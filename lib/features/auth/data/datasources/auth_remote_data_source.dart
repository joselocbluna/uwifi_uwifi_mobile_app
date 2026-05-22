import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:uwifiapp/core/constants/api_endpoints.dart';
import 'package:uwifiapp/core/api/postgrest_api_client.dart';
import 'package:uwifiapp/core/api/postgrest_token_store.dart';

import '../../../../core/utils/app_logger.dart';
import 'auth_local_data_source.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login({required String email, required String password});
  Future<void> logout();
  Future<UserModel?> getCurrentUser();
  Future<bool> isUserLoggedIn();
  Future<void> resetPassword(String email);
  Future<UserModel?> getUserByEmail(String email);
  Future<bool> updatePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final PostgrestApiClient apiClient;
  final PostgrestTokenStore tokenStore;
  final AuthLocalDataSource localDataSource;

  AuthRemoteDataSourceImpl({
    required this.apiClient,
    required this.tokenStore,
    required this.localDataSource,
  });

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      await apiClient.login(username: email, password: password);

      final customerData = await _getCustomerByEmail(email);
      if (customerData == null) {
        throw Exception('Login failed: No customer profile returned');
      }

      AppLogger.navInfo('Customer data: $customerData'); // Log para depuración

      final customerCategoryId = customerData['customer_category_fk'] as int?;

      if (customerCategoryId != null &&
          customerCategoryId != 3 &&
          customerCategoryId != 4) {
        AppLogger.authWarning(
          'Login denied: User has category_id $customerCategoryId which is not allowed in mobile app',
        );

        await apiClient.logout();

        throw Exception(
          'UNAUTHORIZED_USER_TYPE: Los usuarios empresariales no tienen acceso a la aplicación móvil. Por favor, contacte a soporte.',
        );
      }

      AppLogger.authInfo(
        'User category validated: $customerCategoryId - Access granted',
      );

      final firstName = customerData['first_name'] as String?;
      final lastName = customerData['last_name'] as String?;
      final usersData = await _getUserProfileByEmail(email);
      final fullName = _buildFullName(
        firstName: firstName,
        lastName: lastName,
        fallback:
            usersData?['first_name'] != null || usersData?['last_name'] != null
                ? _buildFullName(
                    firstName: usersData?['first_name']?.toString(),
                    lastName: usersData?['last_name']?.toString(),
                  )
                : null,
      );

      AppLogger.authInfo('User full name: $fullName');

      return UserModel(
        id: _resolveUserId(customerData, usersData),
        email: email,
        name: fullName,
        profileImageUrl: _stringOrNull(customerData['userphoto']),
        createdAt: _parseDateTime(customerData['created_at']),
        updatedAt: _parseDateTime(
          usersData?['updated_at_timestamp'] ?? customerData['created_at'],
        ),
        customerId: customerData['customer_id'] as int?,
        customerAfiliateId: customerData['customer_afiliate_id'] as int?,
        sharedLinkId: customerData['shared_link_id'] as String?,
        customerCategoryId: customerCategoryId,
      );
    } catch (e) {
      AppLogger.navInfo('Error in login: $e'); // Log para depuración
      throw Exception('Login failed: $e');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await apiClient.logout();
    } catch (e) {
      throw Exception('Logout failed: $e');
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    try {
      final accessToken = await tokenStore.readAccessToken();
      if (accessToken == null || accessToken.isEmpty) {
        return null;
      }

      final cachedUser = await localDataSource.getCachedUser();
      if (cachedUser == null) {
        return null;
      }

      try {
        final customerData = await _getCustomerByEmail(cachedUser.email);
        if (customerData == null) {
          return cachedUser;
        }

        final usersData = await _getUserProfileByEmail(cachedUser.email);
        return UserModel(
          id: _resolveUserId(customerData, usersData),
          email: cachedUser.email,
          name: _buildFullName(
            firstName: _stringOrNull(customerData['first_name']),
            lastName: _stringOrNull(customerData['last_name']),
            fallback: cachedUser.name,
          ),
          profileImageUrl: _stringOrNull(customerData['userphoto']) ??
              cachedUser.profileImageUrl,
          createdAt: _parseDateTime(customerData['created_at']),
          updatedAt: _parseDateTime(
            usersData?['updated_at_timestamp'] ?? customerData['created_at'],
          ),
          customerId: customerData['customer_id'] as int?,
          customerAfiliateId: customerData['customer_afiliate_id'] as int?,
          sharedLinkId: customerData['shared_link_id'] as String?,
          customerCategoryId: customerData['customer_category_fk'] as int?,
        );
      } catch (customerError) {
        AppLogger.navInfo('Error retrieving customer data: $customerError');
        return cachedUser;
      }
    } catch (e) {
      throw Exception('Failed to get current user: $e');
    }
  }

  @override
  Future<bool> isUserLoggedIn() async {
    try {
      final accessToken = await tokenStore.readAccessToken();
      final refreshToken = await tokenStore.readRefreshToken();
      return (accessToken != null && accessToken.isNotEmpty) ||
          (refreshToken != null && refreshToken.isNotEmpty);
    } catch (e) {
      return false;
    }
  }

  @override
  Future<void> resetPassword(String email) async {
    try {
      AppLogger.navInfo(
        'Solicitando restablecimiento de contraseña para: $email',
      );

      // URL del endpoint para restablecer contraseña
      const url = ApiEndpoints.resetPassword;

      // Realizar la solicitud HTTP POST
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      );

      // Verificar la respuesta
      if (response.statusCode != 200) {
        AppLogger.navError('Error al restablecer contraseña: ${response.body}');
        throw Exception(
          'Error al restablecer contraseña: ${response.statusCode}',
        );
      }

      AppLogger.navInfo(
        'Solicitud de restablecimiento de contraseña enviada con éxito',
      );
    } catch (e) {
      AppLogger.navError('Error en resetPassword: $e');
      throw Exception('Error al restablecer contraseña: $e');
    }
  }

  @override
  Future<UserModel?> getUserByEmail(String email) async {
    try {
      AppLogger.authInfo('Buscando usuario por email: $email');

      final userData = await _getCustomerByEmail(email);
      if (userData != null) {
        final usersData = await _getUserProfileByEmail(email);
        return UserModel(
          id: _resolveUserId(userData, usersData),
          email: email,
          name: _buildFullName(
            firstName: _stringOrNull(userData['first_name']),
            lastName: _stringOrNull(userData['last_name']),
          ),
          profileImageUrl: _stringOrNull(userData['userphoto']),
          customerId: userData['customer_id'] as int?,
          customerAfiliateId: userData['customer_afiliate_id'] as int?,
          sharedLinkId: userData['shared_link_id'] as String?,
          customerCategoryId: userData['customer_category_fk'] as int?,
          createdAt: _parseDateTime(userData['created_at']),
          updatedAt: _parseDateTime(
            usersData?['updated_at_timestamp'] ?? userData['created_at'],
          ),
        );
      }

      // Si no encontramos al usuario, devolvemos null
      AppLogger.authWarning('No se encontró usuario con email: $email');
      return null;
    } catch (e) {
      // Si hay algún error, devolvemos null
      AppLogger.authWarning(
        'Error al buscar usuario con email: $email. Error: $e',
      );
      return null;
    }
  }

  @override
  Future<bool> updatePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    AppLogger.authWarning(
      'Password update requested for $userId but the new backend does not expose a compatible change-password endpoint yet.',
    );
    throw Exception('UPDATE_PASSWORD_NOT_SUPPORTED');
  }

  Future<Map<String, dynamic>?> _getCustomerByEmail(String email) {
    return apiClient.getSingle(
      'customer',
      queryParameters: {
        'email': email.toLowerCase(),
        'limit': 1,
      },
    );
  }

  Future<Map<String, dynamic>?> _getUserProfileByEmail(String email) {
    return apiClient.getSingle(
      'users',
      queryParameters: {
        'email': email.toLowerCase(),
        'limit': 1,
      },
    );
  }

  String _resolveUserId(
    Map<String, dynamic> customerData,
    Map<String, dynamic>? usersData,
  ) {
    final authId = _stringOrNull(customerData['auth_id']);
    if (authId != null && authId.isNotEmpty) {
      return authId;
    }

    final profileId = usersData?['user_profile_id'];
    if (profileId != null) {
      return profileId.toString();
    }

    return (customerData['customer_id'] ?? '').toString();
  }

  DateTime _parseDateTime(dynamic value) {
    if (value is DateTime) {
      return value;
    }
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }
    return DateTime.now();
  }

  String? _stringOrNull(dynamic value) {
    final text = value?.toString();
    return (text == null || text.isEmpty) ? null : text;
  }

  String? _buildFullName({
    String? firstName,
    String? lastName,
    String? fallback,
  }) {
    final parts = [
      if (firstName != null) firstName,
      if (lastName != null) lastName
    ].where((part) => part.trim().isNotEmpty).toList();
    if (parts.isNotEmpty) {
      return parts.join(' ').trim();
    }
    return fallback;
  }
}

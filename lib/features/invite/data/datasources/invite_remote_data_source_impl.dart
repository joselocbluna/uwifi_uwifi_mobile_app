import 'package:uwifiapp/core/api/postgrest_api_client.dart';
import 'package:uwifiapp/core/constants/api_endpoints.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../injection_container.dart';
import '../../../customer/domain/entities/customer_details.dart';
import '../../../customer/presentation/bloc/customer_details_bloc.dart';
import '../models/referral_model.dart';
import 'invite_demo_data.dart';
import 'invite_remote_data_source.dart';

/// Implementación del data source remoto para invitaciones
class InviteRemoteDataSourceImpl implements InviteRemoteDataSource {
  final PostgrestApiClient apiClient;
  final String? sessionUserId;
  final CustomerDetails? customerDetails;

  InviteRemoteDataSourceImpl({
    required this.apiClient,
    this.sessionUserId,
    this.customerDetails,
  });

  @override
  Future<ReferralModel> getUserReferral({
    CustomerDetails? customerDetails,
  }) async {
    AppLogger.navInfo(
      'InviteRemoteDataSource: Iniciando getUserReferral (MODO DEMO)...',
    );

    // Simular delay de red
    await Future.delayed(const Duration(milliseconds: 800));

    try {
      AppLogger.navInfo(
        'InviteRemoteDataSource: Usuario actual: ${sessionUserId ?? "guest"}',
      );

      // Obtener el sharedLinkId desde customerDetails si está disponible
      String? sharedLinkId;
      int? customerId;

      // Primero intentamos usar el customerDetails pasado como parámetro
      CustomerDetails? currentCustomerDetails = customerDetails;

      // Si no está disponible como parámetro, intentamos usar el inyectado
      if (currentCustomerDetails == null) {
        currentCustomerDetails = this.customerDetails;
        if (currentCustomerDetails != null) {
          AppLogger.navInfo(
            'InviteRemoteDataSource: Usando CustomerDetails inyectado',
          );
        }
      } else {
        AppLogger.navInfo(
          'InviteRemoteDataSource: Usando CustomerDetails pasado como parámetro',
        );
      }

      // Si aún no está disponible, intentamos obtenerlo del bloc
      if (currentCustomerDetails == null) {
        try {
          final customerDetailsBloc = getIt<CustomerDetailsBloc>();
          final state = customerDetailsBloc.state;
          if (state is CustomerDetailsLoaded) {
            currentCustomerDetails = state.customerDetails;
            AppLogger.navInfo(
              'InviteRemoteDataSource: CustomerDetails obtenido del bloc',
            );
          }
        } catch (e) {
          AppLogger.navError(
            'InviteRemoteDataSource: Error al obtener CustomerDetailsBloc: $e',
          );
        }
      }

      if (currentCustomerDetails != null) {
        sharedLinkId = currentCustomerDetails.sharedLinkId;
        customerId = currentCustomerDetails.customerId;
        AppLogger.navInfo(
          'InviteRemoteDataSource: Usando sharedLinkId: $sharedLinkId',
        );
      } else {
        AppLogger.navInfo(
          'InviteRemoteDataSource: customerDetails no disponible, usando código generado',
        );
      }

      // Usar datos demo en lugar de consultar Supabase
      AppLogger.navInfo('InviteRemoteDataSource: Generando datos demo...');
      final demoReferral = InviteDemoData.getUserReferralDemo(
        userId: sessionUserId,
        customerId: customerId,
        sharedLinkId: sharedLinkId,
      );

      AppLogger.navInfo(
        'InviteRemoteDataSource: Datos demo generados exitosamente',
      );
      AppLogger.navInfo('Código de referido: ${demoReferral.referralCode}');
      AppLogger.navInfo('Total referidos: ${demoReferral.totalReferrals}');
      AppLogger.navInfo(
        'Ganancias totales: \$${demoReferral.totalEarnings.toStringAsFixed(2)}',
      );

      return demoReferral;
    } catch (e) {
      AppLogger.navError(
        'InviteRemoteDataSource: Error al generar datos demo: $e',
      );
      throw ServerException(e.toString());
    }
  }

  @override
  Future<ReferralModel> generateReferralCode() async {
    try {
      if (sessionUserId == null) {
        throw ServerException();
      }

      // Generar código único
      final referralCode = _generateUniqueCode(sessionUserId!);
      final referralLink =
          '${ApiEndpoints.inviteBaseUrl}?linkShared=$referralCode';

      final referralData = {
        'user_id': sessionUserId,
        'referral_code': referralCode,
        'referral_link': referralLink,
        'total_referrals': 0,
        'total_earnings': 0.0,
        'is_active': true,
        'created_at': DateTime.now().toIso8601String(),
      };

      final existing = await apiClient.getSingle(
        'referrals',
        queryParameters: {'user_id': sessionUserId, 'limit': 1},
      );
      Map<String, dynamic> response;
      if (existing == null) {
        await apiClient.post('referrals', body: referralData);
        response = referralData;
      } else {
        await apiClient.patch(
          'referrals',
          queryParameters: {'user_id': sessionUserId},
          body: referralData,
        );
        response = {...existing, ...referralData};
      }

      return ReferralModel.fromJson(response);
    } catch (e) {
      throw ServerException();
    }
  }

  @override
  Future<Map<String, dynamic>> getReferralStats() async {
    try {
      if (sessionUserId == null) {
        throw ServerException();
      }

      final response = await apiClient.getSingle(
        'referrals',
        queryParameters: {
          'user_id': sessionUserId,
          'limit': 1,
        },
      );

      if (response == null) {
        throw ServerException();
      }

      return response;
    } catch (e) {
      throw ServerException();
    }
  }

  /// Genera un código único basado en el ID del usuario
  String _generateUniqueCode(String userId) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final userHash = userId.hashCode.abs();
    return '${userHash.toString().substring(0, 4)}$timestamp'.substring(0, 12);
  }
}

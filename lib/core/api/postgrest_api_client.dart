import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_environment.dart';
import '../utils/app_logger.dart';
import 'postgrest_auth_session.dart';
import 'postgrest_token_store.dart';

class PostgrestApiClient {
  PostgrestApiClient({
    required http.Client httpClient,
    required PostgrestTokenStore tokenStore,
  })  : _httpClient = httpClient,
        _tokenStore = tokenStore;

  final http.Client _httpClient;
  final PostgrestTokenStore _tokenStore;

  Future<PostgrestAuthSession> login({
    required String username,
    required String password,
  }) async {
    final response = await _request<Map<String, dynamic>>(
      method: 'POST',
      path: '/auth/login',
      requiresAuth: false,
      body: {'username': username, 'password': password},
      parser: _requireMap,
    );

    final session = PostgrestAuthSession.fromMap(response);
    if (session.accessToken.isEmpty || session.refreshToken.isEmpty) {
      throw const FormatException('Login response is missing tokens.');
    }

    await _tokenStore.saveSession(session);
    return session;
  }

  Future<PostgrestAuthSession> refresh({String? refreshToken}) async {
    final resolvedRefreshToken =
        refreshToken ?? await _tokenStore.readRefreshToken();
    if (resolvedRefreshToken == null || resolvedRefreshToken.isEmpty) {
      throw Exception('POSTGREST_REFRESH_TOKEN_MISSING');
    }

    final response = await _request<Map<String, dynamic>>(
      method: 'POST',
      path: '/auth/refresh',
      requiresAuth: false,
      body: {'refresh_token': resolvedRefreshToken},
      parser: _requireMap,
      allowRefreshRetry: false,
    );

    final session = PostgrestAuthSession(
      accessToken: (response['access_token'] ?? '').toString(),
      refreshToken: resolvedRefreshToken,
      expiresIn: int.tryParse((response['expires_in'] ?? 0).toString()) ?? 0,
    );

    if (session.accessToken.isEmpty) {
      throw const FormatException('Refresh response is missing access token.');
    }

    await _tokenStore.updateAccessToken(
      accessToken: session.accessToken,
      expiresIn: session.expiresIn,
    );
    return session;
  }

  Future<void> logout() async {
    final refreshToken = await _tokenStore.readRefreshToken();
    try {
      await _request<dynamic>(
        method: 'POST',
        path: '/auth/logout',
        body: {'refresh_token': refreshToken},
        parser: (json) => json,
      );
    } finally {
      await _tokenStore.clear();
    }
  }

  Future<List<dynamic>> getList(
    String resource, {
    Map<String, dynamic>? queryParameters,
    bool requiresAuth = true,
  }) async {
    return _request<List<dynamic>>(
      method: 'GET',
      path: '/$resource',
      queryParameters: queryParameters,
      requiresAuth: requiresAuth,
      parser: (json) => json is List ? json : <dynamic>[],
    );
  }

  Future<Map<String, dynamic>?> getSingle(
    String resource, {
    Map<String, dynamic>? queryParameters,
    bool requiresAuth = true,
  }) async {
    final items = await getList(
      resource,
      queryParameters: {
        ...?queryParameters,
        'limit': queryParameters?['limit'] ?? 1,
      },
      requiresAuth: requiresAuth,
    );

    if (items.isEmpty) {
      return null;
    }

    final first = items.first;
    if (first is! Map<String, dynamic>) {
      throw const FormatException('Expected a JSON object.');
    }
    return first;
  }

  Future<dynamic> post(
    String resource, {
    required dynamic body,
    bool requiresAuth = true,
  }) {
    return _request<dynamic>(
      method: 'POST',
      path: '/$resource',
      requiresAuth: requiresAuth,
      body: body,
      parser: (json) => json,
    );
  }

  Future<dynamic> patch(
    String resource, {
    required dynamic body,
    Map<String, dynamic>? queryParameters,
  }) {
    return _request<dynamic>(
      method: 'PATCH',
      path: '/$resource',
      queryParameters: queryParameters,
      body: body,
      parser: (json) => json,
    );
  }

  Future<dynamic> put(
    String resource, {
    required dynamic body,
    Map<String, dynamic>? queryParameters,
  }) {
    return _request<dynamic>(
      method: 'PUT',
      path: '/$resource',
      queryParameters: queryParameters,
      body: body,
      parser: (json) => json,
    );
  }

  Future<dynamic> delete(
    String resource, {
    Map<String, dynamic>? queryParameters,
  }) {
    return _request<dynamic>(
      method: 'DELETE',
      path: '/$resource',
      queryParameters: queryParameters,
      parser: (json) => json,
    );
  }

  Future<dynamic> rpc(
    String functionName, {
    Map<String, dynamic>? body,
  }) {
    return _request<dynamic>(
      method: 'POST',
      path: '/rpc/$functionName',
      body: body ?? const <String, dynamic>{},
      parser: (json) => json,
    );
  }

  Future<T> _request<T>({
    required String method,
    required String path,
    required T Function(dynamic json) parser,
    Map<String, dynamic>? queryParameters,
    dynamic body,
    bool requiresAuth = true,
    bool allowRefreshRetry = true,
  }) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (requiresAuth) {
      final accessToken = await _tokenStore.readAccessToken();
      if (accessToken == null || accessToken.isEmpty) {
        throw Exception('POSTGREST_ACCESS_TOKEN_MISSING');
      }
      headers['Authorization'] = 'Bearer $accessToken';
    }

    final uri = _buildUri(path, queryParameters);
    final response = await _send(
      method: method,
      uri: uri,
      headers: headers,
      body: body,
    );

    if (response.statusCode == 401 && requiresAuth && allowRefreshRetry) {
      AppLogger.authWarning('PostgREST token expired. Refreshing session...');
      await refresh();
      return _request(
        method: method,
        path: path,
        parser: parser,
        queryParameters: queryParameters,
        body: body,
        requiresAuth: requiresAuth,
        allowRefreshRetry: false,
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(_extractErrorMessage(response));
    }

    if (response.body.isEmpty) {
      return parser(null);
    }

    final decoded = jsonDecode(response.body);
    return parser(decoded);
  }

  Future<http.Response> _send({
    required String method,
    required Uri uri,
    required Map<String, String> headers,
    dynamic body,
  }) {
    switch (method.toUpperCase()) {
      case 'GET':
        return _httpClient.get(uri, headers: headers);
      case 'POST':
        return _httpClient.post(
          uri,
          headers: headers,
          body: body == null ? null : jsonEncode(body),
        );
      case 'PATCH':
        return _httpClient.patch(
          uri,
          headers: headers,
          body: body == null ? null : jsonEncode(body),
        );
      case 'PUT':
        return _httpClient.put(
          uri,
          headers: headers,
          body: body == null ? null : jsonEncode(body),
        );
      case 'DELETE':
        return _httpClient.delete(uri, headers: headers);
      default:
        throw UnsupportedError('Unsupported HTTP method: $method');
    }
  }

  Uri _buildUri(String path, Map<String, dynamic>? queryParameters) {
    final baseUri = Uri.parse(AppEnvironment.postgrestBaseUrl);
    final mergedPath =
        '${baseUri.path.endsWith('/') ? baseUri.path.substring(0, baseUri.path.length - 1) : baseUri.path}$path';
    return baseUri.replace(
      path: mergedPath,
      queryParameters:
          queryParameters?.map((key, value) => MapEntry(key, '$value')),
    );
  }

  String _extractErrorMessage(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final message =
            decoded['message'] ?? decoded['error'] ?? decoded['detail'];
        if (message != null) {
          return message.toString();
        }
      }
    } catch (_) {
      // Ignore parse errors and fallback to raw body.
    }
    return response.body.isEmpty
        ? 'HTTP ${response.statusCode}'
        : response.body;
  }

  static Map<String, dynamic> _requireMap(dynamic json) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException('Expected a JSON object.');
    }
    return json;
  }
}

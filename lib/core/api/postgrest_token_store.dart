import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'postgrest_auth_session.dart';

class PostgrestTokenStore {
  PostgrestTokenStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _accessTokenKey = 'postgrest_access_token';
  static const _refreshTokenKey = 'postgrest_refresh_token';
  static const _expiresInKey = 'postgrest_access_token_expires_in';

  final FlutterSecureStorage _storage;

  Future<void> saveSession(PostgrestAuthSession session) async {
    await _storage.write(key: _accessTokenKey, value: session.accessToken);
    await _storage.write(key: _refreshTokenKey, value: session.refreshToken);
    await _storage.write(
      key: _expiresInKey,
      value: session.expiresIn.toString(),
    );
  }

  Future<void> updateAccessToken({
    required String accessToken,
    required int expiresIn,
  }) async {
    await _storage.write(key: _accessTokenKey, value: accessToken);
    await _storage.write(key: _expiresInKey, value: expiresIn.toString());
  }

  Future<String?> readAccessToken() async {
    return _storage.read(key: _accessTokenKey);
  }

  Future<String?> readRefreshToken() async {
    return _storage.read(key: _refreshTokenKey);
  }

  Future<void> clear() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
    await _storage.delete(key: _expiresInKey);
  }
}

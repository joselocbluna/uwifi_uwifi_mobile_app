class AppConstants {
  // Development runtime - Postgres-Go + API Gateway v3
  static const String baseUrl = 'https://db-dev.u-wifi.cbluna-dev.com';
  static const String postgrestBaseUrl =
      'https://u-wifi-dev.cbluna-dev.com/postgrest/api';
  static const String apiGatewayBaseUrlV3 = '$baseUrl/uapi-v2/v3';
  static const String n8nbaseUrl = 'https://n8nb-dev.u-wifi.cbluna-dev.com';
  static const String ecombaseUrl = 'https://u-wifi-dev.cbluna-dev.com/ecom';
  static const String zequencebaseUrl = 'https://control-dev.zequenze.com';

  // Storage Keys
  static const String userTokenKey = 'user_token';
  static const String userIdKey = 'user_id';

  // API Endpoints
  static const String loginEndpoint = '/auth/login';
  static const String logoutEndpoint = '/auth/logout';

  // App Configuration
  static const String appName = 'UWifi App';
  static const int connectionTimeout = 30000;
  static const int receiveTimeout = 30000;
}

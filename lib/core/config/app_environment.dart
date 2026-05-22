import '../constants/app_constants.dart';

class AppEnvironment {
  const AppEnvironment._();

  static String get postgrestBaseUrl => AppConstants.postgrestBaseUrl;

  static String get apiGatewayBaseUrlV3 => AppConstants.apiGatewayBaseUrlV3;

  static String get n8nBaseUrl => AppConstants.n8nbaseUrl;

  static String get zequenceBaseUrl => AppConstants.zequencebaseUrl;
}

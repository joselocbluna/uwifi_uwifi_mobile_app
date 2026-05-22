import 'package:uwifiapp/core/constants/app_constants.dart';

class ApiEndpoints {
  // Base URL
  static const String n8nBaseUrl = '${AppConstants.n8nbaseUrl}/webhook';
  static const String postgrestBaseUrl = AppConstants.postgrestBaseUrl;
  static const String zequenceBaseUrl =
      '${AppConstants.zequencebaseUrl}/api/v1';
  static const String apiGatewayBaseUrl = '${AppConstants.baseUrl}/uapi';
  // Legacy reference:
  // static const String apiGatewayBaseUrlV2 = '${AppConstants.baseUrl}/uapi/v2';
  static const String apiGatewayBaseUrlV3 = AppConstants.apiGatewayBaseUrlV3;
  static const String inviteBaseUrl = '${AppConstants.ecombaseUrl}/paymentForm';

  // Auth endpoints
  static const String resetPassword =
      '$n8nBaseUrl/uwifi_customer_reset_password';

  // Gateway endpoints
  static const String gatewayInfo = '$n8nBaseUrl/uwifi_gateway_zequence_info';
  static const String gatewayUsageInfo =
      '$n8nBaseUrl/uwifi_gateway_zequence_info_usage';
  static const String deviceVariables =
      '$zequenceBaseUrl/inventory_device_serial_variables';
  static const String gatewayStatus = '$n8nBaseUrl/uwifi_gateway_status';

  // Billing endpoints
  // static const String processPaymentNewCreditCard =
  //     '$apiGatewayBaseUrlV3/payments/ippay/process'; // Solo para onboarding web
  static const String chargeExistingCard =
      '$apiGatewayBaseUrlV3/payments/ippay/charge-existing';
  static const String reactivateExpiredCustomer =
      '$apiGatewayBaseUrlV3/payments/reactivate';

  // Cards endpoints (Gestión de tarjetas de crédito)
  static const String registerNewCreditCard =
      '$apiGatewayBaseUrlV3/cards/register';
  static const String deleteCreditCard =
      '$apiGatewayBaseUrlV3/cards'; // Se concatena /{cardId}/delete
  static const String updateDefaultCreditCard =
      '$apiGatewayBaseUrlV3/cards'; // Se concatena /{cardId}/set-default
  static const String getCustomerCards =
      '$apiGatewayBaseUrlV3/cards/customer'; // Se concatena /{customerId}

  // Invoices v3
  static const String getInvoices = '$apiGatewayBaseUrlV3/invoices';

  // Gateways v3
  static const String getGatewaysByAccount =
      '$apiGatewayBaseUrlV3/gateways/by-account';

  // Support endpoints
  static const String createSupportTicket =
      '$n8nBaseUrl/uwifi_create_support_ticket';
  static const String uploadTicketFiles =
      '$n8nBaseUrl/uwifi_upload_ticket_files';

  // Affiliate endpoints
  static const String sendAffiliateInvitation = '$apiGatewayBaseUrl/afiliate';

  // API Keys
  static const String zequenceApiKey =
      'd43bdbe46e77d09ef9674c240deb7cd0597d3aae';
}

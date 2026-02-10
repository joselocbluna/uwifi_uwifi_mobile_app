import 'package:uwifiapp/core/constants/app_constants.dart';

class ApiEndpoints {
  // Base URL
  static const String n8nBaseUrl = '${AppConstants.n8nbaseUrl}/webhook';
  static const String supabaseBaseUrl = '${AppConstants.baseUrl}/rest/v1/rpc';
  static const String zequenceBaseUrl =
      '${AppConstants.zequencebaseUrl}/api/v1';
  static const String apiGatewayBaseUrl = '${AppConstants.baseUrl}/uapi';
  static const String inviteBaseUrl = '${AppConstants.ecombaseUrl}/paymentForm';

  // Auth endpoints
  static const String resetPassword =
      '$n8nBaseUrl/uwifi_customer_reset_password';
  static const String customerDetails = '$supabaseBaseUrl/get_customer_details';

  // Gateway endpoints
  static const String gatewayInfo = '$n8nBaseUrl/uwifi_gateway_zequence_info';
  static const String gatewayUsageInfo =
      '$n8nBaseUrl/uwifi_gateway_zequence_info_usage';
  static const String trafficInformation =
      '$supabaseBaseUrl/get_traffic_information';
  static const String deviceVariables =
      '$zequenceBaseUrl/inventory_device_serial_variables';
  static const String gatewayStatus = '$n8nBaseUrl/uwifi_gateway_status';

  // Billing endpoints
  static const String updateAutomaticCharge =
      '$supabaseBaseUrl/update_automatic_charge';
  static const String createManualBilling =
      '$apiGatewayBaseUrl/create-manual-billing';

  // Payment endpoints
  static const String updateDefaultCreditCard =
      '$apiGatewayBaseUrl/update-default-creditcard';
  static const String deleteCreditCard =
      '$apiGatewayBaseUrl/delete-credit-card';
  static const String registerNewCreditCard =
      '$apiGatewayBaseUrl/register-new-creditcard';

  // Support endpoints
  static const String ticketCategories =
      '$supabaseBaseUrl/get_support_ticket_categories';
  static const String createSupportTicket =
      '$n8nBaseUrl/uwifi_create_support_ticket';
  static const String customerTickets = '$supabaseBaseUrl/get_customer_tickets';
  static const String uploadTicketFiles =
      '$n8nBaseUrl/uwifi_upload_ticket_files';

  // Affiliate endpoints
  static const String sendAffiliateInvitation = '$apiGatewayBaseUrl/afiliate';

  // API Keys
  static const String zequenceApiKey =
      'd43bdbe46e77d09ef9674c240deb7cd0597d3aae';
}

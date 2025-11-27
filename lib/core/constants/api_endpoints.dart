class ApiEndpoints {
  // Base URL
  static const String baseUrl = 'https://n8nb.u-wifi.com/webhook';
  static const String supabaseBaseUrl = 'https://db.u-wifi.com/rest/v1/rpc';
  static const String zequenceBaseUrl =
      'https://control-dev.zequenze.com/api/v1';
  static const String airflowBaseUrl = 'https://db.u-wifi.com/uapi';
  static const String inviteBaseUrl = 'https://ecom.u-wifi.com/paymentForm';

  // Auth endpoints
  static const String resetPassword = '$baseUrl/uwifi_customer_reset_password';
  static const String customerDetails = '$supabaseBaseUrl/get_customer_details';

  // Gateway endpoints
  static const String gatewayInfo = '$baseUrl/uwifi_gateway_zequence_info';
  static const String gatewayUsageInfo =
      '$baseUrl/uwifi_gateway_zequence_info_usage';
  static const String trafficInformation =
      '$supabaseBaseUrl/get_traffic_information';
  static const String deviceVariables =
      '$zequenceBaseUrl/inventory_device_serial_variables';
  static const String gatewayReboot =
      '$zequenceBaseUrl/inventory_device_serial_operations';

  // Billing endpoints
  static const String updateAutomaticCharge =
      '$supabaseBaseUrl/update_automatic_charge';
  static const String createManualBilling =
      '$airflowBaseUrl/create-manual-billing';

  // Payment endpoints
  static const String updateDefaultCreditCard =
      '$airflowBaseUrl/update-default-creditcard';
  static const String deleteCreditCard = '$airflowBaseUrl/delete-credit-card';
  static const String registerNewCreditCard =
      '$airflowBaseUrl/register-new-creditcard';

  // Support endpoints
  static const String ticketCategories =
      '$supabaseBaseUrl/get_support_ticket_categories';
  static const String createSupportTicket =
      '$baseUrl/uwifi_create_support_ticket';
  static const String customerTickets = '$supabaseBaseUrl/get_customer_tickets';
  static const String uploadTicketFiles = '$baseUrl/uwifi_upload_ticket_files';

  // Affiliate endpoints
  static const String sendAffiliateInvitation = '$airflowBaseUrl/afiliate';

  // API Keys
  static const String zequenceApiKey =
      'd43bdbe46e77d09ef9674c240deb7cd0597d3aae';
}

import 'dart:convert';

import 'package:uwifiapp/core/api/postgrest_api_client.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/customer_bundle_model.dart';
import 'customer_bundle_remote_data_source.dart';

class CustomerBundleRemoteDataSourceImpl
    implements CustomerBundleRemoteDataSource {
  final PostgrestApiClient apiClient;

  CustomerBundleRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<CustomerBundleModel>> getCustomerBundle(int customerId) async {
    try {
      AppLogger.navInfo(
        'Requesting customer bundle: $customerId',
      );

      final billingAccount = await apiClient.getSingle(
        'billing_account',
        queryParameters: {
          'customer_fk': customerId,
          'limit': 1,
        },
      );

      if (billingAccount == null) {
        return [];
      }

      final billingAccountId = billingAccount['billing_account_id'];
      if (billingAccountId == null) {
        return [];
      }

      final subscriptions = await apiClient.getList(
        'gateway_subscription',
        queryParameters: {
          'billing_account_fk': billingAccountId,
          'sort_by': 'created_at',
          'order': 'desc',
          'limit': 20,
        },
      );

      final routerView = await apiClient.getSingle(
        'customer_router_view',
        queryParameters: {
          'customer_id': customerId,
          'limit': 1,
        },
      );

      final response = subscriptions.map((item) {
        final subscription = item as Map<String, dynamic>;
        return {
          'inventory_product_id': routerView?['inventory_product_fk'] ??
              subscription['gateway_subscription_id'] ??
              0,
          'product_status': subscription['operational_status'] ??
              subscription['billing_status'] ??
              '',
          'gateway': {
            'serie_no':
                subscription['serial_number'] ?? routerView?['serie_no'] ?? '',
          },
        };
      }).toList();

      AppLogger.navInfo('Customer bundle response: ${jsonEncode(response)}');

      // Convert the response to a list of models
      return response.map(CustomerBundleModel.fromJson).toList();
    } catch (e) {
      AppLogger.navError('Error getting customer bundle: $e');
      throw ServerException(e.toString());
    }
  }
}

import 'package:uwifiapp/core/api/postgrest_api_client.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/customer_details_model.dart';

abstract class CustomerRemoteDataSource {
  /// Calls the get_customer_details endpoint.
  ///
  /// Throws a [ServerException] for all error codes.
  Future<CustomerDetailsModel> getCustomerDetails(int customerId);
}

class CustomerRemoteDataSourceImpl implements CustomerRemoteDataSource {
  final PostgrestApiClient apiClient;

  CustomerRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<CustomerDetailsModel> getCustomerDetails(int customerId) async {
    try {
      AppLogger.navInfo(
        'Getting customer details for customerId: $customerId',
      );

      final customer = await apiClient.getSingle(
        'customer',
        queryParameters: {'customer_id': customerId, 'limit': 1},
      );

      if (customer == null) {
        AppLogger.navError(
          'Error getting customer details: null response',
        );
        throw ServerException('Error getting customer details');
      }

      final billingAddress = customer['billing_address_fk'] == null
          ? null
          : await apiClient.getSingle(
              'address',
              queryParameters: {
                'address_id': customer['billing_address_fk'],
                'limit': 1,
              },
            );
      final physicalAddress = customer['physical_address_fk'] == null
          ? null
          : await apiClient.getSingle(
              'address',
              queryParameters: {
                'address_id': customer['physical_address_fk'],
                'limit': 1,
              },
            );

      final billingAccount = await apiClient.getSingle(
        'billing_account',
        queryParameters: {'customer_fk': customerId, 'limit': 1},
      );

      final customerServices = await apiClient.getList(
        'customer_service',
        queryParameters: {
          'customer_fk': customerId,
          'limit': 50,
        },
      );

      final services = <Map<String, dynamic>>[];
      for (final link in customerServices) {
        final linkMap = link as Map<String, dynamic>;
        final serviceFk = linkMap['service_fk'];
        if (serviceFk == null) {
          continue;
        }
        final service = await apiClient.getSingle(
          'service',
          queryParameters: {'service_id': serviceFk, 'limit': 1},
        );
        if (service != null) {
          services.add(service);
        }
      }

      return CustomerDetailsModel.fromJson({
        ...customer,
        'billing_address': billingAddress,
        'physical_address': physicalAddress,
        'billing_cycle': billingAccount == null
            ? null
            : {
                'customer_id': customerId,
                'created_at': billingAccount['created_at'],
                'day': null,
                'bill_due_day': null,
                'frequency': billingAccount['timezone'],
                'automatic_charge': billingAccount['autopay_enabled'] ?? false,
                'grace_days': 0,
              },
        'services': services,
        'notes': const [],
      });
    } catch (e) {
      AppLogger.navError('Error in getCustomerDetails: $e');
      throw ServerException(e.toString());
    }
  }
}

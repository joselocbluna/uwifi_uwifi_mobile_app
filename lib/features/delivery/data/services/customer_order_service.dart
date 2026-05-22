import 'package:uwifiapp/core/api/postgrest_api_client.dart';

import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/customer_order.dart';

class CustomerOrderService {
  final PostgrestApiClient _apiClient;

  CustomerOrderService(this._apiClient);

  Future<List<CustomerOrder>> getCustomerOrders(int customerId) async {
    try {
      AppLogger.navInfo(
        'Fetching customer orders for customer ID: $customerId',
      );

      final customer = await _apiClient.getSingle(
        'customer',
        queryParameters: {'customer_id': customerId, 'limit': 1},
      );

      if (customer == null) {
        throw Exception('Error fetching customer orders: No data found');
      }

      final orders = await _apiClient.getList(
        'order',
        queryParameters: {
          'customer_fk': customerId,
          'sort_by': 'created_at',
          'order': 'desc',
          'limit': 50,
        },
      );
      final orderTypes = await _apiClient.getList(
        'order_type',
        queryParameters: {'limit': 50},
      );
      final orderStatuses = await _apiClient.getList(
        'order_status',
        queryParameters: {'limit': 50},
      );

      final typeById = {
        for (final item in orderTypes)
          (item as Map<String, dynamic>)['order_type_id']: item,
      };
      final statusById = {
        for (final item in orderStatuses)
          (item as Map<String, dynamic>)['order_status_id']: item,
      };

      final hydratedOrders = <Map<String, dynamic>>[];
      for (final item in orders) {
        final order = item as Map<String, dynamic>;
        final actions = await _apiClient.getList(
          'order_action',
          queryParameters: {
            'order_fk': order['order_id'],
            'sort_by': 'started_at',
            'order': 'asc',
            'limit': 50,
          },
        );
        final orderStatus = statusById[order['order_status_fk']];
        final orderType = typeById[order['order_type_fk']];

        hydratedOrders.add({
          'order_id': order['order_id'],
          'order_type': orderType?['name'] ?? 'Unknown',
          'creator_name': null,
          'order_status': {
            'order_id': order['order_id'],
            'last_action': actions.length,
            'last_status': orderStatus?['name'] ?? 'Unknown',
            'last_status_id': order['order_status_fk'] ?? 0,
          },
          'order_actions': actions.map((action) {
            final actionMap = action as Map<String, dynamic>;
            final actionStatus = statusById[actionMap['order_status_fk']];
            return {
              'status': actionStatus?['name'] ?? 'Unknown',
              'order_fk': actionMap['order_fk'],
              'started_at': actionMap['started_at'],
              'started_by': actionMap['started_by'],
              'finished_at': actionMap['finished_at'],
              'finished_by': actionMap['finished_by'],
              'order_action_id': actionMap['order_action_id'],
              'order_status_fk': actionMap['order_status_fk'],
            };
          }).toList(),
          'order_type_id': order['order_type_fk'] ?? 0,
          'order_creation': order['created_at'],
          'order_finished': order['finished_at'],
          'order_creator_id': null,
          'creator_last_name': null,
          'creator_first_name': null,
          'creator_sequential_id': null,
        });
      }

      return [
        CustomerOrder.fromJson({
          'customer_id': customer['customer_id'],
          'customer_first_name': customer['first_name'],
          'customer_last_name': customer['last_name'],
          'customer_email': customer['email'],
          'customer_phone': customer['mobile_phone'],
          'customer_status': customer['status'],
          'customer_creation': customer['created_at'],
          'orders': hydratedOrders,
        }),
      ];
    } catch (e) {
      AppLogger.navError('Error in getCustomerOrders: $e');
      throw Exception('Failed to fetch customer orders: $e');
    }
  }

  // Método para obtener el último estado de pedido de tipo "Shipping Router"
  Future<Order?> getLatestShippingRouterOrder(int customerId) async {
    try {
      final orders = await getCustomerOrders(customerId);

      if (orders.isEmpty) {
        return null;
      }

      // Obtener el primer cliente (asumimos que solo hay uno)
      final customerOrder = orders.first;

      // Filtrar órdenes por tipo "Shipping Router"
      final shippingOrders = customerOrder.orders
          .where((order) => order.orderType == 'Shipping Router')
          .toList();

      if (shippingOrders.isEmpty) {
        return null;
      }

      // Ordenar por fecha de creación descendente para obtener la más reciente
      shippingOrders.sort(
        (a, b) => DateTime.parse(
          b.orderCreation,
        ).compareTo(DateTime.parse(a.orderCreation)),
      );

      return shippingOrders.first;
    } catch (e) {
      AppLogger.navError('Error in getLatestShippingRouterOrder: $e');
      return null;
    }
  }
}

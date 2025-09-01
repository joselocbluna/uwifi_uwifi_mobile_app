import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/customer_order.dart';

class CustomerOrderService {
  final SupabaseClient _supabaseClient;

  CustomerOrderService(this._supabaseClient);

  Future<List<CustomerOrder>> getCustomerOrders(int customerId) async {
    try {
      AppLogger.navInfo(
        'Fetching customer orders for customer ID: $customerId',
      );

      final response = await _supabaseClient.rpc(
        'customer_orders',
        params: {'search': '', 'customer_id': customerId},
      );

      if (response.isEmpty) {
        throw Exception('Error fetching customer orders: No data found');
      }

      final data = response as List;
      return data.map((json) => CustomerOrder.fromJson(json)).toList();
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

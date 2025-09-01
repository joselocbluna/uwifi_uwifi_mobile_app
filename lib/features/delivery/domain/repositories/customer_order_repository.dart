import '../entities/customer_order.dart';
import '../../data/services/customer_order_service.dart';

class CustomerOrderRepository {
  final CustomerOrderService _customerOrderService;

  CustomerOrderRepository(this._customerOrderService);

  Future<List<CustomerOrder>> getCustomerOrders(int customerId) async {
    return await _customerOrderService.getCustomerOrders(customerId);
  }

  Future<Order?> getLatestShippingRouterOrder(int customerId) async {
    return await _customerOrderService.getLatestShippingRouterOrder(customerId);
  }
}

class CustomerOrder {
  final int customerId;
  final String customerFirstName;
  final String customerLastName;
  final String customerEmail;
  final String customerPhone;
  final String customerStatus;
  final String customerCreation;
  final List<Order> orders;

  CustomerOrder({
    required this.customerId,
    required this.customerFirstName,
    required this.customerLastName,
    required this.customerEmail,
    required this.customerPhone,
    required this.customerStatus,
    required this.customerCreation,
    required this.orders,
  });

  factory CustomerOrder.fromJson(Map<String, dynamic> json) {
    return CustomerOrder(
      customerId: json['customer_id'],
      customerFirstName: json['customer_first_name'],
      customerLastName: json['customer_last_name'],
      customerEmail: json['customer_email'],
      customerPhone: json['customer_phone'],
      customerStatus: json['customer_status'],
      customerCreation: json['customer_creation'],
      orders: (json['orders'] as List)
          .map((order) => Order.fromJson(order))
          .toList(),
    );
  }
}

class Order {
  final int orderId;
  final String orderType;
  final String? creatorName;
  final OrderStatus orderStatus;
  final List<OrderAction> orderActions;
  final int orderTypeId;
  final String orderCreation;
  final String? orderFinished;
  final int? orderCreatorId;
  final String? creatorLastName;
  final String? creatorFirstName;
  final String? creatorSequentialId;

  Order({
    required this.orderId,
    required this.orderType,
    required this.orderStatus,
    required this.orderActions,
    required this.orderTypeId,
    required this.orderCreation,
    this.creatorName,
    this.orderFinished,
    this.orderCreatorId,
    this.creatorLastName,
    this.creatorFirstName,
    this.creatorSequentialId,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      orderId: json['order_id'],
      orderType: json['order_type'],
      creatorName: json['creator_name'],
      orderStatus: OrderStatus.fromJson(json['order_status']),
      orderActions: (json['order_actions'] as List)
          .map((action) => OrderAction.fromJson(action))
          .toList(),
      orderTypeId: json['order_type_id'],
      orderCreation: json['order_creation'],
      orderFinished: json['order_finished'],
      orderCreatorId: json['order_creator_id'],
      creatorLastName: json['creator_last_name'],
      creatorFirstName: json['creator_first_name'],
      creatorSequentialId: json['creator_sequential_id'],
    );
  }
}

class OrderStatus {
  final int orderId;
  final int lastAction;
  final String lastStatus;
  final int lastStatusId;

  OrderStatus({
    required this.orderId,
    required this.lastAction,
    required this.lastStatus,
    required this.lastStatusId,
  });

  factory OrderStatus.fromJson(Map<String, dynamic> json) {
    return OrderStatus(
      orderId: json['order_id'],
      lastAction: json['last_action'],
      lastStatus: json['last_status'],
      lastStatusId: json['last_status_id'],
    );
  }
}

class OrderAction {
  final String status;
  final int orderFk;
  final String startedAt;
  final String? startedBy;
  final String? finishedAt;
  final String? finishedBy;
  final int orderActionId;
  final int orderStatusFk;

  OrderAction({
    required this.status,
    required this.orderFk,
    required this.startedAt,
    required this.orderActionId,
    required this.orderStatusFk,
    this.startedBy,
    this.finishedAt,
    this.finishedBy,
  });

  factory OrderAction.fromJson(Map<String, dynamic> json) {
    return OrderAction(
      status: json['status'],
      orderFk: json['order_fk'],
      startedAt: json['started_at'],
      startedBy: json['started_by'],
      finishedAt: json['finished_at'],
      finishedBy: json['finished_by'],
      orderActionId: json['order_action_id'],
      orderStatusFk: json['order_status_fk'],
    );
  }
}

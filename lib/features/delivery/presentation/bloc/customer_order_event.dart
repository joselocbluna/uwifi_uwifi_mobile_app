part of 'customer_order_bloc.dart';

abstract class CustomerOrderEvent extends Equatable {
  const CustomerOrderEvent();

  @override
  List<Object> get props => [];
}

class FetchCustomerOrder extends CustomerOrderEvent {
  final int customerId;

  const FetchCustomerOrder(this.customerId);

  @override
  List<Object> get props => [customerId];
}

class RefreshCustomerOrder extends CustomerOrderEvent {
  final int customerId;

  const RefreshCustomerOrder(this.customerId);

  @override
  List<Object> get props => [customerId];
}

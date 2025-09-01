part of 'customer_order_bloc.dart';

abstract class CustomerOrderState extends Equatable {
  const CustomerOrderState();
  
  @override
  List<Object?> get props => [];
}

class CustomerOrderInitial extends CustomerOrderState {}

class CustomerOrderLoading extends CustomerOrderState {}

class CustomerOrderRefreshing extends CustomerOrderState {
  final Order? previousOrder;
  
  const CustomerOrderRefreshing(this.previousOrder);
  
  @override
  List<Object?> get props => [previousOrder];
}

class CustomerOrderLoaded extends CustomerOrderState {
  final Order order;
  
  const CustomerOrderLoaded(this.order);
  
  @override
  List<Object> get props => [order];
}

class CustomerOrderError extends CustomerOrderState {
  final String message;
  
  const CustomerOrderError(this.message);
  
  @override
  List<Object> get props => [message];
}

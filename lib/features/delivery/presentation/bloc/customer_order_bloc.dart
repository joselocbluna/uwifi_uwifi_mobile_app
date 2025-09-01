import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/customer_order.dart';
import '../../domain/repositories/customer_order_repository.dart';
import '../../../../core/utils/app_logger.dart';

part 'customer_order_event.dart';
part 'customer_order_state.dart';

class CustomerOrderBloc extends Bloc<CustomerOrderEvent, CustomerOrderState> {
  final CustomerOrderRepository _repository;

  CustomerOrderBloc(this._repository) : super(CustomerOrderInitial()) {
    on<FetchCustomerOrder>(_onFetchCustomerOrder);
    on<RefreshCustomerOrder>(_onRefreshCustomerOrder);
  }

  Future<void> _onFetchCustomerOrder(
    FetchCustomerOrder event,
    Emitter<CustomerOrderState> emit,
  ) async {
    try {
      emit(CustomerOrderLoading());
      
      final order = await _repository.getLatestShippingRouterOrder(event.customerId);
      
      if (order != null) {
        emit(CustomerOrderLoaded(order));
      } else {
        emit(const CustomerOrderError('No shipping router orders found'));
      }
    } catch (e) {
      AppLogger.navError('Error in _onFetchCustomerOrder: $e');
      emit(CustomerOrderError(e.toString()));
    }
  }

  Future<void> _onRefreshCustomerOrder(
    RefreshCustomerOrder event,
    Emitter<CustomerOrderState> emit,
  ) async {
    try {
      emit(CustomerOrderRefreshing(
        (state is CustomerOrderLoaded) 
          ? (state as CustomerOrderLoaded).order 
          : null
      ));
      
      final order = await _repository.getLatestShippingRouterOrder(event.customerId);
      
      if (order != null) {
        emit(CustomerOrderLoaded(order));
      } else {
        emit(const CustomerOrderError('No shipping router orders found'));
      }
    } catch (e) {
      AppLogger.navError('Error in _onRefreshCustomerOrder: $e');
      emit(CustomerOrderError(e.toString()));
    }
  }
}

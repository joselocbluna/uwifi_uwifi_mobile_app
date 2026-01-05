part of 'customer_referral_bloc.dart';

/// Estados para el CustomerReferralBloc
abstract class CustomerReferralState extends Equatable {
  const CustomerReferralState();

  @override
  List<Object> get props => [];
}

/// Estado inicial
class CustomerReferralInitial extends CustomerReferralState {}

/// Estado de carga
class CustomerReferralLoading extends CustomerReferralState {}

/// Estado de éxito con datos cargados
class CustomerReferralLoaded extends CustomerReferralState {
  final CustomerReferralSummary summary;
  final List<CustomerReferralLog> logs;

  const CustomerReferralLoaded({
    required this.summary,
    required this.logs,
  });

  @override
  List<Object> get props => [summary, logs];
}

/// Estado de error
class CustomerReferralError extends CustomerReferralState {
  final String message;

  const CustomerReferralError(this.message);

  @override
  List<Object> get props => [message];
}

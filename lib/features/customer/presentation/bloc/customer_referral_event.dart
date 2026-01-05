part of 'customer_referral_bloc.dart';

/// Eventos para el CustomerReferralBloc
abstract class CustomerReferralEvent extends Equatable {
  const CustomerReferralEvent();

  @override
  List<Object> get props => [];
}

/// Evento para cargar el resumen y log de referrals
class FetchCustomerReferrals extends CustomerReferralEvent {
  final int customerId;

  const FetchCustomerReferrals(this.customerId);

  @override
  List<Object> get props => [customerId];
}

/// Evento para refrescar los datos de referrals
class RefreshCustomerReferrals extends CustomerReferralEvent {
  final int customerId;

  const RefreshCustomerReferrals(this.customerId);

  @override
  List<Object> get props => [customerId];
}

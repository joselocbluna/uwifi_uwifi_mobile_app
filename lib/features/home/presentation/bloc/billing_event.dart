import 'package:equatable/equatable.dart';

abstract class BillingEvent extends Equatable {
  const BillingEvent();

  @override
  List<Object> get props => [];
}

class GetBillingPeriodEvent extends BillingEvent {
  final String customerId;

  const GetBillingPeriodEvent({required this.customerId});

  @override
  List<Object> get props => [customerId];
}

class GetCustomerBalanceEvent extends BillingEvent {
  final String customerId;

  const GetCustomerBalanceEvent({required this.customerId});

  @override
  List<Object> get props => [customerId];
}

class UpdateAutomaticChargeEvent extends BillingEvent {
  final String customerId;
  final bool value;

  const UpdateAutomaticChargeEvent({
    required this.customerId,
    required this.value,
  });

  @override
  List<Object> get props => [customerId, value];
}

// /// Evento para procesar pago con tarjeta nueva
// class ProcessPaymentNewCardEvent extends BillingEvent {
//   final int customerId;
//   final String billingDate;
//   final double discount;
//   final bool autoPayment;
//   final Map<String, dynamic> cardData;

//   const ProcessPaymentNewCardEvent({
//     required this.customerId,
//     required this.billingDate,
//     required this.discount,
//     required this.autoPayment,
//     required this.cardData,
//   });

//   @override
//   List<Object> get props => [
//         customerId,
//         billingDate,
//         discount,
//         autoPayment,
//         cardData,
//       ];
// }
// NOTA: Solo se usa en onboarding web, no en app móvil

/// Evento para cobrar con tarjeta existente
class ChargeExistingCardEvent extends BillingEvent {
  final int customerId;
  final String billingDate;
  final double discount;
  final bool autoPayment;
  final String cardId;

  const ChargeExistingCardEvent({
    required this.customerId,
    required this.billingDate,
    required this.discount,
    required this.autoPayment,
    required this.cardId,
  });

  @override
  List<Object> get props => [
    customerId,
    billingDate,
    discount,
    autoPayment,
    cardId,
  ];
}

/// Evento para reactivar un cliente con status 'Expired'
class ReactivateExpiredCustomerEvent extends BillingEvent {
  final int customerId;
  final String cardId;

  const ReactivateExpiredCustomerEvent({
    required this.customerId,
    required this.cardId,
  });

  @override
  List<Object> get props => [customerId, cardId];
}

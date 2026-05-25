import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:uwifiapp/core/errors/failures.dart';
import 'package:uwifiapp/core/usecases/usecase.dart';

import '../repositories/billing_repository.dart';

// /// Use case para procesar pago con tarjeta nueva
// class ProcessPaymentNewCard
//     implements UseCase<bool, ProcessPaymentNewCardParams> {
//   final BillingRepository repository;

//   ProcessPaymentNewCard(this.repository);

//   @override
//   Future<Either<Failure, bool>> call(ProcessPaymentNewCardParams params) async {
//     return await repository.processPaymentNewCard(
//       customerId: params.customerId,
//       billingDate: params.billingDate,
//       discount: params.discount,
//       autoPayment: params.autoPayment,
//       cardData: params.cardData,
//     );
//   }
// }

// class ProcessPaymentNewCardParams extends Equatable {
//   final int customerId;
//   final String billingDate;
//   final double discount;
//   final bool autoPayment;
//   final Map<String, dynamic> cardData;

//   const ProcessPaymentNewCardParams({
//     required this.customerId,
//     required this.billingDate,
//     required this.discount,
//     required this.autoPayment,
//     required this.cardData,
//   });

//   @override
//   List<Object?> get props => [
//         customerId,
//         billingDate,
//         discount,
//         autoPayment,
//         cardData,
//       ];
// }
// NOTA: Solo se usa en onboarding web, no en app móvil

/// Use case para cobrar con tarjeta existente
class ChargeExistingCard implements UseCase<bool, ChargeExistingCardParams> {
  final BillingRepository repository;

  ChargeExistingCard(this.repository);

  @override
  Future<Either<Failure, bool>> call(ChargeExistingCardParams params) async {
    return await repository.chargeExistingCard(
      customerId: params.customerId,
      billingDate: params.billingDate,
      discount: params.discount,
      autoPayment: params.autoPayment,
      cardId: params.cardId,
    );
  }
}

class ChargeExistingCardParams extends Equatable {
  final int customerId;
  final String billingDate;
  final double discount;
  final bool autoPayment;
  final String cardId;

  const ChargeExistingCardParams({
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

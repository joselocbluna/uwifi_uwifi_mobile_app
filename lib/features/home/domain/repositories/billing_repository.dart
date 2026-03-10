import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/billing_period.dart';

abstract class BillingRepository {
  /// Obtiene el período de facturación actual para un cliente
  ///
  /// Retorna un [BillingPeriod] si la solicitud es exitosa
  /// Retorna un [Failure] si hay un error
  Future<Either<Failure, BillingPeriod>> getCurrentBillingPeriod(
    String customerId,
  );

  /// Obtiene el balance (monto a pagar) para un cliente
  Future<Either<Failure, double>> getCustomerBalance(String customerId);

  /// Actualiza el estado de cargo automático (AutoPay) para un cliente
  ///
  /// [customerId] - ID del cliente
  /// [value] - true para activar AutoPay, false para desactivarlo
  ///
  /// Retorna [true] si la actualización fue exitosa
  /// Retorna un [Failure] si hay un error
  Future<Either<Failure, bool>> updateAutomaticCharge({
    required String customerId,
    required bool value,
  });

  // /// Procesa un pago con una tarjeta nueva (IPPAY)
  // Future<Either<Failure, bool>> processPaymentNewCard({
  //   required int customerId,
  //   required String billingDate,
  //   required double discount,
  //   required bool autoPayment,
  //   required Map<String, dynamic> cardData,
  // });
  // NOTA: Solo se usa en onboarding web, no en app móvil

  /// Cobra con una tarjeta existente (IPPAY)
  Future<Either<Failure, bool>> chargeExistingCard({
    required int customerId,
    required String billingDate,
    required double discount,
    required bool autoPayment,
    required String cardId,
  });

  /// Reactiva un cliente con status 'Expired'
  Future<Either<Failure, bool>> reactivateExpiredCustomer({
    required int customerId,
    required String cardId,
  });
}

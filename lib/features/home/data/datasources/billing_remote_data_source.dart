import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../models/billing_period_model.dart';

abstract class BillingRemoteDataSource {
  /// Obtiene el período de facturación actual para un cliente
  ///
  /// Retorna un [BillingPeriodModel] si la solicitud es exitosa
  /// Lanza una [ServerException] si hay un error en el servidor
  Future<Either<Failure, BillingPeriodModel>> getCurrentBillingPeriod(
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

  ///
  /// [customerId] - ID del cliente
  /// [billingDate] - Fecha de facturación en formato 'YYYY-MM-DD'
  /// [discount] - Monto de descuento a aplicar
  /// [autoPayment] - Indica si se debe usar el pago automático
  // /// Procesa un pago con una tarjeta nueva (IPPAY)
  // ///
  // /// Retorna [true] si el pago fue exitoso
  // /// Retorna un [Failure] si hay un error
  // Future<Either<Failure, bool>> processPaymentNewCard({
  //   required int customerId,
  //   required String billingDate,
  //   required double discount,
  //   required bool autoPayment,
  //   required Map<String, dynamic> cardData,
  // });
  // NOTA: Solo se usa en onboarding web, no en app móvil

  /// Cobra con una tarjeta existente (IPPAY)
  ///
  /// [customerId] - ID del cliente
  /// [billingDate] - Fecha de facturación en formato 'YYYY-MM-DD'
  /// [discount] - Monto de descuento a aplicar
  /// [autoPayment] - Indica si se debe usar el pago automático
  /// [cardId] - ID de la tarjeta existente a usar
  ///
  /// Retorna [true] si el pago fue exitoso
  /// Retorna un [Failure] si hay un error
  Future<Either<Failure, bool>> chargeExistingCard({
    required int customerId,
    required String billingDate,
    required double discount,
    required bool autoPayment,
    required String cardId,
  });

  /// Reactiva un cliente con status 'Expired'
  ///
  /// [customerId] - ID del cliente a reactivar
  /// [cardId] - ID de la tarjeta registrada para cobrar
  ///
  /// Retorna [true] si la reactivación fue exitosa
  /// Retorna un [Failure] si hay un error
  Future<Either<Failure, bool>> reactivateExpiredCustomer({
    required int customerId,
    required String cardId,
  });
}

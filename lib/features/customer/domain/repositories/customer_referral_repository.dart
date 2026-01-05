import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/customer_referral_log.dart';
import '../entities/customer_referral_summary.dart';

/// Repositorio abstracto para operaciones de referrals de clientes
abstract class CustomerReferralRepository {
  /// Obtiene el resumen de referrals de un cliente
  /// 
  /// Retorna [CustomerReferralSummary] con los totales agregados
  /// Retorna [Failure] si hay algún error
  Future<Either<Failure, CustomerReferralSummary>> getReferralSummary(
    int customerId,
  );

  /// Obtiene el log detallado de referrals de un cliente
  /// 
  /// Retorna una lista de [CustomerReferralLog] con cada referral
  /// Retorna [Failure] si hay algún error
  Future<Either<Failure, List<CustomerReferralLog>>> getReferralLog(
    int customerId,
  );
}

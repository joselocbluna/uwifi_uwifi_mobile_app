import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/customer_referral_log.dart';
import '../repositories/customer_referral_repository.dart';
import 'get_referral_summary.dart'; // Para reutilizar ReferralParams

/// Use case para obtener el log detallado de referrals de un cliente
class GetReferralLog
    implements UseCase<List<CustomerReferralLog>, ReferralParams> {
  final CustomerReferralRepository repository;

  GetReferralLog(this.repository);

  @override
  Future<Either<Failure, List<CustomerReferralLog>>> call(
    ReferralParams params,
  ) async {
    return await repository.getReferralLog(params.customerId);
  }
}

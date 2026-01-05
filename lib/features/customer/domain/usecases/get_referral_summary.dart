import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/customer_referral_summary.dart';
import '../repositories/customer_referral_repository.dart';

/// Use case para obtener el resumen de referrals de un cliente
class GetReferralSummary
    implements UseCase<CustomerReferralSummary, ReferralParams> {
  final CustomerReferralRepository repository;

  GetReferralSummary(this.repository);

  @override
  Future<Either<Failure, CustomerReferralSummary>> call(
    ReferralParams params,
  ) async {
    return await repository.getReferralSummary(params.customerId);
  }
}

/// Parámetros para los use cases de referrals
class ReferralParams extends Equatable {
  final int customerId;

  const ReferralParams({required this.customerId});

  @override
  List<Object?> get props => [customerId];
}

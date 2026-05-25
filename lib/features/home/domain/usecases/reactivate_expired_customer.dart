import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:uwifiapp/core/errors/failures.dart';
import 'package:uwifiapp/core/usecases/usecase.dart';

import '../repositories/billing_repository.dart';

/// Use case para reactivar un cliente con status 'Expired'
class ReactivateExpiredCustomer
    implements UseCase<bool, ReactivateExpiredCustomerParams> {
  final BillingRepository repository;

  ReactivateExpiredCustomer(this.repository);

  @override
  Future<Either<Failure, bool>> call(
    ReactivateExpiredCustomerParams params,
  ) async {
    return await repository.reactivateExpiredCustomer(
      customerId: params.customerId,
      cardId: params.cardId,
    );
  }
}

class ReactivateExpiredCustomerParams extends Equatable {
  final int customerId;
  final String cardId;

  const ReactivateExpiredCustomerParams({
    required this.customerId,
    required this.cardId,
  });

  @override
  List<Object?> get props => [customerId, cardId];
}

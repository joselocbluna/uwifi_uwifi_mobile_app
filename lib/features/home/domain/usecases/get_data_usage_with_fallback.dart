import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/data_usage.dart';
import '../repositories/gateway_repository.dart';

class GetDataUsageWithFallback
    implements UseCase<DataUsage, DataUsageWithFallbackParams> {
  final GatewayRepository repository;

  GetDataUsageWithFallback(this.repository);

  @override
  Future<Either<Failure, DataUsage>> call(
    DataUsageWithFallbackParams params,
  ) async {
    return await repository.getDataUsageWithFallback(
      params.customerId,
      params.serialNumber,
    );
  }
}

class DataUsageWithFallbackParams extends Equatable {
  final String customerId;
  final String? serialNumber;

  const DataUsageWithFallbackParams({
    required this.customerId,
    this.serialNumber,
  });

  @override
  List<Object?> get props => [customerId, serialNumber];
}

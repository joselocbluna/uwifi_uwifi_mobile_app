import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/traffic_data.dart';
import '../repositories/traffic_repository.dart';

class GetTrafficInformationWithFallback
    implements UseCase<List<TrafficData>, TrafficWithFallbackParams> {
  final TrafficRepository repository;

  GetTrafficInformationWithFallback(this.repository);

  @override
  Future<Either<Failure, List<TrafficData>>> call(
    TrafficWithFallbackParams params,
  ) async {
    return await repository.getTrafficInformationWithFallback(
      params.customerId,
      params.startDate,
      params.endDate,
      params.serialNumber,
    );
  }
}

class TrafficWithFallbackParams extends Equatable {
  final String customerId;
  final String startDate;
  final String endDate;
  final String? serialNumber;

  const TrafficWithFallbackParams({
    required this.customerId,
    required this.startDate,
    required this.endDate,
    this.serialNumber,
  });

  @override
  List<Object?> get props => [customerId, startDate, endDate, serialNumber];
}

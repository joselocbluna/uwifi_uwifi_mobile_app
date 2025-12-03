import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/data_usage.dart';

abstract class GatewayRepository {
  Future<Either<Failure, DataUsage>> getDataUsage(String customerId);
  
  /// Intenta obtener datos con fallback a gateway_information_daily
  /// si el endpoint principal no tiene datos
  Future<Either<Failure, DataUsage>> getDataUsageWithFallback(
    String customerId,
    String? serialNumber,
  );
}

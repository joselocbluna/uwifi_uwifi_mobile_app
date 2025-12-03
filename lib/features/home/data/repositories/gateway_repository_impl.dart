import 'package:dartz/dartz.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/data_usage.dart';
import '../../domain/repositories/gateway_repository.dart';
import '../datasources/gateway_remote_data_source.dart';

class GatewayRepositoryImpl implements GatewayRepository {
  final GatewayRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  GatewayRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, DataUsage>> getDataUsage(String customerId) async {
    if (await networkInfo.isConnected) {
      try {
        final dataUsage = await remoteDataSource.getDataUsage(customerId);
        return Right(dataUsage);
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return const Left(NetworkFailure('No hay conexión a Internet'));
    }
  }

  @override
  Future<Either<Failure, DataUsage>> getDataUsageWithFallback(
    String customerId,
    String? serialNumber,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        AppLogger.navInfo(
          '🔄 [REPOSITORY] Obteniendo datos de uso con fallback para customerId: $customerId',
        );
        
        // Si no hay serialNumber, usar método estándar
        if (serialNumber == null || serialNumber.isEmpty) {
          AppLogger.navInfo(
            '⚠️ [REPOSITORY] No hay serialNumber, usando método estándar',
          );
          final dataUsage = await remoteDataSource.getDataUsage(customerId);
          return Right(dataUsage);
        }
        
        // Usar método con fallback del data source
        final dataUsage = await remoteDataSource.getDataUsageWithFallback(
          customerId,
          serialNumber,
        );
        
        return Right(dataUsage);
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return const Left(NetworkFailure('No hay conexión a Internet'));
    }
  }
}

import 'package:dartz/dartz.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/customer_referral_log.dart';
import '../../domain/entities/customer_referral_summary.dart';
import '../../domain/repositories/customer_referral_repository.dart';
import '../datasources/customer_referral_remote_data_source.dart';

/// Implementación del repositorio de referrals
class CustomerReferralRepositoryImpl implements CustomerReferralRepository {
  final CustomerReferralRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  CustomerReferralRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, CustomerReferralSummary>> getReferralSummary(
    int customerId,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final summary = await remoteDataSource.getReferralSummary(customerId);
        return Right(summary);
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      }
    } else {
      return const Left(
        NetworkFailure('No internet connection'),
      );
    }
  }

  @override
  Future<Either<Failure, List<CustomerReferralLog>>> getReferralLog(
    int customerId,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final logs = await remoteDataSource.getReferralLog(customerId);
        return Right(logs);
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      }
    } else {
      return const Left(
        NetworkFailure('No internet connection'),
      );
    }
  }
}

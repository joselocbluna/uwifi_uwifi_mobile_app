import 'package:dartz/dartz.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/customer_clicked.dart';
import '../../domain/repositories/customer_clicked_repository.dart';
import '../datasources/customer_clicked_remote_data_source.dart';
import '../models/customer_clicked_model.dart';

/// Implementación del repositorio para manejar los clicks de usuarios
class CustomerClickedRepositoryImpl implements CustomerClickedRepository {
  final CustomerClickedRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  CustomerClickedRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, bool>> registerCustomerClicked(
    CustomerClicked clicked,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final model = CustomerClickedModel.fromEntity(clicked);
        final result = await remoteDataSource.registerCustomerClicked(model);
        return Right(result);
      } on ServerException {
        return const Left(ServerFailure());
      }
    } else {
      return const Left(NetworkFailure());
    }
  }
}

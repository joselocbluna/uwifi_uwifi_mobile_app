import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/gateway_operations_repository.dart';

class RestartGateway implements UseCase<bool, RestartGatewayParams> {
  final GatewayOperationsRepository repository;

  RestartGateway(this.repository);

  @override
  Future<Either<Failure, bool>> call(RestartGatewayParams params) async {
    return await repository.restartGateway(params.serialNumber);
  }
}

class RestartGatewayParams extends Equatable {
  final String serialNumber;

  const RestartGatewayParams({required this.serialNumber});

  @override
  List<Object> get props => [serialNumber];
}

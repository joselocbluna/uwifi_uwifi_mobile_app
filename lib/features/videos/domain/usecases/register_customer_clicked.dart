import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/customer_clicked.dart';
import '../repositories/customer_clicked_repository.dart';

/// Caso de uso para registrar un click de usuario en un enlace de video
class RegisterCustomerClicked implements UseCase<bool, RegisterCustomerClickedParams> {
  final CustomerClickedRepository repository;

  RegisterCustomerClicked(this.repository);

  @override
  Future<Either<Failure, bool>> call(RegisterCustomerClickedParams params) async {
    return await repository.registerCustomerClicked(
      CustomerClicked(
        mediaFileId: params.mediaFileId,
        customerId: params.customerId,
        pointsEarned: params.pointsEarned,
        dollarsEarned: params.dollarsEarned,
        customerAfiliateId: params.customerAfiliateId,
      ),
    );
  }
}

/// Parámetros para el caso de uso RegisterCustomerClicked
class RegisterCustomerClickedParams extends Equatable {
  final String mediaFileId;
  final int customerId;
  final int pointsEarned;
  final double dollarsEarned;
  final int customerAfiliateId;

  const RegisterCustomerClickedParams({
    required this.mediaFileId,
    required this.customerId,
    required this.pointsEarned,
    required this.dollarsEarned,
    required this.customerAfiliateId,
  });

  @override
  List<Object?> get props => [
        mediaFileId,
        customerId,
        pointsEarned,
        dollarsEarned,
        customerAfiliateId,
      ];
}

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/customer_clicked.dart';

/// Repositorio para manejar los clicks de usuarios en enlaces de videos
abstract class CustomerClickedRepository {
  Future<Either<Failure, bool>> registerCustomerClicked(CustomerClicked clicked);
}

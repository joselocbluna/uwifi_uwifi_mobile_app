import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/notification_repository.dart';

/// Caso de uso para eliminar una notificación
class DeleteNotification implements UseCase<void, int> {
  final NotificationRepository repository;

  DeleteNotification(this.repository);

  @override
  Future<Either<Failure, void>> call(int notificationId) async {
    return await repository.deleteNotification(notificationId);
  }
}

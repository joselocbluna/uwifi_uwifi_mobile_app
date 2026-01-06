import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/notification_entity.dart';
import '../repositories/notification_repository.dart';

/// Caso de uso para obtener las notificaciones del usuario
class GetNotifications implements UseCase<List<NotificationEntity>, int> {
  final NotificationRepository repository;

  GetNotifications(this.repository);

  @override
  Future<Either<Failure, List<NotificationEntity>>> call(int customerId) async {
    return await repository.getNotifications(customerId);
  }
}

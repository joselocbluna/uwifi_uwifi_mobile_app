import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/notification_repository.dart';

/// Caso de uso para obtener el contador de notificaciones no leídas
class GetUnreadCount implements UseCase<int, int> {
  final NotificationRepository repository;

  GetUnreadCount(this.repository);

  @override
  Future<Either<Failure, int>> call(int customerId) async {
    return await repository.getUnreadCount(customerId);
  }
}

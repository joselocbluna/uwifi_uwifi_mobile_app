import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/notification_repository.dart';

/// Parámetros para marcar todas las notificaciones como leídas
class MarkAllAsReadParams {
  final int customerId;
  final String userId;

  const MarkAllAsReadParams({
    required this.customerId,
    required this.userId,
  });
}

/// Caso de uso para marcar todas las notificaciones como leídas
class MarkAllAsRead implements UseCase<void, MarkAllAsReadParams> {
  final NotificationRepository repository;

  MarkAllAsRead(this.repository);

  @override
  Future<Either<Failure, void>> call(MarkAllAsReadParams params) async {
    return await repository.markAllAsRead(
      params.customerId,
      params.userId,
    );
  }
}

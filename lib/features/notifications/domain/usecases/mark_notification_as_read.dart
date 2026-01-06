import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/notification_repository.dart';

/// Parámetros para marcar una notificación como leída
class MarkAsReadParams extends Equatable {
  final int notificationId;
  final String userId;

  const MarkAsReadParams({
    required this.notificationId,
    required this.userId,
  });

  @override
  List<Object?> get props => [notificationId, userId];
}

/// Caso de uso para marcar una notificación como leída
class MarkNotificationAsRead implements UseCase<void, MarkAsReadParams> {
  final NotificationRepository repository;

  MarkNotificationAsRead(this.repository);

  @override
  Future<Either<Failure, void>> call(MarkAsReadParams params) async {
    return await repository.markAsRead(
      params.notificationId,
      params.userId,
    );
  }
}

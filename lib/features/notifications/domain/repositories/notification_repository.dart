import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/notification_entity.dart';

/// Repository para gestionar notificaciones
abstract class NotificationRepository {
  /// Obtiene todas las notificaciones del usuario
  Future<Either<Failure, List<NotificationEntity>>> getNotifications(
    int customerId,
  );

  /// Obtiene el contador de notificaciones no leídas
  Future<Either<Failure, int>> getUnreadCount(int customerId);

  /// Marca una notificación como leída
  Future<Either<Failure, void>> markAsRead(
    int notificationId,
    String userId,
  );

  /// Suscribe a notificaciones en tiempo real
  Stream<NotificationEntity> subscribeToNotifications(int customerId);
}

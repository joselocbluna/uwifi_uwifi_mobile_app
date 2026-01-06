import '../entities/notification_entity.dart';
import '../repositories/notification_repository.dart';

/// Caso de uso para suscribirse a notificaciones en tiempo real
class SubscribeToNotifications {
  final NotificationRepository repository;

  SubscribeToNotifications(this.repository);

  Stream<NotificationEntity> call(int customerId) {
    return repository.subscribeToNotifications(customerId);
  }
}

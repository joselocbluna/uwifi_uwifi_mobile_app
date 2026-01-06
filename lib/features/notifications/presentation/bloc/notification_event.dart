import 'package:equatable/equatable.dart';

import '../../domain/entities/notification_entity.dart';

/// Eventos del Bloc de notificaciones
abstract class NotificationEvent extends Equatable {
  const NotificationEvent();

  @override
  List<Object?> get props => [];
}

/// Evento para cargar las notificaciones
class LoadNotificationsEvent extends NotificationEvent {
  final int customerId;

  const LoadNotificationsEvent(this.customerId);

  @override
  List<Object?> get props => [customerId];
}

/// Evento para cargar el contador de no leídas
class LoadUnreadCountEvent extends NotificationEvent {
  final int customerId;

  const LoadUnreadCountEvent(this.customerId);

  @override
  List<Object?> get props => [customerId];
}

/// Evento para marcar una notificación como leída
class MarkAsReadEvent extends NotificationEvent {
  final int notificationId;
  final String userId;

  const MarkAsReadEvent({
    required this.notificationId,
    required this.userId,
  });

  @override
  List<Object?> get props => [notificationId, userId];
}

/// Evento para suscribirse a notificaciones en tiempo real
class SubscribeToRealtimeEvent extends NotificationEvent {
  final int customerId;

  const SubscribeToRealtimeEvent(this.customerId);

  @override
  List<Object?> get props => [customerId];
}

/// Evento cuando se recibe una nueva notificación via Realtime
class NewNotificationReceivedEvent extends NotificationEvent {
  final NotificationEntity notification;

  const NewNotificationReceivedEvent(this.notification);

  @override
  List<Object?> get props => [notification];
}

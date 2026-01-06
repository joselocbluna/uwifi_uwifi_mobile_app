import 'package:equatable/equatable.dart';

import '../../domain/entities/notification_entity.dart';

/// Estados del Bloc de notificaciones
abstract class NotificationState extends Equatable {
  const NotificationState();

  @override
  List<Object?> get props => [];
}

/// Estado inicial
class NotificationInitial extends NotificationState {
  const NotificationInitial();
}

/// Estado de carga
class NotificationLoading extends NotificationState {
  const NotificationLoading();
}

/// Estado con notificaciones cargadas
class NotificationLoaded extends NotificationState {
  final List<NotificationEntity> notifications;
  final int unreadCount;
  final String currentFilter; // 'all', 'unread', 'read'

  const NotificationLoaded({
    required this.notifications,
    required this.unreadCount,
    this.currentFilter = 'all',
  });

  @override
  List<Object?> get props => [notifications, unreadCount, currentFilter];

  /// Obtiene las notificaciones filtradas
  List<NotificationEntity> get filteredNotifications {
    switch (currentFilter) {
      case 'unread':
        return notifications.where((n) => n.isUnread).toList();
      case 'read':
        return notifications.where((n) => n.isRead).toList();
      default:
        return notifications;
    }
  }

  /// Copia el estado con valores actualizados
  NotificationLoaded copyWith({
    List<NotificationEntity>? notifications,
    int? unreadCount,
    String? currentFilter,
  }) {
    return NotificationLoaded(
      notifications: notifications ?? this.notifications,
      unreadCount: unreadCount ?? this.unreadCount,
      currentFilter: currentFilter ?? this.currentFilter,
    );
  }
}

/// Estado de error
class NotificationError extends NotificationState {
  final String message;

  const NotificationError(this.message);

  @override
  List<Object?> get props => [message];
}

/// Estado cuando se recibe una nueva notificación
class NewNotificationReceived extends NotificationState {
  final NotificationEntity notification;
  final List<NotificationEntity> allNotifications;
  final int unreadCount;

  const NewNotificationReceived({
    required this.notification,
    required this.allNotifications,
    required this.unreadCount,
  });

  @override
  List<Object?> get props => [notification, allNotifications, unreadCount];
}

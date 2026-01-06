import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/usecases/delete_notification.dart';
import '../../domain/usecases/get_notifications.dart';
import '../../domain/usecases/get_unread_count.dart';
import '../../domain/usecases/mark_all_as_read.dart';
import '../../domain/usecases/mark_notification_as_read.dart';
import '../../domain/usecases/subscribe_to_notifications.dart';
import 'notification_event.dart';
import 'notification_state.dart';

/// Bloc para gestionar el estado de las notificaciones
class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final GetNotifications getNotifications;
  final GetUnreadCount getUnreadCount;
  final MarkNotificationAsRead markNotificationAsRead;
  final MarkAllAsRead markAllAsRead;
  final DeleteNotification deleteNotification;
  final SubscribeToNotifications subscribeToNotifications;

  StreamSubscription<NotificationEntity>? _realtimeSubscription;

  NotificationBloc({
    required this.getNotifications,
    required this.getUnreadCount,
    required this.markNotificationAsRead,
    required this.markAllAsRead,
    required this.deleteNotification,
    required this.subscribeToNotifications,
  }) : super(const NotificationInitial()) {
    on<LoadNotificationsEvent>(_onLoadNotifications);
    on<LoadUnreadCountEvent>(_onLoadUnreadCount);
    on<MarkAsReadEvent>(_onMarkAsRead);
    on<MarkAllAsReadEvent>(_onMarkAllAsRead);
    on<DeleteNotificationEvent>(_onDeleteNotification);
    on<FilterNotificationsEvent>(_onFilterNotifications);
    on<SubscribeToRealtimeEvent>(_onSubscribeToRealtime);
    on<NewNotificationReceivedEvent>(_onNewNotificationReceived);
  }

  /// Maneja el evento de cargar notificaciones
  Future<void> _onLoadNotifications(
    LoadNotificationsEvent event,
    Emitter<NotificationState> emit,
  ) async {
    emit(const NotificationLoading());

    AppLogger.navInfo('Loading notifications for customer: ${event.customerId}');

    // Cargar notificaciones y contador en paralelo
    final notificationsResult = await getNotifications(event.customerId);
    final countResult = await getUnreadCount(event.customerId);

    notificationsResult.fold(
      (failure) {
        AppLogger.navError('Error loading notifications: ${failure.message}');
        emit(NotificationError(failure.message));
      },
      (notifications) {
        countResult.fold(
          (failure) {
            AppLogger.navError('Error loading unread count: ${failure.message}');
            emit(NotificationLoaded(
              notifications: notifications,
              unreadCount: 0,
            ));
          },
          (count) {
            AppLogger.navInfo(
              'Notifications loaded: ${notifications.length}, Unread: $count',
            );
            emit(NotificationLoaded(
              notifications: notifications,
              unreadCount: count,
            ));
          },
        );
      },
    );
  }

  /// Maneja el evento de cargar contador de no leídas
  Future<void> _onLoadUnreadCount(
    LoadUnreadCountEvent event,
    Emitter<NotificationState> emit,
  ) async {
    final result = await getUnreadCount(event.customerId);

    result.fold(
      (failure) {
        AppLogger.navError('Error loading unread count: ${failure.message}');
      },
      (count) {
        AppLogger.navInfo('Unread count updated: $count');
        
        if (state is NotificationLoaded) {
          final currentState = state as NotificationLoaded;
          emit(currentState.copyWith(unreadCount: count));
        }
      },
    );
  }

  /// Maneja el evento de marcar como leída
  Future<void> _onMarkAsRead(
    MarkAsReadEvent event,
    Emitter<NotificationState> emit,
  ) async {
    AppLogger.navInfo('Marking notification ${event.notificationId} as read');

    final params = MarkAsReadParams(
      notificationId: event.notificationId,
      userId: event.userId,
    );

    final result = await markNotificationAsRead(params);

    result.fold(
      (failure) {
        AppLogger.navError('Error marking as read: ${failure.message}');
      },
      (_) {
        AppLogger.navInfo('Notification marked as read successfully');
        
        // Actualizar el estado local
        if (state is NotificationLoaded) {
          final currentState = state as NotificationLoaded;
          
          // Actualizar la notificación en la lista
          final updatedNotifications = currentState.notifications.map((n) {
            if (n.notificationId == event.notificationId) {
              return NotificationEntity(
                notificationId: n.notificationId,
                createdAt: n.createdAt,
                customerFk: n.customerFk,
                message: n.message,
                organizationFk: n.organizationFk,
                notificationTypeFk: n.notificationTypeFk,
                viewedBy: event.userId,
                viewedAt: DateTime.now(),
                notificationType: n.notificationType,
                status: 'read',
                isNew: n.isNew,
              );
            }
            return n;
          }).toList();

          // Decrementar el contador de no leídas
          final newUnreadCount = currentState.unreadCount > 0
              ? currentState.unreadCount - 1
              : 0;

          emit(NotificationLoaded(
            notifications: updatedNotifications,
            unreadCount: newUnreadCount,
          ));
        }
      },
    );
  }

  /// Maneja el evento de suscribirse a notificaciones en tiempo real
  Future<void> _onSubscribeToRealtime(
    SubscribeToRealtimeEvent event,
    Emitter<NotificationState> emit,
  ) async {
    AppLogger.navInfo(
      'Subscribing to realtime notifications for customer: ${event.customerId}',
    );

    // Cancelar suscripción anterior si existe
    await _realtimeSubscription?.cancel();

    // Crear nueva suscripción
    _realtimeSubscription = subscribeToNotifications(event.customerId).listen(
      (notification) {
        AppLogger.navInfo('New notification received via Realtime');
        add(NewNotificationReceivedEvent(notification));
      },
      onError: (error) {
        AppLogger.navError('Error in realtime subscription: $error');
      },
    );
  }

  /// Maneja el evento de nueva notificación recibida
  Future<void> _onNewNotificationReceived(
    NewNotificationReceivedEvent event,
    Emitter<NotificationState> emit,
  ) async {
    AppLogger.navInfo('Processing new notification: ${event.notification.message}');

    if (state is NotificationLoaded) {
      final currentState = state as NotificationLoaded;

      // Verificar si la notificación ya existe en la lista (evitar duplicados)
      final alreadyExists = currentState.notifications.any(
        (n) => n.notificationId == event.notification.notificationId,
      );

      if (alreadyExists) {
        AppLogger.navInfo(
          'Notification ${event.notification.notificationId} already exists, skipping',
        );
        return; // No hacer nada si ya existe
      }

      // Agregar la nueva notificación al inicio de la lista
      final updatedNotifications = [
        event.notification,
        ...currentState.notifications,
      ];

      // Incrementar el contador si es no leída
      final newUnreadCount = event.notification.isUnread
          ? currentState.unreadCount + 1
          : currentState.unreadCount;

      emit(NewNotificationReceived(
        notification: event.notification,
        allNotifications: updatedNotifications,
        unreadCount: newUnreadCount,
      ));

      // Después de un breve delay, volver al estado loaded
      await Future.delayed(const Duration(milliseconds: 500));
      
      emit(NotificationLoaded(
        notifications: updatedNotifications,
        unreadCount: newUnreadCount,
      ));
    }
  }

  /// Maneja el evento de marcar todas como leídas
  Future<void> _onMarkAllAsRead(
    MarkAllAsReadEvent event,
    Emitter<NotificationState> emit,
  ) async {
    AppLogger.navInfo('Marking all notifications as read for customer: ${event.customerId}');

    final params = MarkAllAsReadParams(
      customerId: event.customerId,
      userId: event.userId,
    );

    final result = await markAllAsRead(params);

    result.fold(
      (failure) {
        AppLogger.navError('Error marking all as read: ${failure.message}');
      },
      (_) {
        AppLogger.navInfo('All notifications marked as read successfully');
        
        if (state is NotificationLoaded) {
          final currentState = state as NotificationLoaded;
          
          // Actualizar todas las notificaciones como leídas
          final updatedNotifications = currentState.notifications.map((n) {
            return NotificationEntity(
              notificationId: n.notificationId,
              createdAt: n.createdAt,
              customerFk: n.customerFk,
              message: n.message,
              organizationFk: n.organizationFk,
              notificationTypeFk: n.notificationTypeFk,
              viewedBy: event.userId,
              viewedAt: DateTime.now(),
              notificationType: n.notificationType,
              status: 'read',
              isNew: n.isNew,
            );
          }).toList();

          emit(NotificationLoaded(
            notifications: updatedNotifications,
            unreadCount: 0,
            currentFilter: currentState.currentFilter,
          ));
        }
      },
    );
  }

  /// Maneja el evento de eliminar notificación
  Future<void> _onDeleteNotification(
    DeleteNotificationEvent event,
    Emitter<NotificationState> emit,
  ) async {
    AppLogger.navInfo('Deleting notification ${event.notificationId}');

    final result = await deleteNotification(event.notificationId);

    result.fold(
      (failure) {
        AppLogger.navError('Error deleting notification: ${failure.message}');
      },
      (_) {
        AppLogger.navInfo('Notification deleted successfully');
        
        if (state is NotificationLoaded) {
          final currentState = state as NotificationLoaded;
          
          // Remover la notificación de la lista
          final updatedNotifications = currentState.notifications
              .where((n) => n.notificationId != event.notificationId)
              .toList();

          // Decrementar el contador si era no leída
          final deletedNotification = currentState.notifications
              .firstWhere((n) => n.notificationId == event.notificationId);
          final newUnreadCount = deletedNotification.isUnread
              ? currentState.unreadCount - 1
              : currentState.unreadCount;

          emit(NotificationLoaded(
            notifications: updatedNotifications,
            unreadCount: newUnreadCount,
            currentFilter: currentState.currentFilter,
          ));
        }
      },
    );
  }

  /// Maneja el evento de filtrar notificaciones
  Future<void> _onFilterNotifications(
    FilterNotificationsEvent event,
    Emitter<NotificationState> emit,
  ) async {
    AppLogger.navInfo('Filtering notifications: ${event.filter}');

    if (state is NotificationLoaded) {
      final currentState = state as NotificationLoaded;
      
      emit(currentState.copyWith(currentFilter: event.filter));
    }
  }

  @override
  Future<void> close() {
    _realtimeSubscription?.cancel();
    return super.close();
  }
}

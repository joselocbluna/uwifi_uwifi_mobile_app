import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/notification_model.dart';
import 'notification_remote_data_source.dart';

/// Implementación del DataSource remoto para notificaciones usando Supabase
class NotificationRemoteDataSourceImpl
    implements NotificationRemoteDataSource {
  final SupabaseClient supabaseClient;

  NotificationRemoteDataSourceImpl({required this.supabaseClient});

  @override
  Future<List<NotificationModel>> getNotifications(int customerId) async {
    try {
      AppLogger.navInfo('Fetching notifications for customer: $customerId');

      final response = await supabaseClient
          .from('customer_notifications')
          .select()
          .eq('customer_fk', customerId)
          .order('created_at', ascending: false);

      AppLogger.navInfo('Notifications fetched: ${response.length}');

      return (response as List)
          .map((json) => NotificationModel.fromJson(json))
          .toList();
    } catch (e) {
      AppLogger.navError('Error fetching notifications: $e');
      throw ServerException('Error fetching notifications: $e');
    }
  }

  @override
  Future<int> getUnreadCount(int customerId) async {
    try {
      AppLogger.navInfo(
        'Fetching unread count for customer: $customerId',
      );

      // Llamar a la función RPC de Supabase
      final response = await supabaseClient.rpc(
        'get_unread_notifications_count',
        params: {'p_customer_id': customerId},
      );

      AppLogger.navInfo('Unread count: $response');

      return response as int;
    } catch (e) {
      AppLogger.navError('Error fetching unread count: $e');
      throw ServerException('Error fetching unread count: $e');
    }
  }

  @override
  Future<void> markAsRead(int notificationId, String userId) async {
    try {
      AppLogger.navInfo(
        'Marking notification $notificationId as read by $userId',
      );

      // Llamar a la función RPC de Supabase
      await supabaseClient.rpc(
        'mark_notification_as_read',
        params: {
          'p_notification_id': notificationId,
          'p_user_id': userId,
        },
      );

      AppLogger.navInfo('Notification marked as read');
    } catch (e) {
      AppLogger.navError('Error marking notification as read: $e');
      throw ServerException('Error marking notification as read: $e');
    }
  }

  @override
  Future<void> markAllAsRead(int customerId, String userId) async {
    try {
      AppLogger.navInfo(
        'Marking all notifications as read for customer: $customerId',
      );

      // Llamar a la función RPC de Supabase
      await supabaseClient.rpc(
        'mark_all_notifications_as_read',
        params: {
          'p_customer_id': customerId,
          'p_user_id': userId,
        },
      );

      AppLogger.navInfo('All notifications marked as read');
    } catch (e) {
      AppLogger.navError('Error marking all notifications as read: $e');
      throw ServerException('Error marking all notifications as read: $e');
    }
  }

  @override
  Future<void> deleteNotification(int notificationId) async {
    try {
      AppLogger.navInfo('Deleting notification: $notificationId');

      await supabaseClient
          .from('notification')
          .delete()
          .eq('notification_id', notificationId);

      AppLogger.navInfo('Notification deleted successfully');
    } catch (e) {
      AppLogger.navError('Error deleting notification: $e');
      throw ServerException('Error deleting notification: $e');
    }
  }

  @override
  Stream<NotificationModel> subscribeToNotifications(int customerId) {
    try {
      AppLogger.navInfo(
        'Subscribing to notifications for customer: $customerId',
      );

      // Suscribirse a cambios en la tabla notification usando Realtime
      return supabaseClient
          .from('notification')
          .stream(primaryKey: ['notification_id'])
          .eq('customer_fk', customerId)
          .order('created_at', ascending: false)
          .asyncMap((data) async {
            AppLogger.navInfo('New notification received via Realtime');
            
            // Convertir el evento a NotificationModel
            // Necesitamos agregar los campos calculados manualmente
            final notification = data.first;
            
            // Calcular status
            final status = notification['viewed_at'] != null ? 'read' : 'unread';
            
            // Calcular isNew (menos de 24 horas)
            final createdAt = DateTime.parse(notification['created_at'] as String);
            final isNew = DateTime.now().difference(createdAt).inHours < 24;
            
            // Obtener el notification_type desde la tabla notification_type
            String notificationType = 'Unknown';
            final notificationTypeFk = notification['notification_type_fk'];
            
            if (notificationTypeFk != null) {
              try {
                final typeResponse = await supabaseClient
                    .from('notification_type')
                    .select('type')
                    .eq('notification_type_id', notificationTypeFk)
                    .single();
                
                notificationType = typeResponse['type'] as String? ?? 'Unknown';
                AppLogger.navInfo('Notification type fetched: $notificationType');
              } catch (e) {
                AppLogger.navError('Error fetching notification type: $e');
              }
            }
            
            return NotificationModel.fromJson({
              ...notification,
              'notification_type': notificationType,
              'status': status,
              'is_new': isNew,
            });
          });
    } catch (e) {
      AppLogger.navError('Error subscribing to notifications: $e');
      throw ServerException('Error subscribing to notifications: $e');
    }
  }
}

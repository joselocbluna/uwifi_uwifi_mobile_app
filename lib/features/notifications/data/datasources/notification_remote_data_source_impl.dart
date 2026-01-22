import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/notification_model.dart';
import 'notification_remote_data_source.dart';

/// Implementación del DataSource remoto para notificaciones usando Supabase
class NotificationRemoteDataSourceImpl implements NotificationRemoteDataSource {
  final SupabaseClient supabaseClient;

  NotificationRemoteDataSourceImpl({required this.supabaseClient});

  @override
  Future<List<NotificationModel>> getNotifications(int customerId) async {
    try {
      AppLogger.navInfo('Fetching notifications for customer: $customerId');

      // Consulta con JOINs para obtener notification_type y notification_template
      final response = await supabaseClient
          .from('notification')
          .select('''
            *,
            notification_type!notification_type_fk(*),
            notification_template!template_fk(*)
          ''')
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
      AppLogger.navInfo('Fetching unread count for customer: $customerId');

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
        params: {'p_notification_id': notificationId, 'p_user_id': userId},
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
        params: {'p_customer_id': customerId, 'p_user_id': userId},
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
          .order('created_at')
          .asyncMap((data) async {
            AppLogger.navInfo('New notification received via Realtime');

            final notification = data.first;
            final notificationTypeFk = notification['notification_type_fk'];
            final templateFk = notification['template_fk'];

            // Obtener notification_type
            Map<String, dynamic>? notificationType;
            if (notificationTypeFk != null) {
              try {
                notificationType = await supabaseClient
                    .from('notification_type')
                    .select()
                    .eq('notification_type_id', notificationTypeFk)
                    .single();
                AppLogger.navInfo('Notification type fetched');
              } catch (e) {
                AppLogger.navError('Error fetching notification type: $e');
              }
            }

            // Obtener notification_template si existe
            Map<String, dynamic>? template;
            if (templateFk != null) {
              try {
                template = await supabaseClient
                    .from('notification_template')
                    .select()
                    .eq('template_id', templateFk)
                    .single();
                AppLogger.navInfo('Notification template fetched');
              } catch (e) {
                AppLogger.navError('Error fetching notification template: $e');
              }
            }

            // Construir el JSON con los datos relacionados
            return NotificationModel.fromJson({
              ...notification,
              'notification_type': notificationType,
              'notification_template': template,
            });
          });
    } catch (e) {
      AppLogger.navError('Error subscribing to notifications: $e');
      throw ServerException('Error subscribing to notifications: $e');
    }
  }
}

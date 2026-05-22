import 'dart:async';

import 'package:uwifiapp/core/api/postgrest_api_client.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/notification_model.dart';
import 'notification_remote_data_source.dart';

/// Implementación del DataSource remoto para notificaciones usando Supabase
class NotificationRemoteDataSourceImpl implements NotificationRemoteDataSource {
  final PostgrestApiClient apiClient;

  NotificationRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<NotificationModel>> getNotifications(int customerId) async {
    try {
      AppLogger.navInfo('Fetching notifications for customer: $customerId');

      final notifications = await apiClient.getList(
        'notification',
        queryParameters: {
          'customer_fk': customerId,
          'sort_by': 'created_at',
          'order': 'desc',
          'limit': 200,
        },
      );

      AppLogger.navInfo('Notifications fetched: ${notifications.length}');

      final types = await apiClient.getList(
        'notification_type',
        queryParameters: {'limit': 200},
      );
      final templates = await apiClient.getList(
        'notification_template',
        queryParameters: {'limit': 200},
      );

      final typeById = {
        for (final item in types)
          (item as Map<String, dynamic>)['notification_type_id']: item,
      };
      final templateById = {
        for (final item in templates)
          (item as Map<String, dynamic>)['template_id']: item,
      };

      return notifications.map((json) {
        final map = json as Map<String, dynamic>;
        return NotificationModel.fromJson({
          ...map,
          'notification_type': typeById[map['notification_type_fk']],
          'notification_template': templateById[map['template_fk']],
        });
      }).toList();
    } catch (e) {
      AppLogger.navError('Error fetching notifications: $e');
      throw ServerException('Error fetching notifications: $e');
    }
  }

  @override
  Future<int> getUnreadCount(int customerId) async {
    try {
      AppLogger.navInfo('Fetching unread count for customer: $customerId');

      final response = await apiClient.getList(
        'notification',
        queryParameters: {
          'customer_fk': customerId,
          'is_read': false,
          'limit': 200,
        },
      );

      AppLogger.navInfo('Unread count: ${response.length}');

      return response.length;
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

      await apiClient.patch(
        'notification',
        queryParameters: {'notification_id': notificationId},
        body: {
          'is_read': true,
          'viewed_by': userId,
          'viewed_at': DateTime.now().toIso8601String(),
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

      final notifications = await apiClient.getList(
        'notification',
        queryParameters: {
          'customer_fk': customerId,
          'is_read': false,
          'limit': 200,
        },
      );

      for (final item in notifications) {
        final map = item as Map<String, dynamic>;
        await apiClient.patch(
          'notification',
          queryParameters: {'notification_id': map['notification_id']},
          body: {
            'is_read': true,
            'viewed_by': userId,
            'viewed_at': DateTime.now().toIso8601String(),
          },
        );
      }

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

      await apiClient.delete(
        'notification',
        queryParameters: {'notification_id': notificationId},
      );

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

      return const Stream<NotificationModel>.empty();
    } catch (e) {
      AppLogger.navError('Error subscribing to notifications: $e');
      throw ServerException('Error subscribing to notifications: $e');
    }
  }
}

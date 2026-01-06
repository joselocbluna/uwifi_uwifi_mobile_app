import '../models/notification_model.dart';

/// DataSource remoto para notificaciones
abstract class NotificationRemoteDataSource {
  /// Obtiene todas las notificaciones del usuario desde Supabase
  Future<List<NotificationModel>> getNotifications(int customerId);

  /// Obtiene el contador de notificaciones no leídas
  Future<int> getUnreadCount(int customerId);

  /// Marca una notificación como leída
  Future<void> markAsRead(int notificationId, String userId);

  /// Suscribe a notificaciones en tiempo real usando Supabase Realtime
  Stream<NotificationModel> subscribeToNotifications(int customerId);
}

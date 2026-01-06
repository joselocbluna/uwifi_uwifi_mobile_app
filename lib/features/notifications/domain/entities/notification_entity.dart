import 'package:equatable/equatable.dart';

/// Entidad de notificación
class NotificationEntity extends Equatable {
  final int notificationId;
  final DateTime createdAt;
  final int customerFk;
  final String message;
  final int organizationFk;
  final int notificationTypeFk;
  final String? viewedBy;
  final DateTime? viewedAt;
  final String notificationType;
  final String status; // 'read' o 'unread'
  final bool isNew; // true si es menor a 24 horas

  const NotificationEntity({
    required this.notificationId,
    required this.createdAt,
    required this.customerFk,
    required this.message,
    required this.organizationFk,
    required this.notificationTypeFk,
    this.viewedBy,
    this.viewedAt,
    required this.notificationType,
    required this.status,
    required this.isNew,
  });

  /// Indica si la notificación está leída
  bool get isRead => status == 'read';

  /// Indica si la notificación no está leída
  bool get isUnread => status == 'unread';

  @override
  List<Object?> get props => [
        notificationId,
        createdAt,
        customerFk,
        message,
        organizationFk,
        notificationTypeFk,
        viewedBy,
        viewedAt,
        notificationType,
        status,
        isNew,
      ];
}

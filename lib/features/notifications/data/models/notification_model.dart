import '../../domain/entities/notification_entity.dart';

/// Modelo de notificación que extiende la entidad
class NotificationModel extends NotificationEntity {
  const NotificationModel({
    required super.notificationId,
    required super.createdAt,
    required super.customerFk,
    required super.message,
    required super.organizationFk,
    required super.notificationTypeFk,
    required super.notificationType,
    required super.status,
    required super.isNew,
    required super.viewedBy,
    super.viewedAt,
  });

  /// Crea un modelo desde JSON (Supabase response)
  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      notificationId: json['notification_id'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
      customerFk: json['customer_fk'] as int,
      message: json['message'] as String,
      organizationFk: json['organization_fk'] as int,
      notificationTypeFk: json['notification_type_fk'] as int,
      viewedBy: json['viewed_by'] as String?,
      viewedAt: json['viewed_at'] != null
          ? DateTime.parse(json['viewed_at'] as String)
          : null,
      notificationType: json['notification_type'] as String,
      status: json['status'] as String,
      isNew: json['is_new'] as bool,
    );
  }

  /// Convierte el modelo a JSON
  Map<String, dynamic> toJson() {
    return {
      'notification_id': notificationId,
      'created_at': createdAt.toIso8601String(),
      'customer_fk': customerFk,
      'message': message,
      'organization_fk': organizationFk,
      'notification_type_fk': notificationTypeFk,
      'viewed_by': viewedBy,
      'viewed_at': viewedAt?.toIso8601String(),
      'notification_type': notificationType,
      'status': status,
      'is_new': isNew,
    };
  }

  /// Crea una copia del modelo con campos actualizados
  NotificationModel copyWith({
    int? notificationId,
    DateTime? createdAt,
    int? customerFk,
    String? message,
    int? organizationFk,
    int? notificationTypeFk,
    String? viewedBy,
    DateTime? viewedAt,
    String? notificationType,
    String? status,
    bool? isNew,
  }) {
    return NotificationModel(
      notificationId: notificationId ?? this.notificationId,
      createdAt: createdAt ?? this.createdAt,
      customerFk: customerFk ?? this.customerFk,
      message: message ?? this.message,
      organizationFk: organizationFk ?? this.organizationFk,
      notificationTypeFk: notificationTypeFk ?? this.notificationTypeFk,
      viewedBy: viewedBy ?? this.viewedBy,
      viewedAt: viewedAt ?? this.viewedAt,
      notificationType: notificationType ?? this.notificationType,
      status: status ?? this.status,
      isNew: isNew ?? this.isNew,
    );
  }
}

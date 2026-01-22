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
    required super.isRead,
    required super.priority,
    required super.actionTaken,
    required super.categoryType,
    required super.categoryName,
    required super.categoryColor,
    required super.categoryIcon,
    required super.categoryPriority,
    required super.templateFk,
    super.viewedBy,
    super.viewedAt,
    super.actionTakenAt,
    super.variables,
    super.templateKey,
    super.templateIcon,
    super.requiresAction,
    super.actionLabel,
    super.actionRoute,
  });

  /// Crea un modelo desde JSON (Supabase response con JOINs)
  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    // Parsear variables JSONB si existe
    Map<String, dynamic>? variables;
    if (json['variables'] != null) {
      if (json['variables'] is String) {
        // Si viene como string, no hacer nada (ya está parseado por Supabase)
        variables = json['variables'] as Map<String, dynamic>?;
      } else {
        variables = json['variables'] as Map<String, dynamic>?;
      }
    }

    // Extraer datos de notification_type (JOIN)
    final notificationType = json['notification_type'] as Map<String, dynamic>?;

    // Extraer datos de notification_template (JOIN, puede ser null)
    final template = json['notification_template'] as Map<String, dynamic>?;

    return NotificationModel(
      notificationId: json['notification_id'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
      customerFk: json['customer_fk'] as int,
      message: json['message'] as String,
      organizationFk: json['organization_fk'] as int,
      notificationTypeFk: json['notification_type_fk'] as int,
      templateFk: json['template_fk'] as int?,
      viewedBy: json['viewed_by'] as String?,
      viewedAt: json['viewed_at'] != null
          ? DateTime.parse(json['viewed_at'] as String)
          : null,
      isRead: json['is_read'] as bool? ?? false,
      priority: json['priority'] as String? ?? 'normal',
      actionTaken: json['action_taken'] as bool? ?? false,
      actionTakenAt: json['action_taken_at'] != null
          ? DateTime.parse(json['action_taken_at'] as String)
          : null,
      variables: variables,

      // Datos de la categoría (notification_type)
      categoryType: notificationType?['type'] as String? ?? 'UNKNOWN',
      categoryName: notificationType?['category'] as String? ?? 'Unknown',
      categoryColor: notificationType?['color'] as String? ?? '#607D8B',
      categoryIcon: notificationType?['icon'] as String? ?? 'notifications',
      categoryPriority: notificationType?['priority'] as String? ?? 'normal',

      // Datos del template (notification_template, opcional)
      templateKey: template?['template_key'] as String?,
      templateIcon: template?['icon'] as String?,
      requiresAction: template?['requires_action'] as bool?,
      actionLabel: template?['action_label'] as String?,
      actionRoute: template?['action_route'] as String?,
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
      'template_fk': templateFk,
      'viewed_by': viewedBy,
      'viewed_at': viewedAt?.toIso8601String(),
      'is_read': isRead,
      'priority': priority,
      'action_taken': actionTaken,
      'action_taken_at': actionTakenAt?.toIso8601String(),
      'variables': variables,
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
    int? templateFk,
    String? viewedBy,
    DateTime? viewedAt,
    bool? isRead,
    String? priority,
    bool? actionTaken,
    DateTime? actionTakenAt,
    Map<String, dynamic>? variables,
    String? categoryType,
    String? categoryName,
    String? categoryColor,
    String? categoryIcon,
    String? categoryPriority,
    String? templateKey,
    String? templateIcon,
    bool? requiresAction,
    String? actionLabel,
    String? actionRoute,
  }) {
    return NotificationModel(
      notificationId: notificationId ?? this.notificationId,
      createdAt: createdAt ?? this.createdAt,
      customerFk: customerFk ?? this.customerFk,
      message: message ?? this.message,
      organizationFk: organizationFk ?? this.organizationFk,
      notificationTypeFk: notificationTypeFk ?? this.notificationTypeFk,
      templateFk: templateFk ?? this.templateFk,
      viewedBy: viewedBy ?? this.viewedBy,
      viewedAt: viewedAt ?? this.viewedAt,
      isRead: isRead ?? this.isRead,
      priority: priority ?? this.priority,
      actionTaken: actionTaken ?? this.actionTaken,
      actionTakenAt: actionTakenAt ?? this.actionTakenAt,
      variables: variables ?? this.variables,
      categoryType: categoryType ?? this.categoryType,
      categoryName: categoryName ?? this.categoryName,
      categoryColor: categoryColor ?? this.categoryColor,
      categoryIcon: categoryIcon ?? this.categoryIcon,
      categoryPriority: categoryPriority ?? this.categoryPriority,
      templateKey: templateKey ?? this.templateKey,
      templateIcon: templateIcon ?? this.templateIcon,
      requiresAction: requiresAction ?? this.requiresAction,
      actionLabel: actionLabel ?? this.actionLabel,
      actionRoute: actionRoute ?? this.actionRoute,
    );
  }
}

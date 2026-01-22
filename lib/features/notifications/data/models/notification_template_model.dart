import 'package:equatable/equatable.dart';

/// Modelo para el template de notificación
class NotificationTemplateModel extends Equatable {
  final int templateId;
  final DateTime createdAt;
  final int notificationTypeFk;
  final String templateKey;
  final String messageTemplate;
  final String icon;
  final String priority;
  final bool requiresAction;
  final String? actionLabel;
  final String? actionRoute;
  final bool isActive;
  final String? description;

  const NotificationTemplateModel({
    required this.templateId,
    required this.createdAt,
    required this.notificationTypeFk,
    required this.templateKey,
    required this.messageTemplate,
    required this.icon,
    required this.priority,
    required this.requiresAction,
    this.actionLabel,
    this.actionRoute,
    required this.isActive,
    this.description,
  });

  /// Crea un modelo desde JSON (Supabase response)
  factory NotificationTemplateModel.fromJson(Map<String, dynamic> json) {
    return NotificationTemplateModel(
      templateId: json['template_id'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
      notificationTypeFk: json['notification_type_fk'] as int,
      templateKey: json['template_key'] as String,
      messageTemplate: json['message_template'] as String,
      icon: json['icon'] as String,
      priority: json['priority'] as String? ?? 'normal',
      requiresAction: json['requires_action'] as bool? ?? false,
      actionLabel: json['action_label'] as String?,
      actionRoute: json['action_route'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      description: json['description'] as String?,
    );
  }

  /// Convierte el modelo a JSON
  Map<String, dynamic> toJson() {
    return {
      'template_id': templateId,
      'created_at': createdAt.toIso8601String(),
      'notification_type_fk': notificationTypeFk,
      'template_key': templateKey,
      'message_template': messageTemplate,
      'icon': icon,
      'priority': priority,
      'requires_action': requiresAction,
      'action_label': actionLabel,
      'action_route': actionRoute,
      'is_active': isActive,
      'description': description,
    };
  }

  @override
  List<Object?> get props => [
        templateId,
        createdAt,
        notificationTypeFk,
        templateKey,
        messageTemplate,
        icon,
        priority,
        requiresAction,
        actionLabel,
        actionRoute,
        isActive,
        description,
      ];
}

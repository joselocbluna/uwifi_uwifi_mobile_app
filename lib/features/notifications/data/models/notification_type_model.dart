import 'package:equatable/equatable.dart';

/// Modelo para el tipo de notificación (categoría)
class NotificationTypeModel extends Equatable {
  final int notificationTypeId;
  final DateTime createdAt;
  final String type;
  final String category;
  final String priority;
  final String color;
  final String icon;
  final String? description;
  final bool isActive;

  const NotificationTypeModel({
    required this.notificationTypeId,
    required this.createdAt,
    required this.type,
    required this.category,
    required this.priority,
    required this.color,
    required this.icon,
    this.description,
    required this.isActive,
  });

  /// Crea un modelo desde JSON (Supabase response)
  factory NotificationTypeModel.fromJson(Map<String, dynamic> json) {
    return NotificationTypeModel(
      notificationTypeId: json['notification_type_id'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
      type: json['type'] as String,
      category: json['category'] as String,
      priority: json['priority'] as String? ?? 'normal',
      color: json['color'] as String,
      icon: json['icon'] as String,
      description: json['description'] as String?,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  /// Convierte el modelo a JSON
  Map<String, dynamic> toJson() {
    return {
      'notification_type_id': notificationTypeId,
      'created_at': createdAt.toIso8601String(),
      'type': type,
      'category': category,
      'priority': priority,
      'color': color,
      'icon': icon,
      'description': description,
      'is_active': isActive,
    };
  }

  @override
  List<Object?> get props => [
        notificationTypeId,
        createdAt,
        type,
        category,
        priority,
        color,
        icon,
        description,
        isActive,
      ];
}

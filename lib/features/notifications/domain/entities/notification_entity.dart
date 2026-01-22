import 'package:equatable/equatable.dart';

/// Entidad de notificación
class NotificationEntity extends Equatable {
  final int notificationId;
  final DateTime createdAt;
  final int customerFk;
  final String message;
  final int organizationFk;
  final int notificationTypeFk;
  final int? templateFk;
  final String? viewedBy;
  final DateTime? viewedAt;
  final bool isRead;
  final String priority;
  final bool actionTaken;
  final DateTime? actionTakenAt;
  final Map<String, dynamic>? variables;

  // Campos de la categoría (notification_type)
  final String categoryType;
  final String categoryName;
  final String categoryColor;
  final String categoryIcon;
  final String categoryPriority;

  // Campos del template (si existe)
  final String? templateKey;
  final String? templateIcon;
  final bool? requiresAction;
  final String? actionLabel;
  final String? actionRoute;

  const NotificationEntity({
    required this.notificationId,
    required this.createdAt,
    required this.customerFk,
    required this.message,
    required this.organizationFk,
    required this.notificationTypeFk,
    required this.isRead,
    required this.priority,
    required this.actionTaken,
    required this.categoryType,
    required this.categoryName,
    required this.categoryColor,
    required this.categoryIcon,
    required this.categoryPriority,
    required this.templateFk,
    this.viewedBy,
    this.viewedAt,
    this.actionTakenAt,
    this.variables,
    this.templateKey,
    this.templateIcon,
    this.requiresAction,
    this.actionLabel,
    this.actionRoute,
  });

  /// Indica si la notificación no está leída
  bool get isUnread => !isRead;

  /// Indica si es una notificación nueva (menos de 24 horas)
  bool get isNew => DateTime.now().difference(createdAt).inHours < 24;

  /// Obtiene el icono a mostrar (prioriza template icon sobre category icon)
  String get displayIcon => templateIcon ?? categoryIcon;

  /// Obtiene el color de la categoría
  String get displayColor => categoryColor;

  @override
  List<Object?> get props => [
    notificationId,
    createdAt,
    customerFk,
    message,
    organizationFk,
    notificationTypeFk,
    templateFk,
    viewedBy,
    viewedAt,
    isRead,
    priority,
    actionTaken,
    actionTakenAt,
    variables,
    categoryType,
    categoryName,
    categoryColor,
    categoryIcon,
    categoryPriority,
    templateKey,
    templateIcon,
    requiresAction,
    actionLabel,
    actionRoute,
  ];
}

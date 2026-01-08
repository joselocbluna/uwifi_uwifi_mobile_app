import '../../domain/entities/customer_clicked.dart';

/// Modelo para la entidad CustomerClicked
class CustomerClickedModel extends CustomerClicked {
  const CustomerClickedModel({
    required super.mediaFileId,
    required super.customerId,
    required super.pointsEarned,
    required super.dollarsEarned,
    required super.customerAfiliateId,
  });

  /// Crea una instancia desde un mapa de datos (JSON)
  factory CustomerClickedModel.fromJson(Map<String, dynamic> json) {
    return CustomerClickedModel(
      mediaFileId: json['media_file_fk'],
      customerId: json['customer_fk'],
      pointsEarned: json['points_earned'] ?? 0,
      dollarsEarned: (json['dollars_earned'] as num?)?.toDouble() ?? 0.0,
      customerAfiliateId: json['customer_afiliate_id'],
    );
  }

  /// Convierte la instancia a JSON
  Map<String, dynamic> toJson() {
    return {
      'media_file_fk': mediaFileId,
      'customer_fk': customerId,
      'points_earned': pointsEarned,
      'dollars_earned': dollarsEarned,
      'customer_afiliate_id': customerAfiliateId,
    };
  }

  /// Crea una instancia desde una entidad
  factory CustomerClickedModel.fromEntity(CustomerClicked entity) {
    return CustomerClickedModel(
      mediaFileId: entity.mediaFileId,
      customerId: entity.customerId,
      pointsEarned: entity.pointsEarned,
      dollarsEarned: entity.dollarsEarned,
      customerAfiliateId: entity.customerAfiliateId,
    );
  }
}

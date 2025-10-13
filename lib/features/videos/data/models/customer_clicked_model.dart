import '../../domain/entities/customer_clicked.dart';

/// Modelo para la entidad CustomerClicked
class CustomerClickedModel extends CustomerClicked {
  const CustomerClickedModel({
    required super.mediaFileId,
    required super.customerId,
  });

  /// Crea una instancia desde un mapa de datos (JSON)
  factory CustomerClickedModel.fromJson(Map<String, dynamic> json) {
    return CustomerClickedModel(
      mediaFileId: json['media_file_fk'],
      customerId: json['customer_fk'],
    );
  }

  /// Convierte la instancia a JSON
  Map<String, dynamic> toJson() {
    return {
      'media_file_fk': mediaFileId,
      'customer_fk': customerId,
    };
  }

  /// Crea una instancia desde una entidad
  factory CustomerClickedModel.fromEntity(CustomerClicked entity) {
    return CustomerClickedModel(
      mediaFileId: entity.mediaFileId,
      customerId: entity.customerId,
    );
  }
}

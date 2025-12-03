import '../../domain/entities/data_usage.dart';
import 'data_usage_model.dart';

/// Modelo para los datos de gateway_information_daily
class GatewayDailyDataModel {
  final int id;
  final String createdAt;
  final String? deviceName;
  final int? hour;
  final int? tx;
  final int? rx;
  final int? total;
  final int? rxRate;
  final int? txRate;
  final Map<String, dynamic>? metadata;

  GatewayDailyDataModel({
    required this.id,
    required this.createdAt,
    this.deviceName,
    this.hour,
    this.tx,
    this.rx,
    this.total,
    this.rxRate,
    this.txRate,
    this.metadata,
  });

  factory GatewayDailyDataModel.fromJson(Map<String, dynamic> json) {
    return GatewayDailyDataModel(
      id: json['id'] as int,
      createdAt: json['created_at'] as String,
      deviceName: json['device_name'] as String?,
      hour: json['hour'] as int?,
      tx: json['tx'] as int?,
      rx: json['rx'] as int?,
      total: json['total'] as int?,
      rxRate: json['rx_rate'] as int?,
      txRate: json['tx_rate'] as int?,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  /// Convertir a DataUsage para usar en el gráfico de donut
  DataUsage toDataUsage() {
    return DataUsage(
      monthlyRx: rx ?? 0,
      monthlyTx: tx ?? 0,
      monthlyTotal: total ?? 0,
    );
  }

  /// Convertir a DataUsageModel para el data source
  DataUsageModel toDataUsageModel() {
    return DataUsageModel(
      monthlyRx: rx ?? 0,
      monthlyTx: tx ?? 0,
      monthlyTotal: total ?? 0,
    );
  }
}

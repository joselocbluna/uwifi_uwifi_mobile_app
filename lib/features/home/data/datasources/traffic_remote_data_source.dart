import '../models/traffic_data_model.dart';

abstract class TrafficRemoteDataSource {
  /// Llama al endpoint get_traffic_information para obtener los datos de tráfico
  ///
  /// Lanza [ServerException] en caso de error
  Future<List<TrafficDataModel>> getTrafficInformation(
    String customerId,
    String startDate,
    String endDate,
  );

  /// Obtiene información de tráfico con fallback a gateway_information_daily
  /// si el RPC no devuelve datos
  Future<List<TrafficDataModel>> getTrafficInformationWithFallback(
    String customerId,
    String startDate,
    String endDate,
    String serialNumber,
  );
}

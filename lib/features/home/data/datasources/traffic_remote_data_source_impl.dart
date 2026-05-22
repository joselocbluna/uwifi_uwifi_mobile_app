import 'package:uwifiapp/core/api/postgrest_api_client.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/gateway_daily_data_model.dart';
import '../models/traffic_data_model.dart';
import 'traffic_remote_data_source.dart';

class TrafficRemoteDataSourceImpl implements TrafficRemoteDataSource {
  final PostgrestApiClient apiClient;

  TrafficRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<TrafficDataModel>> getTrafficInformation(
    String customerId,
    String startDate,
    String endDate,
  ) async {
    try {
      AppLogger.navInfo(
        'Obteniendo información de tráfico para customerId: $customerId, '
        'desde $startDate hasta $endDate',
      );

      // Preparar el cuerpo de la solicitud
      final requestBody = {
        'customerid': customerId,
        'start_date': startDate,
        'end_date': endDate,
      };

      // Realizar la solicitud a la función RPC de Supabase
      AppLogger.navInfo(
        'Enviando solicitud a get_traffic_information con params: $requestBody',
      );
      final response = await apiClient.rpc(
        'get_traffic_information',
        body: requestBody,
      );
      AppLogger.navInfo('Respuesta recibida: $response');

      // ✅ Si la respuesta es null, lanzar excepción
      if (response == null) {
        AppLogger.navError(
          'Error al obtener información de tráfico: respuesta nula',
        );
        throw ServerException('Error al obtener información de tráfico');
      }

      // Verificar si la respuesta es una lista
      if (response is! List) {
        AppLogger.navError(
          'Error al obtener información de tráfico: formato incorrecto',
        );
        throw ServerException('Formato de respuesta incorrecto');
      }

      // ✅ Si la lista está vacía, retornar lista vacía (no lanzar excepción)
      // Esto permite que el fallback se active en getTrafficInformationWithFallback
      if (response.isEmpty) {
        AppLogger.navInfo(
          '⚠️ RPC devolvió lista vacía - retornando lista vacía para activar fallback',
        );
        return [];
      }

      // Convertir la respuesta a una lista de modelos
      final trafficDataList = (response)
          .map(
            (item) => TrafficDataModel.fromJson(item as Map<String, dynamic>),
          )
          .toList();

      AppLogger.navInfo(
        'Información de tráfico obtenida con éxito: ${trafficDataList.length} registros',
      );

      return trafficDataList;
    } catch (e) {
      AppLogger.navError('Error al obtener información de tráfico: $e');
      throw ServerException(e.toString());
    }
  }

  @override
  Future<List<TrafficDataModel>> getTrafficInformationWithFallback(
    String customerId,
    String startDate,
    String endDate,
    String serialNumber,
  ) async {
    try {
      AppLogger.navInfo(
        '🔄 [TRAFFIC DATA SOURCE] Intentando obtener datos de tráfico con fallback',
      );

      // 1️⃣ Intentar RPC get_traffic_information
      try {
        final trafficData = await getTrafficInformation(
          customerId,
          startDate,
          endDate,
        );

        // Si hay datos, retornarlos
        if (trafficData.isNotEmpty) {
          AppLogger.navInfo(
            '✅ [TRAFFIC DATA SOURCE] Datos obtenidos del RPC: ${trafficData.length} registros',
          );
          return trafficData;
        }

        AppLogger.navInfo(
          '⚠️ [TRAFFIC DATA SOURCE] RPC devolvió lista vacía, intentando fallback...',
        );
      } on ServerException catch (e) {
        AppLogger.navInfo(
          '⚠️ [TRAFFIC DATA SOURCE] Error en RPC: ${e.message}, intentando fallback...',
        );
      }

      // 2️⃣ Intentar fallback a gateway_information_daily
      AppLogger.navInfo(
        '📊 [TRAFFIC FALLBACK] Consultando gateway_information_daily para serial: $serialNumber',
      );

      final response = await apiClient.getSingle(
        'gateway_information_daily',
        queryParameters: {
          'device_name': serialNumber,
          'sort_by': 'created_at',
          'order': 'desc',
          'limit': 1,
        },
      );

      if (response != null) {
        // Hay datos en gateway_information_daily
        final dailyData = GatewayDailyDataModel.fromJson(response);

        // Obtener el mes y año del registro
        final createdAt = DateTime.parse(dailyData.createdAt);
        final monthNum = createdAt.month;
        final year = createdAt.year.toString();
        final monthName = _getMonthName(monthNum);

        // Convertir bytes a GB
        final downloadGB = (dailyData.rx ?? 0) / (1024 * 1024 * 1024);
        final uploadGB = (dailyData.tx ?? 0) / (1024 * 1024 * 1024);
        final totalGB = downloadGB + uploadGB;

        AppLogger.navInfo(
          '✅ [TRAFFIC FALLBACK] Datos obtenidos de gateway_information_daily para mes: $monthName $year',
        );

        return [
          TrafficDataModel(
            month: monthName,
            year: year,
            downloadGB: downloadGB,
            uploadGB: uploadGB,
            totalGB: totalGB,
          ),
        ];
      }

      // 3️⃣ No hay datos en ninguna fuente, retornar mes actual con 0s
      final now = DateTime.now();
      final currentMonthName = _getMonthName(now.month);
      final currentYear = now.year.toString();

      AppLogger.navInfo(
        '⚠️ [TRAFFIC FALLBACK] No hay datos en ninguna fuente, retornando mes actual ($currentMonthName $currentYear) con 0s',
      );

      return [
        TrafficDataModel(
          month: currentMonthName,
          year: currentYear,
          downloadGB: 0.0,
          uploadGB: 0.0,
          totalGB: 0.0,
        ),
      ];
    } catch (e) {
      AppLogger.navError(
        '❌ [TRAFFIC DATA SOURCE] Error en getTrafficInformationWithFallback: $e',
      );
      throw ServerException(e.toString());
    }
  }

  /// Método auxiliar para convertir número de mes a nombre abreviado
  String _getMonthName(int month) {
    const monthNames = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return monthNames[month - 1];
  }
}

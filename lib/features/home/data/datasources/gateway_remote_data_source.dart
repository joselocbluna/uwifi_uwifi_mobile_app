import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/data_usage_model.dart';
import '../models/gateway_daily_data_model.dart';

abstract class GatewayRemoteDataSource {
  /// Calls the uwifi_gateway_zequence_info_usage endpoint
  ///
  /// Throws a [ServerException] for all error codes
  Future<DataUsageModel> getDataUsage(String customerId);
  
  /// Obtiene datos de uso con fallback automático a gateway_information_daily
  /// si el endpoint principal no tiene datos
  Future<DataUsageModel> getDataUsageWithFallback(
    String customerId,
    String serialNumber,
  );
  
  /// Fallback: Obtiene el último registro de gateway_information_daily
  /// usando el serial number del gateway
  ///
  /// Throws a [ServerException] for all error codes
  Future<GatewayDailyDataModel?> getLatestDailyData(String serialNumber);
}

class GatewayRemoteDataSourceImpl implements GatewayRemoteDataSource {
  final http.Client client;
  final SupabaseClient supabaseClient;

  GatewayRemoteDataSourceImpl({
    required this.client,
    required this.supabaseClient,
  });

  @override
  Future<DataUsageModel> getDataUsage(String customerId) async {
    try {
      AppLogger.navInfo(
        'Solicitando información de uso de datos para el cliente: $customerId',
      );

      final response = await client.post(
        Uri.parse(ApiEndpoints.gatewayUsageInfo),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'customer_id': customerId}),
      );

      if (response.statusCode != 200) {
        AppLogger.navError('Error al obtener datos de uso: ${response.body}');
        throw ServerException('Error al obtener datos de uso: ${response.statusCode}');
      }

      AppLogger.navInfo('Datos de uso obtenidos con éxito');
      
      // ✅ Verificar si la respuesta está vacía
      if (response.body.isEmpty || response.body.trim().isEmpty) {
        AppLogger.navInfo(
          '⚠️ Respuesta vacía del endpoint de uso de datos',
        );
        // Lanzar excepción para que el repositorio maneje el fallback
        throw ServerException('Respuesta vacía del endpoint');
      }
      
      return DataUsageModel.fromJson(jsonDecode(response.body));
    } catch (e) {
      AppLogger.navError('Error al obtener datos de uso: $e');
      throw ServerException(e.toString());
    }
  }

  @override
  Future<DataUsageModel> getDataUsageWithFallback(
    String customerId,
    String serialNumber,
  ) async {
    try {
      AppLogger.navInfo(
        '🔄 [DATA SOURCE] Intentando obtener datos con fallback para customerId: $customerId',
      );
      
      // 1️⃣ Intentar endpoint principal
      try {
        final dataUsage = await getDataUsage(customerId);
        
        // Verificar si los datos están vacíos
        if (dataUsage.monthlyTotal == 0 && 
            dataUsage.monthlyRx == 0 && 
            dataUsage.monthlyTx == 0) {
          AppLogger.navInfo(
            '⚠️ [DATA SOURCE] Datos principales vacíos, intentando fallback...',
          );
          // Continuar al fallback
        } else {
          // Datos válidos del endpoint principal
          AppLogger.navInfo(
            '✅ [DATA SOURCE] Datos obtenidos del endpoint principal',
          );
          return dataUsage;
        }
      } on ServerException catch (e) {
        AppLogger.navInfo(
          '⚠️ [DATA SOURCE] Error en endpoint principal: ${e.message}, intentando fallback...',
        );
        // Continuar al fallback
      }
      
      // 2️⃣ Intentar fallback a gateway_information_daily
      final dailyData = await getLatestDailyData(serialNumber);
      
      if (dailyData != null) {
        AppLogger.navInfo(
          '✅ [DATA SOURCE] Datos obtenidos desde gateway_information_daily (fallback)',
        );
        return dailyData.toDataUsageModel();
      }
      
      // 3️⃣ Si no hay datos en ningún lado, retornar 0s
      AppLogger.navInfo(
        '⚠️ [DATA SOURCE] No hay datos en ninguna fuente, retornando 0s',
      );
      return const DataUsageModel(
        monthlyRx: 0,
        monthlyTx: 0,
        monthlyTotal: 0,
      );
    } catch (e) {
      AppLogger.navError('❌ [DATA SOURCE] Error en getDataUsageWithFallback: $e');
      throw ServerException(e.toString());
    }
  }

  @override
  Future<GatewayDailyDataModel?> getLatestDailyData(String serialNumber) async {
    try {
      AppLogger.navInfo(
        '📊 [FALLBACK] Consultando gateway_information_daily para serial: $serialNumber',
      );

      // Consultar el último registro de gateway_information_daily
      // donde device_name = serialNumber, ordenado por created_at DESC
      final response = await supabaseClient
          .from('gateway_information_daily')
          .select()
          .eq('device_name', serialNumber)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (response == null) {
        AppLogger.navInfo(
          '⚠️ [FALLBACK] No se encontraron datos en gateway_information_daily para serial: $serialNumber',
        );
        return null;
      }

      AppLogger.navInfo(
        '✅ [FALLBACK] Datos obtenidos de gateway_information_daily',
      );
      return GatewayDailyDataModel.fromJson(response);
    } catch (e) {
      AppLogger.navError(
        '❌ [FALLBACK] Error al consultar gateway_information_daily: $e',
      );
      return null; // No lanzar excepción, solo retornar null
    }
  }
}

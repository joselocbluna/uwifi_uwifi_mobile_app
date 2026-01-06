import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/errors/exceptions.dart';

abstract class GatewayOperationsRemoteDataSource {
  /// Reinicia el gateway con el número de serie proporcionado
  /// Lanza un [ServerException] si hay un error en el servidor
  Future<bool> rebootGateway(String serialNumber);

  /// Reinicia el gateway (restart) con el número de serie proporcionado
  /// Lanza un [ServerException] si hay un error en el servidor
  Future<bool> restartGateway(String serialNumber);
}

class GatewayOperationsRemoteDataSourceImpl
    implements GatewayOperationsRemoteDataSource {
  final http.Client client;

  GatewayOperationsRemoteDataSourceImpl({required this.client});

  @override
  Future<bool> rebootGateway(String serialNumber) async {
    final url = Uri.parse(ApiEndpoints.gatewayStatus);

    try {
      final response = await client.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'action': 'reboot',
          'value': '0',
          'serie_no': serialNumber,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 202) {
        return true;
      } else {
        throw ServerException(
          'Error reiniciando el gateway: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw ServerException('Error de conexión: $e');
    }
  }

  @override
  Future<bool> restartGateway(String serialNumber) async {
    final url = Uri.parse(ApiEndpoints.gatewayStatus);

    try {
      final response = await client.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'action': 'restart',
          'value': '0',
          'serie_no': serialNumber,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 202) {
        return true;
      } else {
        throw ServerException(
          'Error reiniciando el gateway (restart): ${response.statusCode}',
        );
      }
    } catch (e) {
      throw ServerException('Error de conexión: $e');
    }
  }
}

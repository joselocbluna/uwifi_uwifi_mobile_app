import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/chat_message.dart';
import '../models/chat_message_model.dart';
import 'chatbot_remote_data_source.dart';

/// Implementación de la fuente de datos remota para el chatbot
class ChatbotRemoteDataSourceImpl implements ChatbotRemoteDataSource {
  final Dio _dio;
  final Uuid _uuid;

  /// URL del endpoint de chat
  final String _apiUrl =
      '${ApiEndpoints.n8nBaseUrl}/e6bb7cc3-ea9d-4f55-8a3a-652e7308149c/chat';

  /// Constructor
  ChatbotRemoteDataSourceImpl({required Dio dio})
    : _dio = dio,
      _uuid = const Uuid();

  @override
  Future<ChatMessageModel> sendMessage(
    String content, {
    String? sessionId,
    Function(double)? onProgress,
  }) async {
    try {
      // Usar el sessionId proporcionado o generar uno nuevo si es null
      final String chatSessionId = sessionId ?? _uuid.v4();

      AppLogger.navInfo('Enviando mensaje al chatbot: $content');
      AppLogger.navInfo('Session ID: $chatSessionId');
      AppLogger.navInfo('URL del endpoint: $_apiUrl');

      // Preparar los datos para la petición
      final data = {
        'sessionId': chatSessionId,
        'chatInput': content,
        'action': 'sendMessage',
      };

      AppLogger.navInfo('Datos de la petición: $data');

      // Configurar opciones de Dio para ver más detalles
      final options = Options(
        headers: {'Content-Type': 'application/json'},
        validateStatus: (status) =>
            true, // No lanzar excepción por códigos de estado
        followRedirects: true,
        receiveDataWhenStatusError: true,
      );

      AppLogger.navInfo('Enviando petición POST...');

      // Realizar la petición POST al endpoint
      final response = await _dio.post(
        _apiUrl,
        data: data,
        options: options,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            final progress = (received / total * 100);
            AppLogger.navInfo(
              "Progreso de respuesta: ${progress.toStringAsFixed(1)}%",
            );
            // Notificar el progreso si se proporcionó un callback
            onProgress?.call(progress);
          }
        },
      );

      // Registrar detalles de la respuesta
      AppLogger.navInfo('Código de estado: ${response.statusCode}');
      AppLogger.navInfo('Headers de respuesta: ${response.headers}');
      AppLogger.navInfo('Datos de respuesta: ${response.data}');

      // Verificar si la respuesta es exitosa
      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data;
        String aiResponse = '';

        // Manejar diferentes formatos de respuesta
        if (responseData is Map<String, dynamic> &&
            responseData.containsKey('output')) {
          aiResponse = responseData['output'];
        } else if (responseData is String) {
          aiResponse = responseData;
        } else {
          aiResponse = 'No se pudo procesar la respuesta del servidor';
        }

        AppLogger.navInfo('Respuesta del chatbot recibida: $aiResponse');

        // Crear y devolver un modelo de mensaje con la respuesta
        return ChatMessageModel(
          id: _uuid.v4(),
          text: aiResponse,
          type: ChatMessageType.ai,
          timestamp: DateTime.now(),
        );
      } else {
        final errorMsg =
            'Error en la respuesta del servidor: ${response.statusCode}';
        AppLogger.navError(errorMsg);
        throw Exception(errorMsg);
      }
    } catch (e) {
      final errorMsg = 'Error al enviar el mensaje: ${e.toString()}';
      AppLogger.navError(errorMsg);
      throw Exception(errorMsg);
    }
  }
}

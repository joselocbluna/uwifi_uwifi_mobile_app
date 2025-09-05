import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chatbot_repository.dart';
import '../datasources/chatbot_remote_data_source.dart';
import '../models/chat_message_model.dart';

/// Implementación del repositorio del chatbot
class ChatbotRepositoryImpl implements ChatbotRepository {
  final ChatbotRemoteDataSource _remoteDataSource;
  final String _messagesKey = 'chatbot_messages';

  /// Constructor
  ChatbotRepositoryImpl({required ChatbotRemoteDataSource remoteDataSource})
    : _remoteDataSource = remoteDataSource;

  @override
  Future<ChatMessage> sendMessage(
    String content, {
    String? sessionId,
    Function(double)? onProgress,
  }) async {
    try {
      // Enviar el mensaje al chatbot a través del data source
      final response = await _remoteDataSource.sendMessage(
        content,
        sessionId: sessionId,
        onProgress: onProgress,
      );

      return response;
    } catch (e) {
      AppLogger.navError('Error en el repositorio al enviar mensaje: $e');
      // Devolver un mensaje de error como respuesta del chatbot
      return ChatMessageModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: 'Sorry, something went wrong. Please try again later.',
        type: ChatMessageType.ai,
        timestamp: DateTime.now(),
      );
    }
  }

  @override
  Future<void> saveMessages(List<ChatMessage> messages) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Convertir los mensajes a JSON
      final jsonMessages = messages.map((message) {
        if (message is ChatMessageModel) {
          return message.toJson();
        } else {
          // Si no es un ChatMessageModel, crear uno nuevo
          return ChatMessageModel(
            id: message.id,
            text: message.text,
            type: message.type,
            timestamp: message.timestamp,
            senderInitials: message.senderInitials,
            isLoading: message.isLoading,
          ).toJson();
        }
      }).toList();

      // Guardar los mensajes en SharedPreferences
      await prefs.setString(_messagesKey, jsonEncode(jsonMessages));
      AppLogger.navInfo('Mensajes guardados en SharedPreferences');
    } catch (e) {
      AppLogger.navError('Error al guardar mensajes: $e');
    }
  }

  @override
  Future<List<ChatMessage>> loadMessages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_messagesKey);

      if (jsonString == null || jsonString.isEmpty) {
        AppLogger.navInfo('No hay mensajes guardados');
        return [];
      }

      // Decodificar el JSON y convertir a lista de mensajes
      final jsonList = jsonDecode(jsonString) as List<dynamic>;
      final messages = jsonList
          .map(
            (json) => ChatMessageModel.fromJson(json as Map<String, dynamic>),
          )
          .toList();

      AppLogger.navInfo(
        '${messages.length} mensajes cargados de SharedPreferences',
      );
      return messages;
    } catch (e) {
      AppLogger.navError('Error al cargar mensajes: $e');
      return [];
    }
  }

  @override
  Future<void> clearMessages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_messagesKey);
      AppLogger.navInfo('Mensajes borrados de SharedPreferences');
    } catch (e) {
      AppLogger.navError('Error al borrar mensajes: $e');
    }
  }
}

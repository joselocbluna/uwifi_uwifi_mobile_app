import '../models/chat_message_model.dart';

/// Interfaz para la fuente de datos remota del chatbot
abstract class ChatbotRemoteDataSource {
  /// Envía un mensaje al chatbot y devuelve la respuesta
  /// 
  /// [content] es el contenido del mensaje
  /// [sessionId] es el identificador de la sesión (opcional)
  /// [onProgress] es una función de callback para reportar el progreso (opcional)
  Future<ChatMessageModel> sendMessage(
    String content, {
    String? sessionId,
    Function(double)? onProgress,
  });
}

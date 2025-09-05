import '../entities/chat_message.dart';

/// Interfaz para el repositorio del chatbot
abstract class ChatbotRepository {
  /// Envía un mensaje al chatbot y devuelve la respuesta
  /// 
  /// [content] es el contenido del mensaje
  /// [sessionId] es el identificador de la sesión (opcional)
  /// [onProgress] es una función de callback para reportar el progreso (opcional)
  Future<ChatMessage> sendMessage(
    String content, {
    String? sessionId,
    Function(double)? onProgress,
  });
  
  /// Guarda los mensajes en el almacenamiento local
  Future<void> saveMessages(List<ChatMessage> messages);
  
  /// Carga los mensajes desde el almacenamiento local
  Future<List<ChatMessage>> loadMessages();
  
  /// Borra todos los mensajes del almacenamiento local
  Future<void> clearMessages();
}

import 'package:equatable/equatable.dart';

/// Eventos para el bloc del chatbot
abstract class ChatbotEvent extends Equatable {
  /// Constructor
  const ChatbotEvent();

  @override
  List<Object?> get props => [];
}

/// Evento para cargar los mensajes guardados
class ChatbotMessagesLoadRequested extends ChatbotEvent {
  /// Constructor
  const ChatbotMessagesLoadRequested();
}

/// Evento para enviar un mensaje
class ChatbotMessageSent extends ChatbotEvent {
  /// Contenido del mensaje
  final String message;

  /// Constructor
  const ChatbotMessageSent(this.message);

  @override
  List<Object?> get props => [message];
}

/// Evento para borrar todos los mensajes
class ChatbotMessagesCleared extends ChatbotEvent {
  /// Constructor
  const ChatbotMessagesCleared();
}

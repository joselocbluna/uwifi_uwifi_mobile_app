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
  
  /// Iniciales del remitente (opcional)
  final String senderInitials;

  /// Constructor
  const ChatbotMessageSent(this.message, {this.senderInitials = 'U'});

  @override
  List<Object?> get props => [message, senderInitials];
}

/// Evento para borrar todos los mensajes
class ChatbotMessagesCleared extends ChatbotEvent {
  /// Constructor
  const ChatbotMessagesCleared();
}

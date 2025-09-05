import 'package:equatable/equatable.dart';

import '../../domain/entities/chat_message.dart';

/// Estado del chatbot
enum ChatbotStatus {
  /// Estado inicial
  initial,
  
  /// Cargando mensajes
  loading,
  
  /// Mensajes cargados
  loaded,
  
  /// Procesando mensaje
  processing,
  
  /// Error
  error
}

/// Estado para el bloc del chatbot
class ChatbotState extends Equatable {
  /// Lista de mensajes
  final List<ChatMessage> messages;
  
  /// Estado actual
  final ChatbotStatus status;
  
  /// Mensaje de error
  final String? errorMessage;
  
  /// Progreso de la respuesta (0-100)
  final double progress;
  
  /// ID de la sesión actual
  final String? sessionId;

  /// Constructor
  const ChatbotState({
    this.messages = const [],
    this.status = ChatbotStatus.initial,
    this.errorMessage,
    this.progress = 0,
    this.sessionId,
  });

  /// Estado inicial
  factory ChatbotState.initial() => const ChatbotState();

  /// Crear una copia del estado con algunos campos modificados
  ChatbotState copyWith({
    List<ChatMessage>? messages,
    ChatbotStatus? status,
    String? errorMessage,
    double? progress,
    String? sessionId,
  }) {
    return ChatbotState(
      messages: messages ?? this.messages,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      progress: progress ?? this.progress,
      sessionId: sessionId ?? this.sessionId,
    );
  }

  @override
  List<Object?> get props => [messages, status, errorMessage, progress, sessionId];
}

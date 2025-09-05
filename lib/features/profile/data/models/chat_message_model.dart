import 'package:uuid/uuid.dart';

import '../../domain/entities/chat_message.dart';

/// Modelo de datos para el mensaje de chat
class ChatMessageModel extends ChatMessage {
  /// Constructor
  const ChatMessageModel({
    required String id,
    required String text,
    required ChatMessageType type,
    required DateTime timestamp,
    String senderInitials = '',
    bool isLoading = false,
  }) : super(
          id: id,
          text: text,
          type: type,
          timestamp: timestamp,
          senderInitials: senderInitials,
          isLoading: isLoading,
        );

  /// Crear un modelo desde un mapa JSON
  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'] as String? ?? const Uuid().v4(),
      text: json['text'] as String? ?? json['content'] as String? ?? '',
      type: json['type'] == 'user' || json['type'] == 'ChatMessageType.user'
          ? ChatMessageType.user
          : ChatMessageType.ai,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
      senderInitials: json['senderInitials'] as String? ?? '',
      isLoading: json['isLoading'] as bool? ?? false,
    );
  }

  /// Convertir el modelo a un mapa JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'type': type == ChatMessageType.user ? 'user' : 'ai',
      'timestamp': timestamp.toIso8601String(),
      'senderInitials': senderInitials,
      'isLoading': isLoading,
    };
  }

  /// Crear una copia del modelo con algunos campos modificados
  ChatMessageModel copyWithModel({
    String? id,
    String? text,
    ChatMessageType? type,
    DateTime? timestamp,
    String? senderInitials,
    bool? isLoading,
  }) {
    return ChatMessageModel(
      id: id ?? this.id,
      text: text ?? this.text,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      senderInitials: senderInitials ?? this.senderInitials,
      isLoading: isLoading ?? this.isLoading,
    );
  }
  
  /// Crear un mensaje de usuario
  static ChatMessageModel createUserMessage(String text, {String senderInitials = ''}) {
    return ChatMessageModel(
      id: const Uuid().v4(),
      text: text,
      type: ChatMessageType.user,
      timestamp: DateTime.now(),
      senderInitials: senderInitials,
    );
  }
  
  /// Crear un mensaje de IA
  static ChatMessageModel createAiMessage(String text) {
    return ChatMessageModel(
      id: const Uuid().v4(),
      text: text,
      type: ChatMessageType.ai,
      timestamp: DateTime.now(),
    );
  }
  
  /// Crear un mensaje de carga para la IA
  static ChatMessageModel createLoadingAiMessage() {
    return ChatMessageModel(
      id: const Uuid().v4(),
      text: '',
      type: ChatMessageType.ai,
      timestamp: DateTime.now(),
      isLoading: true,
    );
  }
}

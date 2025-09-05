/// Tipo de mensaje (usuario o IA)
enum ChatMessageType {
  /// Mensaje enviado por el usuario
  user,
  
  /// Mensaje enviado por la IA
  ai
}

/// Entidad que representa un mensaje en el chat
class ChatMessage {
  /// Identificador único del mensaje
  final String id;
  
  /// Contenido del mensaje
  final String text;
  
  /// Tipo de mensaje (usuario o IA)
  final ChatMessageType type;
  
  /// Marca de tiempo cuando se envió el mensaje
  final DateTime timestamp;
  
  /// Iniciales del remitente (para mensajes de usuario)
  final String senderInitials;
  
  /// Indica si el mensaje está cargando
  final bool isLoading;

  /// Constructor
  const ChatMessage({
    required this.id,
    required this.text,
    required this.type,
    required this.timestamp,
    this.senderInitials = '',
    this.isLoading = false,
  });
  
  /// Verifica si el mensaje fue enviado por el usuario
  bool get isUser => type == ChatMessageType.user;
  
  /// Crea una copia del mensaje con algunos campos modificados
  ChatMessage copyWith({
    String? id,
    String? text,
    ChatMessageType? type,
    DateTime? timestamp,
    String? senderInitials,
    bool? isLoading,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      text: text ?? this.text,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      senderInitials: senderInitials ?? this.senderInitials,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

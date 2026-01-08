import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/utils/app_logger.dart';
import '../../data/models/chat_message_model.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chatbot_repository.dart';
import 'chatbot_event.dart';
import 'chatbot_state.dart';

/// Bloc para el chatbot
class ChatbotBloc extends Bloc<ChatbotEvent, ChatbotState> {
  final ChatbotRepository _repository;
  final Uuid _uuid = const Uuid();

  /// Constructor
  ChatbotBloc({required ChatbotRepository repository})
    : _repository = repository,
      super(ChatbotState.initial()) {
    on<ChatbotMessagesLoadRequested>(_onChatbotMessagesLoadRequested);
    on<ChatbotMessageSent>(_onChatbotMessageSent);
    on<ChatbotMessagesCleared>(_onChatbotMessagesCleared);
  }

  /// Maneja el evento para cargar los mensajes guardados
  Future<void> _onChatbotMessagesLoadRequested(
    ChatbotMessagesLoadRequested event,
    Emitter<ChatbotState> emit,
  ) async {
    try {
      emit(state.copyWith(status: ChatbotStatus.loading));

      // Cargar mensajes guardados
      final messages = await _repository.loadMessages();

      // Generar un ID de sesión si no existe
      final sessionId = state.sessionId ?? _uuid.v4();

      emit(
        state.copyWith(
          messages: messages,
          status: ChatbotStatus.loaded,
          sessionId: sessionId,
        ),
      );

      AppLogger.navInfo('Mensajes cargados: ${messages.length}');
    } catch (e) {
      AppLogger.navError('Error al cargar mensajes: $e');
      emit(
        state.copyWith(
          status: ChatbotStatus.error,
          errorMessage: 'Error al cargar los mensajes: $e',
        ),
      );
    }
  }

  /// Maneja el evento para enviar un mensaje
  Future<void> _onChatbotMessageSent(
    ChatbotMessageSent event,
    Emitter<ChatbotState> emit,
  ) async {
    try {
      if (event.message.trim().isEmpty) return;

      // Crear mensaje del usuario
      final userMessage = ChatMessageModel.createUserMessage(
        event.message,
        senderInitials: event
            .senderInitials, // Usar las iniciales proporcionadas en el evento
      );

      // Añadir mensaje del usuario a la lista
      final updatedMessages = List<ChatMessage>.from(state.messages)
        ..add(userMessage);

      // Añadir mensaje de carga para la IA
      final loadingMessage = ChatMessageModel.createLoadingAiMessage();
      updatedMessages.add(loadingMessage);

      // Actualizar estado con el mensaje del usuario y el indicador de carga
      emit(
        state.copyWith(
          messages: updatedMessages,
          status: ChatbotStatus.processing,
        ),
      );

      // Guardar mensajes actualizados
      await _repository.saveMessages(updatedMessages);

      // Enviar mensaje al chatbot
      final response = await _repository.sendMessage(
        event.message,
        sessionId: state.sessionId,
        onProgress: (progress) {
          // Actualizar el progreso
          emit(state.copyWith(progress: progress));
        },
      );

      // Eliminar el mensaje de carga y añadir la respuesta real
      final finalMessages = List<ChatMessage>.from(updatedMessages)
        ..removeLast() // Eliminar el mensaje de carga
        ..add(response); // Añadir la respuesta real

      // Actualizar estado con la respuesta del chatbot
      emit(
        state.copyWith(
          messages: finalMessages,
          status: ChatbotStatus.loaded,
          progress: 0, // Reiniciar el progreso
        ),
      );

      // Guardar mensajes actualizados
      await _repository.saveMessages(finalMessages);

      AppLogger.navInfo('Mensaje enviado y respuesta recibida');
    } catch (e) {
      AppLogger.navError('Error al enviar mensaje: $e');

      // Eliminar el mensaje de carga
      final messages = List<ChatMessage>.from(state.messages);
      if (messages.isNotEmpty && messages.last.isLoading) {
        messages.removeLast();
      }

      // Añadir mensaje de error
      messages.add(
        ChatMessageModel(
          id: _uuid.v4(),
          text: 'Sorry, something went wrong. Please try again later.',
          type: ChatMessageType.ai,
          timestamp: DateTime.now(),
        ),
      );

      emit(
        state.copyWith(
          messages: messages,
          status: ChatbotStatus.error,
          errorMessage: 'Error al enviar el mensaje: $e',
        ),
      );

      // Guardar mensajes actualizados
      await _repository.saveMessages(messages);
    }
  }

  /// Maneja el evento para borrar todos los mensajes
  Future<void> _onChatbotMessagesCleared(
    ChatbotMessagesCleared event,
    Emitter<ChatbotState> emit,
  ) async {
    try {
      // Borrar mensajes guardados
      await _repository.clearMessages();

      // Generar un nuevo ID de sesión
      final newSessionId = _uuid.v4();

      emit(
        state.copyWith(
          messages: [],
          status: ChatbotStatus.loaded,
          sessionId: newSessionId,
        ),
      );

      AppLogger.navInfo(
        'Mensajes borrados y nueva sesión creada: $newSessionId',
      );
    } catch (e) {
      AppLogger.navError('Error al borrar mensajes: $e');
      emit(
        state.copyWith(
          status: ChatbotStatus.error,
          errorMessage: 'Error al borrar los mensajes: $e',
        ),
      );
    }
  }
}

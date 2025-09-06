import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uwifiapp/core/utils/app_logger.dart';
import 'package:uwifiapp/core/utils/responsive_font_sizes_screen.dart';
import 'package:uwifiapp/injection_container.dart' as di;

import '../../../../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../../../../features/auth/presentation/bloc/auth_state.dart';
import '../../../domain/entities/chat_message.dart';
import '../../../domain/repositories/chatbot_repository.dart';
import '../../bloc/chatbot_bloc.dart';
import '../../bloc/chatbot_event.dart';
import '../../bloc/chatbot_state.dart';

/// Página del chatbot envuelta en un BlocProvider
class ChatbotPageWrapper extends StatelessWidget {
  /// Constructor
  const ChatbotPageWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // Obtener el repositorio directamente de GetIt
    final repository = di.getIt<ChatbotRepository>();

    return BlocProvider<ChatbotBloc>(
      create: (context) =>
          ChatbotBloc(repository: repository)
            ..add(const ChatbotMessagesLoadRequested()),
      child: const ChatbotPage(),
    );
  }
}

/// Página principal del chatbot
class ChatbotPage extends StatefulWidget {
  /// Constructor
  const ChatbotPage({super.key});

  @override
  State<ChatbotPage> createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // Iniciales del usuario para mostrar en el avatar
  String _userInitials = 'U';

  @override
  void initState() {
    super.initState();

    // Obtener las iniciales del usuario desde el AuthBloc
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _getUserInitials();
    });
  }

  /// Obtiene las iniciales del usuario desde el AuthBloc
  void _getUserInitials() {
    try {
      final authBloc = di.getIt<AuthBloc>();
      final state = authBloc.state;

      if (state is AuthAuthenticated && state.user.customerId != null) {
        final user = state.user;

        // Intentar obtener iniciales del nombre o email
        final userName = user.name;
        final userEmail = user.email;

        if (userName != null && userName.isNotEmpty) {
          // Obtener iniciales del nombre
          final nameParts = userName.split(' ');
          if (nameParts.length > 1) {
            // Si hay nombre y apellido, usar ambas iniciales
            setState(() {
              _userInitials =
                  nameParts[0][0].toUpperCase() + nameParts[1][0].toUpperCase();
            });
          } else {
            // Si solo hay un nombre, usar la primera letra
            setState(() {
              _userInitials = nameParts[0][0].toUpperCase();
            });
          }
        } else if (userEmail.isNotEmpty) {
          // Si no hay nombre, usar la primera letra del email
          setState(() {
            _userInitials = userEmail[0].toUpperCase();
          });
        }
      }
    } catch (e) {
      // Si hay algún error, mantener la inicial por defecto 'U'
      AppLogger.navError('Error al obtener iniciales del usuario: $e');
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// Envía un mensaje al chatbot
  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;

    final userMessage = _messageController.text;
    _messageController.clear();

    // Enviar el mensaje al chatbot a través del bloc con las iniciales del usuario
    context.read<ChatbotBloc>().add(
      ChatbotMessageSent(userMessage, senderInitials: _userInitials),
    );

    // Scroll al final de la lista
    _scrollToBottom();
  }

  /// Desplaza la lista de mensajes al final
  void _scrollToBottom() {
    // Dar tiempo para que se actualice la UI
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  /// Construye un indicador de escritura para la IA
  Widget _buildTypingIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          const SizedBox(width: 16),
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.green.shade100,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Image.asset(
                'assets/images/homeimage/launcher.png',
                width: 20,
                height: 20,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              "Writing...",
              style: TextStyle(color: Colors.black54),
            ),
          ),
        ],
      ),
    );
  }

  /// Construye una burbuja de mensaje
  Widget _buildMessageBubble(ChatMessage message) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, left: 16, right: 16),
      child: Row(
        mainAxisAlignment: message.isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!message.isUser) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.green.shade100,
              child: Image.asset(
                'assets/images/homeimage/launcher.png',
                width: 20,
                height: 20,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.7,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: message.isUser
                    ? Colors.grey.shade200
                    : Colors.green.shade50,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                message.text,
                style: TextStyle(
                  fontSize: responsiveFontSizesScreen.bodyMedium(context),
                  color: Colors.black87,
                ),
              ),
            ),
          ),
          if (message.isUser) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.grey.shade400,
              child: Text(
                // Usar las iniciales del remitente o 'U' por defecto
                message.senderInitials.isNotEmpty
                    ? message.senderInitials
                    : 'U',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text(
          'U- Chatbot',
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
        centerTitle: false,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              // Borrar todos los mensajes
              context.read<ChatbotBloc>().add(const ChatbotMessagesCleared());
            },
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE))),
                ),
                child: const Row(
                  children: [
                    Text(
                      'Conversation',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Spacer(),
                  ],
                ),
              ),
              Expanded(
                child: BlocConsumer<ChatbotBloc, ChatbotState>(
                  listener: (context, state) {
                    // Desplazar al final cuando se añade un nuevo mensaje o cuando se está procesando
                    if (state.status == ChatbotStatus.loaded ||
                        state.status == ChatbotStatus.processing) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        _scrollToBottom();
                      });
                    }
                  },
                  builder: (context, state) {
                    if (state.status == ChatbotStatus.initial ||
                        (state.status == ChatbotStatus.loading &&
                            state.messages.isEmpty)) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (state.messages.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.chat_bubble_outline,
                              size: 64,
                              color: Colors.grey.withValues(alpha: 0.5),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No messages yet',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey.withValues(alpha: 0.8),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Send a message to start chatting',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: state.status == ChatbotStatus.processing
                          ? state.messages.length +
                                1 // +1 para el indicador de procesamiento
                          : state.messages.length,
                      itemBuilder: (context, index) {
                        // Si es el último elemento y estamos procesando, mostrar el indicador
                        if (state.status == ChatbotStatus.processing &&
                            index == state.messages.length) {
                          return _buildTypingIndicator();
                        }

                        // De lo contrario, mostrar el mensaje normal
                        final message = state.messages[index];
                        return _buildMessageBubble(message);
                      },
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.only(
                  left: 8,
                  right: 8,
                  top: 8,
                  bottom: 24,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withValues(alpha: 0.1),
                      spreadRadius: 1,
                      blurRadius: 3,
                      offset: const Offset(0, -1),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Text(
                        'Bot generated responses maybe inaccurate or misleading, Be sure to double check responses.',
                        style: TextStyle(color: Colors.black54, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            margin: const EdgeInsets.only(left: 8),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: TextField(
                              controller: _messageController,
                              decoration: const InputDecoration(
                                hintText: 'Ask a question',
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                              ),
                              onSubmitted: (_) => _sendMessage(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.send, color: Colors.white),
                            onPressed: _sendMessage,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

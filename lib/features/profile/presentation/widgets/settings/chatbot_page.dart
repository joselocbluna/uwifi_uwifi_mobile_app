import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uwifiapp/core/presentation/widgets/ad_banner_widget.dart';
import 'package:uwifiapp/core/presentation/widgets/loading_view.dart';
import 'package:uwifiapp/core/utils/app_logger.dart';
import 'package:uwifiapp/core/utils/responsive_font_sizes_screen.dart';
import 'package:uwifiapp/injection_container.dart' as di;

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/app_localizations.dart';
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

class _ChatbotPageState extends State<ChatbotPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late AnimationController _animationController;
  late Animation<double> _headerFadeAnimation;
  late Animation<Offset> _headerSlideAnimation;
  late Animation<Offset> _inputSlideAnimation;

  // Iniciales del usuario para mostrar en el avatar
  String _userInitials = 'U';

  @override
  void initState() {
    super.initState();

    // Inicializar animaciones
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _headerFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );

    _headerSlideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOutCubic),
      ),
    );

    _inputSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 1.0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.3, 0.8, curve: Curves.easeOutCubic),
      ),
    );

    _animationController.forward();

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
    _animationController.dispose();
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
              color: AppTheme.getPrimaryColor(context).withValues(alpha: 0.2),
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
              color: AppTheme.getPrimaryColor(context).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              AppLocalizations.of(
                context,
              ).translate('helpCenter.contact.chatbot.status.writing'),
              style: TextStyle(
                color: AppTheme.getSecondaryTextColor(context),
                fontSize: responsiveFontSizesScreen.bodySmall(context),
              ),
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
              backgroundColor: AppTheme.getPrimaryColor(
                context,
              ).withValues(alpha: 0.2),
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
                    ? AppTheme.getCardColor(context)
                    : AppTheme.getPrimaryColor(context).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                message.text,
                style: TextStyle(
                  fontSize: responsiveFontSizesScreen.bodyMedium(context),
                  color: AppTheme.getPrimaryTextColor(context),
                ),
              ),
            ),
          ),
          if (message.isUser) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 16,
              backgroundColor: AppTheme.getSecondaryColor(context),
              child: Text(
                // Usar las iniciales del remitente o 'U' por defecto
                message.senderInitials.isNotEmpty
                    ? message.senderInitials
                    : 'U',
                style: TextStyle(
                  color: AppTheme.getPrimaryTextColor(context),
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
        title: Text(
          AppLocalizations.of(
            context,
          ).translate('helpCenter.contact.chatbot.title'),
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: responsiveFontSizesScreen.headingSmall(context),
            color: AppTheme.getPrimaryTextColor(context),
          ),
        ),
        centerTitle: false,
        backgroundColor: AppTheme.getBackgroundColor(context),
        foregroundColor: AppTheme.getPrimaryTextColor(context),
        elevation: 1,
        actions: [
          IconButton(
            icon: Icon(
              Icons.delete_outline,
              color: AppTheme.getRedColor(context),
            ),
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
              // Header con animación
              FadeTransition(
                opacity: _headerFadeAnimation,
                child: SlideTransition(
                  position: _headerSlideAnimation,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: AppTheme.getBorderColor(context)),
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(
                          AppLocalizations.of(
                            context,
                          ).translate('helpCenter.contact.chatbot.conversation'),
                          style: TextStyle(
                            fontSize: responsiveFontSizesScreen.bodyLarge(context),
                            fontWeight: FontWeight.w500,
                            color: AppTheme.getPrimaryTextColor(context),
                          ),
                        ),
                        const Spacer(),
                      ],
                    ),
                  ),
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
                      return const Center(child: LoadingView());
                    }

                    if (state.messages.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.chat_bubble_outline,
                              size: 64,
                              color: AppTheme.getSecondaryTextColor(
                                context,
                              ).withValues(alpha: 0.5),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              AppLocalizations.of(context).translate(
                                'helpCenter.contact.chatbot.emptyState.noMessages',
                              ),
                              style: TextStyle(
                                fontSize: responsiveFontSizesScreen.bodyLarge(
                                  context,
                                ),
                                color: AppTheme.getSecondaryTextColor(context),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              AppLocalizations.of(context).translate(
                                'helpCenter.contact.chatbot.emptyState.startChatting',
                              ),
                              style: TextStyle(
                                fontSize: responsiveFontSizesScreen.bodyMedium(
                                  context,
                                ),
                                color: AppTheme.getSecondaryTextColor(
                                  context,
                                ).withValues(alpha: 0.8),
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
              // Input area con animación
              SlideTransition(
                position: _inputSlideAnimation,
                child: Container(
                  padding: const EdgeInsets.only(
                    left: 8,
                    right: 8,
                    top: 8,
                    bottom: 24,
                  ),
                  decoration: BoxDecoration(
                  color: AppTheme.getCardColor(context),
                  gradient: AppTheme.getCardGradient(
                    context,
                  ), // Gradiente para modo oscuro
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                  border: Border.all(
                    color: AppTheme.getBorderColor(context),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.getCardColor(context).withAlpha(13),
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Text(
                        AppLocalizations.of(context).translate(
                          'helpCenter.contact.chatbot.input.disclaimer',
                        ),
                        style: TextStyle(
                          color: AppTheme.getSecondaryTextColor(context),
                          fontSize: responsiveFontSizesScreen.bodySmall(
                            context,
                          ),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            margin: const EdgeInsets.only(left: 8),
                            decoration: BoxDecoration(
                              color: AppTheme.getCardColor(context),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: AppTheme.getBorderColor(context),
                              ),
                            ),
                            child: TextField(
                              controller: _messageController,
                              decoration: InputDecoration(
                                hintText: AppLocalizations.of(context).translate(
                                  'helpCenter.contact.chatbot.input.placeholder',
                                ),
                                hintStyle: TextStyle(
                                  color: AppTheme.getSecondaryTextColor(
                                    context,
                                  ),
                                  fontSize: responsiveFontSizesScreen
                                      .bodyMedium(context),
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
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
                            color: AppTheme.getPrimaryColor(context),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: IconButton(
                            icon: Icon(
                              Icons.send,
                              color: AppTheme.getInfoColor(context),
                            ),
                            onPressed: _sendMessage,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const SafeArea(child: AdBannerWidget()),
    );
  }
}

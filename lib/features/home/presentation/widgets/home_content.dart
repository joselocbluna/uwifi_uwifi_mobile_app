import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uwifiapp/core/theme/app_theme.dart';
import 'package:uwifiapp/core/utils/app_logger.dart';
import 'package:uwifiapp/injection_container.dart' as di;

import '../../../notifications/presentation/bloc/notification_bloc.dart';
import '../../../notifications/presentation/bloc/notification_state.dart';
import '../../presentation/bloc/billing_bloc.dart';
import '../../presentation/bloc/billing_state.dart';
import '../../presentation/bloc/service_bloc.dart';
import '../bloc/connection_bloc.dart';
import 'connection/connection_card.dart';
import 'services/service_carousel.dart';
import 'subscription/subscription_card.dart';

class HomeContent extends StatefulWidget {
  final VoidCallback? onNavigateToVideos;

  const HomeContent({super.key, this.onNavigateToVideos});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late List<Animation<double>> _fadeAnimations;
  late List<Animation<Offset>> _slideAnimations;

  @override
  void initState() {
    super.initState();

    // Configurar el controlador de animación
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // Crear animaciones escalonadas para cada componente
    // Agregamos un delay inicial de 0.1 para que la primera animación sea más visible
    _fadeAnimations = List.generate(3, (index) {
      final start = 0.1 + (index * 0.15); // Delay inicial de 100ms
      final end = start + 0.4;
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(start, end, curve: Curves.easeOut),
        ),
      );
    });

    _slideAnimations = List.generate(3, (index) {
      final start = 0.1 + (index * 0.15); // Delay inicial de 100ms
      final end = start + 0.4;
      return Tween<Offset>(
        begin: const Offset(0, 0.3),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(start, end, curve: Curves.easeOutCubic),
        ),
      );
    });

    // Iniciar la animación
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.getBackgroundColor(context),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 16),
          child: MultiBlocProvider(
            providers: [
              BlocProvider<BillingBloc>(create: (_) => di.getIt<BillingBloc>()),
              BlocProvider<ServiceBloc>(create: (_) => di.getIt<ServiceBloc>()),
              BlocProvider<ConnectionBloc>(
                create: (_) => di.getIt<ConnectionBloc>(),
              ),
              BlocProvider<NotificationBloc>(
                create: (_) => di.getIt<NotificationBloc>(),
              ),
            ],
            child: BlocListener<NotificationBloc, NotificationState>(
              listener: (context, state) {
                // Mostrar SnackBar cuando se recibe una nueva notificación
                if (state is NewNotificationReceived) {
                  AppLogger.navInfo('🔔 Nueva notificación recibida - Vibrando dispositivo');
                  
                  // Vibrar el dispositivo con feedback más fuerte
                  HapticFeedback.heavyImpact();
                  
                  // Vibración adicional para asegurar que se sienta
                  Future.delayed(const Duration(milliseconds: 100), () {
                    HapticFeedback.heavyImpact();
                  });
                  
                  AppLogger.navInfo('🔔 Vibración ejecutada');
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          Icon(
                            Icons.notifications_active,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  state.notification.notificationType,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  state.notification.message,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      backgroundColor: AppTheme.getPrimaryColor(context),
                      duration: const Duration(seconds: 4),
                      behavior: SnackBarBehavior.floating,
                      action: SnackBarAction(
                        label: 'Ver',
                        textColor: Colors.white,
                        onPressed: () {
                          // Navegar a la página de notificaciones
                          // Se implementará cuando se agregue la navegación
                        },
                      ),
                    ),
                  );
                }
              },
              child: BlocBuilder<BillingBloc, BillingState>(
              builder: (context, billingState) {
                // Obtener el dueDate del BillingBloc si está disponible
                String? dueDate;
                if (billingState is BillingLoaded) {
                  dueDate = billingState.billingPeriod.dueDate;
                }

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // WiFi connection section - Animated (con botón de notificaciones integrado)
                    _buildAnimatedWidget(
                      index: 0,
                      child: ConnectionCard(dueDate: dueDate),
                    ),

                    const SizedBox(height: 16),

                    // Subscription section - Animated
                    _buildAnimatedWidget(
                      index: 1,
                      child: const SubscriptionCard(),
                    ),

                    const SizedBox(height: 16),

                    // Services carousel (Free Service and Referral) - Animated
                    _buildAnimatedWidget(
                      index: 2,
                      child: ServiceCarousel(
                        onNavigateToVideos: widget.onNavigateToVideos,
                      ),
                    ),

                    // Space for navigation bar
                    const SizedBox(height: 130),
                  ],
                );
              },
            ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedWidget({required int index, required Widget child}) {
    return FadeTransition(
      opacity: _fadeAnimations[index],
      child: SlideTransition(position: _slideAnimations[index], child: child),
    );
  }
}

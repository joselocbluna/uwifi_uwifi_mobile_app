import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uwifiapp/core/theme/app_theme.dart';
import 'package:uwifiapp/injection_container.dart' as di;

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
            ],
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
    );
  }

  Widget _buildAnimatedWidget({required int index, required Widget child}) {
    return FadeTransition(
      opacity: _fadeAnimations[index],
      child: SlideTransition(position: _slideAnimations[index], child: child),
    );
  }
}

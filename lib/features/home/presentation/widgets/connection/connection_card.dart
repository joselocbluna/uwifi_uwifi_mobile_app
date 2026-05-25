import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uwifiapp/core/presentation/widgets/loading_view.dart';
import 'package:uwifiapp/core/utils/app_logger.dart';
import 'package:uwifiapp/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:uwifiapp/features/auth/presentation/bloc/auth_state.dart';
import 'package:uwifiapp/injection_container.dart' as di;

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/app_localizations.dart';
import '../../../../../core/utils/responsive_font_sizes_screen.dart';
import '../../../../notifications/presentation/bloc/notification_bloc.dart';
import '../../../../notifications/presentation/bloc/notification_event.dart';
import '../../../../notifications/presentation/bloc/notification_state.dart';
import '../../../../notifications/presentation/pages/notifications_page.dart';
import '../../bloc/connection_bloc.dart';
import '../../bloc/connection_event.dart';
import '../../bloc/connection_state.dart' as connection_state;
import 'connection_details_page.dart';

class ConnectionCard extends StatefulWidget {
  final String?
  dueDate; // Fecha de vencimiento opcional (formato: "2025-09-23")

  const ConnectionCard({super.key, this.dueDate});

  @override
  State<ConnectionCard> createState() => _ConnectionCardState();
}

class _ConnectionCardState extends State<ConnectionCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late List<Animation<Offset>> _slideAnimations;
  late List<Animation<double>> _fadeAnimations;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _loadConnectionInfo();
    _loadNotifications();
    _subscribeToRealtimeNotifications();
  }

  void _loadNotifications() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated &&
        authState.user.customerAfiliateId != null) {
      final customerId = authState.user.customerAfiliateId!;
      context.read<NotificationBloc>().add(LoadNotificationsEvent(customerId));
    }
  }

  void _subscribeToRealtimeNotifications() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated &&
        authState.user.customerAfiliateId != null) {
      final customerId = authState.user.customerAfiliateId!;
      context.read<NotificationBloc>().add(
        SubscribeToRealtimeEvent(customerId),
      );
    }
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // Crear animaciones escalonadas para cada componente
    _slideAnimations = List.generate(3, (index) {
      final start = index * 0.15;
      final end = start + 0.5;
      return Tween<Offset>(
        begin: const Offset(0.5, 0), // Desde la derecha
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(start, end, curve: Curves.easeOutCubic),
        ),
      );
    });

    _fadeAnimations = List.generate(3, (index) {
      final start = index * 0.15;
      final end = start + 0.5;
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(start, end, curve: Curves.easeOut),
        ),
      );
    });

    // Iniciar la animación
    _animationController.forward();
  }

  void _loadConnectionInfo() {
    // Get customer ID from authentication state
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated &&
        authState.user.customerAfiliateId != null) {
      // GetConnectionInfoEvent expects a non-null int
      final customerId = authState.user.customerAfiliateId!;
      context.read<ConnectionBloc>().add(GetConnectionInfoEvent(customerId));
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 30),
      decoration: BoxDecoration(
        color: AppTheme.getCardColor(context),
        borderRadius: const BorderRadiusGeometry.directional(
          bottomStart: Radius.circular(100),
          bottomEnd: Radius.circular(100),
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.getBoxShadowColor(context),
            blurRadius: 100,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Contenido principal (Row existente)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Gateway image container - Animated
              FadeTransition(
                opacity: _fadeAnimations[0],
                child: SlideTransition(
                  position: _slideAnimations[0],
                  child: Container(
                    width: 80,
                    height: 140,
                    decoration: BoxDecoration(
                      color: AppTheme.getCardColor(context),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(100),
                      child: Image.asset(
                        'assets/images/homeimage/realGateway.png',
                        fit: BoxFit.cover,
                        width: 80,
                        height: 140,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 20),

              // Right side content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Connection status and WiFi name - Animated
                    FadeTransition(
                      opacity: _fadeAnimations[1],
                      child: SlideTransition(
                        position: _slideAnimations[1],
                        child: BlocBuilder<ConnectionBloc, connection_state.ConnectionState>(
                          builder: (context, state) {
                            // Determine connection status and WiFi name
                            String connectionStatus = AppLocalizations.of(
                              context,
                            ).translate('home.connection.loading');
                            String wifiName = AppLocalizations.of(
                              context,
                            ).translate('home.connection.searching');
                            Color statusColor = AppTheme.getSecondaryTextColor(
                              context,
                            );
                            bool isLoading =
                                state is connection_state.ConnectionLoading;

                            if (state is connection_state.ConnectionLoaded) {
                              // Use translated status if it matches known values
                              final rawStatus =
                                  state.gatewayInfo.connectionStatus;
                              connectionStatus = rawStatus == 'Connected'
                                  ? AppLocalizations.of(
                                      context,
                                    ).translate('home.connection.connected')
                                  : AppLocalizations.of(
                                      context,
                                    ).translate('home.connection.disconnected');
                              wifiName = state.gatewayInfo.wifiName;
                              statusColor = rawStatus == 'Connected'
                                  ? AppTheme.getSuccessColor(context)
                                  : AppTheme.getErrorColor(context);
                            } else if (state
                                    is connection_state.ConnectionLoading &&
                                state.previousInfo != null) {
                              final rawStatus =
                                  state.previousInfo!.connectionStatus;
                              connectionStatus = rawStatus == 'Connected'
                                  ? AppLocalizations.of(
                                      context,
                                    ).translate('home.connection.connected')
                                  : AppLocalizations.of(
                                      context,
                                    ).translate('home.connection.disconnected');
                              wifiName = state.previousInfo!.wifiName;
                              statusColor = rawStatus == 'Connected'
                                  ? AppTheme.getSuccessColor(context)
                                  : AppTheme.getErrorColor(context);
                            } else if (state
                                is connection_state.ConnectionError) {
                              connectionStatus = AppLocalizations.of(
                                context,
                              ).translate('home.connection.error');
                              wifiName = AppLocalizations.of(
                                context,
                              ).translate('home.connection.noConnection');
                              statusColor = AppTheme.getErrorColor(context);
                            }

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Connection status with refresh button
                                Row(
                                  children: [
                                    IconButton(
                                      onPressed: null,
                                      icon: Icon(
                                        Icons.mode_standby,
                                        color: statusColor,
                                        size: 16,
                                      ),
                                    ),
                                    Text(
                                      connectionStatus,
                                      style: TextStyle(
                                        color: statusColor,
                                        fontSize: responsiveFontSizesScreen
                                            .labelLarge(context),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    // Botón de recarga manual
                                    SizedBox(
                                      width: 32,
                                      height: 32,
                                      child: IconButton(
                                        icon: isLoading
                                            ? const SizedBox(
                                                child: LoadingView(size: 30),
                                              )
                                            : const Icon(
                                                Icons.refresh,
                                                size: 16,
                                              ),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        onPressed: isLoading
                                            ? null
                                            : () {
                                                // Forzar recarga de la información de conexión
                                                final authState = context
                                                    .read<AuthBloc>()
                                                    .state;
                                                if (authState
                                                        is AuthAuthenticated &&
                                                    authState
                                                            .user
                                                            .customerAfiliateId !=
                                                        null) {
                                                  context.read<ConnectionBloc>().add(
                                                    ForceRefreshConnectionInfoEvent(
                                                      authState
                                                          .user
                                                          .customerAfiliateId!,
                                                    ),
                                                  );
                                                }
                                              },
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 8),

                                // WiFi name
                                Text(
                                  wifiName,
                                  style: TextStyle(
                                    fontSize: responsiveFontSizesScreen
                                        .titleLarge(context),
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.getPrimaryTextColor(
                                      context,
                                    ),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 2,
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Details button - Animated
                    FadeTransition(
                      opacity: _fadeAnimations[2],
                      child: SlideTransition(
                        position: _slideAnimations[2],
                        child: ElevatedButton(
                          onPressed: () {
                            // Get customer ID from authentication state
                            final authState = context.read<AuthBloc>().state;
                            if (authState is AuthAuthenticated &&
                                authState.user.customerAfiliateId != null) {
                              final customerId =
                                  authState.user.customerAfiliateId!;

                              // Usar el dueDate recibido como parámetro
                              AppLogger.navInfo(
                                'Navegando a ConnectionDetailsPage con dueDate: ${widget.dueDate}',
                              );

                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      BlocProvider<ConnectionBloc>(
                                        create: (_) {
                                          final bloc = di
                                              .getIt<ConnectionBloc>();
                                          bloc.add(
                                            GetConnectionInfoEvent(customerId),
                                          );
                                          return bloc;
                                        },
                                        child: ConnectionDetailsPage(
                                          dueDate: widget.dueDate,
                                        ),
                                      ),
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                AppTheme.getTertiaryBackgroundColor(context),
                            foregroundColor: AppTheme.getPrimaryTextColor(
                              context,
                            ),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: Text(
                            AppLocalizations.of(
                              context,
                            ).translate('home.connection.detailsButton'),
                            style: TextStyle(
                              fontSize: responsiveFontSizesScreen.buttonSmall(
                                context,
                              ),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Botón de notificaciones - Esquina superior derecha
          Positioned(
            top: 0,
            right: 0,
            child: BlocBuilder<NotificationBloc, NotificationState>(
              builder: (context, state) {
                int unreadCount = 0;

                if (state is NotificationLoaded) {
                  unreadCount = state.unreadCount;
                } else if (state is NewNotificationReceived) {
                  unreadCount = state.unreadCount;
                }

                return IconButton(
                  icon: Badge(
                    label: Text('$unreadCount'),
                    isLabelVisible: unreadCount > 0,
                    child: Icon(
                      Icons.notifications_outlined,
                      color: AppTheme.getPrimaryTextColor(context),
                      size: 24,
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (newContext) => MultiBlocProvider(
                          providers: [
                            BlocProvider.value(
                              value: context.read<NotificationBloc>(),
                            ),
                            BlocProvider.value(value: context.read<AuthBloc>()),
                          ],
                          child: const NotificationsPage(),
                        ),
                      ),
                    );
                  },
                  tooltip: AppLocalizations.of(
                    context,
                  ).translate('notifications.title'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

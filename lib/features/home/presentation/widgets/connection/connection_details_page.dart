import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:uwifiapp/core/presentation/widgets/ad_banner_widget.dart';
import 'package:uwifiapp/core/utils/app_logger.dart';
import 'package:uwifiapp/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:uwifiapp/features/auth/presentation/bloc/auth_state.dart'
    as app_auth;
import 'package:uwifiapp/injection_container.dart' as di;

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/app_localizations.dart';
import '../../../../../core/utils/responsive_font_sizes_screen.dart';
import '../../bloc/connection_bloc.dart';
import '../../bloc/connection_event.dart';
import '../../bloc/connection_state.dart' as connection_state;
import '../../bloc/data_usage_bloc.dart';
import '../../bloc/data_usage_event.dart';
import 'connected_devices_card.dart';
import 'data_usage_bar_chart.dart';
import 'data_usage_donut_chart.dart';
import 'wifi_settings_page.dart';

class ConnectionDetailsPage extends StatefulWidget {
  final String?
  dueDate; // Fecha de vencimiento opcional (formato: "2025-09-23")

  const ConnectionDetailsPage({super.key, this.dueDate});

  @override
  State<ConnectionDetailsPage> createState() => _ConnectionDetailsPageState();
}

class _ConnectionDetailsPageState extends State<ConnectionDetailsPage>
    with SingleTickerProviderStateMixin {
  bool showLast3Months = false;
  DateTime? lastToggleTime;

  // Animation controllers
  late AnimationController _animationController;
  late List<Animation<Offset>> _slideAnimations;
  late List<Animation<double>> _fadeAnimations;

  @override
  void initState() {
    super.initState();
    _setupAnimations();

    // Log del dueDate recibido
    AppLogger.navInfo(
      'ConnectionDetailsPage iniciado con dueDate: ${widget.dueDate}',
    );

    final authState = context.read<AuthBloc>().state;
    if (authState is app_auth.AuthAuthenticated) {
      final user = authState.user;

      // Check if the user has customerAfiliateId
      if (user.customerAfiliateId != null) {
        AppLogger.navInfo(
          'Loading information for customerAfiliateId: ${user.customerAfiliateId}',
        );

        // Load connection information first
        context.read<ConnectionBloc>().add(
          GetConnectionInfoEvent(user.customerAfiliateId!),
        );

        // ✅ NUEVO: Cargar datos de uso sin serialNumber inicialmente
        // El serialNumber se obtendrá cuando ConnectionBloc cargue los datos
        context.read<DataUsageBloc>().add(
          GetDataUsageEvent(customerId: user.customerAfiliateId.toString()),
        );
      } else {
        AppLogger.navError(
          'Error: User does not have an assigned customerAfiliateId',
        );
      }
    }
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // Crear animaciones escalonadas para cada componente
    const initialDelay = 0.1; // 100ms delay inicial
    _slideAnimations = List.generate(3, (index) {
      final start = initialDelay + (index * 0.13);
      final end = start + 0.33;
      return Tween<Offset>(
        begin: const Offset(0, 0.3), // Desde abajo
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(start, end, curve: Curves.easeOutCubic),
        ),
      );
    });

    _fadeAnimations = List.generate(3, (index) {
      final start = initialDelay + (index * 0.13);
      final end = start + 0.33;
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

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ConnectionBloc, connection_state.ConnectionState>(
      listener: (context, state) {
        // ✅ NUEVO: Cuando se cargue la información de conexión con serialNumber,
        // recargar los datos de uso con fallback
        if (state is connection_state.ConnectionLoaded &&
            state.gatewayInfo.serialNumber != null) {
          final authState = context.read<AuthBloc>().state;
          if (authState is app_auth.AuthAuthenticated &&
              authState.user.customerAfiliateId != null) {
            AppLogger.navInfo(
              '🔄 ConnectionLoaded: Recargando datos de uso con serialNumber: ${state.gatewayInfo.serialNumber}',
            );
            context.read<DataUsageBloc>().add(
              GetDataUsageEvent(
                customerId: authState.user.customerAfiliateId.toString(),
                serialNumber: state.gatewayInfo.serialNumber,
              ),
            );
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context).translate('connectionDetails.title'),
            style: TextStyle(
              fontSize: responsiveFontSizesScreen.headingSmall(context),
              fontWeight: FontWeight.w600,
            ),
          ),
          centerTitle: true,
          backgroundColor: AppTheme.getSecondaryBackgroundColor(context),
          foregroundColor: AppTheme.getPrimaryTextColor(context),
          elevation: 0,
        ),
        body: Container(
          color: AppTheme.getBackgroundColor(context),
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(
              top: 16.0,
              bottom: 76.0, // Espacio para el banner (60px) + padding
            ),
            child: Column(
              children: [
                // Header with image, status, name and Settings button - Animated
                FadeTransition(
                  opacity: _fadeAnimations[0],
                  child: SlideTransition(
                    position: _slideAnimations[0],
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.getCardColor(context),
                        gradient: AppTheme.getCardGradient(
                          context,
                        ), // Gradiente para modo oscuro
                        borderRadius: BorderRadius.circular(30),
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
                      child: Row(
                        children: [
                          // Gateway image container
                          Container(
                            width: 90,
                            height: 120,
                            decoration: BoxDecoration(
                              color: AppTheme.getCardColor(context),
                              borderRadius: BorderRadius.circular(60),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(60),
                              child: Image.asset(
                                'assets/images/homeimage/realGateway.png',
                                fit: BoxFit.cover,
                                width: 90,
                                height: 120,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Right side content
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                BlocBuilder<
                                  ConnectionBloc,
                                  connection_state.ConnectionState
                                >(
                                  builder: (context, state) {
                                    // Determine connection status and WiFi name
                                    String connectionStatus =
                                        AppLocalizations.of(
                                          context,
                                        ).translate('home.connection.loading');
                                    String wifiName = AppLocalizations.of(
                                      context,
                                    ).translate('home.connection.searching');
                                    Color statusColor =
                                        AppTheme.getSecondaryTextColor(context);

                                    if (state
                                        is connection_state.ConnectionLoaded) {
                                      // Use translated status if it matches known values
                                      final rawStatus =
                                          state.gatewayInfo.connectionStatus;
                                      connectionStatus =
                                          rawStatus == 'Connected'
                                          ? AppLocalizations.of(
                                              context,
                                            ).translate(
                                              'home.connection.connected',
                                            )
                                          : AppLocalizations.of(
                                              context,
                                            ).translate(
                                              'home.connection.disconnected',
                                            );
                                      wifiName = state.gatewayInfo.wifiName;
                                      statusColor = rawStatus == 'Connected'
                                          ? AppTheme.getSuccessColor(context)
                                          : AppTheme.getErrorColor(context);
                                    } else if (state
                                            is connection_state.ConnectionLoading &&
                                        state.previousInfo != null) {
                                      final rawStatus =
                                          state.previousInfo!.connectionStatus;
                                      connectionStatus =
                                          rawStatus == 'Connected'
                                          ? AppLocalizations.of(
                                              context,
                                            ).translate(
                                              'home.connection.connected',
                                            )
                                          : AppLocalizations.of(
                                              context,
                                            ).translate(
                                              'home.connection.disconnected',
                                            );
                                      wifiName = state.previousInfo!.wifiName;
                                      statusColor = rawStatus == 'Connected'
                                          ? AppTheme.getSuccessColor(context)
                                          : AppTheme.getErrorColor(context);
                                    } else if (state
                                        is connection_state.ConnectionError) {
                                      connectionStatus = AppLocalizations.of(
                                        context,
                                      ).translate('home.connection.error');
                                      wifiName = AppLocalizations.of(context)
                                          .translate(
                                            'home.connection.noConnection',
                                          );
                                      statusColor = AppTheme.getErrorColor(
                                        context,
                                      );
                                    }
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          connectionStatus,
                                          style: TextStyle(
                                            color: statusColor,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          wifiName,
                                          style: TextStyle(
                                            fontSize: 20,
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
                                const SizedBox(height: 8),
                                // Settings button - Solo para usuarios NO afiliados
                                BlocBuilder<AuthBloc, app_auth.AuthState>(
                                  builder: (context, authState) {
                                    // Verificar si el usuario es afiliado
                                    final user =
                                        authState is app_auth.AuthAuthenticated
                                        ? authState.user
                                        : null;
                                    final isAffiliate =
                                        user?.isAffiliate ?? false;

                                    // Si es afiliado, no mostrar el botón
                                    if (isAffiliate) {
                                      return const SizedBox.shrink();
                                    }

                                    // Si NO es afiliado, mostrar el botón
                                    return ElevatedButton(
                                      onPressed: () {
                                        // Get the customer ID from the authentication state
                                        final authState = context
                                            .read<AuthBloc>()
                                            .state;
                                        if (authState
                                                is app_auth.AuthAuthenticated &&
                                            authState.user.customerAfiliateId !=
                                                null) {
                                          final customerAfiliateId = authState
                                              .user
                                              .customerAfiliateId!;
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  BlocProvider<ConnectionBloc>(
                                                    create: (_) {
                                                      final bloc = di
                                                          .getIt<
                                                            ConnectionBloc
                                                          >();
                                                      bloc.add(
                                                        GetConnectionInfoEvent(
                                                          customerAfiliateId,
                                                        ),
                                                      );
                                                      return bloc;
                                                    },
                                                    child:
                                                        const WifiSettingsPage(),
                                                  ),
                                            ),
                                          );
                                        }
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            AppTheme.getTertiaryBackgroundColor(
                                              context,
                                            ),
                                        foregroundColor:
                                            AppTheme.getPrimaryTextColor(
                                              context,
                                            ),
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        AppLocalizations.of(context).translate(
                                          'connectionDetails.settings',
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Card de Data Usage - Animated
                FadeTransition(
                  opacity: _fadeAnimations[1],
                  child: SlideTransition(
                    position: _slideAnimations[1],
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.getCardColor(context),
                        gradient: AppTheme.getCardGradient(
                          context,
                        ), // Gradiente para modo oscuro
                        borderRadius: BorderRadius.circular(30),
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('connectionDetails.dataUsage'),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: responsiveFontSizesScreen
                                      .headingSmall(context),
                                  color: AppTheme.getPrimaryTextColor(context),
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                icon: Icon(
                                  Icons.refresh,
                                  size: 16,
                                  color: AppTheme.getPrimaryTextColor(context),
                                ),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () {
                                  // Recargar los datos de uso forzando actualización
                                  final authState = context
                                      .read<AuthBloc>()
                                      .state;
                                  if (authState is app_auth.AuthAuthenticated &&
                                      authState.user.customerAfiliateId !=
                                          null) {
                                    context.read<DataUsageBloc>().add(
                                      ForceRefreshDataUsageEvent(
                                        customerId: authState
                                            .user
                                            .customerAfiliateId
                                            .toString(),
                                      ),
                                    );
                                  }
                                },
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                icon: Icon(
                                  Icons.info_outline,
                                  size: 16,
                                  color: AppTheme.getPrimaryTextColor(context),
                                ),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () {
                                  // Obtener el mensaje según si tenemos fecha de vencimiento
                                  String message;

                                  if (widget.dueDate != null) {
                                    try {
                                      // Obtener la fecha de vencimiento
                                      final dueDate = DateTime.parse(
                                        widget.dueDate!,
                                      );

                                      // Obtener el idioma actual
                                      final locale = Localizations.localeOf(
                                        context,
                                      );

                                      // Formatear según el idioma
                                      String formattedDate;
                                      if (locale.languageCode == 'es') {
                                        // Español: "23 de septiembre"
                                        formattedDate = DateFormat(
                                          'd \'de\' MMMM',
                                          'es',
                                        ).format(dueDate);
                                      } else {
                                        // Inglés: "September 23"
                                        formattedDate = DateFormat(
                                          'MMMM d',
                                          'en',
                                        ).format(dueDate);
                                      }

                                      // Usar el mensaje con la fecha formateada
                                      message = AppLocalizations.of(context)
                                          .translate(
                                            'connectionDetails.usageTrackedMessage',
                                          )
                                          .replaceAll('{date}', formattedDate);
                                    } catch (e) {
                                      // Si hay error al parsear, usar mensaje por defecto
                                      message = AppLocalizations.of(context)
                                          .translate(
                                            'connectionDetails.usageTrackedMessageDefault',
                                          );
                                    }
                                  } else {
                                    // Si no hay información de facturación, usar mensaje por defecto
                                    message = AppLocalizations.of(context)
                                        .translate(
                                          'connectionDetails.usageTrackedMessageDefault',
                                        );
                                  }

                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      backgroundColor: AppTheme.getCardColor(
                                        context,
                                      ),
                                      title: Text(
                                        AppLocalizations.of(context).translate(
                                          'connectionDetails.usageTrackedTitle',
                                        ),
                                        style: TextStyle(
                                          color: AppTheme.getPrimaryTextColor(
                                            context,
                                          ),
                                        ),
                                      ),
                                      content: Text(
                                        message,
                                        style: TextStyle(
                                          color: AppTheme.getSecondaryTextColor(
                                            context,
                                          ),
                                        ),
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.of(context).pop(),
                                          child: Text(
                                            AppLocalizations.of(
                                              context,
                                            ).translate('connectionDetails.ok'),
                                            style: TextStyle(
                                              color: AppTheme.getPrimaryColor(
                                                context,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    // Si ya está seleccionado, no hacemos nada
                                    if (!showLast3Months) return;

                                    // Añadir debounce para evitar múltiples actualizaciones rápidas
                                    final now = DateTime.now();
                                    if (lastToggleTime == null ||
                                        now
                                                .difference(lastToggleTime!)
                                                .inMilliseconds >
                                            500) {
                                      setState(() {
                                        showLast3Months = false;
                                        lastToggleTime = now;
                                      });
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6,
                                    ),
                                    backgroundColor: !showLast3Months
                                        ? AppTheme.getPrimaryColor(context)
                                        : AppTheme.getSecondaryBackgroundColor(
                                            context,
                                          ),
                                    foregroundColor: !showLast3Months
                                        ? AppTheme.getInfoColor(context)
                                        : AppTheme.getPrimaryTextColor(context),
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: Text(
                                    AppLocalizations.of(
                                      context,
                                    ).translate('connectionDetails.thisMonth'),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    // Si ya está seleccionado, no hacemos nada
                                    if (showLast3Months) return;

                                    // Añadir debounce para evitar múltiples actualizaciones rápidas
                                    final now = DateTime.now();
                                    if (lastToggleTime == null ||
                                        now
                                                .difference(lastToggleTime!)
                                                .inMilliseconds >
                                            500) {
                                      setState(() {
                                        showLast3Months = true;
                                        lastToggleTime = now;
                                      });
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6,
                                    ),
                                    backgroundColor: showLast3Months
                                        ? AppTheme.getPrimaryColor(context)
                                        : AppTheme.getSecondaryBackgroundColor(
                                            context,
                                          ),
                                    foregroundColor: showLast3Months
                                        ? AppTheme.getInfoColor(context)
                                        : AppTheme.getPrimaryTextColor(context),
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: Text(
                                    AppLocalizations.of(context).translate(
                                      'connectionDetails.last3Months',
                                    ),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          showLast3Months
                              ? BlocBuilder<AuthBloc, app_auth.AuthState>(
                                  builder: (context, state) {
                                    if (state is app_auth.AuthAuthenticated &&
                                        state.user.customerAfiliateId != null) {
                                      // Usar el TrafficBloc global que ya está disponible
                                      return DataUsageBarChart(
                                        customerId: state
                                            .user
                                            .customerAfiliateId
                                            .toString(),
                                      );
                                    }
                                    return Center(
                                      child: Text(
                                        AppLocalizations.of(context).translate(
                                          'connectionDetails.couldNotGetcustomerAfiliateId',
                                        ),
                                      ),
                                    );
                                  },
                                )
                              : const DataUsageDonutChart(),
                        ],
                      ),
                    ),
                  ),
                ),
                // Card de dispositivos conectados - Animated
                FadeTransition(
                  opacity: _fadeAnimations[2],
                  child: SlideTransition(
                    position: _slideAnimations[2],
                    child: const ConnectedDevicesCard(),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        bottomNavigationBar: const SafeArea(child: AdBannerWidget()),
      ), // Cierre del BlocListener
    );
  }
}

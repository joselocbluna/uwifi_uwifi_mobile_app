import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:uwifiapp/core/utils/app_logger.dart';
import 'package:uwifiapp/features/home/domain/entities/active_service.dart';
import 'package:uwifiapp/features/home/presentation/bloc/transaction_bloc.dart';
import 'package:uwifiapp/features/profile/presentation/widgets/myuwifiplan/plan_checkout_page.dart';
import 'package:uwifiapp/injection_container.dart' as di;

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/app_localizations.dart';
import '../../../../../core/utils/responsive_font_sizes_screen.dart';
import '../../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../../auth/presentation/bloc/auth_state.dart' as app_auth;
import '../../../presentation/bloc/billing_bloc.dart';
import '../../../presentation/bloc/billing_event.dart';
import '../../../presentation/bloc/billing_state.dart';
import '../../../presentation/bloc/service_bloc.dart';
import '../../../presentation/bloc/service_event.dart';
import '../../../presentation/bloc/service_state.dart';
import 'plan_details_page.dart';

class SubscriptionCard extends StatefulWidget {
  const SubscriptionCard({super.key});

  @override
  State<SubscriptionCard> createState() => _SubscriptionCardState();
}

class _SubscriptionCardState extends State<SubscriptionCard>
    with SingleTickerProviderStateMixin {
  bool _isFirstLoad = true;
  late AnimationController _animationController;
  late List<Animation<Offset>> _slideAnimations;
  late List<Animation<double>> _fadeAnimations;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    // Intentar cargar datos después de que el widget se haya construido
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadBillingPeriod();
      _loadCustomerActiveServices();
    });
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

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _loadBillingPeriod() {
    final authState = context.read<AuthBloc>().state;
    if (authState is app_auth.AuthAuthenticated) {
      final user = authState.user;

      // Verificar si el usuario tiene customerAfiliateId
      if (user.customerAfiliateId != null) {
        AppLogger.navInfo(
          'Cargando período de facturación para customerAfiliateId: ${user.customerAfiliateId}',
        );
        context.read<BillingBloc>().add(
              GetBillingPeriodEvent(
                  customerId: user.customerAfiliateId.toString()),
            );
      } else {
        AppLogger.navInfo(
          'Error: El usuario no tiene customerAfiliateId asignado',
        );
        // Intentar nuevamente después de un breve retraso
        if (_isFirstLoad) {
          _isFirstLoad = false;
          _scheduleRetry();
        }
      }
    } else {
      // Si no está autenticado todavía, programar un reintento
      if (_isFirstLoad) {
        _isFirstLoad = false;
        _scheduleRetry();
      }
    }
  }

  void _loadCustomerActiveServices() {
    final authState = context.read<AuthBloc>().state;
    if (authState is app_auth.AuthAuthenticated) {
      final user = authState.user;

      // Verificar si el usuario tiene customerAfiliateId
      if (user.customerAfiliateId != null) {
        AppLogger.navInfo(
          'Cargando servicios activos para customerAfiliateId: ${user.customerAfiliateId}',
        );
        context.read<ServiceBloc>().add(
              GetCustomerActiveServicesEvent(
                customerId: user.customerAfiliateId.toString(),
              ),
            );
      } else {
        AppLogger.navInfo(
          'Error: El usuario no tiene customerAfiliateId asignado',
        );
        // El reintento se maneja en _scheduleRetry()
      }
    }
  }

  void _scheduleRetry() {
    // Esperar 2 segundos y volver a intentar cargar los datos
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        AppLogger.navInfo('Reintentando cargar datos...');
        _loadBillingPeriod();
        _loadCustomerActiveServices();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Escuchar cambios en el estado de autenticación
    return BlocListener<AuthBloc, app_auth.AuthState>(
      listener: (context, state) {
        if (state is app_auth.AuthAuthenticated &&
            state.user.customerAfiliateId != null) {
          // Si el usuario se autentica después de que el widget ya está construido
          _loadBillingPeriod();
          _loadCustomerActiveServices();
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.getCardColor(context),
          gradient: AppTheme.getCardGradient(
            context,
          ), // Gradiente para modo oscuro
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppTheme.getBorderColor(context), width: 2),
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
            // Encabezado con icono y texto - Animated
            FadeTransition(
              opacity: _fadeAnimations[0],
              child: SlideTransition(
                position: _slideAnimations[0],
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppTheme.getSuccessColor(context),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          'assets/images/homeimage/launcher.png',
                          fit: BoxFit.cover,
                          width: 40,
                          height: 40,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: BlocBuilder<ServiceBloc, ServiceState>(
                        builder: (context, state) {
                          if (state is ServiceLoading) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppLocalizations.of(context).translate(
                                    'home.subscription.loadingService',
                                  ),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize:
                                        responsiveFontSizesScreen.bodySmall(
                                      context,
                                    ),
                                    color:
                                        AppTheme.getPrimaryTextColor(context),
                                  ),
                                ),
                                Text(
                                  AppLocalizations.of(
                                    context,
                                  ).translate('home.subscription.pleaseWait'),
                                  style: TextStyle(
                                    color: AppTheme.getSecondaryTextColor(
                                      context,
                                    ),
                                    fontSize:
                                        responsiveFontSizesScreen.bodySmall(
                                      context,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          } else if (state is ServiceLoaded &&
                              state.services.isNotEmpty) {
                            final service = state.services.first;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  service.name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize:
                                        responsiveFontSizesScreen.bodySmall(
                                      context,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  service.description,
                                  style: TextStyle(
                                    color:
                                        AppTheme.getPrimaryTextColor(context),
                                    fontSize:
                                        responsiveFontSizesScreen.bodySmall(
                                      context,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          } else if (state is ServiceError) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppLocalizations.of(
                                    context,
                                  ).translate('home.subscription.error'),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize:
                                        responsiveFontSizesScreen.bodySmall(
                                      context,
                                    ),
                                  ),
                                ),
                                Text(
                                  state.message,
                                  style: TextStyle(
                                    color: AppTheme.getErrorColor(context),
                                    fontSize:
                                        responsiveFontSizesScreen.bodySmall(
                                      context,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          } else {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppLocalizations.of(context).translate(
                                    'home.subscription.defaultService',
                                  ),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize:
                                        responsiveFontSizesScreen.bodySmall(
                                      context,
                                    ),
                                    color:
                                        AppTheme.getPrimaryTextColor(context),
                                  ),
                                ),
                                Text(
                                  AppLocalizations.of(context).translate(
                                    'home.subscription.recurringCharge',
                                  ),
                                  style: TextStyle(
                                    color: AppTheme.getSecondaryTextColor(
                                      context,
                                    ),
                                    fontSize:
                                        responsiveFontSizesScreen.bodySmall(
                                      context,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    BlocBuilder<ServiceBloc, ServiceState>(
                      builder: (context, state) {
                        if (state is ServiceLoading) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('home.subscription.loading'),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: responsiveFontSizesScreen
                                      .messageSmall(context),
                                ),
                              ),
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('home.subscription.pleaseWait'),
                                style: TextStyle(
                                  color: AppTheme.getSecondaryTextColor(
                                    context,
                                  ),
                                  fontSize: responsiveFontSizesScreen
                                      .messageSmall(context),
                                ),
                              ),
                            ],
                          );
                        } else if (state is ServiceLoaded &&
                            state.services.isNotEmpty) {
                          final service = state.services.first;
                          final isActive = service.isActive;

                          return Container(
                            constraints: const BoxConstraints(
                              minWidth: 90,
                              maxWidth: 115,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? AppTheme.getPrimaryColor(
                                      context,
                                    ).withAlpha(25)
                                  : AppTheme.getBackgroundRedColor(context),
                              borderRadius: BorderRadius.circular(25),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment
                                  .center, // Centrar el contenido
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: isActive
                                        ? AppTheme.getSuccessColor(context)
                                        : AppTheme.getErrorColor(context),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  isActive
                                      ? AppLocalizations.of(
                                          context,
                                        ).translate('home.subscription.active')
                                      : AppLocalizations.of(
                                          context,
                                        ).translate('myUwifiPlan.expired'),
                                  style: TextStyle(
                                    color: isActive
                                        ? AppTheme.getPrimaryColor(context)
                                        : AppTheme.getErrorColor(context),
                                    fontSize: responsiveFontSizesScreen
                                        .bodySmall(context),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          );
                        } else if (state is ServiceError) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('home.subscription.error'),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: responsiveFontSizesScreen.bodySmall(
                                    context,
                                  ),
                                ),
                              ),
                              Text(
                                state.message,
                                style: TextStyle(
                                  color: AppTheme.getErrorColor(context),
                                  fontSize: responsiveFontSizesScreen.bodySmall(
                                    context,
                                  ),
                                ),
                              ),
                            ],
                          );
                        } else {
                          // Estado inicial o sin servicios
                          return Container(
                            // Quitamos el ancho fijo para evitar overflow
                            constraints: const BoxConstraints(minWidth: 90),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.getBackgroundRedColor(context),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize
                                  .min, // Para que se ajuste al contenido
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: AppTheme.getErrorColor(context),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  AppLocalizations.of(
                                    context,
                                  ).translate('home.subscription.inactive'),
                                  style: TextStyle(
                                    color: AppTheme.getSecondaryTextColor(
                                      context,
                                    ),
                                    fontSize: responsiveFontSizesScreen
                                        .bodySmall(context),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Fecha de vencimiento y monto - Animated
            FadeTransition(
              opacity: _fadeAnimations[1],
              child: SlideTransition(
                position: _slideAnimations[1],
                child: SizedBox(
                  width: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Información de fecha
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_month,
                              size: 16,
                              color: AppTheme.getDetailsGreyColor(context),
                            ),
                            const SizedBox(width: 8),
                            BlocBuilder<BillingBloc, BillingState>(
                              builder: (context, state) {
                                if (state is BillingLoaded) {
                                  // Formatear la fecha para mostrarla en formato MMM dd
                                  final dueDate = state.billingPeriod.dueDate;
                                  final formattedDate = _formatDate(dueDate);
                                  return Text(
                                    '${AppLocalizations.of(context).translate('home.subscription.dueDate')}: $formattedDate',
                                    style: TextStyle(
                                      color: AppTheme.getSecondaryTextColor(
                                        context,
                                      ),
                                      fontSize: responsiveFontSizesScreen
                                          .bodySmall(context),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  );
                                } else {
                                  return Text(
                                    '${AppLocalizations.of(context).translate('home.subscription.dueDate')}: ${AppLocalizations.of(context).translate('home.subscription.loading')}',
                                    style: TextStyle(
                                      color: AppTheme.getSecondaryTextColor(
                                        context,
                                      ),
                                      fontSize: responsiveFontSizesScreen
                                          .bodyMedium(context),
                                    ),
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        // Monto a pagar
                        Row(
                          children: [
                            Icon(
                              Icons.monetization_on_outlined,
                              size: 16,
                              color: AppTheme.getDetailsGreyColor(context),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: BlocBuilder<BillingBloc, BillingState>(
                                builder: (context, state) {
                                  String amountText =
                                      '${AppLocalizations.of(context).translate('home.subscription.amountDue')}: --';

                                  if (state is BillingLoaded &&
                                      state.balance != null) {
                                    // Formatear el balance como moneda
                                    final formatter = NumberFormat.currency(
                                      symbol: '\$',
                                    );
                                    amountText =
                                        '${AppLocalizations.of(context).translate('home.subscription.amountDue')}: ${formatter.format(state.balance)}';
                                  }

                                  return Text(
                                    amountText,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: AppTheme.getSecondaryTextColor(
                                        context,
                                      ),
                                      fontSize: responsiveFontSizesScreen
                                          .bodySmall(context),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Mensaje de advertencia si el servicio está expirado
            BlocBuilder<ServiceBloc, ServiceState>(
              builder: (context, serviceState) {
                if (serviceState is ServiceLoaded &&
                    serviceState.services.isNotEmpty) {
                  final service = serviceState.services.first;

                  // Solo mostrar si está expirado
                  if (service.isExpired) {
                    return BlocBuilder<BillingBloc, BillingState>(
                      builder: (context, billingState) {
                        // Obtener el monto adeudado
                        String amount = '--';
                        if (billingState is BillingLoaded &&
                            billingState.balance != null) {
                          final formatter = NumberFormat.currency(symbol: '\$');
                          amount = formatter.format(billingState.balance);
                        }

                        return Column(
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppTheme.getBackgroundRedColor(context),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppTheme.getBorderRedColor(context),
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.warning_rounded,
                                    color: AppTheme.getRedColor(context),
                                    size: 24,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          AppLocalizations.of(
                                            context,
                                          ).translate(
                                            'myUwifiPlan.expiredWarningTitle',
                                          ),
                                          style: TextStyle(
                                            color: AppTheme.getRedColor(
                                              context,
                                            ),
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          AppLocalizations.of(context)
                                              .translate(
                                                'myUwifiPlan.expiredWarningMessage',
                                              )
                                              .replaceAll('{amount}', amount),
                                          style: TextStyle(
                                            color: AppTheme.getRedColor(
                                              context,
                                            ),
                                            fontSize: 13,
                                            height: 1.3,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                        );
                      },
                    );
                  }
                }
                return const SizedBox.shrink();
              },
            ),

            // Botones de acción - Animated
            // Solo mostrar para usuarios NO afiliados
            BlocBuilder<AuthBloc, app_auth.AuthState>(
              builder: (context, authState) {
                // Verificar si el usuario es afiliado
                final user = authState is app_auth.AuthAuthenticated
                    ? authState.user
                    : null;
                final isAffiliate = user?.isAffiliate ?? false;

                // Si es afiliado, no mostrar los botones
                if (isAffiliate) {
                  return const SizedBox.shrink();
                }

                // Si NO es afiliado, mostrar los botones normalmente
                return FadeTransition(
                  opacity: _fadeAnimations[2],
                  child: SlideTransition(
                    position: _slideAnimations[2],
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Row(
                        children: [
                          // Botón de detalles del plan
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => MultiBlocProvider(
                                      providers: [
                                        BlocProvider<BillingBloc>(
                                          create: (_) =>
                                              di.getIt<BillingBloc>(),
                                        ),
                                        BlocProvider<ServiceBloc>(
                                          create: (_) =>
                                              di.getIt<ServiceBloc>(),
                                        ),
                                        BlocProvider<TransactionBloc>(
                                          create: (_) =>
                                              di.getIt<TransactionBloc>(),
                                        ),
                                      ],
                                      child: const PlanDetailsPage(),
                                    ),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    AppTheme.getBackgroundSecondaryColor(
                                  context,
                                ),
                                elevation: 5,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              child: Text(
                                AppLocalizations.of(context).translate(
                                  'home.subscription.planDetailsButton',
                                ),
                                style: TextStyle(
                                  fontSize: responsiveFontSizesScreen
                                      .buttonMedium(context),
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.getPrimaryTextColor(context),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 8),

                          // Botón de pago
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                // Obtener el valor del servicio actual
                                List<ActiveService> activeServices =
                                    []; // Valor por defecto
                                final serviceState =
                                    context.read<ServiceBloc>().state;
                                if (serviceState is ServiceLoaded &&
                                    serviceState.services.isNotEmpty) {
                                  activeServices = serviceState.services;
                                }

                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => PlanPayNowPage(
                                      services: activeServices,
                                    ),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    AppTheme.getBackgroundPrimaryColor(context),
                                elevation: 5,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                side: BorderSide(
                                  color: AppTheme.getPrimaryColor(context),
                                  width: 2,
                                ),
                              ),
                              child: Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('home.subscription.payNowButton'),
                                style: TextStyle(
                                  fontSize: responsiveFontSizesScreen
                                      .buttonMedium(context),
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.getPrimaryTextButtonColor(
                                    context,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // Método para formatear la fecha en formato MMM dd
  String _formatDate(String dateString) {
    try {
      // Intentar parsear la fecha en formato ISO
      final date = DateTime.parse(dateString);
      final formatter = DateFormat('MMM dd');
      return formatter.format(date);
    } catch (e) {
      // Si hay un error al parsear, devolver la fecha original
      return dateString;
    }
  }
}

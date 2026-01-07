import 'package:animated_toggle_switch/animated_toggle_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// ignore: depend_on_referenced_packages
import 'package:intl/intl.dart';
import 'package:uwifiapp/core/presentation/widgets/ad_banner_widget.dart';
import 'package:uwifiapp/core/presentation/widgets/loading_view.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/app_localizations.dart';
import '../../../../../core/utils/app_logger.dart';
import '../../../../../core/utils/responsive_font_sizes_screen.dart';
import '../../../../../injection_container.dart' as di;
import '../../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../../auth/presentation/bloc/auth_state.dart';
import '../../../../customer/presentation/bloc/customer_referral_bloc.dart';
import '../../../../profile/presentation/bloc/wallet_bloc.dart';
import '../../../../profile/presentation/bloc/wallet_event.dart';
import '../../../../profile/presentation/bloc/wallet_state.dart';
import '../../../domain/entities/transaction.dart';
import '../../bloc/billing_bloc.dart';
import '../../bloc/billing_event.dart';
import '../../bloc/billing_state.dart';
import '../../bloc/service_bloc.dart';
import '../../bloc/service_event.dart';
import '../../bloc/service_state.dart';
import '../../bloc/transaction_bloc.dart';
import '../../bloc/transaction_event.dart';
import '../../bloc/transaction_state.dart';
import '../../pages/invoice_pdf_viewer_page.dart';
import 'referral_widgets.dart';

class PlanDetailsPage extends StatefulWidget {
  const PlanDetailsPage({super.key});

  @override
  State<PlanDetailsPage> createState() => _PlanDetailsPageState();
}

class _PlanDetailsPageState extends State<PlanDetailsPage>
    with SingleTickerProviderStateMixin {
  // Estado para controlar el orden de las transacciones
  bool _newestFirst = true;

  // Variable para controlar la expansión de la sección de usuarios
  bool _isUserGroupExpanded = false;

  // Variable para controlar la expansión de la sección de referrals
  bool _isReferralsExpanded = false;

  // Animation controllers
  late AnimationController _animationController;
  late List<Animation<Offset>> _slideAnimations;
  late List<Animation<double>> _fadeAnimations;

  @override
  void initState() {
    super.initState();
    _setupAnimations();

    // Cargar datos después de que el widget se haya construido
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadTransactionHistory();
      _loadAffiliatedUsers();
      _loadBillingPeriod();
      _loadCustomerActiveServices();
    });
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // Crear animaciones escalonadas para cada componente
    const initialDelay = 0.1; // 100ms delay inicial
    _slideAnimations = List.generate(4, (index) {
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

    _fadeAnimations = List.generate(4, (index) {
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

  void _loadTransactionHistory() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      final user = authState.user;

      // Verificar si el usuario tiene customerId
      if (user.customerId != null) {
        AppLogger.navInfo(
          'Cargando historial de transacciones para customerId: ${user.customerId}',
        );
        context.read<TransactionBloc>().add(
          GetTransactionHistoryEvent(user.customerId.toString()),
        );
      } else {
        AppLogger.navError('Error: El usuario no tiene customerId asignado');
      }
    }
  }

  void _loadBillingPeriod() {
    try {
      final authState = context.read<AuthBloc>().state;
      if (authState is AuthAuthenticated) {
        final user = authState.user;

        // Verificar si el usuario tiene customerId
        if (user.customerId != null) {
          AppLogger.navInfo(
            'Cargando período de facturación para customerId: ${user.customerId}',
          );

          // Intentar acceder a BillingBloc
          context.read<BillingBloc>().add(
            GetBillingPeriodEvent(customerId: user.customerId.toString()),
          );
        } else {
          AppLogger.navError('Error: El usuario no tiene customerId asignado');
        }
      }
    } catch (e) {
      AppLogger.navError('Error al cargar período de facturación: $e');
    }
  }

  void _loadCustomerActiveServices() {
    try {
      final authState = context.read<AuthBloc>().state;
      if (authState is AuthAuthenticated) {
        final user = authState.user;

        // Verificar si el usuario tiene customerId
        if (user.customerId != null) {
          AppLogger.navInfo(
            'Cargando servicios activos para customerId: ${user.customerId}',
          );

          // Intentar acceder a ServiceBloc
          context.read<ServiceBloc>().add(
            GetCustomerActiveServicesEvent(
              customerId: user.customerId.toString(),
            ),
          );
        } else {
          AppLogger.navError('Error: El usuario no tiene customerId asignado');
        }
      }
    } catch (e) {
      AppLogger.navError('Error al cargar servicios activos: $e');
    }
  }

  void _loadAffiliatedUsers() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      final user = authState.user;

      // Verificar si el usuario tiene customerId
      if (user.customerId != null) {
        AppLogger.navInfo(
          'Cargando usuarios afiliados para customerId: ${user.customerId}',
        );
        context.read<WalletBloc>().add(
          GetAffiliatedUsersEvent(customerId: user.customerId.toString()),
        );
      } else {
        AppLogger.navError('Error: El usuario no tiene customerId asignado');
      }
    }
  }

  // Método para mostrar las opciones de ordenamiento
  // El método _showSortOptions ha sido eliminado ya que ahora usamos el AnimatedToggleSwitch

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: AppBar(
        backgroundColor: AppTheme.getSecondaryBackgroundColor(context),
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: AppTheme.getPrimaryTextColor(context),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          AppLocalizations.of(context).translate('planDetails.title'),
          style: TextStyle(
            color: AppTheme.getPrimaryTextColor(context),
            fontWeight: FontWeight.bold,
            fontSize: responsiveFontSizesScreen.headingMedium(context),
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: 96, // Espacio para el banner (60px) + padding
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tarjeta de plan activo - Animated
            FadeTransition(
              opacity: _fadeAnimations[0],
              child: SlideTransition(
                position: _slideAnimations[0],
                child: Container(
                  padding: const EdgeInsets.all(16),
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
                      Image.asset(
                        'assets/images/homeimage/launcher.png',
                        height: 48,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Builder(
                          builder: (context) {
                            try {
                              return BlocBuilder<ServiceBloc, ServiceState>(
                                builder: (context, serviceState) {
                                  try {
                                    return BlocBuilder<
                                      BillingBloc,
                                      BillingState
                                    >(
                                      builder: (context, billingState) {
                                        // Obtener el nombre y tipo del servicio
                                        String serviceName =
                                            AppLocalizations.of(
                                              context,
                                            ).translate(
                                              'planDetails.serviceName',
                                            );
                                        String serviceType =
                                            AppLocalizations.of(
                                              context,
                                            ).translate(
                                              'planDetails.serviceType',
                                            );

                                        if (serviceState is ServiceLoaded &&
                                            serviceState.services.isNotEmpty) {
                                          final service =
                                              serviceState.services.first;
                                          serviceName = service.name;
                                          serviceType = service.type;
                                        }

                                        // Obtener la fecha de vencimiento
                                        String dueDate =
                                            AppLocalizations.of(
                                              context,
                                            ).translate(
                                              'planDetails.dueDateDefault',
                                            );

                                        if (billingState is BillingLoaded) {
                                          final endDate = billingState
                                              .billingPeriod
                                              .dueDate;
                                          final formattedDate = DateFormat(
                                            'MMM dd',
                                          ).format(DateTime.parse(endDate));
                                          dueDate = AppLocalizations.of(context)
                                              .translate('planDetails.dueDate')
                                              .replaceAll(
                                                '{date}',
                                                formattedDate,
                                              );
                                        }

                                        // Obtener el servicio para verificar status
                                        final service =
                                            (serviceState is ServiceLoaded &&
                                                serviceState
                                                    .services
                                                    .isNotEmpty)
                                            ? serviceState.services.first
                                            : null;

                                        return Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    serviceName,
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 16,
                                                      color:
                                                          AppTheme.getPrimaryTextColor(
                                                            context,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                                // Badge dinámico de status
                                                BlocBuilder<
                                                  ServiceBloc,
                                                  ServiceState
                                                >(
                                                  builder: (context, serviceState) {
                                                    if (serviceState
                                                            is ServiceLoaded &&
                                                        serviceState
                                                            .services
                                                            .isNotEmpty) {
                                                      final service =
                                                          serviceState
                                                              .services
                                                              .first;
                                                      final isActive =
                                                          service.isActive;

                                                      return Container(
                                                        padding:
                                                            const EdgeInsets.symmetric(
                                                              horizontal: 14,
                                                              vertical: 6,
                                                            ),
                                                        decoration: BoxDecoration(
                                                          color: isActive
                                                              ? AppTheme.getSuccessColor(
                                                                  context,
                                                                ).withValues(
                                                                  alpha: 0.18,
                                                                )
                                                              : AppTheme.getRedColor(
                                                                  context,
                                                                ).withValues(
                                                                  alpha: 0.18,
                                                                ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                20,
                                                              ),
                                                        ),
                                                        child: Row(
                                                          mainAxisSize:
                                                              MainAxisSize.min,
                                                          children: [
                                                            Container(
                                                              width: 8,
                                                              height: 8,
                                                              decoration: BoxDecoration(
                                                                color: isActive
                                                                    ? AppTheme.getSuccessColor(
                                                                        context,
                                                                      )
                                                                    : AppTheme.getRedColor(
                                                                        context,
                                                                      ),
                                                                shape: BoxShape
                                                                    .circle,
                                                              ),
                                                            ),
                                                            const SizedBox(
                                                              width: 6,
                                                            ),
                                                            Text(
                                                              isActive
                                                                  ? AppLocalizations.of(
                                                                      context,
                                                                    ).translate(
                                                                      'planDetails.active',
                                                                    )
                                                                  : AppLocalizations.of(
                                                                      context,
                                                                    ).translate(
                                                                      'myUwifiPlan.expired',
                                                                    ),
                                                              style: TextStyle(
                                                                color: isActive
                                                                    ? AppTheme.getSuccessColor(
                                                                        context,
                                                                      )
                                                                    : AppTheme.getRedColor(
                                                                        context,
                                                                      ),
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      );
                                                    }
                                                    // Fallback si no hay servicio cargado
                                                    return const SizedBox.shrink();
                                                  },
                                                ),
                                              ],
                                            ),
                                            Text(
                                              serviceType,
                                              style: TextStyle(
                                                color:
                                                    AppTheme.getSecondaryTextColor(
                                                      context,
                                                    ),
                                                fontSize: 14,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              dueDate,
                                              style: TextStyle(
                                                color:
                                                    AppTheme.getSecondaryTextColor(
                                                      context,
                                                    ),
                                                fontSize: 13,
                                              ),
                                            ),
                                            // Advertencia si está expirado
                                            if (service != null &&
                                                service.isExpired) ...[
                                              const SizedBox(height: 16),
                                              // Obtener el balance para mostrar el monto
                                              BlocBuilder<
                                                BillingBloc,
                                                BillingState
                                              >(
                                                builder: (context, billingState) {
                                                  // Obtener el monto adeudado
                                                  String amount = '--';
                                                  if (billingState
                                                          is BillingLoaded &&
                                                      billingState.balance !=
                                                          null) {
                                                    final formatter =
                                                        NumberFormat.currency(
                                                          symbol: '\$',
                                                        );
                                                    amount = formatter.format(
                                                      billingState.balance,
                                                    );
                                                  }

                                                  return Container(
                                                    padding:
                                                        const EdgeInsets.all(
                                                          12,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color:
                                                          AppTheme.getBackgroundRedColor(
                                                            context,
                                                          ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            12,
                                                          ),
                                                      border: Border.all(
                                                        color:
                                                            AppTheme.getBorderRedColor(
                                                              context,
                                                            ),
                                                        width: 1.5,
                                                      ),
                                                    ),
                                                    child: Row(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Icon(
                                                          Icons.warning_rounded,
                                                          color:
                                                              AppTheme.getRedColor(
                                                                context,
                                                              ),
                                                          size: 24,
                                                        ),
                                                        const SizedBox(
                                                          width: 12,
                                                        ),
                                                        Expanded(
                                                          child: Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              Text(
                                                                AppLocalizations.of(
                                                                  context,
                                                                ).translate(
                                                                  'myUwifiPlan.expiredWarningTitle',
                                                                ),
                                                                style: TextStyle(
                                                                  color:
                                                                      AppTheme.getRedColor(
                                                                        context,
                                                                      ),
                                                                  fontSize: 14,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                ),
                                                              ),
                                                              const SizedBox(
                                                                height: 4,
                                                              ),
                                                              Text(
                                                                AppLocalizations.of(
                                                                      context,
                                                                    )
                                                                    .translate(
                                                                      'myUwifiPlan.expiredWarningMessage',
                                                                    )
                                                                    .replaceAll(
                                                                      '{amount}',
                                                                      amount,
                                                                    ),
                                                                style: TextStyle(
                                                                  color:
                                                                      AppTheme.getRedColor(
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
                                                  );
                                                },
                                              ),
                                            ],
                                          ],
                                        );
                                      },
                                    );
                                  } catch (e) {
                                    AppLogger.navError(
                                      'Error en BillingBloc: $e',
                                    );
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          AppLocalizations.of(
                                            context,
                                          ).translate(
                                            'planDetails.serviceName',
                                          ),
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            color: AppTheme.getPrimaryTextColor(
                                              context,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          AppLocalizations.of(
                                            context,
                                          ).translate(
                                            'planDetails.serviceType',
                                          ),
                                          style: TextStyle(
                                            color:
                                                AppTheme.getSecondaryTextColor(
                                                  context,
                                                ),
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          AppLocalizations.of(
                                            context,
                                          ).translate(
                                            'planDetails.dueDateDefault',
                                          ),
                                          style: TextStyle(
                                            color:
                                                AppTheme.getSecondaryTextColor(
                                                  context,
                                                ),
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    );
                                  }
                                },
                              );
                            } catch (e) {
                              AppLogger.navError('Error en ServiceBloc: $e');
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppLocalizations.of(
                                      context,
                                    ).translate('planDetails.serviceName'),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: AppTheme.getPrimaryTextColor(
                                        context,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    AppLocalizations.of(
                                      context,
                                    ).translate('planDetails.serviceType'),
                                    style: TextStyle(
                                      color: AppTheme.getSecondaryTextColor(
                                        context,
                                      ),
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    AppLocalizations.of(
                                      context,
                                    ).translate('planDetails.dueDateDefault'),
                                    style: TextStyle(
                                      color: AppTheme.getSecondaryTextColor(
                                        context,
                                      ),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            // Transaction History - Animated
            FadeTransition(
              opacity: _fadeAnimations[1],
              child: SlideTransition(
                position: _slideAnimations[1],
                child: Container(
                  padding: const EdgeInsets.all(16),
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
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.list_alt,
                                  color: AppTheme.getSecondaryTextColor(
                                    context,
                                  ),
                                  size: 20,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    AppLocalizations.of(context).translate(
                                      'planDetails.transactionHistory',
                                    ),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: responsiveFontSizesScreen
                                          .bodyLarge(context),
                                      color: AppTheme.getPrimaryTextColor(
                                        context,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Toggle switch animado para ordenar transacciones
                          // Envolvemos el toggle en un Container para darle el tamaño deseado
                          Container(
                            width: 150,
                            decoration: BoxDecoration(
                              color: AppTheme.getSecondaryBackgroundColor(
                                context,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppTheme.getBorderColor(context),
                              ),
                            ),
                            child: AnimatedToggleSwitch<bool>.dual(
                              current: _newestFirst,
                              first: false,
                              second: true,
                              spacing: 10.0,
                              height: 38, // Más alto
                              borderWidth: 1.0,
                              style: ToggleStyle(
                                borderColor: AppTheme.getBorderColor(context),
                                backgroundColor:
                                    AppTheme.getSecondaryBackgroundColor(
                                      context,
                                    ),
                                borderRadius: BorderRadius.circular(
                                  10.0,
                                ), // Bordes más redondeados
                                indicatorBorderRadius: BorderRadius.circular(
                                  8.0,
                                ),
                                indicatorColor: AppTheme.getCardColor(context),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black12,
                                    spreadRadius: 0.5,
                                    blurRadius: 1.5,
                                    offset: Offset(0, 1),
                                  ),
                                ],
                              ),
                              iconBuilder: (value) => Transform(
                                // Invertir el icono para Newest (flecha hacia abajo)
                                transform: value
                                    ? Matrix4.rotationX(
                                        3.14159,
                                      ) // Invertir para Newest
                                    : Matrix4.identity(), // Normal para Oldest
                                alignment: Alignment.center,
                                child: Icon(
                                  Icons.sort,
                                  size: 20, // Icono más grande
                                  color: AppTheme.getSecondaryTextColor(
                                    context,
                                  ),
                                ),
                              ),
                              textBuilder: (value) => value
                                  ? Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8.0,
                                      ),
                                      child: Text(
                                        AppLocalizations.of(
                                          context,
                                        ).translate('planDetails.newest'),
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    )
                                  : Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8.0,
                                      ),
                                      child: Text(
                                        AppLocalizations.of(
                                          context,
                                        ).translate('planDetails.oldest'),
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                              onChanged: (value) {
                                setState(() {
                                  _newestFirst = value;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Lista de transacciones (scroll interno, máximo 5 visibles)
                      BlocBuilder<TransactionBloc, TransactionState>(
                        builder: (context, state) {
                          if (state is TransactionLoading) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 16.0),
                                child: LoadingView(),
                              ),
                            );
                          } else if (state is TransactionLoaded) {
                            final transactions = state.transactions;
                            if (transactions.isEmpty) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16.0,
                                ),
                                child: Center(
                                  child: Text(
                                    AppLocalizations.of(
                                      context,
                                    ).translate('planDetails.noTransactions'),
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: AppTheme.getSecondaryTextColor(
                                        context,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }
                            // Ordenar las transacciones según la preferencia del usuario
                            final sortedTransactions = List<Transaction>.from(
                              transactions,
                            );
                            if (_newestFirst) {
                              sortedTransactions.sort(
                                (a, b) => b.createdAt.compareTo(a.createdAt),
                              );
                            } else {
                              sortedTransactions.sort(
                                (a, b) => a.createdAt.compareTo(b.createdAt),
                              );
                            }

                            return ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxHeight: 320,
                              ), // 5 * aprox 64px
                              child: ListView.builder(
                                shrinkWrap: true,
                                physics: const ClampingScrollPhysics(),
                                itemCount: sortedTransactions.length,
                                itemBuilder: (context, i) =>
                                    _transactionItem(sortedTransactions[i]),
                              ),
                            );
                          } else if (state is TransactionError) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 16.0,
                              ),
                              child: Center(
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.error_outline,
                                      color: AppTheme.getErrorColor(context),
                                      size: 48,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      AppLocalizations.of(context)
                                          .translate('planDetails.error')
                                          .replaceAll(
                                            '{message}',
                                            state.message,
                                          ),
                                      style: TextStyle(
                                        color: AppTheme.getErrorColor(context),
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 8),
                                    ElevatedButton(
                                      onPressed: _loadTransactionHistory,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            AppTheme.getPrimaryColor(context),
                                      ),
                                      child: Text(
                                        AppLocalizations.of(
                                          context,
                                        ).translate('planDetails.retry'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          } else {
                            return const SizedBox.shrink();
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            // My user group - Animated
            FadeTransition(
              opacity: _fadeAnimations[2],
              child: SlideTransition(
                position: _slideAnimations[2],
                child: Container(
                  margin: const EdgeInsets.only(top: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.getCardColor(context),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.getBoxShadowColor(context),
                        blurRadius: 100,
                        offset: const Offset(0, 20),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _isUserGroupExpanded = !_isUserGroupExpanded;
                          });
                        },
                        child: Row(
                          children: [
                            Icon(
                              Icons.people,
                              size: 20,
                              color: AppTheme.getPrimaryTextColor(context),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              AppLocalizations.of(
                                context,
                              ).translate('planDetails.myUserGroup'),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: AppTheme.getPrimaryTextColor(context),
                              ),
                            ),
                            const Spacer(),
                            Icon(
                              _isUserGroupExpanded
                                  ? Icons.keyboard_arrow_up
                                  : Icons.keyboard_arrow_down,
                              color: AppTheme.getSecondaryTextColor(context),
                            ),
                          ],
                        ),
                      ),
                      if (_isUserGroupExpanded)
                        BlocBuilder<WalletBloc, WalletState>(
                          builder: (context, state) {
                            // Mostrar indicador de carga solo si no hay datos previos
                            if (state is WalletLoading &&
                                state.affiliatedUsers == null) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 16.0),
                                  child: LoadingView(),
                                ),
                              );
                            }

                            // Obtener usuarios afiliados del estado actual
                            final users = state is WalletLoaded
                                ? state.affiliatedUsers
                                : state is WalletLoading &&
                                      state.affiliatedUsers != null
                                ? state.affiliatedUsers!
                                : [];

                            // Mostrar mensaje si no hay usuarios
                            if (users.isEmpty) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16.0,
                                ),
                                child: Center(
                                  child: Text(
                                    AppLocalizations.of(context).translate(
                                      'planDetails.noAffiliatedUsers',
                                    ),
                                    style: TextStyle(
                                      color: AppTheme.getSecondaryTextColor(
                                        context,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }

                            // Mostrar la lista de usuarios
                            return Column(
                              children: [
                                // Mostrar los usuarios afiliados
                                ...users.map(
                                  (user) => _userItem(
                                    user.customerName,
                                    user.initials,
                                    isAffiliate: user.isAffiliate,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ),

            // Customer Referrals Section
            SlideTransition(
              position: _slideAnimations[3],
              child: FadeTransition(
                opacity: _fadeAnimations[3],
                child: Container(
                  margin: const EdgeInsets.only(top: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.getCardColor(context),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.getBoxShadowColor(context),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: BlocProvider(
                    create: (context) {
                      final authState = context.read<AuthBloc>().state;
                      final customerId = authState is AuthAuthenticated
                          ? authState.user.customerId ?? 0
                          : 0;
                      return di.getIt<CustomerReferralBloc>()
                        ..add(FetchCustomerReferrals(customerId));
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header expandible
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _isReferralsExpanded = !_isReferralsExpanded;
                            });
                          },
                          child: Row(
                            children: [
                              Icon(
                                Icons.card_giftcard,
                                size: 20,
                                color: AppTheme.getPrimaryTextColor(context),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('planDetails.myReferrals'),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: AppTheme.getPrimaryTextColor(context),
                                ),
                              ),
                              const Spacer(),
                              Icon(
                                _isReferralsExpanded
                                    ? Icons.keyboard_arrow_up
                                    : Icons.keyboard_arrow_down,
                                color: AppTheme.getSecondaryTextColor(context),
                              ),
                            ],
                          ),
                        ),

                        // Contenido expandible
                        if (_isReferralsExpanded)
                          BlocBuilder<
                            CustomerReferralBloc,
                            CustomerReferralState
                          >(
                            builder: (context, state) {
                              if (state is CustomerReferralLoading) {
                                return const Center(
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 16.0,
                                    ),
                                    child: LoadingView(),
                                  ),
                                );
                              }

                              if (state is CustomerReferralError) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16.0,
                                  ),
                                  child: Center(
                                    child: Text(
                                      AppLocalizations.of(context).translate(
                                        'planDetails.errorLoadingReferrals',
                                      ),
                                      style: TextStyle(
                                        color: AppTheme.getErrorColor(context),
                                      ),
                                    ),
                                  ),
                                );
                              }

                              if (state is CustomerReferralLoaded) {
                                final summary = state.summary;
                                final logs = state.logs;

                                return Column(
                                  children: [
                                    const SizedBox(height: 16),

                                    // Dashboard de Referrals
                                    ReferralDashboardWidget(summary: summary),

                                    const SizedBox(height: 16),

                                    // Log de Referrals
                                    if (logs.isNotEmpty) ...[
                                      Divider(
                                        color: AppTheme.getBorderColor(
                                          context,
                                        ).withValues(alpha: 0.3),
                                      ),
                                      const SizedBox(height: 16),
                                      ReferralLogWidget(logs: logs),
                                    ] else
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 16.0,
                                        ),
                                        child: Center(
                                          child: Text(
                                            AppLocalizations.of(
                                              context,
                                            ).translate(
                                              'planDetails.noReferralsYet',
                                            ),
                                            style: TextStyle(
                                              color:
                                                  AppTheme.getSecondaryTextColor(
                                                    context,
                                                  ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                );
                              }

                              return const SizedBox.shrink();
                            },
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      bottomNavigationBar: const SafeArea(child: AdBannerWidget()),
    );
  }

  Widget _transactionItem(Transaction transaction) {
    // Determinar el icono y color según el tipo de transacción
    IconData icon;
    Color iconColor;

    if (transaction.transactionType.toLowerCase() == 'payment') {
      icon = Icons.payment;
      iconColor = AppTheme.getBlueColor(context);
    } else if (transaction.transactionType.toLowerCase() ==
        'recurring charge') {
      icon = Icons.attach_money;
      iconColor = AppTheme.getSuccessColor(context);
    } else {
      icon = Icons.receipt;
      iconColor = AppTheme.getWarningColor(context);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: InkWell(
        onTap: transaction.invoiceData?.fileUrl != null
            ? () => _viewInvoice(transaction)
            : null,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.getSecondaryBackgroundColor(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppTheme.getBorderColor(context).withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppTheme.getCardColor(context),
                  border: Border.all(color: iconColor.withValues(alpha: 0.3)),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.formattedDate,
                      style: TextStyle(
                        color: AppTheme.getSecondaryTextColor(context),
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      transaction.transactionType,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppTheme.getPrimaryTextColor(context),
                      ),
                    ),
                    if (transaction.invoiceNumber != null)
                      Text(
                        'Invoice: ${transaction.invoiceNumber}',
                        style: TextStyle(
                          color: AppTheme.getSecondaryTextColor(context),
                          fontSize: 12,
                        ),
                      )
                    else
                      Text(
                        AppLocalizations.of(context)
                            .translate('planDetails.transactionId')
                            .replaceAll(
                              '{id}',
                              transaction.transactionId.toString(),
                            ),
                        style: TextStyle(
                          color: AppTheme.getSecondaryTextColor(context),
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$${transaction.amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppTheme.getPrimaryTextColor(context),
                    ),
                  ),
                  if (transaction.invoiceData?.fileUrl != null)
                    const SizedBox(height: 4),
                  if (transaction.invoiceData?.fileUrl != null)
                    Icon(
                      Icons.picture_as_pdf,
                      size: 18,
                      color: AppTheme.getPrimaryColor(context),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _viewInvoice(Transaction transaction) {
    if (transaction.invoiceData?.fileUrl != null) {
      // Navegar a la pantalla de visualización del PDF
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => InvoicePdfViewerPage(
            invoiceUrl: transaction.invoiceData!.fileUrl!,
            invoiceNumber: transaction.invoiceNumber ?? 'Invoice',
          ),
        ),
      );
    }
  }

  Widget _userItem(String name, String initials, {bool isAffiliate = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppTheme.getSecondaryTextColor(context),
            child: Text(
              initials,
              style: TextStyle(
                color: AppTheme.getInfoColor(context),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              style: TextStyle(
                fontSize: 15,
                color: AppTheme.getPrimaryTextColor(context),
              ),
            ),
          ),
          if (!isAffiliate)
            Icon(
              Icons.star,
              color: AppTheme.getWarningColor(context),
              size: 20,
            ),
        ],
      ),
    );
  }
}

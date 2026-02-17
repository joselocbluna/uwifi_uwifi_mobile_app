import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:uwifiapp/features/home/domain/entities/active_service.dart';

import '../../../../../core/presentation/widgets/ad_banner_widget.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/app_localizations.dart';
import '../../../../../core/utils/app_logger.dart';
import '../../../../../core/utils/responsive_font_sizes_screen.dart';
import '../../../../../injection_container.dart' as di;
import '../../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../../auth/presentation/bloc/auth_state.dart';
import '../../../../customer/presentation/bloc/customer_details_bloc.dart';
import '../../../../home/presentation/bloc/billing_bloc.dart';
import '../../../../home/presentation/bloc/billing_event.dart';
import '../../../../home/presentation/bloc/billing_state.dart';
import '../../../../home/presentation/bloc/service_bloc.dart';
import '../../../../home/presentation/bloc/service_event.dart';
import '../../../../home/presentation/bloc/service_state.dart';
import 'myuwifiplan_autopay_modal.dart';
import 'plan_checkout_page.dart';

class MyUwifiPlanPage extends StatelessWidget {
  const MyUwifiPlanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<BillingBloc>(create: (context) => di.getIt<BillingBloc>()),
        BlocProvider<ServiceBloc>(create: (context) => di.getIt<ServiceBloc>()),
        // Reutilizar el CustomerDetailsBloc existente en lugar de crear uno nuevo
        BlocProvider.value(
          value: BlocProvider.of<CustomerDetailsBloc>(context),
        ),
      ],
      child: const _MyUwifiPlanPageContent(),
    );
  }
}

class _MyUwifiPlanPageContent extends StatefulWidget {
  const _MyUwifiPlanPageContent();

  @override
  State<_MyUwifiPlanPageContent> createState() =>
      _MyUwifiPlanPageContentState();
}

class _MyUwifiPlanPageContentState extends State<_MyUwifiPlanPageContent>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late List<Animation<Offset>> _slideAnimations;
  late List<Animation<double>> _fadeAnimations;
  // Ya no necesitamos el getter autoPayEnabled porque usamos BlocBuilder

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // Crear 3 animaciones escalonadas (una para cada sección principal)
    _slideAnimations = List.generate(
      3,
      (index) =>
          Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
            CurvedAnimation(
              parent: _animationController,
              curve: Interval(
                index * 0.2,
                0.4 + (index * 0.2),
                curve: Curves.easeOut,
              ),
            ),
          ),
    );

    _fadeAnimations = List.generate(
      3,
      (index) => Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(
            index * 0.2,
            0.4 + (index * 0.2),
            curve: Curves.easeIn,
          ),
        ),
      ),
    );

    _animationController.forward();
    // Delay to ensure the widget is fully built before accessing BLOCs
    Future.microtask(() {
      _loadBillingData();
      _loadServiceData();
      _loadCustomerDetails();
    });
  }

  void _loadBillingData() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      final user = authState.user;

      // Verificar si el usuario tiene customerId
      if (user.customerId != null) {
        AppLogger.navInfo(
          'Cargando período de facturación para customerId: ${user.customerId}',
        );
        context.read<BillingBloc>().add(
          GetBillingPeriodEvent(customerId: user.customerId.toString()),
        );
      } else {
        AppLogger.navError('Error: El usuario no tiene customerId asignado');
      }
    }
  }

  void _loadServiceData() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      final user = authState.user;

      // Verificar si el usuario tiene customerId
      if (user.customerId != null) {
        AppLogger.navInfo(
          'Cargando servicios activos para customerId: ${user.customerId}',
        );
        context.read<ServiceBloc>().add(
          GetCustomerActiveServicesEvent(
            customerId: user.customerId.toString(),
          ),
        );
      } else {
        AppLogger.navError('Error: El usuario no tiene customerId asignado');
      }
    }
  }

  // Método para cargar los detalles del cliente si no están cargados
  void _loadCustomerDetails() {
    final customerDetailsState = context.read<CustomerDetailsBloc>().state;
    if (customerDetailsState is! CustomerDetailsLoaded) {
      final authState = context.read<AuthBloc>().state;
      if (authState is AuthAuthenticated) {
        final customerId = authState.user.customerId;
        if (customerId != null) {
          AppLogger.navInfo(
            'Cargando detalles del cliente para ID: $customerId',
          );
          context.read<CustomerDetailsBloc>().add(
            FetchCustomerDetails(customerId),
          );
        }
      }
    }
  }

  // Variable para mantener el estado local del switch
  bool _localAutoPay = false;

  void _onAutoPayChanged(bool value) async {
    final result = await showDialog<AutoPayAction>(
      context: context,
      barrierDismissible: false,
      builder: (context) => MyUwifiPlanAutoPayModal(activating: value),
    );
    if (!mounted) return;

    if (result == AutoPayAction.activated ||
        result == AutoPayAction.deactivated) {
      final bool isActivating = result == AutoPayAction.activated;

      // Obtenemos el customerId del usuario autenticado
      final authState = context.read<AuthBloc>().state;
      if (authState is AuthAuthenticated && authState.user.customerId != null) {
        final customerId = authState.user.customerId.toString();
        final customerIdInt = int.tryParse(authState.user.id) ?? 0;

        // Actualizamos el estado local inmediatamente para que la UI se actualice
        setState(() {
          _localAutoPay = isActivating;
        });

        // Enviamos el evento al BillingBloc para actualizar el estado de AutoPay en el backend
        context.read<BillingBloc>().add(
          UpdateAutomaticChargeEvent(
            customerId: customerId,
            value: isActivating,
          ),
        );

        // Mostramos el modal de confirmación
        await showDialog(
          context: context,
          builder: (context) =>
              MyUwifiPlanAutoPayConfirmationModal(activated: isActivating),
        );
        if (!mounted) return;

        // Después de mostrar la confirmación, recargamos los datos del backend
        // para asegurar que todo esté sincronizado
        _loadBillingData();

        // También recargamos los detalles del cliente para mantener todo sincronizado
        if (customerIdInt > 0) {
          context.read<CustomerDetailsBloc>().add(
            FetchCustomerDetails(customerIdInt),
          );
        }
      } else {
        // Si no hay customerId, mostramos un error
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(
                context,
              ).translate('myUwifiPlan.autoPayError'),
            ),
            backgroundColor: AppTheme.getErrorColor(context),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          AppLocalizations.of(context).translate('myUwifiPlan.title'),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: responsiveFontSizesScreen.headingSmall(context),
          ),
        ),
        centerTitle: true,
        backgroundColor: AppTheme.getBackgroundColor(context),
        foregroundColor: AppTheme.getPrimaryTextColor(context),
        elevation: 0,
      ),
      backgroundColor: AppTheme.getBackgroundColor(context),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card principal del plan - Animated
            FadeTransition(
              opacity: _fadeAnimations[0],
              child: SlideTransition(
                position: _slideAnimations[0],
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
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
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              'assets/images/homeimage/launcher.png',
                              width: 48,
                              height: 48,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: BlocBuilder<ServiceBloc, ServiceState>(
                              builder: (context, state) {
                                if (state is ServiceLoaded &&
                                    state.services.isNotEmpty) {
                                  final service = state
                                      .services
                                      .first; // Tomamos el primer servicio
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        service.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 17,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        service.type,
                                        style: TextStyle(
                                          color: AppTheme.getPrimaryTextColor(
                                            context,
                                          ),
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  );
                                } else if (state is ServiceLoading) {
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        AppLocalizations.of(
                                          context,
                                        ).translate('myUwifiPlan.loading'),
                                        style: TextStyle(
                                          fontSize: responsiveFontSizesScreen
                                              .headingMedium(context),
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.getPrimaryTextColor(
                                            context,
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                } else {
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 8),
                                      Text(
                                        AppLocalizations.of(context).translate(
                                          'myUwifiPlan.internetService',
                                        ),
                                        style: TextStyle(
                                          fontSize: responsiveFontSizesScreen
                                              .bodyLarge(context),
                                          fontWeight: FontWeight.w500,
                                          color: AppTheme.getPrimaryTextColor(
                                            context,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        AppLocalizations.of(context).translate(
                                          'myUwifiPlan.recurringCharge',
                                        ),
                                        style: TextStyle(
                                          fontSize: responsiveFontSizesScreen
                                              .bodyMedium(context),
                                          color: AppTheme.getSecondaryTextColor(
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
                          BlocBuilder<ServiceBloc, ServiceState>(
                            builder: (context, state) {
                              // El estado del servicio no afecta la apariencia del indicador de estado
                              // Siempre mostramos el estado como activo
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.getPrimaryColor(
                                    context,
                                  ).withAlpha(25),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: AppTheme.getSuccessColor(
                                          context,
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      AppLocalizations.of(
                                        context,
                                      ).translate('myUwifiPlan.active'),
                                      style: TextStyle(
                                        color: AppTheme.getPrimaryColor(
                                          context,
                                        ),
                                        fontSize: responsiveFontSizesScreen
                                            .bodySmall(context),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      BlocBuilder<BillingBloc, BillingState>(
                        builder: (context, billingState) {
                          return BlocBuilder<ServiceBloc, ServiceState>(
                            builder: (context, serviceState) {
                              // Obtener el valor del servicio
                              String priceText = '\$0.00';
                              if (serviceState is ServiceLoaded &&
                                  serviceState.services.isNotEmpty) {
                                final service = serviceState.services.first;
                                priceText =
                                    '\$${service.value.toStringAsFixed(2)}';
                              }

                              // Obtener la fecha de vencimiento
                              String dueDate = AppLocalizations.of(
                                context,
                              ).translate('myUwifiPlan.nextDue');
                              if (billingState is BillingLoaded) {
                                try {
                                  final dateFormat = DateFormat('yyyy-MM-dd');
                                  final date = dateFormat.parse(
                                    billingState.billingPeriod.dueDate,
                                  );
                                  final formattedDate = DateFormat(
                                    'MMM dd',
                                  ).format(date);
                                  dueDate = billingState.automaticCharge
                                      ? AppLocalizations.of(context)
                                            .translate('myUwifiPlan.autopayOn')
                                            .replaceAll('{date}', formattedDate)
                                      : AppLocalizations.of(context)
                                            .translate('myUwifiPlan.nextDueOn')
                                            .replaceAll(
                                              '{date}',
                                              formattedDate,
                                            );
                                } catch (e) {
                                  AppLogger.navError(
                                    'Error to format date: $e',
                                  );
                                  dueDate = billingState.automaticCharge
                                      ? AppLocalizations.of(context).translate(
                                          'myUwifiPlan.autopayEnabled',
                                        )
                                      : AppLocalizations.of(context).translate(
                                          'myUwifiPlan.paymentDueSoon',
                                        );
                                }
                              }

                              return Wrap(
                                spacing: 12,
                                runSpacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    priceText,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: responsiveFontSizesScreen
                                          .headingMedium(context),
                                    ),
                                  ),
                                  Text(
                                    dueDate,
                                    style: TextStyle(
                                      color: AppTheme.getSecondaryTextColor(
                                        context,
                                      ),
                                      fontSize: responsiveFontSizesScreen
                                          .bodyMedium(context),
                                    ),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Text(
                            AppLocalizations.of(
                              context,
                            ).translate('myUwifiPlan.autoPay'),
                            style: TextStyle(
                              fontSize: responsiveFontSizesScreen.bodyLarge(
                                context,
                              ),
                              fontWeight: FontWeight.w500,
                              color: AppTheme.getPrimaryTextColor(context),
                            ),
                          ),
                          const SizedBox(width: 10),
                          // Usar CustomerDetailsBloc para el estado del AutoPay
                          BlocConsumer<
                            CustomerDetailsBloc,
                            CustomerDetailsState
                          >(
                            listener: (context, state) {
                              // Actualizar el estado local cuando cambia el estado del bloc
                              if (state is CustomerDetailsLoaded &&
                                  state.customerDetails.billingCycle != null) {
                                _localAutoPay = state
                                    .customerDetails
                                    .billingCycle!
                                    .automaticCharge;
                              }
                            },
                            builder: (context, state) {
                              // Inicializar el valor desde el estado del bloc si es la primera carga
                              if (state is CustomerDetailsLoaded &&
                                  state.customerDetails.billingCycle != null &&
                                  !_localAutoPay) {
                                _localAutoPay = state
                                    .customerDetails
                                    .billingCycle!
                                    .automaticCharge;
                              }

                              // Usar el estado local para el valor del switch
                              // Esto permite que la UI se actualice inmediatamente
                              return Switch(
                                value: _localAutoPay,
                                onChanged: _onAutoPayChanged,
                                activeThumbColor: AppTheme.getPrimaryColor(
                                  context,
                                ),
                              );
                            },
                          ),
                          const Spacer(),
                          ElevatedButton(
                            onPressed: () {
                              // Obtener el valor del servicio actual
                              List<ActiveService> activeServices =
                                  []; // Valor por defecto
                              final serviceState = context
                                  .read<ServiceBloc>()
                                  .state;
                              if (serviceState is ServiceLoaded &&
                                  serviceState.services.isNotEmpty) {
                                activeServices = serviceState.services;
                              }

                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      PlanPayNowPage(services: activeServices),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  AppTheme.getBackgroundPrimaryColor(context),
                              elevation: 5,
                              padding: const EdgeInsets.all(10),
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
                              ).translate('myUwifiPlan.payNow'),
                              style: TextStyle(
                                color: AppTheme.getPrimaryTextButtonColor(
                                  context,
                                ),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Billing Cycle Section - Animated
            const SizedBox(height: 28),
            FadeTransition(
              opacity: _fadeAnimations[1],
              child: SlideTransition(
                position: _slideAnimations[1],
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BlocBuilder<BillingBloc, BillingState>(
                      builder: (context, state) {
                        if (state is BillingLoaded) {
                          try {
                            final dateFormat = DateFormat('yyyy-MM-dd');
                            final date = dateFormat.parse(
                              state.billingPeriod.currentBillingPeriod.endDate,
                            );
                            final formattedDate = DateFormat(
                              'MMMM d',
                            ).format(date);
                            return Text(
                              AppLocalizations.of(context)
                                  .translate('myUwifiPlan.billingCycleEndsOn')
                                  .replaceAll('{date}', formattedDate),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: responsiveFontSizesScreen.bodyLarge(
                                  context,
                                ),
                                color: AppTheme.getPrimaryTextColor(context),
                              ),
                            );
                          } catch (e) {
                            AppLogger.navError(
                              'Error al formatear la fecha: $e',
                            );
                            return Text(
                              AppLocalizations.of(
                                context,
                              ).translate('myUwifiPlan.billingCycleEndsSoon'),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: responsiveFontSizesScreen.bodyLarge(
                                  context,
                                ),
                                color: AppTheme.getPrimaryTextColor(context),
                              ),
                            );
                          }
                        } else if (state is BillingLoading) {
                          return Text(
                            AppLocalizations.of(
                              context,
                            ).translate('myUwifiPlan.loadingBillingInfo'),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: responsiveFontSizesScreen.bodyLarge(
                                context,
                              ),
                              color: AppTheme.getPrimaryTextColor(context),
                            ),
                          );
                        } else {
                          return Text(
                            AppLocalizations.of(
                              context,
                            ).translate('myUwifiPlan.billingCycleInfo'),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: responsiveFontSizesScreen.bodyLarge(
                                context,
                              ),
                              color: AppTheme.getPrimaryTextColor(context),
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            // Billing Note Section - Animated
            const SizedBox(height: 6),
            FadeTransition(
              opacity: _fadeAnimations[2],
              child: SlideTransition(
                position: _slideAnimations[2],
                child: Text(
                  AppLocalizations.of(
                    context,
                  ).translate('myUwifiPlan.billingNote'),
                  style: TextStyle(
                    color: AppTheme.getSecondaryTextColor(context),
                    fontSize: responsiveFontSizesScreen.bodyMedium(context),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const SafeArea(child: AdBannerWidget()),
    );
  }
}

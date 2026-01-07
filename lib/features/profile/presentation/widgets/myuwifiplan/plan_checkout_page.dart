import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:uwifiapp/core/presentation/widgets/ad_banner_widget.dart';
import 'package:uwifiapp/core/presentation/widgets/loading_view.dart';
import 'package:uwifiapp/core/utils/responsive_font_sizes_screen.dart';
import 'package:uwifiapp/features/home/domain/entities/active_service.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/app_localizations.dart';
import '../../../../../core/utils/app_logger.dart';
import '../../../../../injection_container.dart' as di;
import '../../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../../auth/presentation/bloc/auth_state.dart';
import '../../../../home/presentation/bloc/billing_bloc.dart';
import '../../../../home/presentation/bloc/billing_event.dart';
import '../../../../home/presentation/bloc/billing_state.dart';
import '../../../../home/presentation/bloc/service_bloc.dart';
import '../../../../home/presentation/bloc/service_event.dart';
import '../../../../home/presentation/bloc/service_state.dart';
import '../../../domain/entities/credit_card.dart';
import '../../../presentation/bloc/payment_bloc.dart';
import '../../../presentation/bloc/payment_event.dart';
import '../../../presentation/bloc/payment_state.dart';
import 'change_card_sheet.dart';
import 'checkout_summary_page.dart';

class PlanPayNowPage extends StatelessWidget {
  final List<ActiveService> services;
  const PlanPayNowPage({required this.services, super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<BillingBloc>(create: (context) => di.getIt<BillingBloc>()),
        BlocProvider<ServiceBloc>(create: (context) => di.getIt<ServiceBloc>()),
        // Usar el PaymentBloc existente en lugar de crear uno nuevo
        BlocProvider.value(value: BlocProvider.of<PaymentBloc>(context)),
      ],
      child: _PlanPayNowPageContent(services: services),
    );
  }
}

class _PlanPayNowPageContent extends StatefulWidget {
  final List<ActiveService> services;
  const _PlanPayNowPageContent({required this.services});

  @override
  State<_PlanPayNowPageContent> createState() => _PlanPayNowPageContentState();
}

class _PlanPayNowPageContentState extends State<_PlanPayNowPageContent>
    with SingleTickerProviderStateMixin {
  // Animation controllers
  late AnimationController _animationController;
  late List<Animation<Offset>> _slideAnimations;
  late List<Animation<double>> _fadeAnimations;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _loadData();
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

  // Método para obtener el logo de la tarjeta según el token
  Widget _getCardLogo(String token) {
    return Icon(
      Icons.credit_card,
      color: AppTheme.getInfoColor(context),
      size: 25,
    );
  }

  void _loadData() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated && authState.user.customerId != null) {
      final customerId = authState.user.customerId.toString();
      AppLogger.info('Cargando datos para customerId: $customerId');

      // Cargar servicios activos
      context.read<ServiceBloc>().add(
        GetCustomerActiveServicesEvent(customerId: customerId),
      );

      // Cargar período de facturación
      context.read<BillingBloc>().add(
        GetBillingPeriodEvent(customerId: customerId),
      );

      // Cargar métodos de pago
      final paymentBloc = context.read<PaymentBloc>();
      AppLogger.info(
        'Estado actual de PaymentBloc: ${paymentBloc.state.runtimeType}',
      );
      paymentBloc.add(GetCreditCardsEvent(customerId));
      AppLogger.info(
        'Solicitando tarjetas de crédito para customerId: $customerId',
      );
    } else {
      AppLogger.navError('Error: Usuario no autenticado o sin customerId');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: AppTheme.getPrimaryTextColor(context),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          AppLocalizations.of(context).translate('planCheckout.title'),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.getPrimaryTextColor(context),
          ),
        ),
        centerTitle: true,
        backgroundColor: AppTheme.getSecondaryBackgroundColor(context),
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Encabezado de servicios - Animated
                      FadeTransition(
                        opacity: _fadeAnimations[0],
                        child: SlideTransition(
                          position: _slideAnimations[0],
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('planCheckout.yourServices'),
                                style: TextStyle(
                                  color: AppTheme.getSecondaryTextColor(
                                    context,
                                  ),
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('planCheckout.price'),
                                style: TextStyle(
                                  color: AppTheme.getSecondaryTextColor(
                                    context,
                                  ),
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Lista de servicios - Animated
                      FadeTransition(
                        opacity: _fadeAnimations[1],
                        child: SlideTransition(
                          position: _slideAnimations[1],
                          child: BlocBuilder<ServiceBloc, ServiceState>(
                            builder: (context, state) {
                              if (state is ServiceLoading) {
                                return const Center(child: LoadingView());
                              } else if (state is ServiceLoaded &&
                                  state.services.isNotEmpty) {
                                // Calcular el total
                                double totalAmount = 0;
                                for (var service in state.services) {
                                  totalAmount += service.value;
                                }

                                return Column(
                                  children: [
                                    // Lista de servicios
                                    ListView.separated(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: state.services.length,
                                      separatorBuilder: (context, index) =>
                                          const Divider(height: 16),
                                      itemBuilder: (context, index) {
                                        final service = state.services[index];
                                        return Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            // Nombre del servicio
                                            Expanded(
                                              flex: 3,
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    service.name,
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
                                                  if (service
                                                      .description
                                                      .isNotEmpty)
                                                    Text(
                                                      service.description,
                                                      style: TextStyle(
                                                        color:
                                                            AppTheme.getSecondaryTextColor(
                                                              context,
                                                            ),
                                                        fontSize: 14,
                                                      ),
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  Chip(
                                                    label: Text(
                                                      service.type,
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        color:
                                                            AppTheme.getPrimaryTextColor(
                                                              context,
                                                            ),
                                                      ),
                                                    ),
                                                    backgroundColor:
                                                        AppTheme.getSecondaryBackgroundColor(
                                                          context,
                                                        ),
                                                    labelPadding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 8,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            // Precio del servicio
                                            Expanded(
                                              child: BlocBuilder<BillingBloc, BillingState>(
                                                builder: (context, state) {
                                                  String priceText =
                                                      '\$${service.value.toStringAsFixed(2)}';

                                                  if (state is BillingLoaded &&
                                                      state.balance != null) {
                                                    // Usar el balance real del cliente
                                                    final formatter =
                                                        NumberFormat.currency(
                                                          symbol: '\$',
                                                        );
                                                    priceText = formatter
                                                        .format(state.balance);
                                                  }

                                                  return Text(
                                                    priceText,
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 16,
                                                      color:
                                                          AppTheme.getPrimaryTextColor(
                                                            context,
                                                          ),
                                                    ),
                                                    textAlign: TextAlign.end,
                                                  );
                                                },
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),

                                    const SizedBox(height: 16),
                                    const Divider(),
                                    const SizedBox(height: 8),

                                    // Total
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          AppLocalizations.of(
                                            context,
                                          ).translate('planCheckout.total'),
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                            color: AppTheme.getPrimaryTextColor(
                                              context,
                                            ),
                                          ),
                                        ),
                                        BlocBuilder<BillingBloc, BillingState>(
                                          builder: (context, state) {
                                            String totalText =
                                                '\$${totalAmount.toStringAsFixed(2)}';

                                            if (state is BillingLoaded &&
                                                state.balance != null) {
                                              // Usar el balance real del cliente
                                              final formatter =
                                                  NumberFormat.currency(
                                                    symbol: '\$',
                                                  );
                                              totalText = formatter.format(
                                                state.balance,
                                              );
                                            }

                                            return Text(
                                              totalText,
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 20,
                                                color: AppTheme.getSuccessColor(
                                                  context,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                );
                              } else {
                                return Center(
                                  child: Text(
                                    AppLocalizations.of(context).translate(
                                      'planCheckout.noServicesAvailable',
                                    ),
                                    style: TextStyle(
                                      color: AppTheme.getSecondaryTextColor(
                                        context,
                                      ),
                                    ),
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      // Payment options section - Animated
                      FadeTransition(
                        opacity: _fadeAnimations[2],
                        child: SlideTransition(
                          position: _slideAnimations[2],
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('planCheckout.paymentOptions'),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: AppTheme.getPrimaryTextColor(context),
                                ),
                              ),
                              const SizedBox(height: 18),
                              BlocBuilder<PaymentBloc, PaymentState>(
                                buildWhen: (previous, current) {
                                  // Reconstruir siempre que cambie el estado
                                  AppLogger.info(
                                    'PaymentBloc estado anterior: ${previous.runtimeType}, nuevo: ${current.runtimeType}',
                                  );
                                  return true;
                                },
                                builder: (context, state) {
                                  AppLogger.info(
                                    'Construyendo UI con estado PaymentBloc: ${state.runtimeType}',
                                  );
                                  if (state is PaymentLoading) {
                                    return const Center(child: LoadingView());
                                  } else if (state is PaymentLoaded &&
                                      state.creditCards.isNotEmpty) {
                                    // Encontrar la tarjeta predeterminada
                                    CreditCard defaultCard;
                                    try {
                                      defaultCard = state.creditCards
                                          .firstWhere((card) => card.isDefault);
                                      AppLogger.info(
                                        'Tarjeta predeterminada encontrada: ${defaultCard.id}',
                                      );
                                    } catch (e) {
                                      // Si no hay tarjeta predeterminada, usar la primera
                                      defaultCard = state.creditCards.first;
                                      AppLogger.info(
                                        'No hay tarjeta predeterminada, usando la primera: ${defaultCard.id}',
                                      );
                                    }

                                    return Column(
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: ConstrainedBox(
                                                constraints:
                                                    const BoxConstraints(
                                                      minHeight: 160,
                                                    ),
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          18,
                                                        ),
                                                  ),
                                                  child: ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          16,
                                                        ),
                                                    child: Stack(
                                                      children: [
                                                        // Fondo de la tarjeta
                                                        Positioned.fill(
                                                          child: Container(
                                                            decoration: BoxDecoration(
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    16,
                                                                  ),
                                                              image: const DecorationImage(
                                                                image: AssetImage(
                                                                  'assets/images/profile/CreditCardUI.png',
                                                                ),
                                                                fit: BoxFit
                                                                    .cover,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                        // Contenido de la tarjeta
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets.all(
                                                                16.0,
                                                              ),
                                                          child: Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .spaceBetween,
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .min,
                                                            children: [
                                                              Row(
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .spaceBetween,
                                                                children: [
                                                                  const Flexible(
                                                                    child: Text(
                                                                      'CREDIT CARD',
                                                                      style: TextStyle(
                                                                        color: Colors
                                                                            .white,
                                                                        fontWeight:
                                                                            FontWeight.bold,
                                                                      ),
                                                                      maxLines:
                                                                          1,
                                                                      overflow:
                                                                          TextOverflow
                                                                              .ellipsis,
                                                                    ),
                                                                  ),
                                                                  const SizedBox(
                                                                    width: 8,
                                                                  ),
                                                                  // Logo de la tarjeta
                                                                  _getCardLogo(
                                                                    defaultCard
                                                                        .token,
                                                                  ),
                                                                ],
                                                              ),
                                                              const SizedBox(
                                                                height: 16,
                                                              ),
                                                              Text(
                                                                '**** **** **** ${defaultCard.token.substring(defaultCard.token.length - 4)}',
                                                                style: const TextStyle(
                                                                  color: Colors
                                                                      .white,
                                                                  fontSize: 18,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                  letterSpacing:
                                                                      2.0,
                                                                ),
                                                                maxLines: 1,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                              ),
                                                              const SizedBox(
                                                                height: 12,
                                                              ),
                                                              Row(
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .spaceBetween,
                                                                children: [
                                                                  Flexible(
                                                                    flex: 2,
                                                                    child: Text(
                                                                      defaultCard
                                                                          .cardHolder
                                                                          .toUpperCase(),
                                                                      style: const TextStyle(
                                                                        color: Colors
                                                                            .white70,
                                                                        fontSize:
                                                                            12,
                                                                      ),
                                                                      maxLines:
                                                                          1,
                                                                      overflow:
                                                                          TextOverflow
                                                                              .ellipsis,
                                                                    ),
                                                                  ),
                                                                  const SizedBox(
                                                                    width: 8,
                                                                  ),
                                                                  Text(
                                                                    '${defaultCard.expirationMonth}/${defaultCard.expirationYear}',
                                                                    style: const TextStyle(
                                                                      color: Colors
                                                                          .white70,
                                                                      fontSize:
                                                                          12,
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
                                              ),
                                            ),
                                            const SizedBox(width: 18),
                                            Image.asset(
                                              'assets/images/profile/PaypalBanner.png',
                                              width: 100,
                                              height: 60,
                                              fit: BoxFit.contain,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 18),
                                        SizedBox(
                                          width: 180,
                                          child: OutlinedButton.icon(
                                            onPressed: () async {
                                              // Obtener el customerId y las tarjetas disponibles
                                              final authState = context
                                                  .read<AuthBloc>()
                                                  .state;
                                              String? customerId;
                                              if (authState
                                                      is AuthAuthenticated &&
                                                  authState.user.customerId !=
                                                      null) {
                                                customerId = authState
                                                    .user
                                                    .customerId
                                                    .toString();
                                              }

                                              // Obtener las tarjetas del estado actual del PaymentBloc
                                              final paymentState = context
                                                  .read<PaymentBloc>()
                                                  .state;
                                              List<CreditCard> creditCards = [];
                                              CreditCard? defaultCard;

                                              if (paymentState
                                                  is PaymentLoaded) {
                                                creditCards =
                                                    paymentState.creditCards;

                                                // Buscar la tarjeta predeterminada
                                                try {
                                                  defaultCard = creditCards
                                                      .firstWhere(
                                                        (card) =>
                                                            card.isDefault,
                                                      );
                                                } catch (e) {
                                                  // Si no hay tarjeta predeterminada y hay tarjetas, usar la primera
                                                  if (creditCards.isNotEmpty) {
                                                    defaultCard =
                                                        creditCards.first;
                                                  }
                                                }
                                              } else {
                                                // Si no hay tarjetas cargadas, intentar cargarlas
                                                if (customerId != null) {
                                                  context
                                                      .read<PaymentBloc>()
                                                      .add(
                                                        GetCreditCardsEvent(
                                                          customerId,
                                                        ),
                                                      );
                                                  // Esperar un momento para que se carguen las tarjetas
                                                  await Future.delayed(
                                                    const Duration(
                                                      milliseconds: 300,
                                                    ),
                                                  );

                                                  if (!context.mounted) return;

                                                  // Intentar obtener las tarjetas nuevamente
                                                  final updatedState = context
                                                      .read<PaymentBloc>()
                                                      .state;
                                                  if (updatedState
                                                      is PaymentLoaded) {
                                                    creditCards = updatedState
                                                        .creditCards;
                                                    try {
                                                      defaultCard = creditCards
                                                          .firstWhere(
                                                            (card) =>
                                                                card.isDefault,
                                                          );
                                                    } catch (e) {
                                                      if (creditCards
                                                          .isNotEmpty) {
                                                        defaultCard =
                                                            creditCards.first;
                                                      }
                                                    }
                                                  }
                                                }
                                              }

                                              // Mostrar el modal de selección de tarjeta
                                              if (!context.mounted) return;

                                              await showModalBottomSheet(
                                                context: context,
                                                isScrollControlled: true,
                                                backgroundColor:
                                                    AppTheme.getBackgroundColor(
                                                      context,
                                                    ),
                                                shape:
                                                    const RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.vertical(
                                                            top:
                                                                Radius.circular(
                                                                  25,
                                                                ),
                                                          ),
                                                    ),
                                                builder: (context) =>
                                                    MultiBlocProvider(
                                                      providers: [
                                                        BlocProvider.value(
                                                          value:
                                                              BlocProvider.of<
                                                                PaymentBloc
                                                              >(context),
                                                        ),
                                                        BlocProvider.value(
                                                          value:
                                                              BlocProvider.of<
                                                                AuthBloc
                                                              >(context),
                                                        ),
                                                      ],
                                                      child: ChangeCardSheet(
                                                        creditCards:
                                                            creditCards,
                                                        defaultCard:
                                                            defaultCard,
                                                      ),
                                                    ),
                                              );

                                              // Forzar actualización de la UI después de cerrar el modal
                                              if (customerId != null) {
                                                // Recargar las tarjetas para obtener los cambios
                                                if (!context.mounted) return;
                                                context.read<PaymentBloc>().add(
                                                  GetCreditCardsEvent(
                                                    customerId,
                                                  ),
                                                );

                                                // Esperar un momento para que se actualice el estado
                                                await Future.delayed(
                                                  const Duration(
                                                    milliseconds: 300,
                                                  ),
                                                );

                                                // Forzar reconstrucción del widget
                                                if (mounted) {
                                                  setState(() {});
                                                  AppLogger.info(
                                                    'Forzando reconstrucción del widget después de cambiar tarjeta',
                                                  );
                                                }
                                              }
                                            },
                                            icon: Icon(
                                              Icons.sync_alt,
                                              color:
                                                  AppTheme.getPrimaryTextButtonColor(
                                                    context,
                                                  ),
                                            ),
                                            label: Text(
                                              AppLocalizations.of(
                                                context,
                                              ).translate(
                                                'planCheckout.changeCard',
                                              ),
                                              style: TextStyle(
                                                color:
                                                    AppTheme.getPrimaryTextButtonColor(
                                                      context,
                                                    ),
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  AppTheme.getBackgroundPrimaryColor(
                                                    context,
                                                  ),
                                              elevation: 5,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 12,
                                                  ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(18),
                                              ),
                                              side: BorderSide(
                                                color: AppTheme.getPrimaryColor(
                                                  context,
                                                ),
                                                width: 2,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  } else {
                                    // No hay tarjetas o error al cargar
                                    return Column(
                                      children: [
                                        Container(
                                          height: 140,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              18,
                                            ),
                                            border: Border.all(
                                              color: AppTheme.getBorderColor(
                                                context,
                                              ),
                                            ),
                                          ),
                                          child: Center(
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  Icons.credit_card_outlined,
                                                  size: 48,
                                                  color:
                                                      AppTheme.getSecondaryTextColor(
                                                        context,
                                                      ),
                                                ),
                                                const SizedBox(height: 8),
                                                Text(
                                                  AppLocalizations.of(
                                                    context,
                                                  ).translate(
                                                    'planCheckout.noPaymentMethods',
                                                  ),
                                                  style: TextStyle(
                                                    color:
                                                        AppTheme.getSecondaryTextColor(
                                                          context,
                                                        ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 18),
                                        SizedBox(
                                          width: 180,
                                          child: OutlinedButton.icon(
                                            onPressed: () {
                                              Navigator.of(
                                                context,
                                              ).pushNamed('/addcard');
                                            },
                                            icon: Icon(
                                              Icons.add,
                                              color:
                                                  AppTheme.getPrimaryTextButtonColor(
                                                    context,
                                                  ),
                                            ),
                                            label: Text(
                                              AppLocalizations.of(
                                                context,
                                              ).translate(
                                                'planCheckout.addCard',
                                              ),
                                              style: TextStyle(
                                                color:
                                                    AppTheme.getPrimaryTextButtonColor(
                                                      context,
                                                    ),
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  AppTheme.getBackgroundPrimaryColor(
                                                    context,
                                                  ),
                                              elevation: 5,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 12,
                                                  ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(18),
                                              ),
                                              side: BorderSide(
                                                color: AppTheme.getPrimaryColor(
                                                  context,
                                                ),
                                                width: 2,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  }
                                },
                              ),
                              const SizedBox(height: 18),
                              // Usar BlocBuilder para habilitar/deshabilitar el botón según el balance
                              BlocBuilder<BillingBloc, BillingState>(
                                builder: (context, billingState) {
                                  // Verificar si el balance es cero
                                  bool isBalanceZero = false;

                                  if (billingState is BillingLoaded &&
                                      billingState.balance != null) {
                                    // Comprobar si el balance es cero o muy cercano a cero (para manejar errores de redondeo)
                                    isBalanceZero =
                                        billingState.balance! <= 0.001;
                                    AppLogger.info(
                                      'Balance para botón Continue to Checkout: ${billingState.balance}, isBalanceZero: $isBalanceZero',
                                    );
                                  }

                                  // Si el balance es cero, mostrar mensaje en lugar del botón
                                  if (isBalanceZero) {
                                    return Center(
                                      child: Text(
                                        AppLocalizations.of(context).translate(
                                          'checkoutSummary.noPaymentNeeded',
                                        ),
                                        style: TextStyle(
                                          color: AppTheme.getSuccessColor(
                                            context,
                                          ),
                                          fontSize: 18,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    );
                                  }

                                  // Si hay balance a pagar, mostrar el botón
                                  return Center(
                                    child: OutlinedButton(
                                      onPressed: () {
                                        // Obtener los servicios del ServiceBloc
                                        final serviceState = context
                                            .read<ServiceBloc>()
                                            .state;

                                        // Registrar información sobre los servicios para depuración
                                        if (serviceState is ServiceLoaded &&
                                            serviceState.services.isNotEmpty) {
                                          AppLogger.info(
                                            'Número de servicios a procesar: ${serviceState.services.length}',
                                          );

                                          // Calcular el monto total para el log (solo para depuración)
                                          double totalAmount = 0;
                                          for (var service
                                              in serviceState.services) {
                                            totalAmount += service.value;
                                            AppLogger.info(
                                              'Servicio: ${service.name}, Valor: \$${service.value.toStringAsFixed(2)}',
                                            );
                                          }

                                          AppLogger.info(
                                            'Monto total calculado: \$${totalAmount.toStringAsFixed(2)}',
                                          );
                                        } else {
                                          AppLogger.info(
                                            'No hay servicios disponibles o estado no cargado',
                                          );
                                        }

                                        // Obtener la tarjeta predeterminada del PaymentBloc
                                        final paymentState = context
                                            .read<PaymentBloc>()
                                            .state;
                                        CreditCard? defaultCard;

                                        if (paymentState is PaymentLoaded &&
                                            paymentState
                                                .creditCards
                                                .isNotEmpty) {
                                          try {
                                            defaultCard = paymentState
                                                .creditCards
                                                .firstWhere(
                                                  (card) => card.isDefault,
                                                );
                                          } catch (e) {
                                            // Si no hay tarjeta predeterminada, usar la primera
                                            defaultCard =
                                                paymentState.creditCards.first;
                                          }
                                        }

                                        // Obtener la instancia actual del BillingBloc
                                        final billingBloc =
                                            BlocProvider.of<BillingBloc>(
                                              context,
                                            );

                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) => BlocProvider.value(
                                              // Usar la instancia existente del BillingBloc
                                              value: billingBloc,
                                              child: CheckoutSummaryPage(
                                                services:
                                                    serviceState
                                                            is ServiceLoaded &&
                                                        serviceState
                                                            .services
                                                            .isNotEmpty
                                                    ? serviceState.services
                                                    : [],
                                                selectedCard: defaultCard,
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            AppTheme.getBackgroundPrimaryColor(
                                              context,
                                            ),
                                        elevation: 5,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 18,
                                          horizontal: 18,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            32,
                                          ),
                                        ),
                                        side: BorderSide(
                                          color: AppTheme.getPrimaryColor(
                                            context,
                                          ),
                                          width: 2,
                                        ),
                                      ),
                                      child: Text(
                                        AppLocalizations.of(context).translate(
                                          'planCheckout.continueToCheckout',
                                        ),
                                        style: TextStyle(
                                          color:
                                              AppTheme.getPrimaryTextButtonColor(
                                                context,
                                              ),
                                          fontWeight: FontWeight.bold,
                                          fontSize: responsiveFontSizesScreen
                                              .buttonLarge(context),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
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

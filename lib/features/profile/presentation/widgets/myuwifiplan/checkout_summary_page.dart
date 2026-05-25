import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:uwifiapp/core/constants/app_constants.dart';
import 'package:uwifiapp/core/presentation/widgets/ad_banner_widget.dart';
import 'package:uwifiapp/core/presentation/widgets/loading_view.dart';
import 'package:uwifiapp/core/theme/app_theme.dart';
import 'package:uwifiapp/core/utils/app_localizations.dart';
import 'package:uwifiapp/core/utils/app_logger.dart';
import 'package:uwifiapp/core/utils/responsive_font_sizes_screen.dart';
import 'package:uwifiapp/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:uwifiapp/features/auth/presentation/bloc/auth_state.dart';
import 'package:uwifiapp/features/customer/presentation/bloc/customer_details_bloc.dart';
import 'package:uwifiapp/features/home/domain/entities/active_service.dart';
import 'package:uwifiapp/features/home/presentation/bloc/billing_bloc.dart';
import 'package:uwifiapp/features/home/presentation/bloc/billing_event.dart';
import 'package:uwifiapp/features/home/presentation/bloc/billing_state.dart';
import 'package:uwifiapp/features/profile/domain/entities/credit_card.dart';

class CheckoutSummaryPage extends StatefulWidget {
  final List<ActiveService> services;
  final CreditCard? selectedCard;

  const CheckoutSummaryPage({
    required this.services,
    super.key,
    this.selectedCard,
  });

  @override
  State<CheckoutSummaryPage> createState() => _CheckoutSummaryPageState();
}

class _CheckoutSummaryPageState extends State<CheckoutSummaryPage>
    with SingleTickerProviderStateMixin {
  late CreditCard selectedCard;
  bool _localAutoPay = false;
  bool isProcessing = false;
  int totalPoints = 0;

  // Animation controllers
  late AnimationController _animationController;
  late List<Animation<Offset>> _slideAnimations;
  late List<Animation<double>> _fadeAnimations;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    selectedCard = widget.selectedCard!;
    // Verificar los servicios recibidos
    AppLogger.info(
      'CheckoutSummaryPage - Servicios recibidos: ${widget.services.length}',
    );

    // Calcular el monto total
    double totalAmount = 0;
    for (var service in widget.services) {
      totalAmount += service.value;
      AppLogger.info(
        'Servicio: ${service.name}, Valor: \$${service.value.toStringAsFixed(2)}',
      );
    }
    AppLogger.info(
      'Monto total calculado: \$${totalAmount.toStringAsFixed(2)}',
    );

    // Cargar los puntos acumulados del usuario
    _loadWalletData();

    // Cargar el estado de AutoPay
    _loadCustomerDetails();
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

  // Método para cargar los datos de wallet (puntos acumulados)
  void _loadWalletData() {
    // Simulamos puntos acumulados para esta implementación
    setState(() {
      totalPoints =
          0; // En una implementación real, esto vendría del sistema de puntos
    });
  }

  // Método para cargar los detalles del cliente (estado de AutoPay y balance)
  void _loadCustomerDetails() {
    // Establecer el valor predeterminado para AutoPay
    setState(() {
      _localAutoPay = false;
    });

    // Obtener el customerId del usuario autenticado
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated && authState.user.customerId != null) {
      final customerId = authState.user.customerId!.toString();
      final billingBloc = context.read<BillingBloc>();

      // Si ya tenemos el periodo cargado, sólo refrescamos el balance.
      // Si no, cargamos el periodo para que el bloc pueda derivar el balance.
      if (billingBloc.state is BillingLoaded) {
        AppLogger.info('Solicitando balance para customerId: $customerId');
        billingBloc.add(GetCustomerBalanceEvent(customerId: customerId));
      } else {
        AppLogger.info(
          'BillingBloc sin BillingLoaded; solicitando periodo y balance para customerId: $customerId',
        );
        billingBloc.add(GetBillingPeriodEvent(customerId: customerId));
      }
    } else {
      AppLogger.navError('Error: Usuario no autenticado o sin customerId');
    }
  }

  String _paymentTimeoutMessage() {
    return AppLocalizations.of(
      context,
    ).translate('checkoutSummary.paymentTimeout');
  }

  String _normalizeBillingErrorMessage(String message) {
    final trimmedMessage = message.trim();
    final lowercaseMessage = trimmedMessage.toLowerCase();

    if (lowercaseMessage.contains('timeout') ||
        lowercaseMessage.contains('timed out') ||
        lowercaseMessage.contains('tiempo de espera agotado')) {
      return _paymentTimeoutMessage();
    }

    return trimmedMessage;
  }

  // Método para manejar el cambio de estado del switch de AutoPay
  void _onAutoPayChanged(bool value) {
    // Actualizamos el estado local inmediatamente para que la UI se actualice
    setState(() {
      _localAutoPay = value;
    });

    // En el checkout no enviamos el evento al backend inmediatamente
    // El estado se enviará cuando el usuario confirme el pago
    AppLogger.info(
      'AutoPay cambiado a: $value (se aplicará al confirmar el pago)',
    );
  }

  // Método para calcular el monto total de los servicios
  double _calculateTotal() {
    double total = 0;
    for (var service in widget.services) {
      total += service.value;
    }
    return total;
  }

  // Método para procesar el pago
  void _processPayment() async {
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated || authState.user.customerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(
              context,
            ).translate('checkoutSummary.userNotIdentified'),
          ),
        ),
      );
      return;
    }

    // Obtener el ID del cliente
    final customerId = authState.user.customerId!;
    // Validar que el ID sea válido
    if (customerId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(
              context,
            ).translate('checkoutSummary.invalidCustomerId'),
          ),
        ),
      );
      return;
    }

    // Mostrar diálogo de confirmación
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: AppTheme.getCardColor(context),
            title: Text(
              AppLocalizations.of(
                context,
              ).translate('checkoutSummary.confirmPayment'),
              style: TextStyle(color: AppTheme.getPrimaryTextColor(context)),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)
                      .translate('checkoutSummary.confirmMessage')
                      .replaceAll(
                        '{amount}',
                        '\$${_calculateTotal().toStringAsFixed(2)}',
                      ),
                  style: TextStyle(
                    color: AppTheme.getPrimaryTextColor(context),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(context)
                      .translate('checkoutSummary.paymentMethodLabel')
                      .replaceAll('{last4}', selectedCard.last4Digits),
                  style: TextStyle(
                    color: AppTheme.getSecondaryTextColor(context),
                  ),
                ),
                if (_localAutoPay)
                  Text(
                    AppLocalizations.of(
                      context,
                    ).translate('checkoutSummary.autoPayMessage'),
                    style: TextStyle(
                      color: AppTheme.getSecondaryTextColor(context),
                    ),
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(
                  AppLocalizations.of(
                    context,
                  ).translate('checkoutSummary.cancel'),
                  style: TextStyle(color: AppTheme.getPrimaryColor(context)),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(
                  AppLocalizations.of(
                    context,
                  ).translate('checkoutSummary.confirm'),
                  style: TextStyle(color: AppTheme.getPrimaryColor(context)),
                ),
              ),
            ],
          ),
        ) ??
        false;

    if (!confirmed || !mounted) return;

    setState(() {
      isProcessing = true;
    });

    // Obtener la fecha actual para la facturación
    final now = DateTime.now();
    final billingDate = DateFormat('yyyy-MM-dd').format(now);

    // Obtener el status del cliente del CustomerDetailsBloc
    final customerDetailsState = context.read<CustomerDetailsBloc>().state;
    String customerStatus = 'Active'; // Default

    if (customerDetailsState is CustomerDetailsLoaded) {
      customerStatus = customerDetailsState.customerDetails.status;
      AppLogger.info('Status del cliente: $customerStatus');
    }

    // Obtener el balance del cliente del BillingBloc
    final billingState = context.read<BillingBloc>().state;
    double amountToCharge = 0.0;

    if (billingState is BillingLoaded && billingState.balance != null) {
      amountToCharge = billingState.balance!;
      AppLogger.info(
        'Balance del cliente a cobrar: \$${amountToCharge.toStringAsFixed(2)}',
      );
    } else {
      AppLogger.navError('No se pudo obtener el balance del cliente');
      if (mounted) {
        setState(() {
          isProcessing = false;
        });
      }
      return;
    }

    // Decidir qué endpoint usar según el status del cliente
    final billingResultFuture = _listenForBillingState();

    if (customerStatus == 'Expired') {
      // Cliente Expired: usar endpoint de reactivación
      AppLogger.info(
        'Cliente Expired - Reactivando con tarjeta ID: ${selectedCard.id}',
      );

      context.read<BillingBloc>().add(
            ReactivateExpiredCustomerEvent(
              customerId: customerId,
              cardId: selectedCard.id.toString(),
            ),
          );
    } else {
      // Cliente Active: usar endpoint de pago normal
      AppLogger.info(
        'Cliente Active - Cobrando con tarjeta existente - ID: ${selectedCard.id}, Monto: \$${amountToCharge.toStringAsFixed(2)}',
      );

      context.read<BillingBloc>().add(
            ChargeExistingCardEvent(
              customerId: customerId,
              billingDate: billingDate,
              discount: amountToCharge, // Monto a cobrar (balance del cliente)
              autoPayment: _localAutoPay,
              cardId: selectedCard.id
                  .toString(), // Usar el ID de la tarjeta (no el token)
            ),
          );
    }

    // Escuchar el estado del BillingBloc para mostrar el resultado
    final finalBillingState = await billingResultFuture;

    // Desactivar el indicador de procesamiento
    if (mounted) {
      setState(() {
        isProcessing = false;
      });
    }

    AppLogger.info('Estado de facturación recibido: $finalBillingState');

    // Manejar el resultado según el estado del BillingBloc
    if (finalBillingState is BillingSuccess) {
      // Aplicar los puntos acumulados si están disponibles
      if (totalPoints > 0) {
        AppLogger.info('Aplicando $totalPoints puntos al pago');
        // Aquí enviaríamos el evento para usar los puntos
      }

      // Mostramos un diálogo de éxito
      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppTheme.getCardColor(context),
          title: Text(
            AppLocalizations.of(
              context,
            ).translate('checkoutSummary.paymentSuccess'),
            style: TextStyle(color: AppTheme.getPrimaryTextColor(context)),
          ),
          content: Text(
            AppLocalizations.of(
              context,
            ).translate('checkoutSummary.paymentProcessed'),
            style: TextStyle(color: AppTheme.getSecondaryTextColor(context)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                AppLocalizations.of(context).translate('checkoutSummary.ok'),
                style: TextStyle(color: AppTheme.getPrimaryColor(context)),
              ),
            ),
          ],
        ),
      );

      // Regresamos a la página principal
      if (!mounted) return;
      Navigator.of(context).pop(true); // Retornamos true para indicar éxito
    } else if (finalBillingState is BillingError) {
      // Mostrar mensaje de error
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)
                .translate('checkoutSummary.error')
                .replaceAll(
                  '{message}',
                  _normalizeBillingErrorMessage(finalBillingState.message),
                ),
          ),
        ),
      );
    }
  }

  /// Escucha los cambios de estado del BillingBloc hasta que se complete el proceso
  Future<BillingState> _listenForBillingState() {
    final currentState = context.read<BillingBloc>().state;
    if (currentState is BillingSuccess || currentState is BillingError) {
      return Future.value(currentState);
    }

    final completer = Completer<BillingState>();
    late final StreamSubscription subscription;

    subscription = context.read<BillingBloc>().stream.listen((state) {
      if (state is BillingSuccess || state is BillingError) {
        completer.complete(state);
        subscription.cancel();
      }
    });

    // Esperar un poco más que el timeout de red para evitar falsos negativos
    Future.delayed(
      const Duration(milliseconds: AppConstants.receiveTimeout + 5000),
      () {
        if (!completer.isCompleted) {
          completer.complete(
            BillingError(message: _paymentTimeoutMessage()),
          );
          subscription.cancel();
        }
      },
    );

    return completer.future;
  }

  // Método para obtener el icono de la tarjeta según el token
  Widget _getCardIcon(String token) {
    // Determinar el tipo de tarjeta basado en el token
    return Icon(
      Icons.credit_card,
      color: AppTheme.getPrimaryTextColor(context),
      size: 25,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: AppTheme.getPrimaryTextColor(context),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          AppLocalizations.of(context).translate('checkoutSummary.title'),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.getPrimaryTextColor(context),
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppTheme.getSecondaryBackgroundColor(context),
      ),
      backgroundColor: AppTheme.getBackgroundColor(context),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Column(
          children: [
            // Invoice container - Animated
            FadeTransition(
              opacity: _fadeAnimations[0],
              child: SlideTransition(
                position: _slideAnimations[0],
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.getCardColor(context),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(
                          context,
                        ).translate('checkoutSummary.yourInvoice'),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                          color: AppTheme.getPrimaryTextColor(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppLocalizations.of(
                          context,
                        ).translate('checkoutSummary.itemsList'),
                        style: TextStyle(
                          color: AppTheme.getSecondaryTextColor(context),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Lista de servicios
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: widget.services.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final service = widget.services[index];
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                flex: 3,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      service.name,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: AppTheme.getPrimaryTextColor(
                                          context,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      service.type,
                                      style: TextStyle(
                                        color: AppTheme.getSecondaryTextColor(
                                          context,
                                        ),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '\$${service.value.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: AppTheme.getPrimaryTextColor(context),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 8),

                      // Información de la tarjeta seleccionada
                      if (widget.selectedCard != null) ...[
                        const SizedBox(height: 16),
                        Text(
                          AppLocalizations.of(
                            context,
                          ).translate('checkoutSummary.paymentMethod'),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.getPrimaryTextColor(context),
                          ),
                        ),
                        Row(
                          children: [
                            _getCardIcon(widget.selectedCard!.token),
                            const SizedBox(width: 8),
                            Text(
                              AppLocalizations.of(context)
                                  .translate('checkoutSummary.cardEnding')
                                  .replaceAll(
                                    '{last4}',
                                    widget.selectedCard!.token.substring(
                                      widget.selectedCard!.token.length - 4,
                                    ),
                                  ),
                              style: TextStyle(
                                color: AppTheme.getPrimaryTextColor(context),
                              ),
                            ),
                          ],
                        ),
                      ],

                      const Divider(),
                      const SizedBox(height: 16),
                      Text(
                        AppLocalizations.of(
                          context,
                        ).translate('checkoutSummary.accumulatedPoints'),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.getPrimaryTextColor(context),
                        ),
                      ),
                      // Mostrar puntos acumulados (simulación)
                      Row(
                        children: [
                          Text(
                            totalPoints > 0 ? totalPoints.toString() : '\$0.00',
                            style: TextStyle(
                              color: AppTheme.getSuccessColor(context),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            AppLocalizations.of(
                              context,
                            ).translate('checkoutSummary.inPoints'),
                            style: TextStyle(
                              color: AppTheme.getPrimaryTextColor(context),
                            ),
                          ),
                        ],
                      ),
                      if (totalPoints > 0)
                        Text(
                          AppLocalizations.of(
                            context,
                          ).translate('checkoutSummary.pointsDeducted'),
                          style: TextStyle(
                            color: AppTheme.getSecondaryTextColor(context),
                            fontSize: 12,
                          ),
                        ),
                      const SizedBox(height: 16),
                      Text(
                        AppLocalizations.of(
                          context,
                        ).translate('checkoutSummary.orderSummary'),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.getPrimaryTextColor(context),
                        ),
                      ),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(
                              context,
                            ).translate('checkoutSummary.subtotal'),
                            style: TextStyle(
                              color: AppTheme.getSecondaryTextColor(context),
                            ),
                          ),
                          BlocConsumer<BillingBloc, BillingState>(
                            listener: (context, state) {
                              // Agregar logs para depuración
                              AppLogger.info(
                                'BillingBloc state: ${state.runtimeType}',
                              );
                              if (state is BillingLoaded) {
                                AppLogger.info(
                                  'Balance cargado: ${state.balance}',
                                );
                              }
                            },
                            builder: (context, state) {
                              String subtotalText =
                                  '\$${_calculateTotal().toStringAsFixed(2)}';

                              if (state is BillingLoaded &&
                                  state.balance != null) {
                                // Usar el balance real del cliente
                                final formatter = NumberFormat.currency(
                                  symbol: '\$',
                                );
                                subtotalText = formatter.format(state.balance);
                                AppLogger.info(
                                  'Mostrando balance: $subtotalText',
                                );
                              } else {
                                AppLogger.info(
                                  'Estado no es BillingLoaded o balance es null',
                                );
                              }

                              return Text(
                                subtotalText,
                                style: TextStyle(
                                  color: AppTheme.getSecondaryTextColor(
                                    context,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(
                              context,
                            ).translate('checkoutSummary.discount'),
                            style: TextStyle(
                              color: AppTheme.getSecondaryTextColor(context),
                            ),
                          ),
                          Text(
                            '\$0.00',
                            style: TextStyle(
                              color: AppTheme.getSecondaryTextColor(context),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(
                              context,
                            ).translate('checkoutSummary.total'),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: AppTheme.getPrimaryTextColor(context),
                            ),
                          ),
                          BlocConsumer<BillingBloc, BillingState>(
                            listener: (context, state) {
                              // Agregar logs para depuración
                              AppLogger.info(
                                'Total - BillingBloc state: ${state.runtimeType}',
                              );
                              if (state is BillingLoaded) {
                                AppLogger.info(
                                  'Total - Balance cargado: ${state.balance}',
                                );
                              }
                            },
                            builder: (context, state) {
                              String totalText =
                                  '\$${_calculateTotal().toStringAsFixed(2)}';

                              if (state is BillingLoaded &&
                                  state.balance != null) {
                                // Usar el balance real del cliente
                                final formatter = NumberFormat.currency(
                                  symbol: '\$',
                                );
                                totalText = formatter.format(state.balance);
                                AppLogger.info(
                                  'Total - Mostrando balance: $totalText',
                                );
                              } else {
                                AppLogger.info(
                                  'Total - Estado no es BillingLoaded o balance es null',
                                );
                              }

                              return Text(
                                totalText,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: AppTheme.getPrimaryTextColor(context),
                                ),
                              );
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),
                      // Switch de AutoPay
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(
                              context,
                            ).translate('checkoutSummary.enableAutoPay'),
                            style: TextStyle(
                              color: AppTheme.getPrimaryTextColor(context),
                            ),
                          ),
                          Switch(
                            value: _localAutoPay,
                            onChanged: _onAutoPayChanged,
                            activeThumbColor: AppTheme.getPrimaryColor(context),
                          ),
                        ],
                      ),

                      if (totalPoints > 0) ...[
                        const SizedBox(height: 16),
                        Text(
                          AppLocalizations.of(
                            context,
                          ).translate('checkoutSummary.availablePoints'),
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: AppTheme.getPrimaryTextColor(context),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              AppLocalizations.of(context)
                                  .translate('checkoutSummary.points')
                                  .replaceAll(
                                    '{points}',
                                    totalPoints.toString(),
                                  ),
                              style: TextStyle(
                                color: AppTheme.getPrimaryTextColor(context),
                              ),
                            ),
                            Text(
                              '-\$${(totalPoints / 100).toStringAsFixed(2)}',
                              style: TextStyle(
                                color: AppTheme.getSuccessColor(context),
                              ),
                            ),
                          ],
                        ),
                      ],

                      const SizedBox(height: 50),
                      // Usar BlocBuilder para mostrar u ocultar el botón según el balance
                      BlocBuilder<BillingBloc, BillingState>(
                        builder: (context, state) {
                          // Verificar si el balance es cero
                          bool isBalanceZero = false;

                          if (state is BillingLoaded && state.balance != null) {
                            // Comprobar si el balance es cero o muy cercano a cero (para manejar errores de redondeo)
                            isBalanceZero = state.balance! <= 0.001;
                            AppLogger.info(
                              'Balance para botón: ${state.balance}, isBalanceZero: $isBalanceZero',
                            );
                          }

                          // Si el balance es cero, no mostrar el botón
                          if (isBalanceZero) {
                            return Center(
                              child: Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('checkoutSummary.noPaymentNeeded'),
                                style: TextStyle(
                                  color: AppTheme.getSuccessColor(context),
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }

                          // Si hay balance a pagar, mostrar el botón
                          return SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: isProcessing ? null : _processPayment,
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    AppTheme.getBackgroundPrimaryColor(context),
                                elevation: 5,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 18,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(32),
                                ),
                                side: BorderSide(
                                  color: AppTheme.getPrimaryColor(context),
                                  width: 2,
                                ),
                              ),
                              child: isProcessing
                                  ? const LoadingView(size: 30)
                                  : Text(
                                      AppLocalizations.of(context).translate(
                                        'checkoutSummary.makePayment',
                                      ),
                                      style: TextStyle(
                                        color:
                                            AppTheme.getPrimaryTextButtonColor(
                                          context,
                                        ),
                                        fontSize: responsiveFontSizesScreen
                                            .buttonLarge(context),
                                        fontWeight: FontWeight.w500,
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
            ),
            const Spacer(),
          ],
        ),
      ),
      bottomNavigationBar: const SafeArea(child: AdBannerWidget()),
    );
  }
}

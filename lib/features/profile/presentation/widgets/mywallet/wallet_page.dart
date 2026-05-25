import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uwifiapp/core/presentation/widgets/ad_banner_widget.dart';
import 'package:uwifiapp/core/presentation/widgets/loading_view.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/app_localizations.dart';
import '../../../../../core/utils/app_logger.dart';
import '../../../../../core/utils/responsive_font_sizes_screen.dart';
import '../../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../../auth/presentation/bloc/auth_state.dart';
import '../../../../home/presentation/bloc/service_bloc.dart';
import '../../../../home/presentation/bloc/service_event.dart';
import '../../../../home/presentation/bloc/service_state.dart';
import '../../../domain/entities/credit_card.dart';
import '../../bloc/payment_bloc.dart';
import '../../bloc/payment_event.dart';
import '../../bloc/payment_state.dart';
import '../../bloc/wallet_bloc.dart';
import '../../bloc/wallet_event.dart';
import '../../bloc/wallet_state.dart';
import 'credit_card_swiper.dart';
import 'user_circle.dart';

class WalletPage extends StatefulWidget {
  const WalletPage({super.key});

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late List<Animation<Offset>> _slideAnimations;
  late List<Animation<double>> _fadeAnimations;
  var _isProcessingCardOperation = false;

  // Método para construir los círculos de puntos
  Widget _buildPointCircle(
    String value,
    bool isActive,
    Color color,
    BuildContext context,
  ) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive ? color : AppTheme.getTertiaryColor(context),
        border: Border.all(
          color: isActive
              ? AppTheme.getTealColor(context)
              : AppTheme.getTertiaryColor(context),
          width: 4,
        ),
        boxShadow: [
          BoxShadow(
            color: isActive
                ? AppTheme.getTealColor(context).withValues(alpha: 0.3)
                : AppTheme.getTrasnparentColor(context),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Center(
        child: Text(
          value,
          style: TextStyle(
            color: AppTheme.getInfoColor(context),
            fontWeight: FontWeight.bold,
            fontSize: responsiveFontSizesScreen.bodyMedium(context),
          ),
        ),
      ),
    );
  }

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
    // Cargar usuarios afiliados, tarjetas, puntos y servicios después de que el widget se haya construido
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAffiliatedUsers();
      _loadCreditCards();
      _loadCustomerPoints();
      _loadServices();
    });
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

  void _loadCustomerPoints() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      final user = authState.user;

      // Verificar si el usuario tiene customerId y customerAfiliateId
      if (user.customerId != null && user.customerAfiliateId != null) {
        final customerAfiliateId = user.customerAfiliateId.toString();

        AppLogger.navInfo(
          'Cargando puntos del cliente para customerId: ${user.customerId}, customerAfiliateId: $customerAfiliateId',
        );

        context.read<WalletBloc>().add(
          GetCustomerPointsEvent(
            customerId: user.customerId.toString(),
            customerAfiliateId: customerAfiliateId,
          ),
        );
      } else {
        AppLogger.navError(
          'Error: El usuario no tiene customerId o customerAfiliateId asignado',
        );
      }
    }
  }

  void _loadCreditCards() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      final user = authState.user;

      // Verificar si el usuario tiene customerId
      if (user.customerId != null) {
        AppLogger.navInfo(
          'Cargando tarjetas para customerId: ${user.customerId}',
        );
        context.read<PaymentBloc>().add(
          GetCreditCardsEvent(user.customerId.toString()),
        );
      } else {
        AppLogger.navError('Error: El usuario no tiene customerId asignado');
      }
    }
  }

  void _loadServices() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      final user = authState.user;

      // Verificar si el usuario tiene customerId
      if (user.customerId != null) {
        AppLogger.navInfo(
          'Cargando servicios para customerId: ${user.customerId}',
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

  // Método para establecer una tarjeta como predeterminada
  void _setDefaultCard(CreditCard card) {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      final user = authState.user;
      if (user.customerId != null) {
        // Mostrar un diálogo de confirmación
        showDialog(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              backgroundColor: AppTheme.getCardColor(context),
              title: Text(
                AppLocalizations.of(
                  context,
                ).translate('wallet.setDefaultTitle'),
                style: TextStyle(color: AppTheme.getPrimaryTextColor(context)),
              ),
              content: Text(
                AppLocalizations.of(context)
                    .translate('wallet.setDefaultMessage')
                    .replaceAll('{cardHolder}', card.cardHolder)
                    .replaceAll('{last4}', card.last4Digits),
                style: TextStyle(
                  color: AppTheme.getSecondaryTextColor(context),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.getSecondaryTextColor(context),
                  ),
                  child: Text(
                    AppLocalizations.of(context).translate('wallet.cancel'),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();

                    // Activar la bandera para indicar que estamos procesando una operación
                    setState(() {
                      _isProcessingCardOperation = true;
                    });

                    // Mostrar un indicador de carga mientras se establece la tarjeta como predeterminada
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (loadingContext) {
                        return Center(
                          child: Material(
                            color: Colors.transparent,
                            child: Container(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 40,
                              ),
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: AppTheme.getCardColor(context),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const LoadingView(),
                                  const SizedBox(height: 16),
                                  Text(
                                    AppLocalizations.of(
                                      context,
                                    ).translate('wallet.settingDefault'),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: AppTheme.getPrimaryTextColor(
                                        context,
                                      ),
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );

                    // Disparar el evento para establecer la tarjeta como predeterminada
                    context.read<PaymentBloc>().add(
                      SetDefaultCardEvent(
                        customerId: user.customerId.toString(),
                        cardId: card.id.toString(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.getPrimaryColor(context),
                    foregroundColor: AppTheme.getLightColor(context),
                  ),
                  child: Text(
                    AppLocalizations.of(context).translate('wallet.confirm'),
                  ),
                ),
              ],
            );
          },
        );
      }
    }
  }

  // Método para eliminar una tarjeta
  void _deleteCard(CreditCard card) {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      final user = authState.user;
      if (user.customerId != null) {
        // Mostrar un diálogo de confirmación
        showDialog(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              backgroundColor: AppTheme.getCardColor(context),
              title: Text(
                AppLocalizations.of(context).translate('wallet.deleteTitle'),
                style: TextStyle(color: AppTheme.getPrimaryTextColor(context)),
              ),
              content: Text(
                AppLocalizations.of(context)
                    .translate('wallet.deleteMessage')
                    .replaceAll('{last4}', card.last4Digits),
                style: TextStyle(
                  color: AppTheme.getSecondaryTextColor(context),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.getSecondaryTextColor(context),
                  ),
                  child: Text(
                    AppLocalizations.of(context).translate('wallet.cancel'),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();

                    // Activar la bandera para indicar que estamos procesando una operación
                    setState(() {
                      _isProcessingCardOperation = true;
                    });

                    // Mostrar un indicador de carga mientras se elimina la tarjeta
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (loadingContext) {
                        return Center(
                          child: Material(
                            color: Colors.transparent,
                            child: Container(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 40,
                              ),
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: AppTheme.getCardColor(context),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const LoadingView(),
                                  const SizedBox(height: 16),
                                  Text(
                                    AppLocalizations.of(
                                      context,
                                    ).translate('wallet.deletingCard'),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: AppTheme.getPrimaryTextColor(
                                        context,
                                      ),
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );

                    // Disparar el evento para eliminar la tarjeta
                    context.read<PaymentBloc>().add(
                      DeleteCreditCardEvent(
                        customerId: user.customerId.toString(),
                        cardId: card.id.toString(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.getErrorColor(context),
                    foregroundColor: AppTheme.getLightColor(context),
                  ),
                  child: Text(
                    AppLocalizations.of(context).translate('wallet.delete'),
                  ),
                ),
              ],
            );
          },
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
          AppLocalizations.of(context).translate('wallet.title'),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: responsiveFontSizesScreen.headingSmall(context),
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppTheme.getBackgroundColor(context),
        foregroundColor: AppTheme.getPrimaryTextColor(context),
      ),
      backgroundColor: AppTheme.getBackgroundColor(context),
      body: BlocListener<PaymentBloc, PaymentState>(
        listener: (context, state) {
          // Solo procesar si estamos en medio de una operación de tarjeta
          if (!_isProcessingCardOperation) return;

          // Cerrar el diálogo de carga cuando cambie el estado
          if (state is PaymentLoaded || state is PaymentError) {
            // Resetear la bandera
            _isProcessingCardOperation = false;

            // Verificar si hay un diálogo abierto y cerrarlo
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            }

            // Mostrar mensaje de éxito o error
            if (state is PaymentLoaded) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    AppLocalizations.of(
                      context,
                    ).translate('wallet.operationSuccess'),
                    style: const TextStyle(color: Colors.white),
                  ),
                  backgroundColor: Colors.green,
                  duration: const Duration(seconds: 2),
                ),
              );
            } else if (state is PaymentError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    state.message,
                    style: const TextStyle(color: Colors.white),
                  ),
                  backgroundColor: Colors.red,
                  duration: const Duration(seconds: 3),
                ),
              );
            }
          }
        },
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Free Points Section - Animated
                const SizedBox(height: 8),
                FadeTransition(
                  opacity: _fadeAnimations[0],
                  child: SlideTransition(
                    position: _slideAnimations[0],
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(
                            context,
                          ).translate('wallet.freePoints'),
                          style: TextStyle(
                            fontSize: responsiveFontSizesScreen.bodyLarge(
                              context,
                            ),
                            fontWeight: FontWeight.w500,
                            color: AppTheme.getPrimaryTextColor(context),
                          ),
                        ),
                        const SizedBox(height: 4),
                        BlocBuilder<WalletBloc, WalletState>(
                          builder: (context, state) {
                            if (state is WalletLoaded &&
                                state.customerPoints != null) {
                              // ✅ Usar solo puntos del backend (sin puntos locales)
                              final totalPoints =
                                  state.customerPoints!.totalPointsEarned;

                              return Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '$totalPoints',
                                    style: const TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Text(
                                      AppLocalizations.of(
                                        context,
                                      ).translate('wallet.points'),
                                      style: TextStyle(
                                        fontSize: responsiveFontSizesScreen
                                            .bodyLarge(context),
                                        color: AppTheme.getPrimaryTextColor(
                                          context,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            } else if (state is WalletLoading) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 8.0),
                                  child: LoadingView(),
                                ),
                              );
                            } else if (state is WalletError) {
                              return Center(
                                child: Text(
                                  'Error: ${state.message}',
                                  style: TextStyle(
                                    color: AppTheme.getErrorColor(context),
                                  ),
                                ),
                              );
                            } else {
                              return Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '0',
                                    style: TextStyle(
                                      fontSize: responsiveFontSizesScreen
                                          .headingLarge(context),
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.getPrimaryTextColor(
                                        context,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Text(
                                      AppLocalizations.of(
                                        context,
                                      ).translate('wallet.points'),
                                      style: TextStyle(
                                        fontSize: responsiveFontSizesScreen
                                            .bodyLarge(context),
                                        color: AppTheme.getPrimaryTextColor(
                                          context,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                // My Accumulated Section - Animated
                const SizedBox(height: 18),
                FadeTransition(
                  opacity: _fadeAnimations[1],
                  child: SlideTransition(
                    position: _slideAnimations[1],
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('wallet.myAccumulated'),
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  fontSize: responsiveFontSizesScreen.bodyLarge(
                                    context,
                                  ),
                                  color: AppTheme.getPrimaryTextColor(context),
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                              ),
                            ),
                            const SizedBox(width: 6),
                            IconButton(
                              icon: Icon(
                                Icons.info_outline,
                                size: 18,
                                color: AppTheme.getSecondaryTextColor(context),
                              ),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: () {
                                // Obtener el precio base del ServiceBloc
                                final serviceState = context
                                    .read<ServiceBloc>()
                                    .state;
                                double basePrice = 38.0; // Valor por defecto

                                if (serviceState is ServiceLoaded &&
                                    serviceState.services.isNotEmpty) {
                                  try {
                                    final baseService = serviceState.services
                                        .firstWhere(
                                          (service) => service.serviceId == 1,
                                        );
                                    basePrice = baseService.value;
                                  } catch (e) {
                                    AppLogger.navInfo(
                                      'Servicio base no encontrado en Wallet, usando valor por defecto: \$basePrice',
                                    );
                                  }
                                }

                                // Calcular los precios
                                final priceMax =
                                    '\$${basePrice.toStringAsFixed(0)}';

                                final priceParams = {'priceMax': priceMax};

                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: Text(
                                      AppLocalizations.of(context).translate(
                                        'wallet.accumulatedPointsInfoTitle',
                                      ),
                                    ),
                                    content: Text(
                                      AppLocalizations.of(
                                        context,
                                      ).translateWithNamedParams(
                                        'wallet.accumulatedPointsInfoMessage',
                                        priceParams,
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(context).pop(),
                                        child: Text(
                                          AppLocalizations.of(
                                            context,
                                          ).translate('wallet.ok'),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        BlocBuilder<WalletBloc, WalletState>(
                          builder: (context, state) {
                            // Calcular el progreso basado en los dólares del cliente
                            double progress = 0.0;
                            bool isFirstActive = false;
                            bool isSecondActive = false;
                            bool isThirdActive = false;
                            bool isFourthActive = false;
                            bool isFifthActive = false;

                            if (state is WalletLoaded &&
                                state.customerPoints != null) {
                              // Usar totalDollars del backend directamente
                              final totalDollars =
                                  state.customerPoints!.totalDollars;

                              // Determinar qué círculos están activos basado en los dólares
                              isFirstActive = totalDollars >= 10.0; // $10
                              isSecondActive = totalDollars >= 20.0; // $20
                              isThirdActive = totalDollars >= 30.0; // $30
                              isFourthActive = totalDollars >= 40.0; // $40
                              isFifthActive =
                                  totalDollars >= 55.0; // Precio máximo

                              // Calcular el progreso para la línea (solo después de $20)
                              // ✅ NUEVO: La línea solo se muestra después de alcanzar $20
                              if (totalDollars < 20.0) {
                                progress =
                                    0.0; // Sin progreso visible hasta $20
                              } else if (totalDollars >= 55.0) {
                                progress = 1.0; // 100% de progreso
                              } else if (totalDollars >= 40.0) {
                                // Entre $40 y precio máximo ($40 a $55)
                                // Mapear de 0.88 a 1.0 (desde $30 hasta el final)
                                progress =
                                    0.88 +
                                    ((totalDollars - 40.0) / 15.0) * 0.12;
                              } else if (totalDollars >= 30.0) {
                                // Entre $30 y $40
                                // Mapear de 0.66 a 0.88 (desde $20 hasta $30)
                                progress =
                                    0.66 +
                                    ((totalDollars - 30.0) / 10.0) * 0.22;
                              } else if (totalDollars >= 20.0) {
                                // Entre $20 y $30
                                // Mapear de 0.0 a 0.66 (comienza en $20)
                                progress =
                                    ((totalDollars - 20.0) / 10.0) * 0.66;
                              }
                            }

                            return Container(
                              height: 80,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Línea de conexión (background)
                                  Positioned(
                                    left: 30,
                                    right: 30,
                                    child: Container(
                                      height: 4,
                                      color: Colors.grey.shade300,
                                    ),
                                  ),
                                  // Línea de progreso (foreground)
                                  Positioned(
                                    left: 30,
                                    width:
                                        (MediaQuery.of(context).size.width -
                                            76) *
                                        progress,
                                    child: Container(
                                      height: 4,
                                      color: AppTheme.getTealColor(context),
                                    ),
                                  ),
                                  // Círculos de puntos
                                  BlocBuilder<ServiceBloc, ServiceState>(
                                    builder: (context, serviceState) {
                                      // Obtener el precio del servicio base (U-Wifi Internet, serviceId = 1)
                                      double basePrice =
                                          55.0; // Valor por defecto

                                      if (serviceState is ServiceLoaded &&
                                          serviceState.services.isNotEmpty) {
                                        // Buscar el servicio con serviceId = 1 (U-Wifi Internet)
                                        try {
                                          final baseService = serviceState
                                              .services
                                              .firstWhere(
                                                (service) =>
                                                    service.serviceId == 1,
                                              );
                                          basePrice = baseService.value;
                                        } catch (e) {
                                          // Si no se encuentra el servicio con ID 1, usar el valor por defecto
                                          AppLogger.navInfo(
                                            'Servicio base no encontrado, usando valor por defecto: \$basePrice',
                                          );
                                        }
                                      }

                                      return Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          _buildPointCircle(
                                            '\$10',
                                            isFirstActive,
                                            isFirstActive
                                                ? AppTheme.getTealColor(context)
                                                : AppTheme.getDetailsGreyColor(
                                                    context,
                                                  ),
                                            context,
                                          ),
                                          _buildPointCircle(
                                            '\$20',
                                            isSecondActive,
                                            isSecondActive
                                                ? AppTheme.getTealColor(context)
                                                : AppTheme.getDetailsGreyColor(
                                                    context,
                                                  ),
                                            context,
                                          ),
                                          _buildPointCircle(
                                            '\$30',
                                            isThirdActive,
                                            isThirdActive
                                                ? AppTheme.getTealColor(context)
                                                : AppTheme.getDetailsGreyColor(
                                                    context,
                                                  ),
                                            context,
                                          ),
                                          _buildPointCircle(
                                            '\$40',
                                            isFourthActive,
                                            isFourthActive
                                                ? AppTheme.getTealColor(context)
                                                : AppTheme.getDetailsGreyColor(
                                                    context,
                                                  ),
                                            context,
                                          ),
                                          _buildPointCircle(
                                            '\$${basePrice.toStringAsFixed(0)}',
                                            isFifthActive,
                                            isFifthActive
                                                ? AppTheme.getTealColor(context)
                                                : AppTheme.getDetailsGreyColor(
                                                    context,
                                                  ),
                                            context,
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 6),
                      ],
                    ),
                  ),
                ),
                // Payment Methods Section - Animated
                const SizedBox(height: 18),
                FadeTransition(
                  opacity: _fadeAnimations[2],
                  child: SlideTransition(
                    position: _slideAnimations[2],
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      AppLocalizations.of(
                                        context,
                                      ).translate('wallet.meAndAffiliated'),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: responsiveFontSizesScreen
                                            .bodyLarge(context),
                                        color: AppTheme.getPrimaryTextColor(
                                          context,
                                        ),
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  IconButton(
                                    icon: Icon(
                                      Icons.info_outline,
                                      size: 18,
                                      color: AppTheme.getSecondaryTextColor(
                                        context,
                                      ),
                                    ),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    onPressed: () {
                                      showDialog(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          title: Text(
                                            AppLocalizations.of(
                                              context,
                                            ).translate(
                                              'wallet.affiliatedUsersInfoTitle',
                                            ),
                                          ),
                                          content: Text(
                                            AppLocalizations.of(
                                              context,
                                            ).translate(
                                              'wallet.affiliatedUsersInfoMessage',
                                            ),
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.of(context).pop(),
                                              child: Text(
                                                AppLocalizations.of(
                                                  context,
                                                ).translate('wallet.ok'),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton.icon(
                              onPressed: () {
                                Navigator.of(context).pushNamed('/adduser');
                              },
                              icon: Icon(
                                Icons.add,
                                color: AppTheme.getPrimaryColor(context),
                              ),
                              label: Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('wallet.affiliateButton'),
                                style: TextStyle(
                                  color: AppTheme.getPrimaryColor(context),
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                  color: AppTheme.getPrimaryColor(context),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        BlocBuilder<WalletBloc, WalletState>(
                          builder: (context, state) {
                            // Mostrar indicador de carga solo si no hay datos previos
                            if (state is WalletLoading &&
                                state.affiliatedUsers == null) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 8.0),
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

                            if (users.isEmpty) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8.0,
                                ),
                                child: Text(
                                  AppLocalizations.of(
                                    context,
                                  ).translate('wallet.noAffiliated'),
                                  style: TextStyle(
                                    color: AppTheme.getSecondaryTextColor(
                                      context,
                                    ),
                                  ),
                                ),
                              );
                            }

                            return SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: users
                                    .map(
                                      (user) =>
                                          UserCircle.fromAffiliatedUser(user),
                                    )
                                    .toList(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 24),
                        BlocBuilder<PaymentBloc, PaymentState>(
                          builder: (context, paymentState) {
                            // Obtener el número de tarjetas
                            int cardCount = 0;
                            if (paymentState is PaymentLoaded) {
                              cardCount = paymentState.creditCards.length;
                            }

                            return Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    '${AppLocalizations.of(context).translate('wallet.paymentMethods')}${cardCount > 0 ? ' ($cardCount)' : ''}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      fontSize: responsiveFontSizesScreen
                                          .bodyLarge(context),
                                      color: AppTheme.getPrimaryTextColor(
                                        context,
                                      ),
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 2,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                OutlinedButton.icon(
                                  onPressed: () {
                                    Navigator.of(context).pushNamed('/addcard');
                                  },
                                  icon: Icon(
                                    Icons.add,
                                    color: AppTheme.getPrimaryColor(context),
                                  ),
                                  label: Text(
                                    AppLocalizations.of(
                                      context,
                                    ).translate('wallet.addCardButton'),
                                    style: TextStyle(
                                      color: AppTheme.getPrimaryColor(context),
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(
                                      color: AppTheme.getPrimaryColor(context),
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 24),
                        BlocBuilder<PaymentBloc, PaymentState>(
                          builder: (context, state) {
                            if (state is PaymentLoading) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 16.0),
                                  child: LoadingView(),
                                ),
                              );
                            } else if (state is PaymentLoaded) {
                              final cards = state.creditCards;
                              if (cards.isEmpty) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16.0,
                                  ),
                                  child: Center(
                                    child: Text(
                                      AppLocalizations.of(
                                        context,
                                      ).translate('wallet.noCards'),
                                      style: TextStyle(
                                        fontSize: responsiveFontSizesScreen
                                            .bodyLarge(context),
                                        color: AppTheme.getSecondaryTextColor(
                                          context,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }
                              return ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxHeight:
                                      MediaQuery.of(context).size.height * 0.3,
                                  minHeight: 180,
                                ),
                                child: CreditCardSwiper(
                                  cards: cards,
                                  onSetDefault: _setDefaultCard,
                                  onDelete: _deleteCard,
                                ),
                              );
                            } else if (state is PaymentError) {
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
                                        'Error: ${state.message}',
                                        style: TextStyle(
                                          color: AppTheme.getErrorColor(
                                            context,
                                          ),
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: 8),
                                      ElevatedButton(
                                        onPressed: _loadCreditCards,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              AppTheme.getPrimaryColor(context),
                                          foregroundColor:
                                              AppTheme.getLightColor(context),
                                        ),
                                        child: Text(
                                          AppLocalizations.of(
                                            context,
                                          ).translate('wallet.retryButton'),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            } else {
                              return Center(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: Image.asset(
                                    'assets/images/profile/CreditCardUI.png',
                                    width: double.infinity,
                                    height: 180,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              );
                            }
                          },
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const SafeArea(child: AdBannerWidget()),
    );
  }
}

// El widget UserCircle se ha movido a un archivo separado

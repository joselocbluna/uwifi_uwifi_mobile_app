import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uwifiapp/core/presentation/widgets/ad_banner_widget.dart';
import 'package:uwifiapp/core/presentation/widgets/loading_view.dart';
import 'package:uwifiapp/core/theme/app_theme.dart';
import 'package:uwifiapp/core/utils/app_localizations.dart';
import 'package:uwifiapp/core/utils/responsive_font_sizes_screen.dart';

import '../../../../core/utils/app_logger.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../../data/services/customer_order_service.dart';
import '../../domain/repositories/customer_order_repository.dart';
import '../bloc/customer_order_bloc.dart';
import '../widgets/order_tracker_widget.dart';

class ModemDeliveryProgressPage extends StatefulWidget {
  const ModemDeliveryProgressPage({super.key});

  @override
  State<ModemDeliveryProgressPage> createState() =>
      _ModemDeliveryProgressPageState();
}

class _ModemDeliveryProgressPageState extends State<ModemDeliveryProgressPage>
    with SingleTickerProviderStateMixin {
  late CustomerOrderBloc _customerOrderBloc;
  late AnimationController _animationController;
  late List<Animation<double>> _fadeAnimations;
  late List<Animation<Offset>> _slideAnimations;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    AppLogger.navInfo('ModemDeliveryProgressPage initialized');

    // Configurar animaciones
    _setupAnimations();

    // Inicializar el bloc
    final supabase = Supabase.instance.client;
    final customerOrderService = CustomerOrderService(supabase);
    final customerOrderRepository = CustomerOrderRepository(
      customerOrderService,
    );
    _customerOrderBloc = CustomerOrderBloc(customerOrderRepository);

    // Obtener el usuario actual
    _getCurrentUser();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // Crear animaciones escalonadas para cada componente
    _fadeAnimations = List.generate(3, (index) {
      final start = 0.1 + (index * 0.15);
      final end = start + 0.4;
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(start, end, curve: Curves.easeOut),
        ),
      );
    });

    _slideAnimations = List.generate(3, (index) {
      final start = 0.1 + (index * 0.15);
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

    // Iniciar animaciones
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _customerOrderBloc.close();
    super.dispose();
  }

  Future<void> _getCurrentUser() async {
    try {
      // Obtener el estado actual del AuthBloc para acceder al usuario autenticado
      final authState = context.read<AuthBloc>().state;

      if (authState is AuthAuthenticated) {
        final user = authState.user;
        final userId = user.id;
        final customerId = user.customerId;

        AppLogger.navInfo('Current user ID: $userId, Customer ID: $customerId');

        if (customerId != null) {
          // Disparar el evento para obtener los pedidos con el customerId real del usuario
          _customerOrderBloc.add(FetchCustomerOrder(customerId));
        } else {
          AppLogger.navError('User does not have a customer ID assigned');
        }
      } else {
        AppLogger.navError('No user authenticated or invalid auth state');
      }
    } catch (e) {
      AppLogger.navError('Error getting current user: $e');
    }
  }

  // Método para obtener la fecha estimada de entrega (3 días después de hoy)
  String _getEstimatedDeliveryDate(BuildContext context) {
    final now = DateTime.now();
    final estimatedDate = now.add(const Duration(days: 3));

    // Obtener el locale actual de la app
    final locale = Localizations.localeOf(context);
    final languageCode = '${locale.languageCode}_${locale.countryCode}';

    // Formato: "Month Day, Year" para inglés (e.g., "September 15, 2025")
    // Formato: "Day de Month de Year" para español (e.g., "15 de septiembre de 2025")
    if (languageCode.startsWith('es')) {
      return DateFormat('d \'de\' MMMM \'de\' y', 'es').format(estimatedDate);
    } else {
      return DateFormat('MMMM d, y', 'en').format(estimatedDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsiveFontSize = ResponsiveFontSizesScreen();

    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: AppBar(
        backgroundColor: AppTheme.getBackgroundColor(context),
        elevation: 0,
        title: Text(
          AppLocalizations.of(context).translate('modemDelivery.title'),
          style: TextStyle(
            fontSize: responsiveFontSize.headingMedium(context),
            fontWeight: FontWeight.bold,
            color: AppTheme.getPrimaryColor(context),
          ),
        ),
        centerTitle: true,
        actions: [
          // Botón de refresh
          IconButton(
            icon: _isLoading
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppTheme.getPrimaryColor(context),
                      ),
                    ),
                  )
                : Icon(Icons.refresh, color: AppTheme.getPrimaryColor(context)),
            onPressed: _isLoading ? null : _refreshDeliveryStatus,
            tooltip: AppLocalizations.of(
              context,
            ).translate('modemDelivery.refresh'),
          ),
          // Botón de logout
          IconButton(
            icon: Icon(Icons.logout, color: AppTheme.getErrorColor(context)),
            onPressed: _showLogoutConfirmationDialog,
            tooltip: AppLocalizations.of(
              context,
            ).translate('modemDelivery.logout'),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Tarjeta con fecha estimada de entrega - Animated
                      FadeTransition(
                        opacity: _fadeAnimations[0],
                        child: SlideTransition(
                          position: _slideAnimations[0],
                          child: Card(
                            elevation: 2,
                            color: AppTheme.getCardColor(context),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: AppTheme.getPrimaryColor(context),
                                width: 1.5,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16.0,
                                vertical: 12.0,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.calendar_today,
                                    color: AppTheme.getPrimaryColor(context),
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
                                            'modemDelivery.estimatedDelivery',
                                          ),
                                          style: TextStyle(
                                            fontSize: responsiveFontSize
                                                .bodyMedium(context),
                                            fontWeight: FontWeight.bold,
                                            color: AppTheme.getPrimaryTextColor(
                                              context,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            Text(
                                              _getEstimatedDeliveryDate(
                                                context,
                                              ),
                                              style: TextStyle(
                                                fontSize: responsiveFontSize
                                                    .titleMedium(context),
                                                fontWeight: FontWeight.bold,
                                                color: AppTheme.getPrimaryColor(
                                                  context,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              AppLocalizations.of(
                                                context,
                                              ).translate(
                                                'modemDelivery.deliveryTime',
                                              ),
                                              style: TextStyle(
                                                fontSize: responsiveFontSize
                                                    .bodySmall(context),
                                                color:
                                                    AppTheme.getSecondaryTextColor(
                                                      context,
                                                    ),
                                                fontStyle: FontStyle.italic,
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
                      const SizedBox(height: 16),

                      // Timeline vertical con los pasos de entrega usando BlocBuilder - Animated
                      FadeTransition(
                        opacity: _fadeAnimations[1],
                        child: SlideTransition(
                          position: _slideAnimations[1],
                          child:
                              BlocBuilder<
                                CustomerOrderBloc,
                                CustomerOrderState
                              >(
                                bloc: _customerOrderBloc,
                                builder: (context, state) {
                                  if (state is CustomerOrderLoading) {
                                    return const Center(
                                      child: Padding(
                                        padding: EdgeInsets.all(32.0),
                                        child: LoadingView(),
                                      ),
                                    );
                                  } else if (state is CustomerOrderLoaded) {
                                    return OrderTrackerWidget(
                                      order: state.order,
                                    );
                                  } else if (state is CustomerOrderError) {
                                    return Center(
                                      child: Padding(
                                        padding: const EdgeInsets.all(32.0),
                                        child: Column(
                                          children: [
                                            Icon(
                                              Icons.error_outline,
                                              color: AppTheme.getErrorColor(
                                                context,
                                              ),
                                              size: 48,
                                            ),
                                            const SizedBox(height: 16),
                                            Text(
                                              AppLocalizations.of(
                                                context,
                                              ).translateWithParams(
                                                'modemDelivery.error.message',
                                                [state.message],
                                              ),
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                color: AppTheme.getErrorColor(
                                                  context,
                                                ),
                                                fontSize: responsiveFontSize
                                                    .bodyMedium(context),
                                              ),
                                            ),
                                            const SizedBox(height: 16),
                                            ElevatedButton(
                                              onPressed: _refreshDeliveryStatus,
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    AppTheme.getPrimaryColor(
                                                      context,
                                                    ),
                                                foregroundColor:
                                                    AppTheme.getInfoColor(
                                                      context,
                                                    ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 24,
                                                      vertical: 12,
                                                    ),
                                              ),
                                              child: Text(
                                                AppLocalizations.of(
                                                  context,
                                                ).translate(
                                                  'modemDelivery.error.retry',
                                                ),
                                                style: TextStyle(
                                                  fontSize: responsiveFontSize
                                                      .buttonMedium(context),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  } else {
                                    // Estado inicial o desconocido
                                    return _buildPlaceholderTimeline(
                                      context,
                                      responsiveFontSize,
                                    );
                                  }
                                },
                              ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Botón "I received my gateway" - Animated
                      FadeTransition(
                        opacity: _fadeAnimations[2],
                        child: SlideTransition(
                          position: _slideAnimations[2],
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32.0,
                            ),
                            child: ElevatedButton(
                              onPressed: _showReceivedGatewayDialog,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.getPrimaryColor(
                                  context,
                                ),
                                foregroundColor: AppTheme.getInfoColor(context),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                elevation: 3,
                              ),
                              child: Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('modemDelivery.receivedButton'),
                                style: TextStyle(
                                  fontSize: responsiveFontSize.buttonMedium(
                                    context,
                                  ),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Texto "I have not received my gateway yet" - Animated
                      FadeTransition(
                        opacity: _fadeAnimations[2],
                        child: SlideTransition(
                          position: _slideAnimations[2],
                          child: Center(
                            child: TextButton(
                              onPressed: _showNotReceivedGatewayDialog,
                              child: Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('modemDelivery.notReceivedButton'),
                                style: TextStyle(
                                  decoration: TextDecoration.underline,
                                  fontSize: responsiveFontSize.bodyMedium(
                                    context,
                                  ),
                                  color: AppTheme.getSecondaryTextColor(
                                    context,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const SafeArea(child: AdBannerWidget()),
    );
  }

  // Widget para mostrar un timeline de placeholder mientras se carga
  Widget _buildPlaceholderTimeline(
    BuildContext context,
    ResponsiveFontSizesScreen responsiveFontSize,
  ) {
    // Definición de los pasos del tracking según el mockup
    final List<Map<String, dynamic>> trackingSteps = [
      {
        'title': AppLocalizations.of(
          context,
        ).translate('modemDelivery.steps.orderPlaced'),
        'icon': Icons.check_circle_outline,
        'status': 'completed',
      },
      {
        'title': AppLocalizations.of(
          context,
        ).translate('modemDelivery.steps.waitingEquipment'),
        'icon': Icons.settings,
        'status': 'completed',
      },
      {
        'title': AppLocalizations.of(
          context,
        ).translate('modemDelivery.steps.waitingPackaging'),
        'icon': Icons.inventory_2_outlined,
        'status': 'completed',
      },
      {
        'title': AppLocalizations.of(
          context,
        ).translate('modemDelivery.steps.waitingDelivery'),
        'icon': Icons.local_shipping_outlined,
        'status': 'completed',
      },
      {
        'title': AppLocalizations.of(
          context,
        ).translate('modemDelivery.steps.onTheWay'),
        'icon': Icons.directions_bus_outlined,
        'status': 'active',
      },
      {
        'title': AppLocalizations.of(
          context,
        ).translate('modemDelivery.steps.delivered'),
        'icon': Icons.home_outlined,
        'status': 'pending',
      },
    ];

    return Column(
      children: List.generate(trackingSteps.length, (index) {
        final step = trackingSteps[index];
        final isLast = index == trackingSteps.length - 1;

        // Determinar el color según el estado
        Color circleColor;
        switch (step['status']) {
          case 'completed':
            circleColor = AppTheme.getPrimaryColor(context);
            break;
          case 'active':
            circleColor = AppTheme.getPrimaryColor(context);
            break;
          case 'pending':
          default:
            circleColor = AppTheme.getDetailsGreyColor(context);
            break;
        }

        return Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Círculo con icono
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: circleColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    step['icon'],
                    color: AppTheme.getInfoColor(context),
                    size: 30,
                  ),
                ),
                const SizedBox(width: 16),
                // Texto del paso
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      step['title'],
                      style: TextStyle(
                        fontSize: responsiveFontSize.bodyMedium(context),
                        fontWeight: step['status'] == 'active'
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: step['status'] == 'pending'
                            ? AppTheme.getSecondaryTextColor(context)
                            : AppTheme.getPrimaryTextColor(context),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // Línea conectora vertical (excepto para el último elemento)
            if (!isLast)
              Padding(
                padding: const EdgeInsets.only(left: 30),
                child: Container(
                  height: 40,
                  width: 2,
                  color: step['status'] == 'pending'
                      ? AppTheme.getDetailsGreyColor(context)
                      : AppTheme.getPrimaryColor(context),
                ),
              ),
          ],
        );
      }),
    );
  }

  // Método para refrescar el estado de entrega
  Future<void> _refreshDeliveryStatus() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Obtener el estado actual del AuthBloc para acceder al usuario autenticado
      final authState = context.read<AuthBloc>().state;

      if (authState is AuthAuthenticated && authState.user.customerId != null) {
        // Disparar el evento para refrescar los pedidos con el customerId real del usuario
        _customerOrderBloc.add(
          RefreshCustomerOrder(authState.user.customerId!),
        );
      } else {
        AppLogger.navError(
          'No se pudo obtener el customerId para refrescar los datos',
        );
      }

      // Simular un tiempo de carga
      await Future.delayed(const Duration(seconds: 1));
    } catch (e) {
      AppLogger.navError('Error refreshing delivery status: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Método para mostrar el diálogo de confirmación de logout
  void _showLogoutConfirmationDialog() {
    final responsiveFontSize = ResponsiveFontSizesScreen();

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.getCardColor(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            AppLocalizations.of(
              context,
            ).translate('modemDelivery.dialogs.logout.title'),
            style: TextStyle(
              fontSize: responsiveFontSize.dialogTitle(context),
              fontWeight: FontWeight.bold,
              color: AppTheme.getPrimaryTextColor(context),
            ),
          ),
          content: Text(
            AppLocalizations.of(
              context,
            ).translate('modemDelivery.dialogs.logout.message'),
            style: TextStyle(
              fontSize: responsiveFontSize.dialogContent(context),
              color: AppTheme.getSecondaryTextColor(context),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                AppLocalizations.of(
                  context,
                ).translate('modemDelivery.dialogs.logout.cancel'),
                style: TextStyle(
                  fontSize: responsiveFontSize.buttonMedium(context),
                  color: AppTheme.getSecondaryTextColor(context),
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _logout();
              },
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.getErrorColor(context),
              ),
              child: Text(
                AppLocalizations.of(
                  context,
                ).translate('modemDelivery.dialogs.logout.confirm'),
                style: TextStyle(
                  fontSize: responsiveFontSize.buttonMedium(context),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // Método para realizar el logout
  void _logout() {
    context.read<AuthBloc>().add(LogoutRequested());
  }

  // Método para mostrar el diálogo de confirmación de recepción del gateway
  void _showReceivedGatewayDialog() {
    final responsiveFontSize = ResponsiveFontSizesScreen();

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.getCardColor(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            AppLocalizations.of(
              context,
            ).translate('modemDelivery.dialogs.received.title'),
            style: TextStyle(
              fontSize: responsiveFontSize.dialogTitle(context),
              fontWeight: FontWeight.bold,
              color: AppTheme.getPrimaryTextColor(context),
            ),
          ),
          content: Text(
            AppLocalizations.of(
              context,
            ).translate('modemDelivery.dialogs.received.message'),
            style: TextStyle(
              fontSize: responsiveFontSize.dialogContent(context),
              color: AppTheme.getSecondaryTextColor(context),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                AppLocalizations.of(
                  context,
                ).translate('modemDelivery.dialogs.received.cancel'),
                style: TextStyle(
                  fontSize: responsiveFontSize.buttonMedium(context),
                  color: AppTheme.getSecondaryTextColor(context),
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _handleGatewayReceived();
              },
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.getPrimaryColor(context),
              ),
              child: Text(
                AppLocalizations.of(
                  context,
                ).translate('modemDelivery.dialogs.received.confirm'),
                style: TextStyle(
                  fontSize: responsiveFontSize.buttonMedium(context),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // Método para manejar la confirmación de recepción del gateway
  void _handleGatewayReceived() {
    // Verificar si el estado actual es "Order Finished"
    final state = _customerOrderBloc.state;
    if (state is CustomerOrderLoaded &&
        state.order.orderStatus.lastStatus == 'Order Finished') {
      // Redirigir al usuario a la página principal
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
      );
    } else {
      // Mostrar mensaje de que aún no está entregado
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(
                context,
              ).translate('modemDelivery.snackbar.notDelivered'),
              style: TextStyle(
                fontSize: ResponsiveFontSizesScreen().snackBarText(context),
              ),
            ),
            backgroundColor: AppTheme.getWarningColor(context),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }

  // Método para mostrar el diálogo cuando el usuario no ha recibido el gateway
  void _showNotReceivedGatewayDialog() {
    final responsiveFontSize = ResponsiveFontSizesScreen();

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.getCardColor(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            AppLocalizations.of(
              context,
            ).translate('modemDelivery.dialogs.notReceived.title'),
            style: TextStyle(
              fontSize: responsiveFontSize.dialogTitle(context),
              fontWeight: FontWeight.bold,
              color: AppTheme.getPrimaryTextColor(context),
            ),
          ),
          content: Text(
            AppLocalizations.of(
              context,
            ).translate('modemDelivery.dialogs.notReceived.message'),
            style: TextStyle(
              fontSize: responsiveFontSize.dialogContent(context),
              color: AppTheme.getSecondaryTextColor(context),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                AppLocalizations.of(
                  context,
                ).translate('modemDelivery.dialogs.notReceived.cancel'),
                style: TextStyle(
                  fontSize: responsiveFontSize.buttonMedium(context),
                  color: AppTheme.getSecondaryTextColor(context),
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _callSupportTeam();
              },
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.getPrimaryColor(context),
              ),
              child: Text(
                AppLocalizations.of(
                  context,
                ).translate('modemDelivery.dialogs.notReceived.confirm'),
                style: TextStyle(
                  fontSize: responsiveFontSize.buttonMedium(context),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // Método para llamar al equipo de soporte
  void _callSupportTeam() async {
    const String supportPhoneNumber =
        '+1-800-123-4567'; // Número de teléfono de prueba
    // Eliminar cualquier carácter no numérico del número de teléfono
    final cleanedNumber = supportPhoneNumber.replaceAll(RegExp(r'[^0-9]'), '');

    // Crear la URI para abrir la aplicación de llamadas sin iniciar la llamada
    final Uri launchUri = Uri.parse('tel:$cleanedNumber');
    try {
      // Abrir la aplicación de llamadas
      await launchUrl(launchUri, mode: LaunchMode.externalApplication);
    } catch (e) {
      AppLogger.navError('Error launching phone call: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(
                context,
              ).translate('modemDelivery.snackbar.callError'),
              style: TextStyle(
                fontSize: ResponsiveFontSizesScreen().snackBarText(context),
              ),
            ),
            backgroundColor: AppTheme.getErrorColor(context),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }
}

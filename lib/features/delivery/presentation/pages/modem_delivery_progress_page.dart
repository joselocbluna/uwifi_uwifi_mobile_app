import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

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

class _ModemDeliveryProgressPageState extends State<ModemDeliveryProgressPage> {
  late CustomerOrderBloc _customerOrderBloc;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    AppLogger.navInfo('ModemDeliveryProgressPage initialized');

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

  @override
  void dispose() {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Gateway Tracking',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
        centerTitle: true,
        actions: [
          // Botón de refresh
          IconButton(
            icon: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _refreshDeliveryStatus,
          ),
          // Botón de logout
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            onPressed: _showLogoutConfirmationDialog,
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
                      // Tarjeta con fecha estimada de entrega
                      Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: const BorderSide(color: Colors.green),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.calendar_today,
                                color: Colors.green,
                                size: 22,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Estimated Delivery Date',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        const Text(
                                          'September 15, 2025', // Fecha placeholder
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.green,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '(9:00 AM - 5:00 PM)',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[600],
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
                      const SizedBox(height: 16),

                      // Timeline vertical con los pasos de entrega usando BlocBuilder
                      BlocBuilder<CustomerOrderBloc, CustomerOrderState>(
                        bloc: _customerOrderBloc,
                        builder: (context, state) {
                          if (state is CustomerOrderLoading) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(32.0),
                                child: CircularProgressIndicator(),
                              ),
                            );
                          } else if (state is CustomerOrderLoaded) {
                            return OrderTrackerWidget(order: state.order);
                          } else if (state is CustomerOrderError) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(32.0),
                                child: Column(
                                  children: [
                                    const Icon(
                                      Icons.error_outline,
                                      color: Colors.red,
                                      size: 48,
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'Error: ${state.message}',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(color: Colors.red),
                                    ),
                                    const SizedBox(height: 16),
                                    ElevatedButton(
                                      onPressed: _refreshDeliveryStatus,
                                      child: const Text('Retry'),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          } else {
                            // Estado inicial o desconocido
                            return _buildPlaceholderTimeline();
                          }
                        },
                      ),

                      const SizedBox(height: 16),

                      // Botón "I received my gateway"
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32.0),
                        child: ElevatedButton(
                          onPressed: () {
                            _showReceivedGatewayDialog();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: const Text(
                            'I received my gateway',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Texto "I have not received my gateway yet"
                      Center(
                        child: TextButton(
                          onPressed: () {
                            _showNotReceivedGatewayDialog();
                          },
                          child: const Text(
                            'I have not received my gateway yet',
                            style: TextStyle(
                              decoration: TextDecoration.underline,
                              fontSize: 16,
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
    );
  }

  // Widget para mostrar un timeline de placeholder mientras se carga
  Widget _buildPlaceholderTimeline() {
    // Definición de los pasos del tracking según el mockup
    final List<Map<String, dynamic>> trackingSteps = [
      {
        'title': 'Order Placed',
        'icon': Icons.check_circle_outline,
        'status': 'completed',
      },
      {
        'title': 'Waiting for Equipment Assignment',
        'icon': Icons.settings,
        'status': 'completed',
      },
      {
        'title': 'Waiting for Packaging',
        'icon': Icons.inventory_2_outlined,
        'status': 'completed',
      },
      {
        'title': 'Waiting for Delivery',
        'icon': Icons.local_shipping_outlined,
        'status': 'completed',
      },
      {
        'title': 'On the Way',
        'icon': Icons.directions_bus_outlined,
        'status': 'active',
      },
      {'title': 'Delivered', 'icon': Icons.home_outlined, 'status': 'pending'},
    ];

    return Column(
      children: List.generate(trackingSteps.length, (index) {
        final step = trackingSteps[index];
        final isLast = index == trackingSteps.length - 1;

        // Determinar el color según el estado
        Color circleColor;
        switch (step['status']) {
          case 'completed':
            circleColor = Colors.green;
            break;
          case 'active':
            circleColor = Colors.green;
            break;
          case 'pending':
          default:
            circleColor = Colors.grey.shade300;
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
                  child: Icon(step['icon'], color: Colors.white, size: 30),
                ),
                const SizedBox(width: 16),
                // Texto del paso
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      step['title'],
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: step['status'] == 'active'
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: step['status'] == 'pending'
                            ? Colors.grey
                            : Colors.black87,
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
                      ? Colors.grey.shade300
                      : Colors.green,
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
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _logout();
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Logout'),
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
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Did You Receive Your Gateway?'),
          content: const Text(
            'Please confirm if you have received your package so we can complete the delivery process and grant you access to the app.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _handleGatewayReceived();
              },
              style: TextButton.styleFrom(foregroundColor: Colors.blue),
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );
  }

  // Método para manejar la confirmación de recepción del gateway
  void _handleGatewayReceived() {
    // Verificar si el estado actual es "Delivered"
    final state = _customerOrderBloc.state;
    if (state is CustomerOrderLoaded &&
        state.order.orderStatus.lastStatus == 'Delivered') {
      // Redirigir al usuario a la página principal
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
      );
    } else {
      // Mostrar mensaje de que aún no está entregado
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Your gateway is not marked as delivered yet. Please wait for delivery confirmation.',
          ),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  // Método para mostrar el diálogo cuando el usuario no ha recibido el gateway
  void _showNotReceivedGatewayDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('We\'re Sorry to Hear That'),
          content: const Text(
            'We\'re sorry your package hasn\'t arrived yet. By clicking "Confirm," you\'ll be connected directly to our support team by phone. We\'re here to help and will do our best to resolve the issue as quickly as possible.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _callSupportTeam();
              },
              style: TextButton.styleFrom(foregroundColor: Colors.blue),
              child: const Text('Confirm'),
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
          const SnackBar(
            content: Text(
              'Error launching phone call. Please contact support manually.',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

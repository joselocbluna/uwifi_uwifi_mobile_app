import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';

class ModemDeliveryProgressPage extends StatefulWidget {
  const ModemDeliveryProgressPage({super.key});

  @override
  State<ModemDeliveryProgressPage> createState() => _ModemDeliveryProgressPageState();
}

class _ModemDeliveryProgressPageState extends State<ModemDeliveryProgressPage> {
  // Estado actual del proceso de entrega (se actualizará con la API en el futuro)
  int _currentStep = 1;
  bool _isLoading = false;
  final List<String> _stepTitles = [
    'Pedido confirmado',
    'Módem en preparación',
    'Módem en tránsito',
    'Entrega programada',
    'Módem entregado',
  ];

  @override
  void initState() {
    super.initState();
    AppLogger.navInfo('ModemDeliveryProgressPage initialized');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Estado de entrega'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '¡Tu módem está en camino!',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Estamos preparando todo para que puedas disfrutar de tu conexión UWIFI.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 32),
              Expanded(
                child: Stepper(
                  currentStep: _currentStep,
                  controlsBuilder: (context, details) {
                    // No mostrar botones de control
                    return const SizedBox.shrink();
                  },
                  steps: List.generate(
                    _stepTitles.length,
                    (index) => Step(
                      title: Text(_stepTitles[index]),
                      content: Text(
                        _getStepContent(index),
                        style: const TextStyle(color: Colors.grey),
                      ),
                      isActive: index <= _currentStep,
                      state: _getStepState(index),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: ElevatedButton(
                  onPressed: _isLoading ? null : () => _refreshDeliveryStatus(),
                  child: _isLoading
                      ? const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                            SizedBox(width: 10),
                            Text('Actualizando...'),
                          ],
                        )
                      : const Text('Actualizar estado'),
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: SizedBox(
                  width: 180,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                      ),
                    ),
                    onPressed: () {
                      _showLogoutDialog(context);
                    },
                    child: const Text(
                      'Log Out',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              // Agregamos espacio adicional para evitar que el botón de Logout quede tapado
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // Obtener el contenido descriptivo para cada paso
  String _getStepContent(int step) {
    switch (step) {
      case 0:
        return 'Hemos recibido tu pedido y estamos procesándolo.';
      case 1:
        return 'Estamos preparando tu módem con la configuración personalizada.';
      case 2:
        return 'Tu módem está en camino hacia tu dirección de entrega.';
      case 3:
        return 'La entrega está programada para los próximos días.';
      case 4:
        return '¡Tu módem ha sido entregado! Ahora puedes disfrutar de UWIFI.';
      default:
        return '';
    }
  }

  // Determinar el estado visual de cada paso
  StepState _getStepState(int step) {
    if (step < _currentStep) {
      return StepState.complete;
    } else if (step == _currentStep) {
      return StepState.editing;
    } else {
      return StepState.indexed;
    }
  }

  // Método para actualizar el estado de entrega (simulado por ahora)
  Future<void> _refreshDeliveryStatus() async {
    if (_isLoading) return;
    
    setState(() {
      _isLoading = true;
    });
    
    try {
      // Aquí se llamaría a la API para obtener el estado actual
      AppLogger.navInfo('Actualizando estado de entrega del módem');
      
      // Simulamos una llamada a la API
      await Future.delayed(const Duration(seconds: 2));
      
      // Simulamos una actualización del estado (avanzar un paso si no está en el último)
      setState(() {
        if (_currentStep < _stepTitles.length - 1) {
          _currentStep++;
        }
      });
      
      // Mostramos un mensaje de éxito
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Estado de entrega actualizado'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      AppLogger.navError('Error al actualizar estado de entrega: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al actualizar el estado'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
  
  // Método para mostrar el diálogo de confirmación de logout
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthBloc>().add(LogoutRequested());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }
}

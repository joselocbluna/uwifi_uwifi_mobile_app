import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../../features/auth/presentation/bloc/auth_state.dart';
import '../../../features/notifications/presentation/bloc/notification_bloc.dart';
import '../../../features/notifications/presentation/bloc/notification_event.dart';
import '../../utils/app_logger.dart';

/// Widget que inicializa la suscripción a notificaciones en tiempo real
/// cuando el usuario está autenticado
class NotificationRealtimeInitializer extends StatefulWidget {
  final Widget child;

  const NotificationRealtimeInitializer({
    required this.child,
    super.key,
  });

  @override
  State<NotificationRealtimeInitializer> createState() =>
      _NotificationRealtimeInitializerState();
}

class _NotificationRealtimeInitializerState
    extends State<NotificationRealtimeInitializer> {
  bool _isSubscribed = false;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, authState) {
        AppLogger.navInfo(
          '🔔 NotificationRealtimeInitializer - AuthState: ${authState.runtimeType}',
        );

        if (authState is AuthAuthenticated && !_isSubscribed) {
          final customerId = authState.user.customerAfiliateId;

          if (customerId != null) {
            AppLogger.navInfo(
              '🔔 Usuario autenticado con customerAfiliateId: $customerId',
            );
            AppLogger.navInfo(
              '🔔 Suscribiendo a notificaciones en tiempo real...',
            );

            // Suscribirse a notificaciones en tiempo real
            context.read<NotificationBloc>().add(
                  SubscribeToRealtimeEvent(customerId),
                );

            // Cargar notificaciones existentes
            context.read<NotificationBloc>().add(
                  LoadNotificationsEvent(customerId),
                );

            _isSubscribed = true;

            AppLogger.navInfo(
              '✅ Suscripción a notificaciones en tiempo real completada',
            );
          } else {
            AppLogger.navInfo(
              '⚠️ Usuario autenticado pero sin customerAfiliateId',
            );
          }
        } else if (authState is! AuthAuthenticated && _isSubscribed) {
          AppLogger.navInfo(
            '🔔 Usuario desautenticado, marcando como no suscrito',
          );
          _isSubscribed = false;
        }
      },
      child: widget.child,
    );
  }
}

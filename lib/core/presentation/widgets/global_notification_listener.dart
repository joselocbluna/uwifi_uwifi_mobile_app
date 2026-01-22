import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../features/notifications/presentation/bloc/notification_bloc.dart';
import '../../../features/notifications/presentation/bloc/notification_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_logger.dart';

/// Widget global que escucha las notificaciones en tiempo real
/// y muestra un SnackBar en cualquier pantalla de la aplicación
class GlobalNotificationListener extends StatefulWidget {
  final Widget child;

  const GlobalNotificationListener({required this.child, super.key});

  @override
  State<GlobalNotificationListener> createState() =>
      _GlobalNotificationListenerState();
}

class _GlobalNotificationListenerState
    extends State<GlobalNotificationListener> {
  @override
  void initState() {
    super.initState();
    AppLogger.navInfo('🔔 GlobalNotificationListener - initState() llamado');
  }

  @override
  Widget build(BuildContext context) {
    AppLogger.navInfo('🔔 GlobalNotificationListener - build() llamado');

    return BlocListener<NotificationBloc, NotificationState>(
      listener: (context, state) {
        AppLogger.navInfo(
          '🔔 GlobalNotificationListener - Estado recibido: ${state.runtimeType}',
        );

        // Mostrar SnackBar cuando se recibe una nueva notificación
        if (state is NewNotificationReceived) {
          AppLogger.navInfo('🔔 Nueva notificación recibida globalmente');
          AppLogger.navInfo('📑 Tipo: ${state.notification.categoryType}');
          AppLogger.navInfo('💬 Mensaje: ${state.notification.message}');
          AppLogger.navInfo(
            '🆔 Notification ID: ${state.notification.notificationId}',
          );
          AppLogger.navInfo('👤 Customer FK: ${state.notification.customerFk}');
          AppLogger.navInfo('📊 Estado: ${state.notification.isRead ? "read" : "unread"}');
          AppLogger.navInfo('🆕 Es nueva: ${state.notification.isNew}');
          AppLogger.navInfo('📅 Creada: ${state.notification.createdAt}');
          AppLogger.navInfo('🔔 Vibrando dispositivo...');

          // Vibrar el dispositivo con feedback más fuerte
          HapticFeedback.heavyImpact();

          // Vibración adicional para asegurar que se sienta
          Future.delayed(const Duration(milliseconds: 100), () {
            HapticFeedback.heavyImpact();
          });

          AppLogger.navInfo('🔔 Vibración ejecutada');

          // Mostrar SnackBar flotante con la notificación
          try {
            AppLogger.navInfo('🔔 Intentando mostrar SnackBar...');

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.getBackgroundPrimaryColor(context),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppTheme.getPrimaryColor(context),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.getBackgroundPrimaryColor(
                          context,
                        ).withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.getIconColor(
                            context,
                          ).withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.notifications_active,
                          color: AppTheme.getIconColor(context),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              state.notification.categoryName,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: AppTheme.getPrimaryTextButtonColor(
                                  context,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              state.notification.message,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppTheme.getPrimaryTextColor(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: Icon(
                          Icons.close,
                          color: AppTheme.getIconColor(context),
                          size: 20,
                        ),
                        onPressed: () {
                          AppLogger.navInfo(
                            '🔔 Usuario cerró el SnackBar de notificación',
                          );
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        },
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),
                backgroundColor: Colors.transparent,
                elevation: 0,
                behavior: SnackBarBehavior.floating,
                duration: const Duration(seconds: 5),
                margin: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
              ),
            );

            AppLogger.navInfo(
              '🔔 SnackBar de notificación mostrado globalmente',
            );
          } catch (e, stackTrace) {
            AppLogger.navError(
              '❌ Error al mostrar SnackBar de notificación: $e',
            );
            AppLogger.navError('Stack trace: $stackTrace');
          }
        }
      },
      child: widget.child,
    );
  }
}

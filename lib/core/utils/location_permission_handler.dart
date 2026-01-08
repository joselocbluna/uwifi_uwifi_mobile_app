import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import 'app_logger.dart';

/// Clase para manejar los permisos de ubicación de manera centralizada
class LocationPermissionHandler {
  /// Solicita permisos de ubicación con un diálogo amigable
  ///
  /// Retorna `true` si los permisos fueron concedidos, `false` en caso contrario
  static Future<bool> requestPermission(BuildContext context) async {
    try {
      AppLogger.navInfo(
        'LocationPermissionHandler - Verificando si el servicio de ubicación está habilitado',
      );

      // Verificar si el servicio de ubicación está habilitado
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // Mostrar diálogo para habilitar el servicio de ubicación
        if (!context.mounted) return false;
        final bool shouldOpenSettings = await _showLocationServiceDialog(
          context,
          'Servicio de ubicación desactivado',
          'Para actualizar la ubicación de tu router, necesitamos que actives el servicio de ubicación de tu dispositivo.',
        );

        if (shouldOpenSettings) {
          await Geolocator.openLocationSettings();
          // Verificar nuevamente después de que el usuario regrese de la configuración
          serviceEnabled = await Geolocator.isLocationServiceEnabled();
          if (!serviceEnabled) {
            AppLogger.navError(
              'LocationPermissionHandler - Servicio de ubicación sigue desactivado después de abrir configuración',
            );
            return false;
          }
        } else {
          AppLogger.navError(
            'LocationPermissionHandler - Usuario rechazó activar el servicio de ubicación',
          );
          return false;
        }
      }

      // Verificar permisos actuales
      LocationPermission permission = await Geolocator.checkPermission();
      AppLogger.navInfo(
        'LocationPermissionHandler - Estado actual de permisos: $permission',
      );

      if (permission == LocationPermission.denied) {
        // Mostrar diálogo explicativo antes de solicitar permisos
        if (!context.mounted) return false;
        final bool shouldRequest = await _showPermissionExplanationDialog(
          context,
          'Permiso de ubicación',
          'Necesitamos acceder a tu ubicación para actualizar la posición de tu router cuando estés conectado a tu red Wi-Fi. Esto nos ayuda a mejorar nuestro servicio y asistencia.',
        );

        if (shouldRequest) {
          // Solicitar permiso
          permission = await Geolocator.requestPermission();
          if (permission == LocationPermission.denied) {
            AppLogger.navError(
              'LocationPermissionHandler - Permiso de ubicación denegado',
            );
            return false;
          }
        } else {
          AppLogger.navError(
            'LocationPermissionHandler - Usuario rechazó solicitar permisos',
          );
          return false;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        // Mostrar diálogo para abrir configuración de la app
        if (!context.mounted) return false;
        final bool
        shouldOpenSettings = await _showPermissionDeniedForeverDialog(
          context,
          'Permiso de ubicación denegado permanentemente',
          'Has denegado permanentemente el permiso de ubicación. Para actualizar la ubicación de tu router, necesitamos que habilites este permiso en la configuración de la aplicación.',
        );

        if (shouldOpenSettings) {
          await Geolocator.openAppSettings();
          // Verificar nuevamente después de que el usuario regrese de la configuración
          permission = await Geolocator.checkPermission();
          if (permission == LocationPermission.denied ||
              permission == LocationPermission.deniedForever) {
            AppLogger.navError(
              'LocationPermissionHandler - Permiso sigue denegado después de abrir configuración',
            );
            return false;
          }
        } else {
          AppLogger.navError(
            'LocationPermissionHandler - Usuario rechazó abrir configuración',
          );
          return false;
        }
      }

      // Si llegamos aquí, los permisos fueron concedidos
      AppLogger.navInfo(
        'LocationPermissionHandler - Permisos de ubicación concedidos: $permission',
      );
      return permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always;
    } catch (e) {
      AppLogger.navError(
        'LocationPermissionHandler - Error al solicitar permisos: $e',
      );
      return false;
    }
  }

  /// Muestra un diálogo para explicar por qué se necesita el permiso de ubicación
  static Future<bool> _showPermissionExplanationDialog(
    BuildContext context,
    String title,
    String message,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              child: const Text('No permitir'),
              onPressed: () {
                Navigator.of(context).pop(false);
              },
            ),
            TextButton(
              child: const Text('Permitir'),
              onPressed: () {
                Navigator.of(context).pop(true);
              },
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  /// Muestra un diálogo cuando el servicio de ubicación está desactivado
  static Future<bool> _showLocationServiceDialog(
    BuildContext context,
    String title,
    String message,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () {
                Navigator.of(context).pop(false);
              },
            ),
            TextButton(
              child: const Text('Abrir configuración'),
              onPressed: () {
                Navigator.of(context).pop(true);
              },
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  /// Muestra un diálogo cuando el permiso ha sido denegado permanentemente
  static Future<bool> _showPermissionDeniedForeverDialog(
    BuildContext context,
    String title,
    String message,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () {
                Navigator.of(context).pop(false);
              },
            ),
            TextButton(
              child: const Text('Abrir configuración'),
              onPressed: () {
                Navigator.of(context).pop(true);
              },
            ),
          ],
        );
      },
    );

    return result ?? false;
  }
}

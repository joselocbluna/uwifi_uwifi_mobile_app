import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uwifiapp/core/api/postgrest_api_client.dart';

import '../../../../core/utils/app_logger.dart';
import '../../../../core/utils/location_permission_handler.dart';
import '../../domain/entities/gateway_info.dart';

/// Servicio para detectar si el usuario está conectado a su gateway y actualizar
/// la ubicación del router en Supabase.
class RouterLocationService {
  final NetworkInfo _networkInfo = NetworkInfo();
  final PostgrestApiClient _apiClient;
  final BuildContext? _context;

  // Clave para almacenar la última fecha de actualización
  static const String _lastUpdateKey = 'last_router_location_update';

  RouterLocationService({
    required PostgrestApiClient apiClient,
    BuildContext? context,
  }) : _apiClient = apiClient,
       _context = context;

  /// Verifica si el usuario está conectado a su gateway y actualiza la ubicación
  /// si es necesario. Retorna true si se actualizó la ubicación.
  Future<bool> checkAndUpdateRouterLocation({
    required GatewayInfo gatewayInfo,
    required String serialNumber,
  }) async {
    try {
      // Verificar si han pasado 7 días desde la última actualización
      if (!await _shouldUpdate()) {
        AppLogger.navInfo(
          'No es necesario actualizar la ubicación del router todavía',
        );
        return false;
      }
      AppLogger.navInfo('Es momento de actualizar la ubicación del router');

      // 2. Obtener el SSID actual
      final String? currentSsid = await _networkInfo.getWifiName();
      if (currentSsid == null) {
        AppLogger.navError(
          'No se pudo obtener el SSID actual, no es posible verificar la conexión al gateway',
        );
        return false;
      }

      // 3. Comparar el SSID actual con los SSIDs del gateway
      final String normalizedCurrentSsid = _normalizeSSID(currentSsid);
      final String normalized24GSsid = _normalizeSSID(gatewayInfo.wifi24GName);
      final String normalized5GSsid = _normalizeSSID(gatewayInfo.wifi5GName);

      AppLogger.navInfo(
        'Verificando conexión al gateway. SSID actual: $normalizedCurrentSsid, '
        'Gateway SSIDs: $normalized24GSsid, $normalized5GSsid',
      );

      // Verificar si el usuario está conectado a su gateway
      final bool isConnectedToGateway =
          normalizedCurrentSsid == normalized24GSsid ||
          normalizedCurrentSsid == normalized5GSsid;

      if (!isConnectedToGateway) {
        AppLogger.navInfo(
          'El usuario no está conectado a su gateway. SSID actual: $normalizedCurrentSsid, '
          'Gateway SSIDs: $normalized24GSsid, $normalized5GSsid',
        );
        return false;
      }

      AppLogger.navInfo(
        'Usuario conectado a su gateway. Procediendo con la actualización de ubicación.',
      );

      // 4. Obtener la ubicación actual
      AppLogger.navInfo(
        'checkAndUpdateRouterLocation - Verificando permisos de ubicación',
      );
      final bool hasPermission = await _checkLocationPermission();
      if (!hasPermission) {
        AppLogger.navError(
          'checkAndUpdateRouterLocation - No se tienen permisos de ubicación',
        );
        return false;
      }

      AppLogger.navInfo(
        'checkAndUpdateRouterLocation - Permisos de ubicación concedidos, obteniendo posición',
      );
      try {
        final Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );

        AppLogger.navInfo(
          'checkAndUpdateRouterLocation - Posición obtenida: ${position.latitude}, ${position.longitude}',
        );

        // 5. Actualizar la tabla router_detail en Supabase
        AppLogger.navInfo(
          'checkAndUpdateRouterLocation - Llamando a _updateRouterLocation',
        );
        await _updateRouterLocation(
          serialNumber: serialNumber,
          latitude: position.latitude,
          longitude: position.longitude,
        );

        // 6. Guardar la fecha de actualización
        AppLogger.navInfo(
          'checkAndUpdateRouterLocation - Guardando fecha de actualización',
        );
        await _saveLastUpdateTime();

        AppLogger.navInfo(
          'checkAndUpdateRouterLocation - Ubicación del router actualizada. Lat: ${position.latitude}, Lng: ${position.longitude}',
        );
        return true;
      } catch (e) {
        AppLogger.navError(
          'checkAndUpdateRouterLocation - Error al obtener la posición: $e',
        );
        return false;
      }
    } catch (e) {
      AppLogger.navError('Error al actualizar la ubicación del router: $e');
      return false;
    }
  }

  /// Normaliza un SSID para comparación (elimina comillas y otros caracteres)
  String _normalizeSSID(String ssid) {
    // Los SSIDs pueden venir con comillas o prefijos como "SSID" o \u0022SSID\u0022
    return ssid.replaceAll('"', '').replaceAll('\u0022', '').trim();
  }

  /// Verifica si han pasado 7 días desde la última actualización
  Future<bool> _shouldUpdate() async {
    final prefs = await SharedPreferences.getInstance();
    final lastUpdate = prefs.getInt(_lastUpdateKey);

    // Si no hay última actualización, permitir actualizar
    if (lastUpdate == null) {
      AppLogger.navInfo(
        'No hay registro de última actualización, permitiendo actualizar',
      );
      return true;
    }

    // Calcular la diferencia de tiempo
    final lastUpdateDate = DateTime.fromMillisecondsSinceEpoch(lastUpdate);
    final now = DateTime.now();
    final difference = now.difference(lastUpdateDate);

    // Permitir actualizar si han pasado 7 días
    final shouldUpdate = difference.inDays >= 7;

    if (shouldUpdate) {
      AppLogger.navInfo(
        'Han pasado ${difference.inDays} días desde la última actualización, permitiendo actualizar',
      );
    } else {
      AppLogger.navInfo(
        'Solo han pasado ${difference.inDays} días desde la última actualización, no es necesario actualizar aún',
      );
    }

    return shouldUpdate;
  }

  /// Guarda la fecha actual como última actualización
  Future<void> _saveLastUpdateTime() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastUpdateKey, DateTime.now().millisecondsSinceEpoch);
  }

  /// Verifica y solicita permisos de ubicación
  Future<bool> _checkLocationPermission() async {
    try {
      // Si tenemos un contexto válido, usamos el LocationPermissionHandler para una mejor UX
      if (_context != null) {
        AppLogger.navInfo(
          '_checkLocationPermission - Usando LocationPermissionHandler para solicitar permisos',
        );
        return await LocationPermissionHandler.requestPermission(_context);
      }

      // Fallback al método original si no hay contexto disponible
      AppLogger.navInfo(
        '_checkLocationPermission - Verificando si el servicio de ubicación está habilitado',
      );
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        AppLogger.navError(
          '_checkLocationPermission - Servicio de ubicación no habilitado',
        );
        return false;
      }

      AppLogger.navInfo(
        '_checkLocationPermission - Servicio de ubicación habilitado, verificando permisos',
      );
      LocationPermission permission = await Geolocator.checkPermission();
      AppLogger.navInfo(
        '_checkLocationPermission - Estado actual de permisos: $permission',
      );

      if (permission == LocationPermission.denied) {
        AppLogger.navInfo(
          '_checkLocationPermission - Permisos denegados, solicitando permisos',
        );
        permission = await Geolocator.requestPermission();
        AppLogger.navInfo(
          '_checkLocationPermission - Resultado de solicitud de permisos: $permission',
        );

        if (permission == LocationPermission.denied) {
          AppLogger.navError(
            '_checkLocationPermission - Permisos denegados después de solicitud',
          );
          return false;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        AppLogger.navError(
          '_checkLocationPermission - Permisos denegados permanentemente',
        );
        return false;
      }

      AppLogger.navInfo(
        '_checkLocationPermission - Permisos de ubicación concedidos',
      );
      return true;
    } catch (e) {
      AppLogger.navError(
        '_checkLocationPermission - Error al verificar permisos: $e',
      );
      return false;
    }
  }

  /// Actualiza la ubicación del router en Supabase
  Future<void> _updateRouterLocation({
    required String serialNumber,
    required double latitude,
    required double longitude,
  }) async {
    try {
      AppLogger.navInfo(
        '_updateRouterLocation - Actualizando ubicación en Supabase',
      );
      AppLogger.navInfo('_updateRouterLocation - serialNumber: $serialNumber');
      AppLogger.navInfo(
        '_updateRouterLocation - latitude: $latitude, longitude: $longitude',
      );

      AppLogger.navInfo(
        '_updateRouterLocation - Ejecutando query en Supabase para actualizar ubicación',
      );

      final response = await _apiClient.patch(
        'router_detail',
        queryParameters: {'serie_no': serialNumber},
        body: {'latitude': latitude, 'longitude': longitude},
      );

      AppLogger.navInfo(
        '_updateRouterLocation - Actualización completada con respuesta: $response',
      );

      // Verificar si la actualización fue exitosa consultando los datos actualizados
      final updatedData = await _apiClient.getList(
        'router_detail',
        queryParameters: {
          'serie_no': serialNumber,
          'select': 'latitude,longitude',
          'limit': 1,
        },
      );

      AppLogger.navInfo(
        '_updateRouterLocation - Datos actualizados: $updatedData',
      );
    } catch (e) {
      AppLogger.navError(
        '_updateRouterLocation - Error al actualizar ubicación: $e',
      );
      rethrow;
    }
  }
}

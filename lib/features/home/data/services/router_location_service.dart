import 'package:geolocator/geolocator.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/gateway_info.dart';

/// Servicio para detectar si el usuario está conectado a su gateway y actualizar
/// la ubicación del router en Supabase.
class RouterLocationService {
  final NetworkInfo _networkInfo = NetworkInfo();
  final SupabaseClient _supabaseClient;
  
  // Clave para almacenar la última fecha de actualización
  static const String _lastUpdateKey = 'last_router_location_update';
  
  RouterLocationService({required SupabaseClient supabaseClient})
      : _supabaseClient = supabaseClient;
  
  /// Verifica si el usuario está conectado a su gateway y actualiza la ubicación
  /// si es necesario. Retorna true si se actualizó la ubicación.
  Future<bool> checkAndUpdateRouterLocation({
    required GatewayInfo gatewayInfo,
    required int inventoryProductId,
  }) async {
    try {
      // 1. Verificar si ha pasado una semana desde la última actualización
      if (!await _shouldUpdate()) {
        AppLogger.navInfo('No es necesario actualizar la ubicación del router todavía');
        return false;
      }
      
      // 2. Obtener el SSID actual
      final String? currentSsid = await _networkInfo.getWifiName();
      if (currentSsid == null) {
        AppLogger.navInfo('No se pudo obtener el SSID actual');
        return false;
      }
      
      // 3. Comparar con los SSIDs del gateway
      // Nota: Los SSIDs pueden tener prefijos como '"SSID"' o prefijos de red
      final String normalizedCurrentSsid = _normalizeSSID(currentSsid);
      final String normalized24GSsid = _normalizeSSID(gatewayInfo.wifi24GName);
      final String normalized5GSsid = _normalizeSSID(gatewayInfo.wifi5GName);
      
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
      
      // 4. Obtener la ubicación actual
      final bool hasPermission = await _checkLocationPermission();
      if (!hasPermission) {
        AppLogger.navInfo('No se tienen permisos de ubicación');
        return false;
      }
      
      final Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      
      // 5. Actualizar la tabla router_detail en Supabase
      await _updateRouterLocation(
        inventoryProductId: inventoryProductId,
        latitude: position.latitude,
        longitude: position.longitude,
      );
      
      // 6. Guardar la fecha de actualización
      await _saveLastUpdateTime();
      
      AppLogger.navInfo(
        'Ubicación del router actualizada. Lat: ${position.latitude}, Lng: ${position.longitude}',
      );
      return true;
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
    
    if (lastUpdate == null) {
      return true; // Primera actualización
    }
    
    final lastUpdateDate = DateTime.fromMillisecondsSinceEpoch(lastUpdate);
    final now = DateTime.now();
    final difference = now.difference(lastUpdateDate);
    
    // Actualizar si han pasado 7 días
    return difference.inDays >= 7;
  }
  
  /// Guarda la fecha actual como última actualización
  Future<void> _saveLastUpdateTime() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastUpdateKey, DateTime.now().millisecondsSinceEpoch);
  }
  
  /// Verifica y solicita permisos de ubicación
  Future<bool> _checkLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }
    
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      return false;
    }
    
    return true;
  }
  
  /// Actualiza la ubicación del router en Supabase
  Future<void> _updateRouterLocation({
    required int inventoryProductId,
    required double latitude,
    required double longitude,
  }) async {
    await _supabaseClient
        .from('router_detail')
        .update({
          'latitude': latitude,
          'longitude': longitude,
        })
        .eq('inventory_product_fk', inventoryProductId);
  }
}

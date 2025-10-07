import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/app_logger.dart';

/// Provider para manejar el cambio de idioma en la aplicación
class LocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('en', 'US');
  static const String _localeKey = 'app_locale';

  Locale get locale => _locale;

  LocaleProvider() {
    _loadLocale();
  }

  /// Cargar el idioma guardado en SharedPreferences
  Future<void> _loadLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final localeString = prefs.getString(_localeKey);
      
      if (localeString != null) {
        final parts = localeString.split('_');
        if (parts.length == 2) {
          _locale = Locale(parts[0], parts[1]);
          AppLogger.navInfo('Loaded saved locale: $localeString');
          notifyListeners();
        }
      }
    } catch (e) {
      AppLogger.navError('Error loading locale: $e');
    }
  }

  /// Cambiar el idioma de la aplicación
  Future<void> setLocale(Locale locale) async {
    if (_locale == locale) return;

    _locale = locale;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final localeString = '${locale.languageCode}_${locale.countryCode}';
      await prefs.setString(_localeKey, localeString);
      AppLogger.navInfo('Locale changed to: $localeString');
    } catch (e) {
      AppLogger.navError('Error saving locale: $e');
    }
  }

  /// Obtener el idioma actual como string para el dropdown
  String getCurrentLanguage() {
    if (_locale.languageCode == 'en') {
      return 'English';
    } else if (_locale.languageCode == 'es') {
      return 'Español';
    }
    // Por defecto, retornar English si no se reconoce el idioma
    return 'English';
  }

  /// Establecer el idioma desde el dropdown
  Future<void> setLanguageFromDropdown(String language) async {
    if (language == 'English') {
      await setLocale(const Locale('en', 'US'));
    } else if (language == 'Español') {
      await setLocale(const Locale('es', 'ES'));
    }
  }
}

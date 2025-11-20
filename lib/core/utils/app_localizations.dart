import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_logger.dart';

/// Clase para manejar la internacionalización en la aplicación
class AppLocalizations {
  final Locale locale;
  Map<String, dynamic> _localizedStrings = {};
  static const String _defaultLocale = 'en_US';

  AppLocalizations(this.locale);

  // Método estático para acceder a la instancia desde cualquier lugar
  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ?? AppLocalizations(const Locale('en', 'US'));
  }

  // Método para cargar los archivos JSON de traducciones
  Future<bool> load() async {
    try {
      // Intentamos cargar el archivo para el idioma actual
      String jsonString = await rootBundle.loadString('assets/i18n/${locale.languageCode}_${locale.countryCode}.json');
      _localizedStrings = json.decode(jsonString);
      AppLogger.navInfo('Loaded translations for ${locale.languageCode}_${locale.countryCode}');
      return true;
    } catch (e) {
      // Si falla, intentamos cargar el idioma por defecto
      try {
        String jsonString = await rootBundle.loadString('assets/i18n/$_defaultLocale.json');
        _localizedStrings = json.decode(jsonString);
        AppLogger.navInfo('Loaded default translations for $_defaultLocale');
        return true;
      } catch (e) {
        AppLogger.navError('Failed to load translations: $e');
        return false;
      }
    }
  }

  // Método para obtener una traducción por clave
  String translate(String key) {
    List<String> keys = key.split('.');
    dynamic value = _localizedStrings;
    
    for (String k in keys) {
      if (value is Map && value.containsKey(k)) {
        value = value[k];
      } else {
        return key; // Retorna la clave si no se encuentra la traducción
      }
    }
    
    return value.toString();
  }

  // Método para obtener una traducción con parámetros
  String translateWithParams(String key, List<String> params) {
    String translation = translate(key);
    
    for (int i = 0; i < params.length; i++) {
      translation = translation.replaceAll('{$i}', params[i]);
    }
    
    return translation;
  }

  // Método para obtener una traducción con parámetros nombrados
  String translateWithNamedParams(String key, Map<String, String> params) {
    String translation = translate(key);
    
    params.forEach((paramKey, paramValue) {
      translation = translation.replaceAll('{$paramKey}', paramValue);
    });
    
    return translation;
  }

  // Método estático para inicializar las traducciones
  static Future<AppLocalizations> loadTranslations(Locale locale) async {
    AppLocalizations localizations = AppLocalizations(locale);
    await localizations.load();
    return localizations;
  }
}

// Extensión para facilitar el uso de traducciones
extension TranslateX on BuildContext {
  String tr(String key) {
    return AppLocalizations.of(this).translate(key);
  }
  
  String trParams(String key, List<String> params) {
    return AppLocalizations.of(this).translateWithParams(key, params);
  }

  String trNamed(String key, Map<String, String> params) {
    return AppLocalizations.of(this).translateWithNamedParams(key, params);
  }
}

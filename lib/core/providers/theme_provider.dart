import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Provider para gestionar el tema de la aplicación (claro/oscuro)
class ThemeProvider extends ChangeNotifier {
  static const String _themeKey = 'theme_mode';
  ThemeMode _themeMode = ThemeMode.light;

  ThemeProvider() {
    _loadThemeMode();
  }

  /// Obtiene el modo de tema actual
  ThemeMode get themeMode => _themeMode;

  /// Verifica si el tema oscuro está activo
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  /// Carga el modo de tema guardado desde SharedPreferences
  Future<void> _loadThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isDark = prefs.getBool(_themeKey) ?? false;
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
      notifyListeners();
    } catch (e) {
      // Si hay error, usar tema claro por defecto
      _themeMode = ThemeMode.light;
    }
  }

  /// Cambia el modo de tema y lo guarda en SharedPreferences
  Future<void> setThemeMode(bool isDark) async {
    try {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
      notifyListeners();

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_themeKey, isDark);
    } catch (e) {
      // Manejar error silenciosamente
      debugPrint('Error al guardar el tema: $e');
    }
  }

  /// Alterna entre tema claro y oscuro
  Future<void> toggleTheme() async {
    await setThemeMode(!isDarkMode);
  }
}

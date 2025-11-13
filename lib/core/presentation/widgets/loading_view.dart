import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:uwifiapp/core/theme/app_theme.dart';
import 'package:uwifiapp/core/utils/responsive_font_sizes_screen.dart';

class LoadingView extends StatelessWidget {
  final String message;
  final Color? backgroundColor;
  final Color? indicatorColor;
  final Color? textColor;
  final double size;

  const LoadingView({
    super.key,
    this.message = '',
    this.backgroundColor,
    this.indicatorColor,
    this.textColor,
    this.size = 90,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              // Círculo base blanco
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color:
                      backgroundColor ?? AppTheme.getBackgroundColor(context),
                  shape: BoxShape.circle,
                ),
              ),
              // Animación de onda azul
              SpinKitRipple(
                color: AppTheme.getPrimaryColor(context),
                size: size,
                duration: const Duration(milliseconds: 1500),
              ),
              // Imagen del logo
              Image.asset(
                'assets/images/uwifi.png',
                width: size * 0.33,
                height: size * 0.33,
                fit: BoxFit.contain,
              ),
            ],
          ),
          if (message != '') const SizedBox(height: 12),
          if (message != '')
            Material(
              color: AppTheme.getTrasnparentColor(context),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Text(
                  message,
                  style: TextStyle(
                    color: textColor ?? AppTheme.getTitleTextColor(context),
                    fontSize: responsiveFontSizesScreen.bodyMedium(context),
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Muestra un overlay con un indicador de carga
  ///
  /// Retorna un OverlayEntry que debe ser removido cuando se complete la operación
  ///
  /// Ejemplo de uso:
  /// ```dart
  /// final overlay = LoadingView.showOverlay(context, message: 'Cargando...');
  /// // ... realizar operación ...
  /// overlay.remove(); // Remover el overlay cuando termine
  /// ```
  static OverlayEntry showOverlay(
    BuildContext context, {
    String message = 'Loading...',
    Color overlayColor = Colors.black54,
    Color? indicatorColor = Colors.blue,
    Color? backgroundColor,
    Color? textColor,
  }) {
    final overlayEntry = OverlayEntry(
      builder: (context) => Container(
        color: overlayColor,
        child: LoadingView(
          message: message,
          backgroundColor: backgroundColor,
          indicatorColor: indicatorColor,
          textColor: AppTheme.getTitleTextColor(context),
        ),
      ),
    );

    Overlay.of(context).insert(overlayEntry);
    return overlayEntry;
  }
}

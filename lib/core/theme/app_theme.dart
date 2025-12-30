import 'package:flutter/material.dart';
import 'package:uwifiapp/core/utils/responsive_font_sizes_screen.dart';

class AppTheme {
  // Método para obtener colores según el tema
  static Color getPrimaryColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF3A9B22) // Verde primario para modo oscuro
        : const Color(0xFF02BD30); // Verde primario para modo claro
  }

  static Color getBackgroundPrimaryColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF3A9B22) // Verde primario para modo oscuro
        : Colors.white; // Blanco para modo claro
  }

  static Color getSecondaryColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF5447E7) // Morado para modo oscuro
        : const Color(0xFF6A02C5); // Morado para modo claro
  }

  static Color getBackgroundSecondaryColor(
    BuildContext context, {
    bool white = false,
  }) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF5447E7) // Verde primario para modo oscuro
        : white
        ? Colors.white
        : const Color(0xFFD0D3D7); // Blanco para modo claro
  }

  static Color getTertiaryColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF747474) // Gris para modo oscuro
        : const Color(0xFF505050); // Gris para modo claro
  }

  static Color getAlternateColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF262634) // Gris oscuro para modo oscuro
        : Colors.white; // Gris claro para modo claro
  }

  static Color getTrasnparentColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors
              .transparent // Texto blanco para modo oscuro
        : Colors.transparent; // Texto casi negro para modo claro
  }

  static Color getBarrierColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors
              .black54 // Fondo claro
        : Colors.white54; // Fondo oscuro
  }

  static Color getBackgroundColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF111118) // Fondo oscuro
        : const Color(0xFFF1F4F8); // Fondo claro
  }

  static Color getBackgroundColorFreeU(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.white.withValues(alpha: 0.25)
        : Colors.black.withValues(alpha: 0.25);
  }

  static Color getBackgroundColorExplorer(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF0A0A0A)
        : const Color(0xFF0A0A00);
  }

  static Color getSecondaryBackgroundColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF1B1B15) // Fondo secundario oscuro
        : const Color(0xFFFFFFFF); // Fondo secundario claro (blanco)
  }

  static Color getTertiaryBackgroundColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF1B1B15) // Fondo secundario oscuro
        : const Color(0xFFD0D3D7); // Fondo secundario claro (blanco)
  }

  static Color getPrimaryTextColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFFFFFFF) // Texto blanco para modo oscuro
        : const Color(0xFF1B1B15); // Texto casi negro para modo claro
  }

  static Color getPrimaryTextButtonColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFFFFFFF) // Texto blanco para modo oscuro
        : const Color(0xFF02BD30); // Texto casi negro para modo claro
  }

  static Color getSecondaryTextColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF898989) // Texto gris para modo oscuro
        : const Color(0xFF57636C); // Texto gris para modo claro
  }

  static Color getTertiaryTextColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors
              .black // Texto gris para modo oscuro
        : Colors.white; // Texto gris para modo claro
  }

  static Color getSecondaryTextButtonColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFFFFFFF) // Texto blanco para modo oscuro
        : const Color(0xFF6A02C5); // Texto morado para modo claro
  }

  static Color getTextGreyColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF95A1AC) // Gris más claro para modo oscuro
        : const Color(0xFF57636C); // Color original para modo claro
  }

  static Color getDetailsGreyColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF95A1AC) // Gris más claro para modo oscuro
        : const Color(0xFF57636C); // Color original para modo claro
  }

  static Color getCardColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF252631) // Color tarjetas en modo oscuro
        : Colors.white; // Blanco para tarjetas en modo claro
  }

  /// Devuelve un gradiente para las tarjetas en modo oscuro, o null en modo claro
  static Gradient? getCardGradient(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const LinearGradient(
            begin: Alignment(-0.7, -0.7), // Aproximadamente 220 grados
            end: Alignment(0.7, 0.7),
            colors: [Color(0xFF121219), Color(0xFF27272F)],
          )
        : null; // Null para modo claro (usar color sólido)
  }

  static Color getDarkCardColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors
              .black // Color tarjetas en modo oscuro
        : Colors.black; // Blanco para tarjetas en modo claro
  }

  static Color getIconColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : const Color(0xFF02BD30); // Color verde para iconos en modo claro
  }

  static Color getIconGreyColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF95A1AC)
        : const Color(0xFF57636C); // Color verde para iconos en modo claro
  }

  static Color getBorderColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF43494F)
        : const Color(0xFFD0D3D7); // Gris claro para modo claro
  }

  static Color getBrightnessColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF05C738).withValues(alpha: 0.2)
        : Colors.grey.withAlpha(26);
  }

  static Color getIconToogleColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF05C738)
        : const Color(0xFF02BD30);
  }

  static Color getTitleTextColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : const Color(0xFF1B1B15);
  }

  static Color getIndicatorCurrentIndexCardColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF05C738)
        : const Color(0xFF02BD30);
  }

  static Color getIndicatorIndexCardColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : Colors.black.withAlpha(13);
  }

  // Colores de acento según la paleta
  static Color getAccent1Color(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF3C3C3C) // Accent 1 modo oscuro
        : const Color(0xFFCBCBCB); // Accent 1 modo claro
  }

  static Color getAccent2Color(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF4D3F2C) // Accent 2 modo oscuro
        : const Color(0xFF4D3F2C); // Accent 2 modo claro
  }

  static Color getAccent3Color(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF4D6B8A) // Accent 3 modo oscuro
        : const Color(0xFF4D6B8A); // Accent 3 modo claro
  }

  static Color getAccent4Color(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF2C2C34) // Accent 4 modo oscuro
        : const Color(0xFFCCFFFF); // Accent 4 modo claro
  }

  // Colores semánticos según la paleta
  static Color getSuccessColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF3A9B22) // Verde para modo oscuro
        : const Color(0xFF02BD30); // Verde para modo claro
  }

  static Color getErrorColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFFF5963) // Error color modo oscuro
        : const Color(0xFFFF5963); // Error color modo claro
  }

  static Color getWarningColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF9C6158) // Warning color modo oscuro
        : const Color(0xFF9C6158); // Warning color modo claro
  }

  static Color getInfoColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFFFFFFF) // Info color modo oscuro
        : const Color(0xFFFFFFFF); // Info color modo claro
  }

  static Color getRedColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors
              .red // Info color modo oscuro
        : Colors.red.shade500; // Info color modo claro
  }

  static Color getTealColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors
              .teal // Info color modo oscuro
        : Colors.teal.shade500; // Info color modo claro
  }

  // Colores adicionales para compatibilidad con código existente
  static Color getBlueColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF6472FF) // Azul para modo oscuro
        : const Color(0xFF6A02C5); // Morado para modo claro
  }

  static Color getOrangeColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors
              .amber // Naranja para modo oscuro
        : Colors.orange; // Naranja para modo claro
  }

  static Color getYellowColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF9C6158) // Amarillo para modo oscuro (usando warning)
        : const Color(0xFF9C6158); // Amarillo para modo claro (usando warning)
  }

  static Color getLightColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFF1F4F8) // Blanco para modo oscuro
        : Colors.white; // Blanco para modo claro
  }

  static Color getBackgroundGreenColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors
              .green
              .shade100 // Verde para modo oscuro
        : Colors.green.shade300; // Verde para modo claro
  }

  static Color getBackgroundBlueColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF6472FF).withValues(alpha: 0.1)
        : const Color(0xFF6A02C5).withValues(alpha: 0.1);
  }

  static Color getBackgroundOrangeColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.amber.shade400
        : Colors.orange.shade400;
  }

  static Color getBackgroundRedColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFFF5963).withValues(alpha: 0.1)
        : const Color(0xFFFF5963).withValues(alpha: 0.1);
  }

  static Color getBorderRedColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFFF5963).withValues(alpha: 0.5)
        : const Color(0xFFFF5963).withValues(alpha: 0.2);
  }

  static Color getSubtitleTextColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.grey
        : const Color(0xFF414648);
  }

  static Color getBoxShadowColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0x0FFFFFFF)
        : const Color(0x0F000000);
  }

  static Color getBodyTextColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF414648)
        : const Color(0xFF6B7280);
  }

  static Color getBannerBackgroundColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.white70
        : Colors.black87;
  }

  static Color getBannerTextColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.blue.shade800
        : Colors.blue.shade400;
  }

  static Color getBannerTestModeColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : Colors.black;
  }

  static Color getBannerTestModeTextColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.black
        : Colors.white;
  }

  static String getLogoType(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? 'assets/auth/uwifi_white.png'
        : 'assets/auth/uwifi.png';
  }

  // Colores constantes para compatibilidad con código existente
  static const Color primaryColor = Color(0xFF0047CC);
  static const Color secondaryColor = Color(0xFF0A557A);
  static const Color tertiaryColor = Color(0xFFC84C14);
  static const Color backgroundColor = Color(0xFFf3f3f9);
  static const Color backgroundGreenColor = Color(0xFFF7FFF2);
  static const Color backgroundBlueColor = Color(0xFFEFF6FF);
  static const Color backgroundOrangeColor = Color(0xFFFFF0DF);
  static const Color textGreyColor = Color(0xFF6B7280);
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color grey = Colors.grey;

  // Text Styles dinámicos
  static TextStyle getTitleStyle(BuildContext context) {
    return TextStyle(
      fontWeight: FontWeight.w700,
      fontSize: 22,
      height: 1.0,
      letterSpacing: 0,
      color: getPrimaryColor(context),
    );
  }

  static TextStyle getButtonTextStyle(BuildContext context) {
    return const TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      height: 22 / 18,
      letterSpacing: 0,
      color: white,
    );
  }

  static TextStyle getLinkTextStyle(BuildContext context) {
    return TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: getPrimaryColor(context),
    );
  }

  static TextStyle getGreyTextStyle(BuildContext context) {
    return TextStyle(color: getTextGreyColor(context), fontSize: 14);
  }

  // Text Styles constantes para compatibilidad con código existente
  static const TextStyle titleStyle = TextStyle(
    fontWeight: FontWeight.w700,
    fontSize: 22,
    height: 1.0,
    letterSpacing: 0,
    color: primaryColor,
  );

  static const TextStyle buttonTextStyle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 22 / 18,
    letterSpacing: 0,
    color: white,
  );

  static const TextStyle linkTextStyle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: primaryColor,
  );

  static const TextStyle greyTextStyle = TextStyle(
    color: textGreyColor,
    fontSize: 14,
  );

  // Input Decoration dinámico
  static InputDecoration getInputDecoration(
    BuildContext context, {
    required String labelText,
  }) {
    return InputDecoration(
      labelText: labelText,
      floatingLabelBehavior: FloatingLabelBehavior.auto,
      border: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: getBorderColor(context)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: getBorderColor(context)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: getPrimaryColor(context)),
      ),
      filled: true,
      fillColor: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF162544) // Color oscuro para el fondo del input
          : white,
    );
  }

  // Input Decoration constante para compatibilidad con código existente
  static InputDecoration inputDecoration(
    BuildContext context, {
    // ignore: require_trailing_commas
    required String labelText,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: labelText,
      labelStyle: TextStyle(
        color: getTitleTextColor(context),
        fontSize: responsiveFontSizesScreen.bodyMedium(context),
      ),
      floatingLabelBehavior: FloatingLabelBehavior.auto,
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: getDetailsGreyColor(context)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: getPrimaryColor(context)),
      ),
      filled: true,
      fillColor: AppTheme.getCardColor(context),
      errorMaxLines: 3, // Permitir hasta 3 líneas para mensajes de error
      errorStyle: TextStyle(
        color: Colors.red[700],
        fontSize: responsiveFontSizesScreen.errorText(context),
        height: 1.2, // Espaciado de línea más compacto
      ),
      helperMaxLines: 3, // Permitir hasta 3 líneas para mensajes de ayuda
      helperStyle: TextStyle(
        color: getTextGreyColor(context),
        fontSize: responsiveFontSizesScreen.helperText(context),
        height: 1.2, // Espaciado de línea más compacto
      ),
      suffixIcon: suffixIcon,
    );
  }

  // Button Style dinámico
  static ButtonStyle getPrimaryButtonStyle(BuildContext context) {
    return ElevatedButton.styleFrom(
      backgroundColor: getPrimaryColor(context),
      foregroundColor: AppTheme.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      elevation: 0,
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 24),
      minimumSize: const Size(double.infinity, 50),
    );
  }

  // Button Style constante para compatibilidad con código existente
  static ButtonStyle primaryButtonStyle(BuildContext context) {
    return ElevatedButton.styleFrom(
      backgroundColor: AppTheme.getPrimaryColor(context),
      foregroundColor: AppTheme.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      elevation: 0,
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 24),
      minimumSize: const Size(double.infinity, 50),
    );
  }
}

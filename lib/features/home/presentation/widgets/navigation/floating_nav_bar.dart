import 'package:flutter/material.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/app_localizations.dart';
import '../../../../../core/utils/responsive_font_sizes_screen.dart';
import '../../../../auth/domain/entities/user.dart';
import 'nav_image_icon.dart';

class FloatingNavigationBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final User? user; // Usuario para verificar permisos

  const FloatingNavigationBar({
    required this.currentIndex,
    required this.onTap,
    this.user,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // Construir lista de items dinámicamente según el rol del usuario
    final navItems = _buildNavItems(context);

    return Container(
      height: 80,
      decoration: BoxDecoration(
        // ✅ Fondo transparente para Videos, color del tema para otras pantallas
        color: currentIndex == 0
            ? AppTheme.getTrasnparentColor(context)
            : AppTheme.getCardColor(context),
        boxShadow: currentIndex == 0
            ? [] // ✅ Sin sombra para Videos (transparente)
            : [
                BoxShadow(
                  color: AppTheme.getBoxShadowColor(context).withAlpha(25),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: navItems,
      ),
    );
  }

  /// Construye la lista de items de navegación según el rol del usuario
  List<Widget> _buildNavItems(BuildContext context) {
    final items = <Widget>[];

    // Item 0: FreeU (Videos) - Disponible para todos
    items.add(
      _buildNavItem(
        context: context,
        isImageIcon: true,
        imagePath: 'assets/images/uwifi.png',
        label: AppLocalizations.of(context).translate('navigation.freeU'),
        index: 0,
        isSelected: currentIndex == 0,
      ),
    );

    // Item 1: Home - Disponible para todos
    items.add(
      _buildNavItem(
        context: context,
        icon: Icons.home_outlined,
        label: AppLocalizations.of(context).translate('navigation.home'),
        index: 1,
        isSelected: currentIndex == 1,
      ),
    );

    // Item 2: Invite - SOLO para usuarios residenciales
    // Los usuarios afiliados NO ven este botón
    if (user == null || !user!.isAffiliate) {
      items.add(
        _buildNavItem(
          context: context,
          icon: Icons.person_add_outlined,
          label: AppLocalizations.of(context).translate('navigation.invite'),
          index: 2,
          isSelected: currentIndex == 2,
        ),
      );
    }

    // Item 3 (o 2 si es afiliado): Profile - Disponible para todos
    items.add(
      _buildNavItem(
        context: context,
        icon: Icons.person_outline,
        label: AppLocalizations.of(context).translate('navigation.profile'),
        index: user?.isAffiliate == true ? 2 : 3, // Ajustar índice para afiliados
        isSelected: currentIndex == (user?.isAffiliate == true ? 2 : 3),
      ),
    );

    return items;
  }

  Widget _buildNavItem({
    required BuildContext context,
    required String label,
    required int index,
    required bool isSelected,
    IconData? icon,
    String? imagePath,
    bool isImageIcon = false,
  }) {
    // ✅ Colores dinámicos según la pantalla actual
    final bool isVideoScreen = currentIndex == 0;

    return GestureDetector(
      onTap: () => onTap(index),
      child: Container(
        width: 80,
        padding: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: isSelected
              ? (isVideoScreen
                    ? AppTheme.getPrimaryColor(context).withAlpha(
                        76,
                      ) // ✅ Más opaco para Videos
                    : AppTheme.getPrimaryColor(context).withAlpha(25))
              : AppTheme.getTrasnparentColor(context),
          borderRadius: BorderRadius.circular(25),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              decoration: isVideoScreen && !isSelected
                  ? BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.getBoxShadowColor(
                            context,
                          ).withAlpha(102), // ✅ Sombra para visibilidad
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    )
                  : null,
              child: isImageIcon
                  ? NavImageIcon(
                      imagePath: imagePath!,
                      size: isSelected ? 35 : 28,
                    )
                  : Icon(
                      isSelected ? _getSelectedIcon(icon!) : icon!,
                      color: isVideoScreen
                          ? (isSelected
                                ? AppTheme.getInfoColor(context)
                                : AppTheme.getInfoColor(
                                    context,
                                  ).withAlpha(230)) // ✅ Blancos para Videos
                          : (isSelected
                                ? AppTheme.getPrimaryColor(context)
                                : AppTheme.getPrimaryTextColor(
                                    context,
                                  )), // ✅ Colores normales para otras pantallas
                      size: isSelected ? 35 : 28,
                    ),
            ),
            Container(
              decoration: isVideoScreen && !isSelected
                  ? BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.getBoxShadowColor(
                            context,
                          ).withAlpha(102), // ✅ Sombra para texto
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    )
                  : null,
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isVideoScreen
                      ? (isSelected
                            ? AppTheme.getInfoColor(context)
                            : AppTheme.getInfoColor(
                                context,
                              ).withAlpha(230)) // ✅ Blancos para Videos
                      : (isSelected
                            ? AppTheme.getPrimaryColor(context)
                            : AppTheme.getPrimaryTextColor(
                                context,
                              )), // ✅ Colores normales para otras pantallas
                  fontSize: responsiveFontSizesScreen.labelMedium(context),
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getSelectedIcon(IconData icon) {
    switch (icon) {
      case Icons.home_outlined:
      case Icons.home_outlined:
        return Icons.home;
      case Icons.person_add_outlined:
        return Icons.person_add;
      case Icons.person_outline:
        return Icons.person;
      default:
        return icon;
    }
  }
}

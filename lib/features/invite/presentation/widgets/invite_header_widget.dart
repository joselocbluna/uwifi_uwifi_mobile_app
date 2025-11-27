import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_localizations.dart';
import '../../../../core/utils/responsive_font_sizes_screen.dart';

/// Widget del encabezado de invitación con gradiente y icono
class InviteHeaderWidget extends StatefulWidget {
  const InviteHeaderWidget({super.key});

  @override
  State<InviteHeaderWidget> createState() => _InviteHeaderWidgetState();
}

class _InviteHeaderWidgetState extends State<InviteHeaderWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late List<Animation<Offset>> _slideAnimations;
  late List<Animation<double>> _fadeAnimations;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // Crear animaciones escalonadas para cada componente
    _slideAnimations = List.generate(2, (index) {
      final start = index * 0.15;
      final end = start + 0.5;
      return Tween<Offset>(
        begin: const Offset(0.5, 0), // Desde la derecha
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(start, end, curve: Curves.easeOutCubic),
        ),
      );
    });

    _fadeAnimations = List.generate(2, (index) {
      final start = index * 0.15;
      final end = start + 0.5;
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(start, end, curve: Curves.easeOut),
        ),
      );
    });

    // Iniciar la animación
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.getPrimaryColor(context),
            AppTheme.getSecondaryColor(context),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.getBoxShadowColor(context),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Row con imagen y texto - Animated
          FadeTransition(
            opacity: _fadeAnimations[0],
            child: SlideTransition(
              position: _slideAnimations[0],
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/homeimage/UserMetalic.png',
                    width: 70,
                    height: 70,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(
                            context,
                          ).translate('invite.header.bringFriend'),
                          style: TextStyle(
                            color: AppTheme.getLightColor(context),
                            fontSize: responsiveFontSizesScreen.titleSmall(context),
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppLocalizations.of(
                            context,
                          ).translate('invite.header.getDiscounts'),
                          style: TextStyle(
                            color: AppTheme.getLightColor(context),
                            fontSize: responsiveFontSizesScreen.titleMedium(context),
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Descripción centrada - Animated
          FadeTransition(
            opacity: _fadeAnimations[1],
            child: SlideTransition(
              position: _slideAnimations[1],
              child: Text(
            AppLocalizations.of(context).translate('invite.header.description'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.getLightColor(context).withValues(alpha: 0.9),
              fontSize: responsiveFontSizesScreen.bodyMedium(context),
              height: 1.5,
            ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

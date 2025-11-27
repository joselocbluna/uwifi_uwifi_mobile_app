import 'package:flutter/material.dart';
import 'package:uwifiapp/core/theme/app_theme.dart';
import 'package:uwifiapp/core/utils/app_localizations.dart';
import 'package:uwifiapp/core/utils/responsive_font_sizes_screen.dart';

import 'free_u_info_page.dart';

class FreeServiceCard extends StatefulWidget {
  final VoidCallback? onNavigateToVideos;
  
  const FreeServiceCard({super.key, this.onNavigateToVideos});

  @override
  State<FreeServiceCard> createState() => _FreeServiceCardState();
}

class _FreeServiceCardState extends State<FreeServiceCard>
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
    _slideAnimations = List.generate(3, (index) {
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

    _fadeAnimations = List.generate(3, (index) {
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
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.only(top: 4, left: 16, bottom: 4),
      decoration: BoxDecoration(
        color: AppTheme.getDarkCardColor(context),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          // Contenedor del lado derecho con GIF justificado a la derecha - Animated
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            child: FadeTransition(
              opacity: _fadeAnimations[0],
              child: SlideTransition(
                position: _slideAnimations[0],
                child: Center(
                  child: Container(
                    width: 120,
                    height: 140,
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.all(Radius.circular(15)),
                      child: Image.asset(
                        'assets/images/homeimage/mainCoinGif.gif',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Contenido del lado izquierdo - Animated
          FadeTransition(
            opacity: _fadeAnimations[1],
            child: SlideTransition(
              position: _slideAnimations[1],
              child: SizedBox(
            width: MediaQuery.of(context).size.width * 0.6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Título con imagen FREE U
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    Text(
                      AppLocalizations.of(
                        context,
                      ).translate('home.carousel.freeService'),
                      style: TextStyle(
                        color: AppTheme.getLightColor(context),
                        fontSize: responsiveFontSizesScreen.bodySmall(context),
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Image.asset(
                      'assets/images/homeimage/FreeU.png',
                      height: 35,
                      fit: BoxFit.contain,
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // Texto descriptivo
                Text(
                  AppLocalizations.of(
                    context,
                  ).translate('home.carousel.freeServiceDescription'),
                  style: TextStyle(
                    color: AppTheme.getLightColor(context),
                    fontSize: responsiveFontSizesScreen.bodySmall(context),
                    height: 1.0,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 8),

                // Botón de más información (justificado a la izquierda)
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final result = await Navigator.of(context).push<int>(
                        MaterialPageRoute(
                          builder: (context) => const FreeUInfoPage(),
                        ),
                      );
                      
                      // Si el resultado es 0, navegar a la página de videos
                      if (result == 0 && widget.onNavigateToVideos != null) {
                        widget.onNavigateToVideos!();
                      }
                    },
                    icon: Image.asset(
                      'assets/images/uwifi.png',
                      height: 16,
                      width: 16,
                    ),
                    label: Text(
                      AppLocalizations.of(
                        context,
                      ).translate('home.carousel.seeMore'),
                      style: TextStyle(
                        fontSize: responsiveFontSizesScreen.bodySmall(context),
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.getPrimaryColor(context),
                      side: BorderSide(
                        color: AppTheme.getPrimaryColor(context),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),
              ],
            ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

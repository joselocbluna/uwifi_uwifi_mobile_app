import 'package:flutter/material.dart';
import 'package:uwifiapp/core/theme/app_theme.dart';
import 'package:uwifiapp/core/utils/app_localizations.dart';
import 'package:uwifiapp/core/utils/responsive_font_sizes_screen.dart';

import 'free_u_info_page.dart';

class FreeServiceCard extends StatelessWidget {
  const FreeServiceCard({super.key});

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
          // Contenedor del lado derecho con GIF justificado a la derecha
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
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
          // Contenido del lado izquierdo
          SizedBox(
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
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const FreeUInfoPage(),
                        ),
                      );
                    },
                    icon: Icon(
                      const IconData(0xe800, fontFamily: 'MyFlutterApp'),
                      color: AppTheme.getPrimaryColor(context),
                      size: 16,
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
        ],
      ),
    );
  }
}

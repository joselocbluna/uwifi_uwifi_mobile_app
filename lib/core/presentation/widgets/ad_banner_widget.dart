import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../theme/app_theme.dart';
import '../../utils/ad_manager.dart';
import '../../utils/app_localizations.dart';
import '../../utils/app_logger.dart';
import '../../utils/responsive_font_sizes_screen.dart';

/// Widget reutilizable para mostrar banners de anuncios en toda la aplicación
///
/// Este widget maneja automáticamente:
/// - Carga de anuncios adaptativos de Google AdMob
/// - Fallback a banner de prueba si no se puede cargar el anuncio
/// - Disposición automática de recursos
/// - Adaptación a diferentes tamaños de pantalla
///
/// Uso:
/// ```dart
/// AdBannerWidget(
///   height: 60, // Opcional, por defecto 60
/// )
/// ```
class AdBannerWidget extends StatefulWidget {
  /// Altura del banner en píxeles
  final double height;

  /// Si es true, siempre muestra el banner de prueba (útil para desarrollo)
  final bool forceTestMode;

  const AdBannerWidget({
    super.key,
    this.height = 60,
    this.forceTestMode = false,
  });

  @override
  State<AdBannerWidget> createState() => _AdBannerWidgetState();
}

class _AdBannerWidgetState extends State<AdBannerWidget> {
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;

  @override
  void initState() {
    super.initState();

    // Solo cargar anuncios si no estamos en modo de prueba forzado
    if (!widget.forceTestMode) {
      _loadBannerAd();
    }
  }

  /// Carga el anuncio banner adaptativo
  void _loadBannerAd() {
    // Primero cargamos un banner estándar para asegurar que haya un anuncio
    _bannerAd = AdManager.createBannerAd();
    _bannerAd!
        .load()
        .then((value) {
          if (mounted) {
            setState(() {
              _isAdLoaded = true;
            });
          }
        })
        .catchError((error) {
          AppLogger.navInfo('Error al cargar el anuncio: $error');
          if (mounted) {
            setState(() {
              _isAdLoaded = false;
            });
          }
        });

    // Luego, una vez que el widget esté completamente montado, intentamos cargar un banner adaptativo
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final width = MediaQuery.of(context).size.width.truncate();
      AdManager.createAdaptiveBannerAd(width).then((adaptiveBanner) {
        if (adaptiveBanner != null && mounted) {
          // Disponer del banner anterior si existe
          _bannerAd?.dispose();

          // Asignar y cargar el nuevo banner adaptativo
          _bannerAd = adaptiveBanner;
          _bannerAd!
              .load()
              .then((_) {
                if (mounted) {
                  setState(() {
                    _isAdLoaded = true;
                  });
                }
              })
              .catchError((error) {
                AppLogger.navInfo(
                  'Error al cargar el anuncio adaptativo: $error',
                );
                if (mounted) {
                  setState(() {
                    _isAdLoaded = false;
                  });
                }
              });
        }
      });
    });
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      width: MediaQuery.of(context).size.width,
      color: AppTheme.getCardColor(context),
      child: _buildBannerContent(context),
    );
  }

  /// Construye el contenido del banner
  /// Muestra el anuncio real si está cargado, o el banner de prueba
  Widget _buildBannerContent(BuildContext context) {
    // Si estamos en modo de prueba forzado o el anuncio no está cargado
    if (widget.forceTestMode || !_isAdLoaded || _bannerAd == null) {
      return _buildTestAdBanner(context);
    }

    // Mostrar el anuncio real (comentado por ahora, se puede activar cuando esté listo)
    // return SizedBox(
    //   width: MediaQuery.of(context).size.width,
    //   height: _bannerAd!.size.height.toDouble(),
    //   child: AdWidget(ad: _bannerAd!),
    // );

    // Por ahora, siempre mostramos el banner de prueba
    return _buildTestAdBanner(context);
  }

  /// Widget para mostrar un banner de prueba cuando no se puede cargar un anuncio real
  Widget _buildTestAdBanner(BuildContext context) {
    return Container(
      height: widget.height,
      width: double.infinity,
      color: AppTheme.getBannerBackgroundColor(context),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 15.0),
            child: Text(
              AppLocalizations.of(context).translate('ads.niceJob'),
              style: TextStyle(
                color: AppTheme.getBannerTextColor(context),
                fontWeight: FontWeight.bold,
                fontSize: responsiveFontSizesScreen.bodyMedium(context),
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 6.0),
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            decoration: BoxDecoration(
              color: AppTheme.getBannerTestModeColor(context),
              borderRadius: BorderRadius.circular(4),
            ),
            alignment: Alignment.center,
            child: Text(
              AppLocalizations.of(context).translate('ads.testMode'),
              style: TextStyle(
                color: AppTheme.getBannerTestModeTextColor(context),
                fontSize: responsiveFontSizesScreen.bodySmall(context),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 15.0),
            child: Row(
              children: [
                Text(
                  AppLocalizations.of(context).translate('ads.testAd'),
                  style: TextStyle(
                    color: AppTheme.getBannerTestModeTextColor(context),
                    fontSize: responsiveFontSizesScreen.bodySmall(context),
                  ),
                ),
                const SizedBox(width: 8),
                Image.asset('assets/admob.png', width: 24, height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

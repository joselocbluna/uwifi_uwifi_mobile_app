import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/app_localizations.dart';
import '../../../../../core/utils/app_logger.dart';
import '../../../../../core/utils/responsive_font_sizes_screen.dart';
import '../../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../../auth/presentation/bloc/auth_state.dart';
import '../../../domain/entities/ad.dart';
import '../../../domain/usecases/register_customer_clicked.dart';
import '../../pages/ad_webview_page.dart';

/// ✅ Specialized widget to display detailed video information
/// Modal bottom sheet with minimalist design and button to visit URL
class VideoInfoBottomSheet extends StatelessWidget {
  final Ad ad;
  final VoidCallback? onVisitUrl; // Callback para pausar el video
  final VoidCallback? onReturnFromUrl; // Callback para reanudar el video

  const VideoInfoBottomSheet({
    required this.ad,
    this.onVisitUrl,
    this.onReturnFromUrl,
    super.key,
  });

  static Future<void> show(
    BuildContext context,
    Ad ad, {
    VoidCallback? onVisitUrl,
    VoidCallback? onReturnFromUrl,
  }) {
    AppLogger.videoInfo('Showing video information for ad: ${ad.id}');

    return showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.getTrasnparentColor(context),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => VideoInfoBottomSheet(
        ad: ad,
        onVisitUrl: onVisitUrl,
        onReturnFromUrl: onReturnFromUrl,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.getCardColor(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with logo/avatar and close button
          Row(
            children: [
              // Logo/Avatar
              _buildAvatar(context),
              const SizedBox(width: 12),
              // Title and subtitle
              Expanded(child: _buildHeaderContent()),
              // Close button
              IconButton(
                icon: Icon(
                  Icons.close,
                  color: AppTheme.getSecondaryTextColor(context),
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Description message
          _buildMessage(),

          const SizedBox(height: 24),

          // Visit URL button
          _buildVisitUrlButton(context),

          // Safe area padding at the bottom
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }

  // Widget to display the avatar/logo
  Widget _buildAvatar(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppTheme.getPrimaryColor(context),
        shape: BoxShape.circle,
        image: ad.thumbnailUrl != null
            ? DecorationImage(
                image: NetworkImage(ad.thumbnailUrl!),
                fit: BoxFit.cover,
              )
            : const DecorationImage(
                image: AssetImage('assets/images/homeimage/launcher.png'),
                fit: BoxFit.cover,
              ),
      ),
      child: ad.thumbnailUrl == null
          ? Center(
              child: Icon(
                Icons.play_arrow,
                color: AppTheme.getIconGreyColor(context),
                size: 24,
              ),
            )
          : null,
    );
  }

  // Widget to display title and subtitle
  Widget _buildHeaderContent() {
    return Builder(
      builder: (context) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Nombre de la plataforma
            Row(
              children: [
                Flexible(
                  child: Text(
                    ad.metadata?.partner ??
                        ad.partner ??
                        'U-Wifi', // Valor fijo ya que partner ya no existe
                    style: TextStyle(
                      fontSize: responsiveFontSizesScreen.bodyLarge(context),
                      fontWeight: FontWeight.bold,
                      color: AppTheme.getPrimaryTextColor(context),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 4),
                // Verification badge icon
                Container(
                  padding: const EdgeInsets.all(1),
                  decoration: BoxDecoration(
                    color: AppTheme.getPrimaryColor(context),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.getCardColor(context)),
                  ),
                  child: Icon(
                    Icons.check,
                    color: AppTheme.getAlternateColor(context),
                    size: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '• ${_formatDuration(context, ad.metadata?.durationSeconds ?? ad.seconds ?? 0)}',
              style: TextStyle(
                fontSize: responsiveFontSizesScreen.bodyMedium(context),
                color: AppTheme.getSecondaryTextColor(context),
              ),
            ),
          ],
        );
      },
    );
  }

  // Widget to display the main message
  Widget _buildMessage() {
    return Builder(
      builder: (context) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ad.title,
              style: TextStyle(
                fontSize: responsiveFontSizesScreen.bodyLarge(context),
                fontWeight: FontWeight.bold,
                color: AppTheme.getPrimaryTextColor(context),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              ad.description, // Usamos solo description ya que overview ya no existe
              style: TextStyle(
                fontSize: responsiveFontSizesScreen.bodyMedium(context),
                color: AppTheme.getSecondaryTextColor(context),
                height: 1.4,
              ),
              textAlign: TextAlign.justify,
            ),
          ],
        );
      },
    );
  }

  // Registrar el click del usuario en la base de datos
  Future<void> _registerClick(BuildContext context) async {
    try {
      // Obtener el estado de autenticación actual
      final authState = context.read<AuthBloc>().state;

      // Verificar si el usuario está autenticado
      if (authState is AuthAuthenticated) {
        final user = authState.user;
        final customerId = user.customerId;

        // Verificar que los valores no sean nulos
        if (customerId == null) {
          AppLogger.videoError('❌ Error: customerId is null');
          return;
        }

        final mediaFileId = ad.id;

        // Obtener pointsEarned del ad (pointsPerClick)
        final pointsEarned = ad.pointsPerClick ?? 0;

        // Calcular dollarsEarned: pointsPerClick / pointsDollarConversionFactor
        double dollarsEarned = 0.0;
        if (ad.pointsDollarConversionFactor != null &&
            ad.pointsDollarConversionFactor! > 0 &&
            ad.pointsPerClick != null) {
          dollarsEarned = ad.pointsPerClick! / ad.pointsDollarConversionFactor!;
          AppLogger.videoInfo(
            '💵 Calculated dollarsEarned for click: $dollarsEarned (${ad.pointsPerClick} / ${ad.pointsDollarConversionFactor})',
          );
        } else {
          AppLogger.videoWarning(
            '⚠️ pointsDollarConversionFactor or pointsPerClick is null/zero, dollarsEarned will be 0.0',
          );
        }

        // Obtener customerAfiliateId (si es nulo, usar customerId)
        final customerAfiliateId = user.customerAfiliateId ?? customerId;

        // Registrar el click usando el caso de uso
        final registerCustomerClicked =
            GetIt.instance<RegisterCustomerClicked>();
        final result = await registerCustomerClicked(
          RegisterCustomerClickedParams(
            mediaFileId: mediaFileId,
            customerId: customerId,
            pointsEarned: pointsEarned,
            dollarsEarned: dollarsEarned,
            customerAfiliateId: customerAfiliateId,
          ),
        );

        result.fold(
          (failure) => AppLogger.videoError(
            '❌ Error registering customer clicked: ${failure.message}',
          ),
          (success) =>
              AppLogger.videoInfo('✅ Customer clicked registered successfully'),
        );
      } else {
        AppLogger.videoWarning(
          '⚠️ User not authenticated, skipping click registration',
        );
      }
    } catch (e) {
      AppLogger.videoError('❌ Error registering customer clicked: $e');
    }
  }

  // Widget for the visit URL button
  Widget _buildVisitUrlButton(BuildContext context) {
    // Verificar si hay URL disponible
    final hasUrl = ad.outlink != null;

    return Visibility(
      visible: hasUrl,
      child: SizedBox(
        width: double.infinity,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Shimmer(
            colorOpacity: 0.4,
            duration: const Duration(seconds: 2),
            child: ElevatedButton(
              onPressed: () async {
                // Asegurar que la URL tenga el formato correcto

                String urlString = ad.outlink ?? "";
                if (!urlString.startsWith('http://') &&
                    !urlString.startsWith('https://')) {
                  urlString = 'https://$urlString';
                }

                // Registrar el click en la base de datos
                AppLogger.videoInfo(
                  '📊 Registrando click del usuario en la base de datos',
                );
                await _registerClick(context);

                // Registrar el tiempo antes de abrir la URL
                AppLogger.videoInfo(
                  '🔗 Abriendo URL en WebView interno: $urlString',
                );

                // Pausar el video si hay un callback disponible
                if (onVisitUrl != null) {
                  AppLogger.videoInfo(
                    '⏸️ Pausando video antes de abrir WebView',
                  );
                  onVisitUrl!();
                }

                // Mostrar un mensaje antes de navegar al WebView interno
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppLocalizations.of(
                          context,
                        ).translate('videos.videoInfo.loadingAd'),
                      ),
                      backgroundColor: AppTheme.getPrimaryColor(context),
                      duration: const Duration(seconds: 1),
                    ),
                  );

                  try {
                    // Navegar al WebView interno
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AdWebViewPage(
                          url: urlString,
                          title: AppLocalizations.of(
                            context,
                          ).translate('videos.videoInfo.freeU'),
                          rewardPoints: ad.pointsPerClick ?? 0,
                        ),
                      ),
                    );

                    // La recompensa y la animación se manejan dentro de AdWebViewPage
                    // No necesitamos hacer nada más aquí
                    AppLogger.videoInfo(
                      '🔗 Usuario regresó del WebView interno',
                    );

                    // Reanudar el video si hay un callback disponible
                    if (onReturnFromUrl != null) {
                      AppLogger.videoInfo(
                        '▶️ Reanudando video después de cerrar WebView',
                      );
                      onReturnFromUrl!();
                    }

                    // Cerramos el bottom sheet
                    if (!context.mounted) return;
                    Navigator.pop(context);
                  } catch (e) {
                    // Si hay un error al abrir el WebView, mostrar un mensaje
                    AppLogger.videoError('❌ Error al abrir WebView: $e');

                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          AppLocalizations.of(context)
                              .translate('videos.videoInfo.urlError')
                              .replaceAll('{error}', e.toString()),
                        ),
                        backgroundColor: AppTheme.getErrorColor(context),
                      ),
                    );

                    // Reanudar el video en caso de error también
                    if (onReturnFromUrl != null) {
                      AppLogger.videoInfo(
                        '▶️ Reanudando video después de error en WebView',
                      );
                      onReturnFromUrl!();
                    }
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.getBackgroundPrimaryColor(context),
                elevation: 5,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                side: BorderSide(
                  color: AppTheme.getPrimaryColor(context),
                  width: 2,
                ),
              ),
              child: Text(
                AppLocalizations.of(
                  context,
                ).translate('videos.videoInfo.visitUrl'),
                style: TextStyle(
                  fontSize: responsiveFontSizesScreen.buttonMedium(context),
                  fontWeight: FontWeight.bold,
                  color: AppTheme.getPrimaryTextButtonColor(context),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Método para formatear la duración en minutos y segundos
  String _formatDuration(BuildContext context, int seconds) {
    return AppLocalizations.of(context)
        .translate('videos.videoInfo.duration')
        .replaceAll('{seconds}', seconds.toString());
  }
}

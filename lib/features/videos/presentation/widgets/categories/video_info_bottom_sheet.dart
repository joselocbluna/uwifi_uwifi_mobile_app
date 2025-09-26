import 'package:flutter/material.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

import '../../../../../core/utils/app_logger.dart';
import '../../../domain/entities/ad.dart';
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
      backgroundColor: Colors.transparent,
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
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with logo/avatar and close button
          Row(
            children: [
              // Logo/Avatar
              _buildAvatar(),
              const SizedBox(width: 12),
              // Title and subtitle
              Expanded(child: _buildHeaderContent()),
              // Close button
              IconButton(
                icon: const Icon(Icons.close, color: Colors.black54),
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
  Widget _buildAvatar() {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.green,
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
          ? const Center(
              child: Icon(Icons.play_arrow, color: Colors.white, size: 24),
            )
          : null,
    );
  }

  // Widget to display title and subtitle
  Widget _buildHeaderContent() {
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
                    'U-Wifi', // Valor fijo ya que partner ya no existe
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 4),
            // Verification badge icon
            Container(
              padding: const EdgeInsets.all(1),
              decoration: BoxDecoration(
                color: Colors.black,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white),
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 12),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '• ${_formatDuration(ad.metadata?.durationSeconds ?? 0)}', // Ya no mostramos la duración porque durationVideo y duration ya no existen
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
      ],
    );
  }

  // Widget to display the main message
  Widget _buildMessage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ad.title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          ad.description, // Usamos solo description ya que overview ya no existe
          style: TextStyle(fontSize: 14, color: Colors.grey[800], height: 1.4),
          textAlign: TextAlign.justify,
        ),
      ],
    );
  }

  // Widget for the visit URL button
  Widget _buildVisitUrlButton(BuildContext context) {
    // Verificar si hay URL disponible
    final hasUrl = ad.metadata?.urlAd != null;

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
                String urlString = ad.metadata!.urlAd!;
                if (!urlString.startsWith('http://') &&
                    !urlString.startsWith('https://')) {
                  urlString = 'https://$urlString';
                }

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
                    const SnackBar(
                      content: Text('Loading ad...'),
                      backgroundColor: Colors.blue,
                      duration: Duration(seconds: 1),
                    ),
                  );

                  try {
                    // Navegar al WebView interno
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            AdWebViewPage(url: urlString, title: 'Free U'),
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
                    Navigator.pop(context);
                  } catch (e) {
                    // Si hay un error al abrir el WebView, mostrar un mensaje
                    AppLogger.videoError('❌ Error al abrir WebView: $e');
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'No se pudo abrir la URL: ${e.toString()}',
                        ),
                        backgroundColor: Colors.red,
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
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Visit URL',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Método para formatear la duración en minutos y segundos
  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')} min';
  }
}

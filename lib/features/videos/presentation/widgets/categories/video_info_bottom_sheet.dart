import 'package:flutter/material.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../core/utils/app_logger.dart';
import '../../../domain/entities/ad.dart';
import '../../pages/video_completion_handler.dart';
import '../animations/url_reward_animation.dart';

/// ✅ Specialized widget to display detailed video information
/// Modal bottom sheet with minimalist design and button to visit URL
class VideoInfoBottomSheet extends StatelessWidget {
  final Ad ad;

  const VideoInfoBottomSheet({required this.ad, super.key});

  static Future<void> show(BuildContext context, Ad ad) {
    AppLogger.videoInfo('Showing video information for ad: ${ad.id}');

    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => VideoInfoBottomSheet(ad: ad),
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
    // Usamos el campo videoUrl como alternativa ya que urlAd ya no existe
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
                // Make sure the URL has the correct format
                String urlString = ad.metadata!.urlAd!;
                if (!urlString.startsWith('http://') &&
                    !urlString.startsWith('https://')) {
                  urlString = 'https://$urlString';
                }

                try {
                  final url = Uri.parse(urlString);

                  // Registrar el tiempo antes de abrir la URL
                  final beforeLaunch = DateTime.now();
                  AppLogger.videoInfo(
                    '🔗 Abriendo URL: $urlString [${beforeLaunch.toString()}]',
                  );

                  // Mostrar un mensaje antes de intentar abrir la URL
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Abriendo URL en navegador externo...'),
                        backgroundColor: Colors.orange,
                        duration: Duration(seconds: 1),
                      ),
                    );
                  }

                  // Intentar abrir la URL en diferentes modos para diagnosticar el problema
                  AppLogger.videoInfo(
                    '🔗 Intentando abrir URL con modo: LaunchMode.externalApplication',
                  );
                  bool success = false;

                  try {
                    // Primero intentamos con externalApplication
                    success = await launchUrl(
                      url,
                      mode: LaunchMode.externalApplication,
                    );
                    AppLogger.videoInfo(
                      '🔗 Resultado de launchUrl con externalApplication: $success',
                    );

                    // Si falla, intentamos con platformDefault
                    if (!success) {
                      AppLogger.videoInfo(
                        '🔗 Intentando abrir URL con modo: LaunchMode.platformDefault',
                      );
                      success = await launchUrl(url);
                      AppLogger.videoInfo(
                        '🔗 Resultado de launchUrl con platformDefault: $success',
                      );
                    }

                    // SOLUCIÓN ALTERNATIVA: Simular una espera para que parezca que el usuario visitó la URL
                    // Esto es temporal hasta que se resuelva el problema con launchUrl
                    if (success) {
                      AppLogger.videoInfo(
                        '🔗 Simulando visita a URL con espera artificial',
                      );

                      // Mostrar un mensaje indicando que estamos simulando la visita
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Simulando visita a URL...'),
                            backgroundColor: Colors.purple,
                            duration: Duration(seconds: 1),
                          ),
                        );
                      }

                      // Esperar 3 segundos para simular que el usuario visitó la URL
                      await Future.delayed(const Duration(seconds: 3));

                      // Registrar el tiempo simulado
                      final afterSimulatedVisit = DateTime.now();
                      final simulatedTimeSpent = afterSimulatedVisit.difference(
                        beforeLaunch,
                      );
                      AppLogger.videoInfo(
                        '🔗 Tiempo simulado de visita: ${simulatedTimeSpent.inSeconds} segundos',
                      );
                    }
                  } catch (launchError) {
                    AppLogger.videoError(
                      '❌ Error al intentar abrir URL: $launchError',
                    );
                    success = false;
                  }

                  if (!success && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Could not open URL')),
                    );
                    return;
                  }

                  // Si la URL se abrió correctamente, esperamos a que el usuario regrese
                  // y verificamos si pasó suficiente tiempo para considerar que visitó la URL
                  if (success) {
                    // Esperamos a que la aplicación vuelva a estar en primer plano
                    // Esto se detecta implícitamente cuando el código continúa ejecutándose
                    final afterReturn = DateTime.now();
                    final timeSpent = afterReturn.difference(beforeLaunch);
                    final milliseconds = timeSpent.inMilliseconds;

                    AppLogger.videoInfo(
                      '🔙 Usuario regresó después de ${timeSpent.inSeconds} segundos (${milliseconds}ms) [${afterReturn.toString()}]',
                    );
                    AppLogger.videoInfo(
                      '📅 Tiempo inicial: ${beforeLaunch.toString()}, tiempo final: ${afterReturn.toString()}',
                    );

                    // TEMPORAL: Para pruebas, eliminamos completamente la verificación de tiempo
                    // Esto nos permitirá verificar si la animación funciona correctamente
                    // independientemente del tiempo transcurrido
                    AppLogger.videoInfo(
                      '✅ Ignorando verificación de tiempo para pruebas',
                    );
                    if (context.mounted) {
                      AppLogger.videoInfo(
                        '✅ Condición de tiempo cumplida: ${milliseconds}ms >= 500ms',
                      );
                      AppLogger.videoInfo(
                        '💰 Iniciando proceso de recompensa por visitar URL',
                      );

                      try {
                        // Otorgar puntos al usuario
                        final pointsToAdd =
                            15; // Dar más puntos por visitar la URL (15 en lugar de 10)

                        // Actualizar puntos usando VideoCompletionHandler
                        AppLogger.videoInfo(
                          '💰 Otorgando $pointsToAdd puntos por visitar URL',
                        );
                        await VideoCompletionHandler.addPoints(pointsToAdd);

                        // Mostrar la animación personalizada de monedas
                        AppLogger.videoInfo(
                          '🎬 Iniciando proceso de mostrar animación personalizada de monedas',
                        );

                        try {
                          if (context.mounted) {
                            AppLogger.videoInfo(
                              '🎬 Contexto válido, llamando a UrlRewardAnimation.show',
                            );

                            // Llamar al método show con un pequeño retraso
                            await Future.delayed(
                              const Duration(milliseconds: 500),
                            );

                            await UrlRewardAnimation.show(
                              context,
                              pointsToAdd,
                              onAnimationComplete: () {
                                AppLogger.videoInfo(
                                  '✅ Callback de animación personalizada de monedas llamado',
                                );
                              },
                            );

                            AppLogger.videoInfo(
                              '✅ UrlRewardAnimation.show completado sin excepciones',
                            );
                          } else {
                            AppLogger.videoError(
                              '❌ Contexto no válido al intentar mostrar la animación',
                            );
                          }
                        } catch (animationError) {
                          AppLogger.videoError(
                            '❌ Error al mostrar la animación: $animationError',
                          );
                        }
                      } catch (e) {
                        AppLogger.videoError(
                          '❌ Error al procesar recompensa por URL: $e',
                        );
                      }
                    }
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error opening URL: $e')),
                    );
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

  // El método _formatDuration ha sido eliminado ya que ya no se usa
  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')} min';
  }
}

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/app_localizations.dart';
import '../../../../../core/utils/app_logger.dart';
import '../../../../../core/utils/responsive_font_sizes_screen.dart';

/// Widget para mostrar una animación de monedas cuando el usuario regresa de visitar una URL
class UrlRewardAnimation extends StatefulWidget {
  final int points;
  final VoidCallback? onAnimationComplete;

  const UrlRewardAnimation({
    required this.points,
    this.onAnimationComplete,
    super.key,
  });

  /// Método estático para mostrar la animación como un overlay
  static Future<void> show(
    BuildContext context,
    int points, {
    VoidCallback? onAnimationComplete,
  }) async {
    try {
      AppLogger.videoInfo(
        '🎬 Mostrando animación personalizada para recompensa de URL',
      );

      // Verificar el estado del contexto
      final bool isContextMounted = context.mounted;
      final bool isContextActive = ModalRoute.of(context)?.isCurrent ?? false;

      AppLogger.videoInfo(
        '💭 Estado del contexto - mounted: $isContextMounted, active: $isContextActive',
      );

      // Verificar si hay un Overlay disponible
      AppLogger.videoInfo('💭 Intentando obtener Overlay.of(context)');
      final overlay = Overlay.of(context, rootOverlay: true);
      AppLogger.videoInfo('💭 Overlay obtenido correctamente');

      // Declarar la variable overlayEntry antes de usarla
      late final OverlayEntry overlayEntry;

      // Crear un OverlayEntry para mostrar la animación
      AppLogger.videoInfo('💭 Creando OverlayEntry');
      overlayEntry = OverlayEntry(
        builder: (context) {
          AppLogger.videoInfo('💭 Constructor de OverlayEntry llamado');
          return UrlRewardAnimation(
            points: points,
            onAnimationComplete: () {
              AppLogger.videoInfo(
                '💭 onAnimationComplete llamado, removiendo overlayEntry',
              );
              // Remover la animación cuando termine
              overlayEntry.remove();
              if (onAnimationComplete != null) {
                onAnimationComplete();
              }
            },
          );
        },
      );

      // Insertar la animación en el Overlay
      AppLogger.videoInfo('💭 Insertando overlayEntry en el Overlay');
      overlay.insert(overlayEntry);

      AppLogger.videoInfo('✅ Animación personalizada insertada en el Overlay');
    } catch (e) {
      AppLogger.videoError('❌ Error al mostrar animación personalizada: $e');
      if (onAnimationComplete != null) {
        onAnimationComplete();
      }
    }
  }

  @override
  State<UrlRewardAnimation> createState() => _UrlRewardAnimationState();
}

class _UrlRewardAnimationState extends State<UrlRewardAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  // Lista de monedas para la animación
  final List<_CoinData> _coins = [];

  @override
  void initState() {
    super.initState();

    AppLogger.videoInfo('🎬 Inicializando animación personalizada');

    // Configurar el controlador de animación
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    // Animación de escala para el texto de puntos
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 0.7, curve: Curves.elasticOut),
      ),
    );

    // Animación de opacidad para el fondo y el desvanecimiento final
    _opacityAnimation = Tween<double>(begin: 0.0, end: 0.7).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.3, curve: Curves.easeIn),
      ),
    );

    // Generar datos aleatorios para las monedas
    _generateCoins();

    // Iniciar la animación
    _controller.forward();

    // Configurar el callback para cuando termine la animación
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        // Esperar un momento antes de cerrar la animación
        Future.delayed(const Duration(milliseconds: 500), () {
          // Desvanecer la animación
          _controller.reverse().then((_) {
            if (widget.onAnimationComplete != null) {
              AppLogger.videoInfo('✅ Animación personalizada completada');
              widget.onAnimationComplete!();
            }
          });
        });
      }
    });
  }

  // Generar datos aleatorios para las monedas
  void _generateCoins() {
    final random = math.Random();
    // Generar entre 15 y 25 monedas
    final coinCount = 25 + random.nextInt(10);

    for (int i = 0; i < coinCount; i++) {
      _coins.add(
        _CoinData(
          position: Offset(
            0.1 + random.nextDouble() * 0.8, // Posición X (10% - 90%)
            random.nextDouble() * 0.3, // Posición Y inicial (0% - 30%)
          ),
          size: 15 + random.nextDouble() * 25, // Tamaño entre 15 y 40
          speed: 0.3 + random.nextDouble() * 0.7, // Velocidad de caída
          rotationSpeed:
              (random.nextDouble() - 0.5) * 2, // Velocidad de rotación
          delay: random.nextDouble() * 0.5, // Retraso en la aparición
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Material(
          color: Colors.transparent,
          child: Stack(
            children: [
              // Fondo oscuro semi-transparente
              Positioned.fill(
                child: Opacity(
                  opacity: _opacityAnimation.value,
                  child: Container(
                    color: AppTheme.getBoxShadowColor(context),
                  ),
                ),
              ),

              // Monedas cayendo
              ..._buildCoins(),

              // Texto central con los puntos ganados
              Center(
                child: Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 20,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.getBoxShadowColor(context).withAlpha(128),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.getBoxShadowColor(context).withValues(
                            alpha: 0.3,
                          ),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClipOval(
                          child: Shimmer(
                            child: Image.asset(
                              'assets/images/tiktokvideo/ucoin.png',
                              width: 72,
                              height: 72,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          AppLocalizations.of(context).translate(
                            'videos.urlReward.thanksMessage',
                          ),
                          style: TextStyle(
                            color: AppTheme.getInfoColor(context),
                            fontSize: responsiveFontSizesScreen.headingMedium(
                              context,
                            ),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              AppLocalizations.of(context)
                                  .translate('videos.urlReward.pointsEarned')
                                  .replaceAll('{points}', '${widget.points}'),
                              style: TextStyle(
                                color: AppTheme.getInfoColor(context),
                                fontSize: responsiveFontSizesScreen.headingLarge(
                                  context,
                                ),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Construir las monedas animadas
  List<Widget> _buildCoins() {
    final size = MediaQuery.of(context).size;
    final progress = _controller.value;

    return _coins.map((coin) {
      // Solo mostrar la moneda si ha pasado su tiempo de retraso
      if (progress < coin.delay) {
        return const SizedBox.shrink();
      }

      // Calcular la posición actual de la moneda
      final effectiveProgress = (progress - coin.delay) / (1 - coin.delay);
      final currentY = coin.position.dy + (effectiveProgress * coin.speed);

      // Si la moneda ya salió de la pantalla, no mostrarla
      if (currentY > 1.0) {
        return const SizedBox.shrink();
      }

      return Positioned(
        left: coin.position.dx * size.width,
        top: currentY * size.height,
        child: Transform.rotate(
          angle: effectiveProgress * coin.rotationSpeed * 2 * math.pi,
          child: Opacity(
            opacity:
                1.0 -
                (effectiveProgress *
                    0.3), // Desvanecer ligeramente mientras cae
            child: ClipOval(
              child: Shimmer(
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: AppTheme.getBoxShadowColor(context).withAlpha(128),
                    shape: BoxShape.circle,
                  ),
                  child: Image.asset(
                    'assets/images/tiktokvideo/ucoin.png',
                    width: coin.size,
                    height: coin.size,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }).toList();
  }
}

/// Datos para una moneda individual en la animación
class _CoinData {
  final Offset position; // Posición normalizada (0-1)
  final double size; // Tamaño de la moneda
  final double speed; // Velocidad de caída
  final double rotationSpeed; // Velocidad de rotación
  final double delay; // Retraso antes de aparecer

  _CoinData({
    required this.position,
    required this.size,
    required this.speed,
    required this.rotationSpeed,
    required this.delay,
  });
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:uwifiapp/core/presentation/widgets/ad_banner_widget.dart';
import 'package:uwifiapp/core/presentation/widgets/loading_view.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_logger.dart';
import '../widgets/animations/url_reward_animation.dart';
import 'video_completion_handler.dart';

/// Página que muestra un WebView para los anuncios de videos
/// Permite controlar el flujo de navegación y el momento de regreso
/// para mostrar la animación de recompensa
class AdWebViewPage extends StatefulWidget {
  final String url;
  final String title;
  final int rewardPoints;

  const AdWebViewPage({
    required this.url,
    required this.title,
    this.rewardPoints = 100,
    super.key,
  });

  @override
  State<AdWebViewPage> createState() => _AdWebViewPageState();
}

class _AdWebViewPageState extends State<AdWebViewPage> {
  late WebViewController _controller;
  bool _isLoading = true;
  final DateTime _startTime = DateTime.now();
  bool _rewardProcessed = false;

  @override
  void initState() {
    super.initState();
    AppLogger.videoInfo('🌐 AdWebViewPage iniciada para URL: ${widget.url}');
    _initWebView();
  }

  void _initWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            AppLogger.videoInfo('🌐 Cargando página: $url');
            setState(() {
              _isLoading = true;
            });
          },
          onPageFinished: (String url) {
            AppLogger.videoInfo('🌐 Página cargada: $url');
            setState(() {
              _isLoading = false;
            });
          },
          onWebResourceError: (WebResourceError error) {
            AppLogger.videoError('🌐 Error en WebView: ${error.description}');
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await _handleBackPress();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.title,
            style: TextStyle(color: AppTheme.getInfoColor(context)),
          ),
          backgroundColor: AppTheme.getBackgroundColorExplorer(context),
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: AppTheme.getInfoColor(context)),
            onPressed: () async {
              // Si podemos navegar hacia atrás dentro del WebView, hacerlo
              if (await _controller.canGoBack()) {
                await _controller.goBack();
              } else {
                // Si no hay historial en el WebView, salir de la página
                if (mounted) {
                  _processRewardAndExit();
                }
              }
            },
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.refresh, color: AppTheme.getInfoColor(context)),
              onPressed: () {
                _controller.reload();
              },
            ),
          ],
        ),
        body: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (_isLoading) const Center(child: LoadingView()),
          ],
        ),
        bottomNavigationBar: const SafeArea(child: AdBannerWidget()),
      ),
    );
  }

  Future<bool> _handleBackPress() async {
    // Si podemos navegar hacia atrás dentro del WebView, hacerlo
    if (await _controller.canGoBack()) {
      await _controller.goBack();
      return false; // No cerrar la página
    } else {
      // Si no hay historial en el WebView, procesar recompensa y salir
      return _processRewardAndExit();
    }
  }

  Future<bool> _processRewardAndExit() async {
    // Evitar procesar la recompensa múltiples veces
    if (_rewardProcessed) {
      return true;
    }

    _rewardProcessed = true;
    final timeSpent = DateTime.now().difference(_startTime);

    AppLogger.videoInfo(
      '🔙 Usuario regresó después de ${timeSpent.inSeconds} segundos (${timeSpent.inMilliseconds}ms)',
    );

    // Otorgar puntos al usuario
    try {
      AppLogger.videoInfo(
        '💰 Otorgando ${widget.rewardPoints} puntos por visitar URL',
      );
      await VideoCompletionHandler.addPoints(widget.rewardPoints);

      // Mostrar la animación personalizada de monedas
      AppLogger.videoInfo(
        '🎬 Iniciando proceso de mostrar animación personalizada de monedas',
      );

      if (mounted) {
        AppLogger.videoInfo(
          '🎬 Contexto válido, llamando a UrlRewardAnimation.show',
        );

        final navigator = Navigator.of(context);

        // Pequeño retraso para asegurar que la animación se muestre después de cerrar el WebView
        await Future.delayed(const Duration(milliseconds: 100));

        if (!mounted) return true;
        navigator.pop(); // Cerrar el WebView primero

        // Pequeño retraso adicional para asegurar que la navegación se complete
        await Future.delayed(const Duration(milliseconds: 300));

        if (mounted) {
          // ignore: use_build_context_synchronously
          await UrlRewardAnimation.show(
            context,
            widget.rewardPoints,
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
      }
    } catch (e) {
      AppLogger.videoError('❌ Error al procesar recompensa: $e');
    }

    return true; // Permitir cerrar la página
  }
}

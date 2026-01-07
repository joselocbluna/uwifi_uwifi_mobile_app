import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:uwifiapp/core/presentation/widgets/ad_banner_widget.dart';
import 'package:uwifiapp/core/presentation/widgets/loading_view.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_localizations.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/utils/responsive_font_sizes_screen.dart';
import '../../../../injection_container.dart' as di;
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../home/presentation/bloc/service_bloc.dart';
import '../../../home/presentation/bloc/service_event.dart';
import '../../../profile/presentation/bloc/wallet_bloc.dart';
import '../../../profile/presentation/bloc/wallet_event.dart';
import '../../../profile/presentation/bloc/wallet_state.dart';
import '../../domain/entities/ad.dart';
import '../bloc/genres_bloc.dart';
import '../bloc/genres_event.dart';
import '../bloc/genres_state.dart';
import '../bloc/video_explorer_bloc.dart';
import '../bloc/video_likes_bloc.dart';
import '../bloc/videos_bloc.dart';
import '../bloc/videos_event.dart';
import '../bloc/videos_state.dart';
import '../managers/tiktok_video_manager.dart';
import '../widgets/categories/video_explorer_button.dart';
import '../widgets/categories/video_explorer_page.dart';
import '../widgets/categories/video_info_bottom_sheet.dart';
import '../widgets/coins/coins_action_widget.dart';
import '../widgets/likes/like_action_widget.dart';
import '../widgets/progressindicator/smart_video_progress_indicator.dart';
import '../widgets/tiktok_video_player.dart';
import 'video_completion_handler.dart';

/// Main TikTok/Instagram style video feed page - CLEAN AND FUNCTIONAL
class TikTokVideoFeedPage extends StatefulWidget {
  const TikTokVideoFeedPage({super.key});

  // Método estático para acceder al estado actual
  static _TikTokVideoFeedPageState? of(BuildContext context) {
    return context.findAncestorStateOfType<_TikTokVideoFeedPageState>();
  }

  @override
  State<TikTokVideoFeedPage> createState() => _TikTokVideoFeedPageState();
}

class _TikTokVideoFeedPageState extends State<TikTokVideoFeedPage> {
  late PageController _pageController;
  late TikTokVideoManager _videoManager;
  int _currentIndex = 0;
  VideoPlayerController? _currentVideoController;

  // Flag para prevenir carga automática después de selección manual
  bool _manualSelectionActive = false;

  // Key para forzar recreación del PageView
  Key _pageViewKey = UniqueKey();

  // ✅ NUEVO: Control de auto-play de videos
  int _autoPlayCount = 0; // Contador de videos reproducidos automáticamente
  static const int _maxAutoPlayVideos = 5; // Límite de auto-play
  bool _isAutoAdvancing = false; // Flag para detectar si el cambio es automático

  // Variables para la navegación entre categorías
  List<String> _categoryIds = [];
  List<String> _categoryNames = [];
  bool _isSwipingCategory = false;
  double _horizontalDragStartPosition = 0;
  double _horizontalDragEndPosition = 0;

  // Índice de la categoría actual (0 = Todos, 1 = primera categoría, etc.)
  int _currentCategoryIndex = 0;

  // Método para obtener el nombre de la categoría actual
  String getCurrentCategoryName() {
    if (_categoryNames.isEmpty) return 'Free U';

    final categoryName = _currentCategoryIndex < _categoryNames.length
        ? _categoryNames[_currentCategoryIndex]
        : 'Free U';

    // Si es "Todos", mostrar "All"
    return categoryName == 'Todos' ? 'All' : categoryName;
  }

  // Animación para el cambio de categoría
  bool _isAnimatingCategoryChange = false;

  // Modo aleatorio activado por defecto
  final bool _isRandomMode = false;

  // Variables para trackear visualizaciones parciales
  int? _previousVideoIndex;
  Ad? _previousVideo;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _videoManager = TikTokVideoManager();
    _videoManager.addListener(_onVideoManagerChanged);

    // ✅ INITIALIZE the points system
    VideoCompletionHandler.loadUserPointsFromStorage();

    // Load initial videos and wallet data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_manualSelectionActive) {
        AppLogger.videoInfo(
          '🎲 Iniciando carga de videos - Modo aleatorio: ${_isRandomMode ? "ACTIVADO" : "DESACTIVADO"}',
        );

        if (_isRandomMode) {
          // Cargar videos en modo aleatorio
          AppLogger.videoInfo(
            '🎲 Cargando videos aleatorios (categoryId: 0, limit: 20)',
          );
          context.read<VideosBloc>().add(
            const LoadRandomVideosEvent(
              categoryId: 0, // Categoría 0 = Todos
              limit: 20,
            ),
          );
        } else {
          // Cargar videos ordenados por fecha (modo normal)
          AppLogger.videoInfo(
            '📅 Cargando videos ordenados por fecha (categoryName: All)',
          );
          context.read<VideosBloc>().add(
            const LoadVideosPaginatedEvent(
              categoryName: null, // null = Todos
            ),
          );
        }

        // Get customer ID and load wallet data
        final authState = context.read<AuthBloc>().state;
        if (authState is AuthAuthenticated) {
          if (authState.user.customerId != null && authState.user.customerAfiliateId != null) {
            final customerId = authState.user.customerId.toString();
            final customerAfiliateId = authState.user.customerAfiliateId.toString();
            AppLogger.videoInfo(
              '🪙 Loading wallet points with customerId: $customerId, customerAfiliateId: $customerAfiliateId',
            );
            context.read<WalletBloc>().add(
              GetCustomerPointsEvent(
                customerId: customerId,
                customerAfiliateId: customerAfiliateId,
              ),
            );
          } else {
            AppLogger.videoError(
              '❌ User has no customerId or customerAfiliateId assigned.',
            );
          }
        }

        // Cargar las categorías disponibles
        _loadCategories();
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _videoManager.removeListener(_onVideoManagerChanged);
    _videoManager.dispose();
    _currentVideoController?.dispose();
    super.dispose();
  }

  // Método para cargar las categorías disponibles
  void _loadCategories() {
    final genresState = context.read<GenresBloc>().state;
    if (genresState is GenresLoaded) {
      setState(() {
        _categoryIds = genresState.genres
            .map((genre) => genre.id.toString())
            .toList();
        _categoryNames = genresState.genres.map((genre) => genre.name).toList();

        // Añadir "Todos" como primera categoría si no existe
        if (!_categoryNames.contains('Todos')) {
          _categoryIds.insert(0, '0');
          _categoryNames.insert(0, 'Todos');
        }
      });
    } else {
      // Si las categorías no están cargadas, solicitar cargarlas
      context.read<GenresBloc>().add(const LoadGenresEvent());
    }
  }

  void _onVideoManagerChanged() {
    if (!mounted) return;

    // Only update if the index actually changed
    if (_currentIndex != _videoManager.currentIndex) {
      Future.microtask(() {
        if (mounted && _videoManager.currentIndex != _currentIndex) {
          try {
            setState(() {
              _currentIndex = _videoManager.currentIndex;
            });

            // Synchronize PageController
            if (_pageController.hasClients && mounted) {
              _pageController.animateToPage(
                _currentIndex,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            }
          } catch (e) {
            AppLogger.videoError('❌ Error updating video index: $e');
          }
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get current customer ID from AuthBloc
    final authState = context.read<AuthBloc>().state;
    String? customerId;

    if (authState is AuthAuthenticated) {
      if (authState.user.customerId != null && authState.user.customerAfiliateId != null) {
        customerId = authState.user.customerId.toString();
        final customerAfiliateId = authState.user.customerAfiliateId.toString();
        AppLogger.videoInfo(
          '🪙 Loading wallet points with customerId: $customerId, customerAfiliateId: $customerAfiliateId',
        );
        // Load wallet data with the customer ID
        context.read<WalletBloc>().add(
          GetCustomerPointsEvent(
            customerId: customerId,
            customerAfiliateId: customerAfiliateId,
          ),
        );
        // Load services to get base price
        context.read<ServiceBloc>().add(
          GetCustomerActiveServicesEvent(customerId: customerId),
        );
      } else {
        AppLogger.videoError(
          '❌ User has no customerId assigned in build method. Cannot load points.',
        );
      }
    }

    // Verificar si hay nuevas categorías disponibles
    final genresState = context.watch<GenresBloc>().state;
    if (genresState is GenresLoaded && _categoryIds.isEmpty) {
      _loadCategories();
    }

    return Scaffold(
      // Eliminamos el AppBar tradicional para usar uno personalizado superpuesto
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: AppTheme.getBackgroundColorExplorer(context),
        elevation: 0, // Sin sombra
        title: Text(
          _currentCategoryIndex < _categoryNames.length
              ? _categoryNames[_currentCategoryIndex] == 'Todos'
                    ? AppLocalizations.of(context).translate('videos.all')
                    : _categoryNames[_currentCategoryIndex]
              : AppLocalizations.of(context).translate('videos.loading'),
          style: TextStyle(
            color: AppTheme.getInfoColor(context),
            fontSize: responsiveFontSizesScreen.headingSmall(context),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: BlocProvider<VideoLikesBloc>(
        create: (context) => di.getIt<VideoLikesBloc>(),
        child: GestureDetector(
          onHorizontalDragStart: (details) {
            _horizontalDragStartPosition = details.globalPosition.dx;
          },
          onHorizontalDragUpdate: (details) {
            _horizontalDragEndPosition = details.globalPosition.dx;
          },
          onHorizontalDragEnd: (details) {
            // Solo procesar el gesto si tenemos categorías cargadas
            if (_categoryIds.isEmpty) return;

            // Calcular la distancia del deslizamiento
            final dragDistance =
                _horizontalDragEndPosition - _horizontalDragStartPosition;

            // Si el deslizamiento es significativo (más de 50px)
            if (dragDistance.abs() > 50) {
              // Evitar múltiples cambios de categoría mientras se procesa uno
              if (_isSwipingCategory) return;
              _isSwipingCategory = true;

              // Determinar la dirección del deslizamiento
              if (dragDistance > 0) {
                // Deslizamiento hacia la derecha (categoría anterior)
                _navigateToPreviousCategory();
              } else {
                // Deslizamiento hacia la izquierda (categoría siguiente)
                _navigateToNextCategory();
              }

              // Restablecer el flag después de un tiempo
              Future.delayed(const Duration(milliseconds: 500), () {
                if (mounted) {
                  setState(() {
                    _isSwipingCategory = false;
                  });
                }
              });
            }
          },
          child: BlocBuilder<VideosBloc, VideosState>(
            builder: (context, state) {
              if (state is VideosLoading) {
                return const Center(child: LoadingView());
              }

              if (state is VideosError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        color: AppTheme.getErrorColor(context),
                        size: 48,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        AppLocalizations.of(
                          context,
                        ).translate('videos.errorTitle'),
                        style: TextStyle(
                          color: AppTheme.getLightColor(context),
                          fontSize: responsiveFontSizesScreen.bodyLarge(
                            context,
                          ),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          state.message,
                          style: TextStyle(
                            color: AppTheme.getLightColor(
                              context,
                            ).withValues(alpha: 0.7),
                            fontSize: responsiveFontSizesScreen.bodyMedium(
                              context,
                            ),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Botón para reintentar
                      ElevatedButton.icon(
                        onPressed: () {
                          // Reintentar cargar videos de la categoría actual
                          final categoryName =
                              _categoryNames.isNotEmpty &&
                                  _currentCategoryIndex < _categoryNames.length
                              ? _categoryNames[_currentCategoryIndex]
                              : null;

                          context.read<VideosBloc>().add(
                            LoadVideosPaginatedEvent(categoryName: categoryName),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.getBannerBackgroundColor(
                            context,
                          ),
                          foregroundColor: AppTheme.getLightColor(context),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: const Icon(Icons.refresh),
                        label: Text(
                          AppLocalizations.of(
                            context,
                          ).translate('videos.retryButton'),
                        ),
                      ),
                      // Botón para cambiar de categoría
                      if (_categoryIds.length > 1)
                        TextButton(
                          onPressed: () {
                            // Navegar a la siguiente categoría
                            _navigateToNextCategory();
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: AppTheme.getLightColor(context),
                          ),
                          child: Text(
                            AppLocalizations.of(
                              context,
                            ).translate('videos.tryAnotherCategory'),
                          ),
                        ),
                    ],
                  ),
                );
              }

              if (state is VideosLoaded) {
                final videos = state.videos;

                return Stack(
                  children: [
                    // Barra superior con indicador de categoría y botón de explorar
                    Positioned(
                      top: MediaQuery.of(context).padding.top + 8,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Indicador de flecha izquierda para deslizamiento
                          if (_categoryNames.length > 1 &&
                              _currentCategoryIndex > 0)
                            AnimatedOpacity(
                              opacity: _isAnimatingCategoryChange ? 0.0 : 0.6,
                              duration: const Duration(milliseconds: 300),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                margin: const EdgeInsets.only(right: 8),
                                decoration: BoxDecoration(
                                  color: AppTheme.getBannerBackgroundColor(
                                    context,
                                  ).withValues(alpha: 0.4),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.chevron_left,
                                  color: AppTheme.getLightColor(context),
                                  size: 16,
                                ),
                              ),
                            ),

                          // Indicador de categoría actual con animación
                          if (_categoryNames.isNotEmpty &&
                              _currentCategoryIndex < _categoryNames.length)
                            AnimatedOpacity(
                              opacity: _isAnimatingCategoryChange ? 0.7 : 1.0,
                              duration: const Duration(milliseconds: 300),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.getBannerBackgroundColor(
                                    context,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                  border: _isAnimatingCategoryChange
                                      ? Border.all(
                                          color: AppTheme.getLightColor(
                                            context,
                                          ),
                                          width: 1.5,
                                        )
                                      : null,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Indicador de carga durante el cambio de categoría
                                    if (_isAnimatingCategoryChange)
                                      Container(
                                        width: 16,
                                        height: 16,
                                        margin: const EdgeInsets.only(right: 8),
                                        child: const LoadingView(),
                                      )
                                    else
                                      Icon(
                                        Icons.category,
                                        color: AppTheme.getLightColor(context),
                                        size: 16,
                                      ),
                                    const SizedBox(width: 6),
                                    Text(
                                      _categoryNames[_currentCategoryIndex],
                                      style: TextStyle(
                                        color: AppTheme.getLightColor(context),
                                        fontSize: responsiveFontSizesScreen
                                            .bodyMedium(context),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    // Mostrar contador de categorías si hay más de una
                                    if (_categoryNames.length > 1)
                                      Text(
                                        ' (${_currentCategoryIndex + 1}/${_categoryNames.length})',
                                        style: TextStyle(
                                          color: AppTheme.getLightColor(
                                            context,
                                          ).withValues(alpha: 0.6),
                                          fontSize: responsiveFontSizesScreen
                                              .bodySmall(context),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),

                          // Indicador de flecha derecha para deslizamiento
                          if (_categoryNames.length > 1 &&
                              _currentCategoryIndex < _categoryNames.length - 1)
                            AnimatedOpacity(
                              opacity: _isAnimatingCategoryChange ? 0.0 : 0.6,
                              duration: const Duration(milliseconds: 300),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                margin: const EdgeInsets.only(
                                  left: 8,
                                  right: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.getBannerBackgroundColor(
                                    context,
                                  ).withValues(alpha: 0.4),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.chevron_right,
                                  color: AppTheme.getLightColor(context),
                                  size: 16,
                                ),
                              ),
                            ),

                          // Botón de explorar
                          GestureDetector(
                            onTap: _showVideoExplorer,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppTheme.getBannerBackgroundColor(
                                  context,
                                ).withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Icon(
                                Icons.grid_view_rounded,
                                color: AppTheme.getLightColor(context),
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // PageView principal con videos
                    PageView.builder(
                      key: _pageViewKey,
                      controller: _pageController,
                      scrollDirection: Axis.vertical,
                      itemCount: videos.length,
                      onPageChanged: (index) async {
                        // ✅ NUEVO: Resetear contador si es swipe manual
                        if (!_isAutoAdvancing) {
                          AppLogger.videoInfo(
                            '👆 Swipe manual detectado - Reseteando contador de auto-play',
                          );
                          _autoPlayCount = 0;
                        } else {
                          AppLogger.videoInfo(
                            '🤖 Cambio automático - Manteniendo contador: $_autoPlayCount',
                          );
                          _isAutoAdvancing = false; // Resetear flag
                        }

                        // ✅ NUEVO: Registrar visualización parcial del video anterior
                        if (_previousVideoIndex != null && 
                            _previousVideo != null && 
                            _previousVideoIndex != index) {
                          
                          // Obtener segundos vistos del video anterior
                          int secondsWatched = 0;
                          if (_currentVideoController != null && 
                              _currentVideoController!.value.isInitialized) {
                            secondsWatched = _currentVideoController!.value.position.inSeconds;
                          }
                          
                          // Solo registrar si vio al menos 1 segundo
                          if (secondsWatched > 0) {
                            AppLogger.videoInfo(
                              '📊 Registrando visualización PARCIAL: "${_previousVideo!.title}" - ${secondsWatched}s vistos',
                            );
                            
                            // Registrar visualización parcial (sin puntos, is_complete=false)
                            await VideoCompletionHandler.handleVideoCompletion(
                              context,
                              _previousVideo!,
                              customPoints: 0, // Sin puntos para videos parciales
                              secondsWatched: secondsWatched,
                              isComplete: false, // Video NO completado
                              showAnimation: false, // No mostrar animación
                            );
                          }
                        }
                        
                        // Actualizar video anterior para el próximo cambio
                        _previousVideoIndex = index;
                        if (index < videos.length) {
                          _previousVideo = videos[index];
                        }

                        setState(() {
                          _currentIndex = index;
                        });

                        // Resetear flag de selección manual después de navegar
                        if (_manualSelectionActive && index >= 3) {
                          _manualSelectionActive = false;
                          AppLogger.videoInfo(
                            '🔄 Resetting manual selection flag',
                          );
                        }

                        // Lazy loading
                        if (index >= videos.length - 3 &&
                            !_manualSelectionActive) {
                          AppLogger.videoInfo(
                            '🔄 [LAZY LOADING] Loading more videos',
                          );
                          context.read<VideosBloc>().add(
                            LoadVideosPaginatedEvent(
                              page: state.currentPage + 1,
                              categoryName: state.currentCategory,
                            ),
                          );
                        }

                        // Sincronizar con VideoManager
                        await _videoManager.goToVideo(index);
                      },
                      itemBuilder: (context, index) {
                        final video = videos[index];

                        return TikTokVideoPlayer(
                          videoUrl: video.videoUrl,
                          isCurrentVideo: index == _currentIndex,
                          // ✅ CALLBACK MEJORADO: Usar VideoCompletionHandler
                          onVideoFinished: () => _handleVideoFinished(),
                          onMoreInfoPressed: () {
                            _pauseCurrentVideo();
                            VideoInfoBottomSheet.show(
                              context,
                              video,
                              onVisitUrl: () => _pauseCurrentVideo(),
                              onReturnFromUrl: () => _resumeCurrentVideo(),
                            ).then((_) {
                              _resumeCurrentVideo();
                            });
                          },
                          onControllerChanged: (controller) {
                            if (index == _currentIndex) {
                              // Actualizar el controlador sin setState para evitar errores durante el build
                              _currentVideoController = controller;

                              // Programar el setState para después del ciclo de build actual
                              Future.microtask(() {
                                if (mounted) {
                                  setState(() {
                                    // El estado ya fue actualizado, esto solo notifica a Flutter
                                  });
                                }
                              });
                            }
                          },
                        );
                      },
                    ),

                    // UI Elements
                    Positioned(
                      right: 16,
                      top: MediaQuery.of(context).size.height * 0.3,
                      child: Column(
                        key: const ValueKey('action_buttons'),
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Botón "More Information"
                          Builder(
                            builder: (context) {
                              final currentVideo =
                                  videos.isNotEmpty &&
                                      _currentIndex < videos.length
                                  ? videos[_currentIndex]
                                  : null;

                              // Crear un contenedor circular con el efecto shimmer
                              return ClipOval(
                                child: Shimmer(
                                  color: AppTheme.getBarrierColor(
                                    context,
                                  ).withValues(alpha: 0.6),
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppTheme.getBannerBackgroundColor(
                                        context,
                                      ).withAlpha(128),
                                      shape: BoxShape.circle,
                                    ),
                                    child: InkWell(
                                      onTap: currentVideo != null
                                          ? () {
                                              _pauseCurrentVideo();
                                              VideoInfoBottomSheet.show(
                                                context,
                                                currentVideo,
                                                onVisitUrl: () =>
                                                    _pauseCurrentVideo(),
                                                onReturnFromUrl: () =>
                                                    _resumeCurrentVideo(),
                                              ).then((_) {
                                                _resumeCurrentVideo();
                                              });
                                            }
                                          : null,
                                      borderRadius: BorderRadius.circular(25),
                                      child: Icon(
                                        Icons.info,
                                        color: AppTheme.getInfoColor(context),
                                        size: 28,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 16),

                          // Widget de Exploración de Videos
                          VideoExplorerButton(
                            onVideoSelected:
                                (
                                  video,
                                  playlist,
                                  startIndex, {
                                  String? categoryName,
                                }) {
                                  _handleVideoSelection(
                                    video,
                                    playlist,
                                    startIndex,
                                    categoryName: categoryName,
                                  );
                                },
                            onExplorerOpened: () {
                              _pauseCurrentVideo();
                            },
                            onExplorerClosed: () {
                              _resumeCurrentVideo();
                            },
                          ),
                          const SizedBox(height: 16),

                          // Widget de Monedas
                          Builder(
                            builder: (context) {
                              final currentVideo = _currentIndex < videos.length
                                  ? videos[_currentIndex]
                                  : videos.first;

                              // Usar el constructor con clave global para poder acceder al estado desde VideoCompletionHandler
                              return CoinsActionWidget.withGlobalKey(
                                video: currentVideo,
                                onDialogOpened: () {
                                  _pauseCurrentVideo();
                                },
                                onDialogClosed: () {
                                  _resumeCurrentVideo();
                                },
                                onCoinsEarned: () {
                                  // Callback opcional
                                },
                              );
                            },
                          ),
                          const SizedBox(height: 16),

                          // Widget de Likes
                          Builder(
                            builder: (context) {
                              final currentVideo =
                                  videos.isNotEmpty &&
                                      _currentIndex < videos.length
                                  ? videos[_currentIndex]
                                  : videos.first;

                              // Obtener la lista de videos con like desde el WalletBloc
                              List<String>? likedVideos;
                              final walletState = context
                                  .watch<WalletBloc>()
                                  .state;
                              if (walletState is WalletLoaded &&
                                  walletState.customerPoints != null) {
                                likedVideos =
                                    walletState.customerPoints!.adsLiked;
                                AppLogger.videoInfo(
                                  '📊 Videos con like obtenidos: ${likedVideos.length}',
                                );
                              }

                              return LikeActionWidget(
                                key: const ValueKey('likes_widget'),
                                video: currentVideo,
                                videoManager: _videoManager,
                                likedVideos: likedVideos,
                                onLikeToggled: () {
                                  // Refrescar los puntos del cliente para actualizar la lista de videos con like
                                  final authState = context
                                      .read<AuthBloc>()
                                      .state;
                                  if (authState is AuthAuthenticated &&
                                      authState.user.customerId != null &&
                                      authState.user.customerAfiliateId != null) {
                                    final customerId = authState.user.customerId
                                        .toString();
                                    final customerAfiliateId = authState
                                        .user
                                        .customerAfiliateId
                                        .toString();
                                    context.read<WalletBloc>().add(
                                      GetCustomerPointsEvent(
                                        customerId: customerId,
                                        customerAfiliateId: customerAfiliateId,
                                      ),
                                    );
                                  }
                                },
                              );
                            },
                          ),
                          // Espacio adicional al final de la columna de botones
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),

                    // Indicador de progreso
                    Positioned(
                      top: 120,
                      right: 16,
                      child:
                          _currentVideoController != null &&
                              _currentVideoController!.value.isInitialized
                          ? VideoProgressIndicatorMinimal(
                              controller: _currentVideoController,
                              size: 40,
                              strokeWidth: 5,
                              progressColor: AppTheme.getPrimaryColor(context),
                              backgroundColor: AppTheme.getTertiaryColor(
                                context,
                              ),
                              textColor: AppTheme.getInfoColor(context),
                            )
                          : const SizedBox(width: 84, height: 84),
                    ),
                  ],
                );
              } else {
                return const SizedBox.shrink();
              }
            },
          ),
        ),
      ),
      bottomNavigationBar: const SafeArea(child: AdBannerWidget()),
    );
  }

  // ✅ MÉTODO PRINCIPAL: Manejar cuando termina un video
  void _handleVideoFinished() {
    AppLogger.videoInfo(
      '🏁 Video finished callback received - Index: $_currentIndex',
    );

    // Log para depurar estado inicial
    AppLogger.videoInfo(
      '📍 DIAGNÓSTICO: Estado antes de manejar video finalizado:',
    );
    AppLogger.videoInfo('📍 - Video actual índice: $_currentIndex');
    AppLogger.videoInfo('📍 - Widget montado: ${mounted ? "Sí" : "No"}');

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        AppLogger.videoError('❌ Widget no está montado en postFrameCallback');
        return;
      }

      final videosState = context.read<VideosBloc>().state;
      List<Ad> videoList = [];
      if (videosState is VideosLoaded) {
        videoList = videosState.videos;
        AppLogger.videoInfo('📍 Videos cargados: ${videoList.length}');
      } else {
        AppLogger.videoError(
          '❌ Estado de videos no es VideosLoaded: ${videosState.runtimeType}',
        );
      }

      if (videoList.isNotEmpty && _currentIndex < videoList.length) {
        final currentVideo = videoList[_currentIndex];
        AppLogger.videoInfo(
          '🎞️ Procesando finalización de video: "${currentVideo.title}" (ID: ${currentVideo.id})',
        );

        // ✅ USE VideoCompletionHandler to handle video completion
        // Pero NO avanzar automáticamente al siguiente video
        AppLogger.videoInfo(
          '📍 Llamando a VideoCompletionHandler.handleVideoCompletion',
        );
        VideoCompletionHandler.handleVideoCompletion(
          context,
          currentVideo, // Pasar el video completo con sus puntos específicos
          onAnimationComplete: () {
            AppLogger.videoInfo('🌟 onAnimationComplete callback ejecutado');
            
            // ✅ NUEVO: Auto-avance con límite de 5 videos
            _autoPlayCount++;
            AppLogger.videoInfo(
              '📊 Auto-play count: $_autoPlayCount/$_maxAutoPlayVideos',
            );

            if (_autoPlayCount < _maxAutoPlayVideos) {
              // Aún no hemos llegado al límite, avanzar automáticamente
              AppLogger.videoInfo(
                '▶️ Auto-avanzando al siguiente video ($_autoPlayCount/$_maxAutoPlayVideos)',
              );
              _advanceToNextVideo();
            } else {
              // Llegamos al límite, pausar y esperar interacción del usuario
              AppLogger.videoInfo(
                '🛑 Límite de auto-play alcanzado ($_maxAutoPlayVideos videos). Esperando interacción del usuario.',
              );

              // Pausar el video actual para indicar visualmente que ha terminado
              if (_currentVideoController != null &&
                  _currentVideoController!.value.isPlaying) {
                _currentVideoController!.pause();
              }
            }
          },
          customPoints: currentVideo.metadata?.points ?? currentVideo.points,
          secondsWatched:
              currentVideo.seconds ?? currentVideo.metadata?.durationSeconds,
        );
      }
      // Eliminamos el else que llamaba a _advanceToNextVideo
      // para que nunca avance automáticamente
    });
  }

  /// ✅ NUEVO: Avanzar automáticamente al siguiente video
  void _advanceToNextVideo() {
    AppLogger.videoInfo('⏭️ Avanzando al siguiente video automáticamente');
    
    // Verificar que hay un siguiente video
    final videosBloc = context.read<VideosBloc>();
    final state = videosBloc.state;
    
    if (state is VideosLoaded && _currentIndex < state.videos.length - 1) {
      // Marcar que el siguiente cambio es automático
      _isAutoAdvancing = true;
      
      // Avanzar al siguiente video usando el PageController
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      AppLogger.videoInfo('⚠️ No hay más videos para avanzar automáticamente');
    }
  }

  // Handle manual video selection
  void _handleVideoSelection(
    Ad video,
    List<Ad> playlist,
    int startIndex, {
    String? categoryName,
  }) {
    _manualSelectionActive = true;

    AppLogger.videoInfo(
      '🎬 Iniciando selección de video: ${video.title} (ID: ${video.id}, Categoría: ${categoryName ?? "Todos"})',
    );

    // Si se especificó una categoría, actualizar el índice de categoría actual y cargar videos de esa categoría
    if (categoryName != null) {
      // Buscar el índice de la categoría en la lista de categorías
      final categoryIndex = _categoryNames.indexOf(categoryName);

      if (categoryIndex >= 0) {
        _currentCategoryIndex = categoryIndex;
        AppLogger.videoInfo(
          '🔄 Actualizando categoría actual a: $categoryName (índice: $_currentCategoryIndex)',
        );

        // Cargar videos de esta categoría específica
        AppLogger.videoInfo(
          '📋 Cargando videos filtrados por categoría: $categoryName antes de mostrar video seleccionado',
        );

        // Usar el mismo modo de carga que en _changeCategory
        if (_isRandomMode) {
          context.read<VideosBloc>().add(
            LoadRandomVideosEvent(categoryId: 0, limit: 20), // TODO: Actualizar también
          );
        } else {
          context.read<VideosBloc>().add(
            LoadVideosPaginatedEvent(categoryName: categoryName == 'Todos' ? null : categoryName),
          );
        }
      } else {
        AppLogger.videoError(
          '❌ No se encontró la categoría: $categoryName en la lista de categorías disponibles',
        );
      }
    } else {
      AppLogger.videoInfo(
        '⚠️ No se especificó categoría, usando la categoría actual: $_currentCategoryIndex',
      );
    }

    // Paso 1: Pausar y limpiar el video actual
    if (_currentVideoController != null) {
      try {
        AppLogger.videoInfo('⏸️ Pausando video actual');
        if (_currentVideoController!.value.isInitialized) {
          _currentVideoController!.pause();
        }
      } catch (e) {
        AppLogger.videoError('❌ Error al pausar video actual: $e');
      }
    }

    // Paso 2: Verificar que el índice corresponda al video correcto
    int verifiedIndex = startIndex;
    if (startIndex < playlist.length) {
      if (playlist[startIndex].id != video.id) {
        // El índice no corresponde al video seleccionado, buscar el índice correcto
        final correctIndex = playlist.indexWhere((v) => v.id == video.id);
        if (correctIndex >= 0) {
          verifiedIndex = correctIndex;
          AppLogger.videoInfo(
            '⚠️ Corrigiendo índice: $startIndex → $verifiedIndex para video ID: ${video.id}',
          );
        }
      }
    }

    // Paso 3: Limpiar el VideoManager antes de actualizar
    AppLogger.videoInfo('🧹 Limpiando VideoManager');
    _videoManager.removeListener(_onVideoManagerChanged);
    _videoManager.dispose();
    _videoManager = TikTokVideoManager();
    _videoManager.addListener(_onVideoManagerChanged);

    // Paso 4: Recrear PageController
    AppLogger.videoInfo('🔄 Recreando PageController');
    _pageController.dispose();
    _pageController = PageController(initialPage: verifiedIndex);

    // Paso 5: Actualizar VideoManager con la nueva lista
    AppLogger.videoInfo('📋 Actualizando lista de videos en VideoManager');
    _videoManager.updateVideos(playlist);

    // Paso 6: Actualizar estado y forzar reconstrucción del PageView
    setState(() {
      _currentIndex = verifiedIndex;
      _pageViewKey = UniqueKey();
      _currentVideoController =
          null; // Limpiar referencia al controlador anterior
    });

    // Paso 7: Navegar al video seleccionado con un delay para permitir que se cargue la categoría
    AppLogger.videoInfo(
      '▶️ Navegando al video seleccionado (índice: $verifiedIndex)',
    );

    // Aumentar el delay para dar tiempo a que se carguen los videos de la categoría
    // si se especificó una categoría
    final delayMs = (categoryName != null) ? 500 : 300;

    AppLogger.videoInfo(
      '⏳ Esperando $delayMs ms antes de navegar al video seleccionado',
    );

    AppLogger.videoInfo('🎬 Playlist: ${playlist.length} videos');

    Future.delayed(Duration(milliseconds: delayMs), () {
      if (mounted) {
        _videoManager.goToVideo(verifiedIndex);

        // Log adicional para depuración
        AppLogger.videoInfo(
          '🔔 Navegación completada al video ${video.title} (ID: ${video.id}) en categoría ${categoryName ?? "Todos"}',
        );
      }
    });

    AppLogger.videoInfo(
      '✅ Video seleccionado desde explorador: ${video.title} (índice: $verifiedIndex, ID: ${video.id})',
    );
  }

  // Este método fue eliminado para corregir errores de lint

  // Método para pausar el video actual
  void _pauseCurrentVideo() {
    if (_currentVideoController != null &&
        _currentVideoController!.value.isInitialized) {
      try {
        if (_currentVideoController!.value.isPlaying) {
          AppLogger.videoInfo(
            '⏸️ Pausando video actual por interacción con UI',
          );
          _currentVideoController!.pause();
        }
      } catch (e) {
        AppLogger.videoError('❌ Error al pausar video: $e');
      }
    }
  }

  // Método para reanudar el video actual
  void _resumeCurrentVideo() {
    if (_currentVideoController != null &&
        _currentVideoController!.value.isInitialized) {
      try {
        if (!_currentVideoController!.value.isPlaying) {
          AppLogger.videoInfo(
            '▶️ Reanudando video después de interacción con UI',
          );
          // Verificar si el video está en su posición final
          final position = _currentVideoController!.value.position;
          final duration = _currentVideoController!.value.duration;
          final isNearEnd =
              position >= duration - const Duration(milliseconds: 500);

          if (isNearEnd) {
            AppLogger.videoInfo(
              '📌 Manteniendo video en posición final: ${position.inSeconds}s',
            );
            // No hacer nada, mantener el video en su posición final
          } else {
            _currentVideoController!.play();
          }
        }
      } catch (e) {
        AppLogger.videoError('❌ Error al reanudar video: $e');
      }
    }
  }

  // Método para mostrar el explorador de videos (usado en el menú de opciones)
  void _showVideoExplorer() {
    _pauseCurrentVideo();
    HapticFeedback.mediumImpact();

    // Mostrar modal con explorador de videos por categoría
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      barrierColor: AppTheme.getBannerBackgroundColor(
        context,
      ).withValues(alpha: 0.8),
      builder: (context) => BlocProvider(
        create: (context) => di.getIt<VideoExplorerBloc>(),
        child: VideoExplorerPage(
          onVideoSelected:
              (
                video,
                playlist,
                startIndex, {
                String? categoryName,
              }) {
                _handleVideoSelection(
                  video,
                  playlist,
                  startIndex,
                  categoryName: categoryName,
                );
              },
          onClose: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  // Método para navegar a la categoría anterior
  void _navigateToPreviousCategory() {
    if (_categoryIds.isEmpty) return;

    // Calcular el índice anterior, con ciclo circular
    final previousIndex = (_currentCategoryIndex - 1 < 0)
        ? _categoryIds.length - 1
        : _currentCategoryIndex - 1;

    _changeCategory(previousIndex);
  }

  // Método para navegar a la siguiente categoría
  void _navigateToNextCategory() {
    if (_categoryIds.isEmpty) return;

    // Calcular el índice siguiente, con ciclo circular
    final nextIndex = (_currentCategoryIndex + 1 >= _categoryIds.length)
        ? 0
        : _currentCategoryIndex + 1;

    _changeCategory(nextIndex);
  }

  // Método para cambiar de categoría
  void _changeCategory(int newIndex) {
    // Evitar cambios si ya estamos en esa categoría
    if (_currentCategoryIndex == newIndex) return;

    // Aplicar vibración sutil para feedback táctil
    HapticFeedback.lightImpact();

    setState(() {
      _currentCategoryIndex = newIndex;
      _isAnimatingCategoryChange = true;
    });

    // Obtener el nombre de la categoría
    final categoryName = _categoryNames[newIndex];

    AppLogger.videoInfo(
      '🔄 Cambiando a categoría: $categoryName',
    );

    // Mostrar indicador de carga animado
    _showCategoryChangeIndicator(
      newIndex > _currentCategoryIndex ? 'right' : 'left',
    );

    // Cargar videos de la categoría seleccionada según el modo activo
    AppLogger.videoInfo(
      '🔄 Cambiando categoría en modo: ${_isRandomMode ? "ALEATORIO" : "NORMAL"} (Categoría: $categoryName)',
    );

    if (_isRandomMode) {
      // Cargar videos aleatorios de la categoría seleccionada
      AppLogger.videoInfo(
        '🎲 Cargando videos aleatorios para categoría $categoryName',
      );
      context.read<VideosBloc>().add(
        LoadRandomVideosEvent(categoryId: 0, limit: 20), // TODO: Actualizar LoadRandomVideosEvent también
      );
    } else {
      // Cargar videos ordenados por fecha de la categoría seleccionada
      AppLogger.videoInfo(
        '📅 Cargando videos ordenados por fecha para categoría $categoryName',
      );
      context.read<VideosBloc>().add(
        LoadVideosPaginatedEvent(categoryName: categoryName == 'Todos' ? null : categoryName),
      );
    }

    // Esperar a que se carguen los videos y luego navegar al primer video
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        AppLogger.videoInfo(
          '🔄 Reseteando índice de video al cambiar categoría: $_currentIndex -> 0',
        );
        
        setState(() {
          _isAnimatingCategoryChange = false;
          _currentIndex = 0; // ✅ RESETEAR índice al cambiar de categoría
        });
        
        // Resetear el VideoManager al primer video
        _videoManager.goToVideo(0);
        
        // Usar animación para cambiar de página
        _pageController.animateToPage(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
        
        AppLogger.videoInfo('✅ Navegación a primer video de categoría completada');
      }
    });
  }

  // Mostrar indicador animado de cambio de categoría
  void _showCategoryChangeIndicator(String direction) {
    // Crear un overlay para mostrar una animación de transición
    OverlayState? overlayState = Overlay.of(context);
    OverlayEntry? entry;

    entry = OverlayEntry(
      builder: (context) => Positioned.fill(
        child: Material(
          color: Colors.transparent,
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  direction == 'left'
                      ? Icons.arrow_back_ios_rounded
                      : Icons.arrow_forward_ios_rounded,
                  color: AppTheme.getLightColor(context).withValues(alpha: 0.8),
                  size: 32,
                ),
                const SizedBox(width: 12),
                Text(
                  _categoryNames[_currentCategoryIndex],
                  style: TextStyle(
                    color: AppTheme.getLightColor(
                      context,
                    ).withValues(alpha: 0.9),
                    fontSize: responsiveFontSizesScreen.bodyLarge(context),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    // Mostrar el overlay
    overlayState.insert(entry);

    // Remover después de un tiempo
    Future.delayed(const Duration(milliseconds: 500), () {
      entry?.remove();
    });
  }
}

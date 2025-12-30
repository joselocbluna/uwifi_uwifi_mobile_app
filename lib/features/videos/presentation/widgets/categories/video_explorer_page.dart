import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uwifiapp/core/presentation/widgets/loading_view.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/app_localizations.dart';
import '../../../../../core/utils/app_logger.dart';
import '../../../../../core/utils/responsive_font_sizes_screen.dart';
import '../../../domain/entities/ad.dart';
import '../../../domain/entities/genre_with_videos.dart';
import '../../bloc/video_explorer_bloc.dart';
import '../../bloc/video_explorer_event.dart';
import '../../bloc/video_explorer_state.dart';
import 'category_filter_widget.dart';
import 'search_bar_widget.dart';
import 'video_grid_widget.dart';

/// Widget principal para explorar videos con filtros y miniaturas
class VideoExplorerPage extends StatefulWidget {
  final Function(
    Ad video,
    List<Ad> playlist,
    int startIndex, {
    String? categoryName,
  })?
  onVideoSelected;
  final VoidCallback? onClose;

  const VideoExplorerPage({super.key, this.onVideoSelected, this.onClose});

  @override
  State<VideoExplorerPage> createState() => _VideoExplorerPageState();
}

class _VideoExplorerPageState extends State<VideoExplorerPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    // Configurar scroll infinito
    _scrollController.addListener(_onScroll);

    // Cargar categorías al inicializar
    Future.microtask(() {
      if (mounted) {
        context.read<VideoExplorerBloc>().add(const LoadCategoriesEvent());
        // ✅ NUEVO: Cargar automáticamente todos los videos al inicio
        // Aumentar el delay para asegurar que las categorías se hayan cargado completamente
        Future.delayed(const Duration(milliseconds: 800), () {
          if (mounted) {
            AppLogger.videoInfo(
              '🚀 Iniciando carga automática de todos los videos',
            );

            // Ocultar el teclado si está abierto
            FocusScope.of(context).unfocus();

            // Enviar evento para cargar todos los videos (categoría "All")
            context.read<VideoExplorerBloc>().add(
              const FilterByCategory(categoryName: 'All', clearCache: true),
            );

            // Log adicional para depuración
            AppLogger.videoInfo(
              '🔍 Evento FilterByCategory enviado con categoryName: All',
            );
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      // Cargar más videos cuando esté cerca del final
      context.read<VideoExplorerBloc>().add(const LoadMoreVideosEvent());
    }
  }

  void _onVideoTap(Ad video, int index) {
    AppLogger.videoInfo(
      '🎬 Video seleccionado desde explorador: ${video.title} (ID: ${video.id})',
    );

    // Buscar el índice correcto del video en la lista filtrada actual
    final currentState = context.read<VideoExplorerBloc>().state;
    if (currentState is VideoExplorerLoaded) {
      if (currentState.searchQuery.isNotEmpty) {
        AppLogger.videoInfo(
          '🎬 Video seleccionado desde búsqueda: ${currentState.searchQuery} (ID: ${video.id})',
        );

        // Usar la lista completa de videos disponible en el estado
        final videosCategory = currentState.categories
            .firstWhere((category) => category.id == video.categoryId)
            .videos;
        AppLogger.videoInfo(
          '💾 Usando lista completa de videos de categoría (${videosCategory.length}) para selección desde búsqueda',
        );

        // Encontrar el índice exacto del video por ID en la lista filtrada
        final correctIndex = videosCategory.indexWhere((v) => v.id == video.id);
        final useIndex = correctIndex >= 0 ? correctIndex : index;

        // Obtener información de categoría seleccionada
        AppLogger.videoInfo(
          '📊 Índice en grid: $index, Índice correcto en lista: $useIndex, Categoría: ${video.categoryName ?? "Todos"} (ID: ${video.categoryId ?? "null"})',
        );

        // Enviar evento al bloc
        context.read<VideoExplorerBloc>().add(
          SelectVideoEvent(
            videoId: video.id,
            startIndex: useIndex,
            categoryId: video.categoryId,
            categoryName: video.categoryName,
          ),
        );

        // Llamar al callback si existe
        Future.delayed(const Duration(milliseconds: 800), () {
          if (widget.onVideoSelected != null) {
            widget.onVideoSelected!(
              video,
              videosCategory,
              useIndex,
              categoryName: video.categoryName,
            );
          }
        });
      } else {
        // Seleccionar video desde vista de categoría
        AppLogger.videoInfo(
          '🎬 Video seleccionado desde categoría: ${currentState.selectedCategory?.name ?? "Todos"} (ID: ${currentState.selectedCategory?.id ?? "null"})',
        );

        // Usar la lista completa de videos filtrados por categoría
        final videosCategory = currentState.filteredVideos;
        AppLogger.videoInfo(
          '💾 Usando lista de videos filtrados (${videosCategory.length}) para selección desde categoría',
        );

        // Encontrar el índice exacto del video por ID en la lista filtrada
        final correctIndex = videosCategory.indexWhere((v) => v.id == video.id);
        final useIndex = correctIndex >= 0 ? correctIndex : index;

        // Obtener información de categoría seleccionada
        AppLogger.videoInfo(
          '📊 Índice en grid: $index, Índice correcto en lista: $useIndex, Categoría: ${currentState.selectedCategory?.name ?? "Todos"} (ID: ${currentState.selectedCategory?.id ?? "null"})',
        );

        // Enviar evento al bloc
        context.read<VideoExplorerBloc>().add(
          SelectVideoEvent(
            videoId: video.id,
            startIndex: useIndex,
            categoryId: currentState.selectedCategory?.id ?? 0,
            categoryName: currentState.selectedCategory?.name ?? 'Todos',
          ),
        );

        // Llamar al callback si existe
        if (widget.onVideoSelected != null) {
          widget.onVideoSelected!(
            video,
            videosCategory, // Usar la lista de videos filtrados por categoría
            useIndex,
            categoryName: currentState.selectedCategory?.name ?? 'Todos',
          );
        }
      }
    } else {
      // Si no tenemos el estado cargado, usar el índice original
      context.read<VideoExplorerBloc>().add(
        SelectVideoEvent(videoId: video.id, startIndex: index),
      );

      // Llamar al callback si existe (sin categoría)
      if (widget.onVideoSelected != null) {
        widget.onVideoSelected!(video, [video], index);
      }
    }
  }

  void _closeExplorer() {
    widget.onClose?.call();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<VideoExplorerBloc, VideoExplorerState>(
      listener: (context, state) {
        if (state is VideoSelectedForPlayback) {
          // Cerrar explorador y reproducir video
          widget.onVideoSelected?.call(
            state.selectedVideo,
            state.playlist,
            state.startIndex,
          );
          widget.onClose?.call();
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.getBackgroundColorExplorer(context),
        body: Stack(
          children: [
            // Contenido principal con padding para AppBar y Banner
            Padding(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 146, // AppBar height
                bottom: 60, // Banner height
              ),
              child: Column(
                children: [
                  // Barra de búsqueda
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                    child: SearchBarWidget(
                      controller: _searchController,
                      onChanged: (query) {
                        context.read<VideoExplorerBloc>().add(
                          SearchVideosEvent(query),
                        );
                      },
                    ),
                  ),

                  // Filtros de categorías
                  _buildCategoryFilters(),

                  // Grid de videos
                  Expanded(child: _buildVideoGrid()),
                ],
              ),
            ),

            // AppBar personalizado en la parte superior
            Positioned(
              top: 50,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.getBackgroundColorExplorer(context),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.getBackgroundColorExplorer(
                        context,
                      ).withValues(alpha: 0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Container(
                  height: 100,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: [
                      // Botón de cerrar
                      IconButton(
                        icon: Icon(
                          Icons.close,
                          color: AppTheme.getInfoColor(context),
                          size: 28,
                        ),
                        onPressed: _closeExplorer,
                      ),
                      const SizedBox(width: 8),

                      // Título y contador
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Título con overflow protection
                            Flexible(
                              child: Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('videos.explorer.title'),
                                style: TextStyle(
                                  color: AppTheme.getInfoColor(context),
                                  fontSize: responsiveFontSizesScreen
                                      .headingSmall(context),
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                            // Contador con overflow protection
                            BlocBuilder<VideoExplorerBloc, VideoExplorerState>(
                              builder: (context, state) {
                                if (state is VideoExplorerLoaded) {
                                  return Flexible(
                                    child: Text(
                                      AppLocalizations.of(context)
                                          .translate(
                                            'videos.explorer.availableVideos',
                                          )
                                          .replaceAll(
                                            '{count}',
                                            '${state.filteredVideos.length}',
                                          ),
                                      style: TextStyle(
                                        color: AppTheme.getInfoColor(
                                          context,
                                        ).withValues(alpha: 0.7),
                                        fontSize: responsiveFontSizesScreen
                                            .bodySmall(context),
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                  );
                                }
                                return const SizedBox.shrink();
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Banner de AdMob en la parte inferior
            Positioned(
              bottom: Platform.isIOS ? 0 : 48, // iOS: 0, Android: 48
              left: 0,
              right: 0,
              child: _buildAdBanner(context),
            ),
          ],
        ),
      ),
    );
  }

  // Banner de prueba de AdMob (igual que en home_page.dart)
  Widget _buildAdBanner(BuildContext context) {
    return Container(
      height: 60,
      width: MediaQuery.of(context).size.width,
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

  // Mantener una referencia al estado actual del filtro seleccionado
  GenreWithVideos? _currentSelectedCategory;

  Widget _buildCategoryFilters() {
    return BlocConsumer<VideoExplorerBloc, VideoExplorerState>(
      listenWhen: (previous, current) {
        // Solo escuchar cuando cambia selectedCategory
        if (previous is VideoExplorerLoaded && current is VideoExplorerLoaded) {
          return previous.selectedCategory != current.selectedCategory;
        }
        return false;
      },
      listener: (context, state) {
        if (state is VideoExplorerLoaded) {
          // Actualizar la referencia local
          _currentSelectedCategory = state.selectedCategory;
          AppLogger.videoInfo(
            '📢 LISTENER - Actualizado _currentSelectedCategory a: ${_currentSelectedCategory?.name ?? "null"}',
          );
        }
      },
      buildWhen: (previous, current) {
        // Reconstruir en cualquier cambio de estado
        return true;
      },
      builder: (context, state) {
        if (state is VideoExplorerLoaded) {
          // Ordenar las categorías alfabéticamente por nombre
          final sortedCategories = List<GenreWithVideos>.from(state.categories)
            ..sort((a, b) => a.name.compareTo(b.name));

          // Registrar en log para depuración
          AppLogger.videoInfo(
            'Categorías ordenadas alfabéticamente: ${sortedCategories.map((c) => c.name).join(', ')}',
          );

          // Log del estado actual
          AppLogger.videoInfo(
            '📢 WIDGET - Estado actual: selectedCategory: ${state.selectedCategory?.name ?? "null"}',
          );
          AppLogger.videoInfo(
            '📢 WIDGET - Referencia local: _currentSelectedCategory: ${_currentSelectedCategory?.name ?? "null"}',
          );

          // Usar la referencia local para el estado seleccionado
          // Esto asegura que el widget siempre tenga el estado más actualizado
          return CategoryFilterWidget(
            categories: sortedCategories, // Usar la lista ordenada
            totalUniqueVideos:
                state.videos.length, // Total de videos únicos (85)
            selectedCategory:
                _currentSelectedCategory, // Usar la referencia local en lugar de state.selectedCategory
            onCategorySelected: (category) {
              // Ocultar el teclado si está abierto
              FocusScope.of(context).unfocus();

              // Log detallado antes de enviar el evento
              AppLogger.videoInfo(
                '📍 Iniciando selección de categoría: ${category?.name ?? "All"}',
              );

              // Actualizar inmediatamente la referencia local para una respuesta visual inmediata
              setState(() {
                _currentSelectedCategory = category;
                AppLogger.videoInfo(
                  '🔄 Actualizando _currentSelectedCategory inmediatamente a: ${_currentSelectedCategory?.name ?? "null"}',
                );
              });

              if (category == null) {
                // Show all videos
                AppLogger.videoInfo(
                  '📡 Enviando evento FilterByCategory con categoryName: "All"',
                );
                context.read<VideoExplorerBloc>().add(
                  const FilterByCategory(categoryName: 'All'),
                );
              } else {
                // Filter by specific category
                AppLogger.videoInfo(
                  '📡 Enviando evento FilterByCategory con categoryId: ${category.id}, categoryName: "${category.name}"',
                );
                context.read<VideoExplorerBloc>().add(
                  FilterByCategory(
                    categoryId: category.id,
                    categoryName: category.name,
                  ),
                );
              }

              // Registrar acción completa para depuración
              AppLogger.videoInfo(
                '✅ Categoría seleccionada: ${category?.name ?? "All"}, teclado ocultado, evento enviado al bloc',
              );

              // Vibrar para dar feedback táctil al usuario
              HapticFeedback.selectionClick();
            },
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildVideoGrid() {
    return BlocBuilder<VideoExplorerBloc, VideoExplorerState>(
      builder: (context, state) {
        if (state is VideoExplorerLoading) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const LoadingView(),
                const SizedBox(height: 16),
                Builder(
                  builder: (context) => Text(
                    AppLocalizations.of(
                      context,
                    ).translate('videos.explorer.loadingVideos'),
                    style: TextStyle(
                      color: AppTheme.getInfoColor(
                        context,
                      ).withValues(alpha: 0.7),
                      fontSize: responsiveFontSizesScreen.bodyLarge(context),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        if (state is VideoExplorerError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  color: AppTheme.getRedColor(context).withValues(alpha: 0.8),
                  size: 48,
                ),
                const SizedBox(height: 16),
                Builder(
                  builder: (context) => Text(
                    AppLocalizations.of(
                      context,
                    ).translate('videos.explorer.errorTitle'),
                    style: TextStyle(
                      color: AppTheme.getInfoColor(
                        context,
                      ).withValues(alpha: 0.9),
                      fontSize: responsiveFontSizesScreen.bodyLarge(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  state.message,
                  style: TextStyle(
                    color: AppTheme.getInfoColor(
                      context,
                    ).withValues(alpha: 0.7),
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    context.read<VideoExplorerBloc>().add(
                      const RefreshVideosEvent(),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.getInfoColor(
                      context,
                    ).withValues(alpha: 0.1),
                    foregroundColor: AppTheme.getInfoColor(context),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Builder(
                    builder: (context) => Text(
                      AppLocalizations.of(
                        context,
                      ).translate('videos.explorer.retryButton'),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        if (state is VideoExplorerLoaded) {
          // Log para verificar la cantidad de videos cargados
          AppLogger.videoInfo(
            '📊 Mostrando ${state.filteredVideos.length} videos en UI',
          );

          if (state.filteredVideos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    state.searchQuery.isNotEmpty
                        ? Icons.search_off
                        : Icons.video_library_outlined,
                    color: AppTheme.getInfoColor(
                      context,
                    ).withValues(alpha: 0.5),
                    size: 64,
                  ),
                  const SizedBox(height: 16),
                  Builder(
                    builder: (context) => Text(
                      state.searchQuery.isNotEmpty
                          ? AppLocalizations.of(
                              context,
                            ).translate('videos.explorer.noVideosFound')
                          : AppLocalizations.of(
                              context,
                            ).translate('videos.explorer.noVideosAvailable'),
                      style: TextStyle(
                        color: AppTheme.getInfoColor(
                          context,
                        ).withValues(alpha: 0.8),
                        fontSize: responsiveFontSizesScreen.bodyLarge(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Builder(
                    builder: (context) => Text(
                      state.searchQuery.isNotEmpty
                          ? AppLocalizations.of(
                              context,
                            ).translate('videos.explorer.tryDifferentSearch')
                          : AppLocalizations.of(context).translate(
                              'videos.explorer.selectDifferentCategory',
                            ),
                      style: TextStyle(
                        color: AppTheme.getInfoColor(
                          context,
                        ).withValues(alpha: 0.6),
                        fontSize: responsiveFontSizesScreen.bodyMedium(context),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return VideoGridWidget(
            videos: state.filteredVideos,
            scrollController: _scrollController,
            onVideoTap: _onVideoTap,
            isLoadingMore: state.isLoadingMore,
            isRefreshing: state.isRefreshing,
            onRefresh: () {
              context.read<VideoExplorerBloc>().add(const RefreshVideosEvent());
            },
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}

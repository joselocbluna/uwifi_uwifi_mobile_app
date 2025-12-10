import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/app_logger.dart';
import '../../data/datasources/video_search_service.dart';
import '../../domain/entities/ad.dart';
import '../../domain/entities/genre_with_videos.dart';
import '../../domain/usecases/get_ads.dart';
import '../../domain/usecases/get_ads_with_params.dart';
import '../../domain/usecases/get_genres_with_videos.dart';
import 'video_explorer_event.dart';
import 'video_explorer_state.dart';

/// BLoC para la exploración y filtrado de videos
class VideoExplorerBloc extends Bloc<VideoExplorerEvent, VideoExplorerState> {
  final GetAds getAdsUseCase;
  final GetAdsWithParams getAdsWithParamsUseCase;
  final GetGenresWithVideos getGenresWithVideosUseCase;
  final VideoSearchService videoSearchService;

  // Cache para optimizar rendimiento
  final Map<String, List<Ad>> _videoCache = {};
  final Map<int, List<Ad>> _categoryCache = {};
  List<GenreWithVideos> _categoriesCache = [];

  VideoExplorerBloc({
    required this.getAdsUseCase,
    required this.getAdsWithParamsUseCase,
    required this.getGenresWithVideosUseCase,
    required this.videoSearchService,
  }) : super(const VideoExplorerInitial()) {
    on<LoadCategoriesEvent>(_onLoadCategories);
    on<FilterByCategory>(_onFilterByCategory);
    on<SearchVideosEvent>(_onSearchVideos);
    on<LoadMoreVideosEvent>(_onLoadMoreVideos);
    on<RefreshVideosEvent>(_onRefreshVideos);
    on<SelectVideoEvent>(_onSelectVideo);
    on<ClearFiltersEvent>(_onClearFilters);
  }

  /// Cargar categorías disponibles
  Future<void> _onLoadCategories(
    LoadCategoriesEvent event,
    Emitter<VideoExplorerState> emit,
  ) async {
    emit(const VideoExplorerLoading());

    try {
      AppLogger.videoInfo('🔄 Cargando categorías para explorador...');

      // Intentar usar cache primero
      if (_categoriesCache.isNotEmpty) {
        AppLogger.videoInfo('✅ Usando categorías desde cache');
        emit(
          VideoExplorerLoaded(
            categories: _categoriesCache,
            videos: const [],
            filteredVideos: const [],
          ),
        );
        return;
      }

      final result = await getGenresWithVideosUseCase(NoParams());

      result.fold(
        (failure) {
          AppLogger.videoError(
            '❌ Error cargando categorías: ${_mapFailureToMessage(failure)}',
          );
          emit(
            VideoExplorerError(
              message: _mapFailureToMessage(failure),
              errorCode: failure.runtimeType.toString(),
            ),
          );
        },
        (categories) {
          _categoriesCache = categories;
          AppLogger.videoInfo('✅ Categorías cargadas: ${categories.length}');

          // Extraer todos los videos de todas las categorías
          final allVideos = categories
              .expand((category) => category.videos)
              .toList();
          AppLogger.videoInfo(
            '🎥 Total de videos extraídos de categorías: ${allVideos.length}',
          );

          emit(
            VideoExplorerLoaded(
              categories: categories,
              videos: allVideos, // Guardar todos los videos aquí
              filteredVideos: const [],
            ),
          );
        },
      );
    } catch (e) {
      AppLogger.videoError('❌ Error inesperado cargando categorías: $e');
      emit(
        const VideoExplorerError(
          message: 'Error inesperado al cargar categorías',
          errorCode: 'UNEXPECTED_ERROR',
        ),
      );
    }
  }

  /// Filtrar videos por categoría
  Future<void> _onFilterByCategory(
    FilterByCategory event,
    Emitter<VideoExplorerState> emit,
  ) async {
    if (state is! VideoExplorerLoaded) return;

    final currentState = state as VideoExplorerLoaded;

    try {
      AppLogger.videoInfo(
        '🔍 Filtrando por categoría: ${event.categoryName} (ID: ${event.categoryId})',
      );

      // Mostrar estado de carga
      emit(currentState.copyWith(isRefreshing: true));

      String cacheKey = 'category_${event.categoryId ?? 'all'}';

      // Verificar cache si no se solicita limpiar
      if (!event.clearCache && _videoCache.containsKey(cacheKey)) {
        AppLogger.videoInfo(
          '✅ Usando videos desde cache para: ${event.categoryName}',
        );
        final cachedVideos = _videoCache[cacheKey]!;

        // Encontrar categoría seleccionada
        GenreWithVideos? selectedCategory;

        // Si es la categoría "All", establecer explícitamente a null
        if (event.categoryName == 'All' || event.categoryId == null) {
          selectedCategory = null;
          AppLogger.videoInfo(
            '📍 BLOC CACHE - Categoría "All" seleccionada, estableciendo selectedCategory a null',
          );
        } else {
          // Para otras categorías, buscar por ID
          selectedCategory = currentState.categories.firstWhere(
            (cat) => cat.id == event.categoryId,
            orElse: () => currentState.categories.first,
          );
        }

        AppLogger.videoInfo(
          '📍 BLOC CACHE - Emitiendo estado con selectedCategory: ${selectedCategory?.name ?? "null"}',
        );

        emit(
          currentState.copyWith(
            filteredVideos: cachedVideos,
            selectedCategory: selectedCategory,
            searchQuery: '',
            isRefreshing: false,
            currentPage: 1,
            hasMoreVideos: cachedVideos.length >= 20,
          ),
        );
        return;
      }

      // ✅ NUEVO: Filtrar usando las categorías que ya tenemos cargadas
      List<Ad> videos;

      if (event.categoryId == null || event.categoryName == 'All') {
        // Mostrar todos los videos (sin duplicados)
        AppLogger.videoInfo('🔍 Mostrando todos los videos');
        
        // Usar un Set para eliminar duplicados basados en el ID del video
        final uniqueVideosMap = <String, Ad>{};
        for (var category in currentState.categories) {
          for (var video in category.videos) {
            uniqueVideosMap[video.id] = video;
          }
        }
        videos = uniqueVideosMap.values.toList();
        
        AppLogger.videoInfo(
          '📊 Total de videos únicos: ${videos.length}',
        );
      } else {
        // Filtrar por categoría específica usando los videos ya cargados
        final categoryToFilter = currentState.categories.firstWhere(
          (cat) => cat.id == event.categoryId,
          orElse: () => currentState.categories.first,
        );
        
        videos = categoryToFilter.videos;
        
        AppLogger.videoInfo(
          '🔍 Filtrando por categoría "${categoryToFilter.name}": ${videos.length} videos',
        );
      }

      // Guardar en cache
      _videoCache[cacheKey] = videos;

      // Encontrar categoría seleccionada para el estado
      GenreWithVideos? selectedCategory;

      // Si es la categoría "All", establecer explícitamente a null
      if (event.categoryName == 'All' || event.categoryId == null) {
        selectedCategory = null;
        AppLogger.videoInfo(
          '📍 BLOC - Categoría "All" seleccionada, estableciendo selectedCategory a null',
        );
      } else {
        // Para otras categorías, buscar por ID
        selectedCategory = currentState.categories.firstWhere(
          (cat) => cat.id == event.categoryId,
          orElse: () => currentState.categories.first,
        );
      }

      // Log para depurar el estado de selectedCategory
      AppLogger.videoInfo(
        '📍 BLOC - Estableciendo selectedCategory: ${selectedCategory?.name ?? "null"} para evento con categoryName: ${event.categoryName}',
      );

      // Log detallado del resultado de filtrado
      AppLogger.videoInfo(
        '📊 Resultado del filtrado - Categoría: ${event.categoryName} (ID: ${event.categoryId})',
      );
      AppLogger.videoInfo('📂 Total videos encontrados: ${videos.length}');
      AppLogger.videoInfo(
        '✅ Videos filtrados exitosamente para ${event.categoryName}',
      );

      // Usar un Set para obtener videos únicos (sin duplicados)
      final uniqueVideosMap = <String, Ad>{};
      for (var category in currentState.categories) {
        for (var video in category.videos) {
          uniqueVideosMap[video.id] = video;
        }
      }
      final allVideos = uniqueVideosMap.values.toList();

      emit(
        currentState.copyWith(
          videos: allVideos, // Mantener la lista completa de videos únicos
          filteredVideos: videos,
          selectedCategory: selectedCategory,
          searchQuery: '',
          isRefreshing: false,
          currentPage: 1,
          hasMoreVideos: videos.length >= 20,
        ),
      );
    } catch (e) {
      AppLogger.videoError('❌ Error inesperado filtrando videos: $e');
      emit(currentState.copyWith(isRefreshing: false));
    }
  }

  /// Buscar videos por texto usando el servicio RPC de Supabase
  Future<void> _onSearchVideos(
    SearchVideosEvent event,
    Emitter<VideoExplorerState> emit,
  ) async {
    if (state is! VideoExplorerLoaded) return;

    final currentState = state as VideoExplorerLoaded;

    try {
      AppLogger.videoInfo('🔍 Buscando videos con RPC: "${event.query}"');

      // Si la consulta está vacía, mostrar todos los videos
      if (event.query.isEmpty) {
        // Asegurar que tenemos la lista completa de videos
        final allVideos = currentState.categories
            .expand((category) => category.videos)
            .toList();

        // Ordena los videos por fecha de creación
        final sortedVideos = allVideos
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        emit(
          currentState.copyWith(
            videos: sortedVideos, // Mantener la lista completa de videos
            searchQuery: '',
            filteredVideos: allVideos, // Mostrar todos los videos
            isRefreshing: false,
          ),
        );
        return;
      }

      // Mostrar estado de carga
      emit(currentState.copyWith(isRefreshing: true));

      // Usar el servicio de búsqueda RPC
      final searchResults = await videoSearchService.searchVideos(event.query);

      // Actualizar el estado con los resultados de la búsqueda
      emit(
        currentState.copyWith(
          searchQuery: event.query,
          filteredVideos: searchResults,
          isRefreshing: false,
        ),
      );

      AppLogger.videoInfo(
        '✅ Búsqueda RPC completada: ${searchResults.length} resultados',
      );
    } catch (e) {
      AppLogger.videoError('❌ Error en búsqueda RPC: $e');
      // En caso de error, mantener el estado actual pero quitar el indicador de carga
      emit(currentState.copyWith(isRefreshing: false));
    }
  }

  /// Cargar más videos (paginación)
  Future<void> _onLoadMoreVideos(
    LoadMoreVideosEvent event,
    Emitter<VideoExplorerState> emit,
  ) async {
    if (state is! VideoExplorerLoaded) return;

    final currentState = state as VideoExplorerLoaded;

    if (currentState.isLoadingMore || !currentState.hasMoreVideos) {
      return;
    }

    try {
      emit(currentState.copyWith(isLoadingMore: true));

      final nextPage = currentState.currentPage + 1;
      final categoryName = currentState.selectedCategory?.name;

      AppLogger.videoInfo(
        '📄 Cargando página $nextPage para categoría: ${categoryName ?? "todas"}',
      );

      final result = await getAdsWithParamsUseCase(
        GetAdsParams(page: nextPage, categoryName: categoryName),
      );

      result.fold(
        (failure) {
          AppLogger.videoError(
            '❌ Error cargando más videos: ${_mapFailureToMessage(failure)}',
          );
          emit(currentState.copyWith(isLoadingMore: false));
        },
        (newVideos) {
          final updatedVideos = [...currentState.filteredVideos, ...newVideos];

          // Actualizar cache
          String cacheKey = 'category_${categoryName ?? 'all'}';
          _videoCache[cacheKey] = updatedVideos;

          AppLogger.videoInfo(
            '✅ Más videos cargados: ${newVideos.length} nuevos, ${updatedVideos.length} total',
          );

          emit(
            currentState.copyWith(
              filteredVideos: updatedVideos,
              isLoadingMore: false,
              currentPage: nextPage,
              hasMoreVideos: newVideos.length >= 20,
            ),
          );
        },
      );
    } catch (e) {
      AppLogger.videoError('❌ Error inesperado cargando más videos: $e');
      emit(currentState.copyWith(isLoadingMore: false));
    }
  }

  /// Refrescar videos
  Future<void> _onRefreshVideos(
    RefreshVideosEvent event,
    Emitter<VideoExplorerState> emit,
  ) async {
    if (state is! VideoExplorerLoaded) return;

    final currentState = state as VideoExplorerLoaded;

    // Limpiar cache y recargar
    _videoCache.clear();
    _categoryCache.clear();

    if (currentState.selectedCategory != null) {
      add(
        FilterByCategory(
          categoryId: currentState.selectedCategory!.id,
          categoryName: currentState.selectedCategory!.name,
          clearCache: true,
        ),
      );
    } else {
      add(const FilterByCategory(categoryName: 'Todos', clearCache: true));
    }
  }

  /// Seleccionar video para reproducir
  Future<void> _onSelectVideo(
    SelectVideoEvent event,
    Emitter<VideoExplorerState> emit,
  ) async {
    if (state is! VideoExplorerLoaded) return;

    final currentState = state as VideoExplorerLoaded;

    try {
      // Buscar el video seleccionado
      final selectedVideo = currentState.filteredVideos.firstWhere(
        (video) => video.id == event.videoId,
      );

      // Usar la categoría pasada en el evento o la del estado actual
      final categoryId = event.categoryId ?? currentState.selectedCategory?.id;
      final categoryName =
          event.categoryName ?? currentState.selectedCategory?.name;

      AppLogger.videoInfo(
        '🎬 Video seleccionado: ${selectedVideo.title} (Categoría: ${categoryName ?? "Todos"}, ID: ${categoryId ?? "null"})',
      );

      emit(
        VideoSelectedForPlayback(
          selectedVideo: selectedVideo,
          playlist: currentState.filteredVideos,
          startIndex: event.startIndex,
          categoryId: categoryId,
          categoryName: categoryName,
        ),
      );
    } catch (e) {
      AppLogger.videoError('❌ Error seleccionando video: $e');
    }
  }

  /// Limpiar filtros
  Future<void> _onClearFilters(
    ClearFiltersEvent event,
    Emitter<VideoExplorerState> emit,
  ) async {
    if (state is! VideoExplorerLoaded) return;

    final currentState = state as VideoExplorerLoaded;

    emit(
      currentState.copyWith(
        searchQuery: '',
        filteredVideos: currentState.videos,
        clearCategory: true,
      ),
    );

    AppLogger.videoInfo('🧹 Filtros limpiados');
  }

  /// Mapear errores a mensajes de usuario
  String _mapFailureToMessage(Failure failure) {
    switch (failure.runtimeType) {
      case ServerFailure _:
        return 'Error de conexión con el servidor';
      case CacheFailure _:
        return 'Error al acceder a los datos locales';
      case NetworkFailure _:
        return 'Verifique su conexión a internet';
      default:
        return 'Ha ocurrido un error inesperado';
    }
  }

  @override
  Future<void> close() {
    _videoCache.clear();
    _categoryCache.clear();
    _categoriesCache.clear();
    return super.close();
  }
}

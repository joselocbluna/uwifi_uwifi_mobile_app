import 'package:flutter/foundation.dart';
import 'package:uwifiapp/core/constants/app_constants.dart';
import 'package:uwifiapp/core/api/postgrest_api_client.dart';

import '../../../../core/errors/exceptions.dart';
import '../models/ad_model.dart';
import '../models/genre_with_videos_model.dart';
import 'videos_remote_data_source.dart';

class VideosRemoteDataSourceImpl implements VideosRemoteDataSource {
  final PostgrestApiClient apiClient;

  VideosRemoteDataSourceImpl({required this.apiClient});

  /// Método helper para reintentar requests con backoff exponencial
  Future<T> _retryRequest<T>(
    Future<T> Function() request, {
    int maxRetries = 3,
    String functionName = 'desconocida',
  }) async {
    int attempt = 0;
    while (attempt < maxRetries) {
      try {
        return await request();
      } catch (e, stackTrace) {
        attempt++;
        if (attempt >= maxRetries) {
          debugPrint(
            '❌ Función: $functionName - Máximo de reintentos alcanzado: $e',
          );
          debugPrint('❌ StackTrace: $stackTrace');
          rethrow;
        }

        final delayMs =
            (attempt * 1000) + (attempt * 500); // Backoff exponencial
        debugPrint(
          '🔄 Función: $functionName - Reintentando request en ${delayMs}ms (intento $attempt/$maxRetries)',
        );
        await Future.delayed(Duration(milliseconds: delayMs));
      }
    }
    throw ServerException();
  }

  @override
  Future<List<AdModel>> getVideos() async {
    return _retryRequest(() async {
      final response = await apiClient.getList(
        'media_library.media_files',
        queryParameters: {
          'file_type': 'video',
          'sort_by': 'created_at_timestamp',
          'order': 'desc',
          'limit': 200,
        },
      );

      return response
          .map((json) => AdModel.fromJson(json as Map<String, dynamic>))
          .toList();
    }, functionName: 'getVideos');
  }

  @override
  Future<List<AdModel>> getVideosPaginated({
    required int page,
    int limit = 10,
    String? categoryName,
  }) async {
    return _retryRequest(() async {
      debugPrint(
        '🔎 Cargando videos paginados - Página: $page, Categoría: ${categoryName ?? "All"}',
      );

      // Obtener todos los videos de tipo video
      final response = await apiClient.getList(
        'media_library.media_files',
        queryParameters: {
          'file_type': 'video',
          'sort_by': 'created_at_timestamp',
          'order': 'desc',
          'page': page,
          'limit': limit,
        },
      );

      final allVideos = response
          .map((json) => AdModel.fromJson(json as Map<String, dynamic>))
          .toList();

      // Si se especifica una categoría, filtrar localmente por el array categories
      if (categoryName != null &&
          categoryName.isNotEmpty &&
          categoryName != 'All') {
        debugPrint(
          '🔍 Filtrando videos que contengan la categoría: "$categoryName"',
        );
        final filteredVideos = allVideos.where((video) {
          if (video.categories == null || video.categories!.isEmpty) {
            return false;
          }
          // Verificar si el array categories contiene el categoryName
          final hasCategory = video.categories!.contains(categoryName);
          if (hasCategory) {
            debugPrint(
              '✅ Video "${video.title}" contiene categoría "$categoryName"',
            );
          }
          return hasCategory;
        }).toList();

        debugPrint(
          '📊 Videos filtrados: ${filteredVideos.length} de ${allVideos.length}',
        );
        return filteredVideos;
      }

      debugPrint('📊 Videos obtenidos (sin filtro): ${allVideos.length}');
      return allVideos;
    });
  }

  @override
  Future<List<AdModel>> getRandomVideos({
    int limit = 10,
    int? categoryId,
  }) async {
    return _retryRequest(() async {
      debugPrint(
        '🎲 Obteniendo videos aleatorios usando RPC (límite: $limit, categoría: $categoryId)',
      );

      final response = await apiClient.getList(
        'media_library.media_files',
        queryParameters: {
          'file_type': 'video',
          'is_active': true,
          'limit': 200,
        },
      );

      var videos = response
          .map((json) => AdModel.fromJson(json as Map<String, dynamic>))
          .where((video) {
        if (categoryId == null || categoryId <= 0) {
          return true;
        }
        return video.categoryId == categoryId ||
            (video.categories?.contains(categoryId.toString()) ?? false);
      }).toList();

      videos.shuffle();
      if (videos.length > limit) {
        videos = videos.take(limit).toList();
      }

      if (videos.isNotEmpty && videos.length > 1) {
        debugPrint('🔍 Verificando orden aleatorio de los primeros 5 videos:');
        for (int i = 0; i < videos.length && i < 5; i++) {
          final video = videos[i];
          debugPrint(
            '  Video #$i: ${video.id} - ${video.title} (prioridad: ${video.priority})',
          );
        }
      }

      return videos;
    }, functionName: 'getRandomVideos');
  }

  @override
  Future<List<GenreWithVideosModel>> getVideosByGenre() async {
    return _retryRequest(() async {
      debugPrint('🔍 Obteniendo géneros con videos...');

      // 1. Primero obtener todos los géneros desde la nueva tabla media_categories
      final genresResponse = await _retryRequest(() async {
        return await apiClient.getList(
          'media_library.media_categories',
          queryParameters: {
            'visible': true,
            'sort_by': 'name',
            'order': 'asc',
            'limit': 100,
          },
        );
      }, functionName: 'getVideosByGenre.getGenres');

      final genres = genresResponse.map((item) {
        final json = item as Map<String, dynamic>;
        return {
          'id': (json['id'] ?? 0).toString(),
          'name': json['name'] as String,
          'description': json['description'] as String?,
          // Usamos una imagen por defecto para mantener compatibilidad con la UI
          'poster_img': json['poster_img'] as String?,
        };
      }).toList();

      debugPrint(
        '📚 Obtenidos ${genres.length} géneros desde media_categories',
      );

      // 2. Ahora agrupamos videos por categoría usando la vista de media_files
      // Primero obtenemos todos los videos
      final videosResponse = await _retryRequest(() async {
        return await apiClient.getList(
          'media_library.media_files',
          queryParameters: {
            'file_type': 'video',
            'sort_by': 'created_at_timestamp',
            'order': 'desc',
            'limit': 500,
          },
        );
      }, functionName: 'getVideosByGenre.getVideos');

      final videos = videosResponse;
      debugPrint(
        '🎥 Obtenidos ${videos.length} videos desde vw_media_files_with_posters',
      );

      // Agrupamos los videos por categoría usando el array 'categories'
      final Map<String, List<Map<String, dynamic>>> videosByCategory = {};

      for (final item in videos) {
        final video = item as Map<String, dynamic>;
        // Obtener el array de categorías del video
        final categoriesArray = video['categories'] as List<dynamic>?;
        final videoTitle = video['title'] ?? video['name'] ?? 'Sin título';

        if (categoriesArray != null && categoriesArray.isNotEmpty) {
          // El video pertenece a múltiples categorías
          debugPrint(
            '📹 Video "$videoTitle" pertenece a ${categoriesArray.length} categorías: ${categoriesArray.join(", ")}',
          );

          for (var categoryName in categoriesArray) {
            final categoryNameStr = categoryName.toString();
            if (!videosByCategory.containsKey(categoryNameStr)) {
              videosByCategory[categoryNameStr] = [];
            }
            // Agregar el video a cada categoría a la que pertenece
            videosByCategory[categoryNameStr]!.add(video);
          }
        } else {
          // Fallback: usar category_name si no existe el array categories
          final categoryName =
              video['category_name'] ?? video['name'] ?? 'Sin categoría';
          debugPrint(
            '⚠️ Video "$videoTitle" no tiene array categories, usando category_name: $categoryName',
          );

          if (!videosByCategory.containsKey(categoryName)) {
            videosByCategory[categoryName] = [];
          }
          videosByCategory[categoryName]!.add(video);
        }
      }

      // Log resumen de agrupación
      debugPrint('📊 Resumen de agrupación de videos:');
      videosByCategory.forEach((categoryName, videos) {
        debugPrint('  - $categoryName: ${videos.length} videos');
      });

      // 3. Crear los objetos GenreWithVideosModel
      return videosByCategory.entries.map((entry) {
        final String genreName = entry.key;
        final List<Map<String, dynamic>> categoryVideos = entry.value;

        // Buscar el ID correcto del género por nombre
        final matchingGenre = genres.firstWhere(
          (g) => g['name'] == genreName,
          orElse: () => {
            'id': '0', // Ahora los IDs son String
            'name': genreName,
            'description': null,
            'poster_img':
                '${AppConstants.baseUrl}/assets/placeholder_no_image.jpg',
          },
        );

        // Crear un nuevo objeto JSON con el ID correcto y los videos
        final Map<String, dynamic> enrichedGenreData = {
          'id': matchingGenre['id'],
          'name': genreName,
          'description': matchingGenre['description'],
          'poster_img': matchingGenre['poster_img'],
          'videos': categoryVideos,
        };

        debugPrint(
          '🔑 Procesando categoría "$genreName" (ID: ${matchingGenre['id']}) con ${categoryVideos.length} videos',
        );

        return GenreWithVideosModel.fromJson(enrichedGenreData);
      }).toList();
    }, functionName: 'getVideosByGenre');
  }

  @override
  Future<AdModel> getVideo(String id) async {
    return _retryRequest(() async {
      final response = await apiClient.getSingle(
        'media_library.media_files',
        queryParameters: {'media_file_id': id, 'limit': 1},
      );

      if (response == null) {
        throw ServerException();
      }

      return AdModel.fromJson(response);
    }, functionName: 'getVideo');
  }

  @override
  Future<bool> markVideoAsViewed(String id) async {
    try {
      // Aquí podríamos tener una tabla de visualizaciones de videos
      // por ahora simplemente retornamos true como ejemplo
      return true;
    } catch (e) {
      throw ServerException();
    }
  }

  @override
  Future<bool> likeVideo(String id) async {
    try {
      // Implementación para dar like a un video
      // Podría involucrar una tabla de likes de usuarios
      return true;
    } catch (e) {
      throw ServerException();
    }
  }

  @override
  Future<bool> unlikeVideo(String id) async {
    try {
      // Implementación para quitar like a un video
      // Podría involucrar eliminar un registro de la tabla de likes
      return true;
    } catch (e) {
      throw ServerException();
    }
  }
}

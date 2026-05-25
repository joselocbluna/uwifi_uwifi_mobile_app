import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uwifiapp/core/constants/app_constants.dart';

import '../../../../core/errors/exceptions.dart';
import '../models/ad_model.dart';
import '../models/genre_with_videos_model.dart';
import 'videos_remote_data_source.dart';

class VideosRemoteDataSourceImpl implements VideosRemoteDataSource {
  final SupabaseClient supabaseClient;
  late final SupabaseClient _mediaLibraryClient;

  VideosRemoteDataSourceImpl({required this.supabaseClient}) {
    // Obtener el cliente específico para el esquema media_library
    _mediaLibraryClient = GetIt.instance.get<SupabaseClient>(
      instanceName: 'mediaLibraryClient',
    );
  }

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
      final response = await _mediaLibraryClient
          .from('vw_media_files_with_posters')
          .select()
          .eq('media_type', 'video') // Solo archivos de tipo video
          .order('media_created_at', ascending: false);

      return (response as List).map((json) => AdModel.fromJson(json)).toList();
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
      final offset = (page - 1) * limit;
      final response = await _mediaLibraryClient
          .from('vw_media_files_with_posters')
          .select()
          .eq('media_type', 'video')
          .order('media_created_at', ascending: false)
          .range(offset, offset + limit - 1);

      final allVideos = (response as List)
          .map((json) => AdModel.fromJson(json))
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

      // Llamar a la función RPC get_random_videos_by_genre
      final response = await _mediaLibraryClient.rpc(
        'get_random_videos_by_genre',
        params: {
          'p_category_id': categoryId != null && categoryId > 0
              ? categoryId
              : null,
        },
      );

      debugPrint('🎬 Obtenidos ${response.length} videos aleatorios desde RPC');

      // Log para verificar el orden aleatorio
      if (response.isNotEmpty && response.length > 1) {
        debugPrint('🔍 Verificando orden aleatorio de los primeros 5 videos:');
        for (int i = 0; i < response.length && i < 5; i++) {
          final video = response[i];
          debugPrint(
            '  Video #$i: ${video['id']} - ${video['media_title']} (prioridad: ${video['priority']})',
          );
        }
      }

      // Convertir la respuesta a una lista de AdModel
      final videos = (response as List)
          .map((json) => AdModel.fromJson(json))
          .toList();

      return videos;
    }, functionName: 'getRandomVideos');
  }

  @override
  Future<List<GenreWithVideosModel>> getVideosByGenre() async {
    return _retryRequest(() async {
      debugPrint('🔍 Obteniendo géneros con videos...');

      // 1. Primero obtener todos los géneros desde la nueva tabla media_categories
      final genresResponse = await _retryRequest(() async {
        return await _mediaLibraryClient
            .from('categories_posters')
            .select(
              'media_categories_id, category_name, category_description, file_url',
            )
            .order('category_name');
      }, functionName: 'getVideosByGenre.getGenres');

      final genres = (genresResponse as List).map((json) {
        return {
          'id': json['media_categories_id']
              .toString(), // Convertir explícitamente de int a String
          'name': json['category_name'] as String,
          'description': json['category_description'] as String?,
          // Usamos una imagen por defecto para mantener compatibilidad con la UI
          'poster_img': json['file_url'] as String,
        };
      }).toList();

      debugPrint(
        '📚 Obtenidos ${genres.length} géneros desde media_categories',
      );

      // 2. Ahora agrupamos videos por categoría usando la vista de media_files
      // Primero obtenemos todos los videos
      final videosResponse = await _retryRequest(() async {
        return await _mediaLibraryClient
            .from('vw_media_files_with_posters')
            .select()
            .eq('media_type', 'video')
            .order('media_created_at', ascending: false);
      }, functionName: 'getVideosByGenre.getVideos');

      final videos = videosResponse as List;
      debugPrint(
        '🎥 Obtenidos ${videos.length} videos desde vw_media_files_with_posters',
      );

      // Agrupamos los videos por categoría usando el array 'categories'
      final Map<String, List<Map<String, dynamic>>> videosByCategory = {};

      for (var video in videos) {
        // Obtener el array de categorías del video
        final categoriesArray = video['categories'] as List<dynamic>?;
        final videoTitle = video['media_title'] ?? 'Sin título';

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
          final categoryName = video['category_name'] ?? 'Sin categoría';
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
                '${AppConstants.baseUrl}/storage/v1/object/public/assets/placeholder_no_image.jpg',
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
      final response = await _mediaLibraryClient
          .from('vw_media_files_with_posters')
          .select()
          .eq('media_file_id', id)
          .single();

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

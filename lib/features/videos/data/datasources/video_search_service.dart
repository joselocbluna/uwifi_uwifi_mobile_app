import 'package:uwifiapp/core/api/postgrest_api_client.dart';

import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/ad.dart';
import '../models/ad_model.dart';

/// Servicio para buscar videos usando la función RPC de Supabase
class VideoSearchService {
  final PostgrestApiClient _apiClient;

  VideoSearchService({required PostgrestApiClient apiClient})
      : _apiClient = apiClient;

  /// Busca videos usando la función RPC search_videos
  Future<List<Ad>> searchVideos(String searchTerm) async {
    try {
      AppLogger.videoInfo('🔍 Buscando videos con RPC: "$searchTerm"');

      final response = await _apiClient.getList(
        'media_library.media_files',
        queryParameters: {
          'file_type': 'video',
          'limit': 500,
        },
      );

      final normalizedSearch = searchTerm.toLowerCase();
      final filtered = response.where((videoData) {
        final map = videoData as Map<String, dynamic>;
        final haystack = [
          map['title'],
          map['name'],
          map['description'],
          map['file_description'],
          map['partner'],
        ].whereType<String>().join(' ').toLowerCase();
        return haystack.contains(normalizedSearch);
      }).toList();

      if (filtered.isEmpty) {
        throw Exception(
          'No se encontraron videos para el término de búsqueda: $searchTerm',
        );
      }

      final List<Ad> videos = filtered
          .map(
            (videoData) => AdModel.fromJson(videoData as Map<String, dynamic>),
          )
          .toList();

      AppLogger.videoInfo(
        '✅ Búsqueda RPC completada: ${videos.length} resultados',
      );
      return videos;
    } catch (e) {
      AppLogger.videoError('❌ Error en búsqueda RPC: $e');
      rethrow;
    }
  }
}

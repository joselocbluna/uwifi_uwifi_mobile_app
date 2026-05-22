import 'package:uwifiapp/core/api/postgrest_api_client.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/genre_model.dart';
import 'genres_remote_data_source.dart';

class GenresRemoteDataSourceImpl implements GenresRemoteDataSource {
  final PostgrestApiClient apiClient;

  GenresRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<GenreModel>> getGenres() async {
    try {
      // Ahora usamos la tabla media_categories del esquema media_library
      final response = await apiClient.getList(
        'media_library.media_categories',
        queryParameters: {
          'sort_by': 'name',
          'order': 'asc',
          'limit': 100,
        },
      );

      return response.map((genre) => GenreModel.fromJson(genre)).toList();
    } catch (e) {
      throw ServerException();
    }
  }

  @override
  Future<List<GenreModel>> getVisibleGenres() async {
    try {
      final response = await apiClient.getList(
        'media_library.media_categories',
        queryParameters: {
          'visible': true,
          'sort_by': 'name',
          'order': 'asc',
          'limit': 100,
        },
      );

      return response.map((genre) => GenreModel.fromJson(genre)).toList();
    } catch (e) {
      throw ServerException();
    }
  }

  @override
  Future<GenreModel> getGenre(int id) async {
    try {
      final response = await apiClient.getSingle(
        'media_library.media_categories',
        queryParameters: {'id': id, 'limit': 1},
      );

      if (response == null) {
        throw ServerException();
      }

      return GenreModel.fromJson(response);
    } catch (e) {
      throw ServerException();
    }
  }
}

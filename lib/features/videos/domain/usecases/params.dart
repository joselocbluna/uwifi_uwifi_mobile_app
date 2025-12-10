import 'package:equatable/equatable.dart';

/// Parámetros para obtener un video específico por ID
class VideoParams extends Equatable {
  final String id;

  const VideoParams({required this.id});

  @override
  List<Object> get props => [id];
}

/// Parámetros para obtener videos paginados
class VideosPaginatedParams extends Equatable {
  final int page;
  final int limit;
  final String? categoryName;

  const VideosPaginatedParams({
    required this.page,
    this.limit = 10,
    this.categoryName,
  });

  @override
  List<Object?> get props => [page, limit, categoryName];
}

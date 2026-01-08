import 'package:equatable/equatable.dart';

import '../../data/models/metadata_json.dart';

/// Entidad que representa un video/anuncio en el dominio
class Ad extends Equatable {
  final String id; // Ahora es UUID (media_file_id)
  final String title; // media_title
  final String description; // file_description
  final String videoUrl; // media_url
  final String? thumbnailUrl; // poster_url
  final int? categoryId; // category_id
  final String? categoryName; // category_name
  final String? categoryImageUrl; // category_image_url
  final DateTime createdAt; // media_created_at
  final DateTime? posterCreatedAt; // poster_created_at
  final String mediaType; // media_type
  final String mediaMimeType; // media_mime_type
  final String priority; // priority
  final String? posterTitle; // poster_title
  final MetadataJson? metadata; // Metadatos adicionales del video
  final String? outlink;
  final String? partner;
  final int? points;
  final int? seconds;
  final List<String>? categories; // Array de nombres de categorías
  final int? organizationFk; // organization_fk
  final double? costPerClick; // cost_per_click
  final double? costPerImpression; // cost_per_impression
  final double? ratio; // ratio
  final int? pointsPerClick; // points_per_click
  final int? pointsDollarConversionFactor; // points_dollar_conversion_factor

  const Ad({
    required this.id,
    required this.title,
    required this.description,
    required this.videoUrl,
    required this.createdAt,
    required this.mediaType,
    required this.mediaMimeType,
    required this.priority,
    this.thumbnailUrl,
    this.categoryId,
    this.categoryName,
    this.categoryImageUrl,
    this.posterCreatedAt,
    this.posterTitle,
    this.metadata,
    this.outlink,
    this.partner,
    this.points,
    this.seconds,
    this.categories,
    this.organizationFk,
    this.costPerClick,
    this.costPerImpression,
    this.ratio,
    this.pointsPerClick,
    this.pointsDollarConversionFactor,
  });

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    videoUrl,
    thumbnailUrl,
    categoryId,
    categoryName,
    categoryImageUrl,
    createdAt,
    posterCreatedAt,
    mediaType,
    mediaMimeType,
    priority,
    metadata,
    posterTitle,
    outlink,
    partner,
    points,
    seconds,
    categories,
    organizationFk,
    costPerClick,
    costPerImpression,
    ratio,
    pointsPerClick,
    pointsDollarConversionFactor,
  ];

  /// Crea una copia con algunos campos modificados
  Ad copyWith({
    String? id,
    String? title,
    String? description,
    String? videoUrl,
    String? thumbnailUrl,
    int? categoryId,
    String? categoryName,
    String? categoryImageUrl,
    DateTime? createdAt,
    DateTime? posterCreatedAt,
    String? mediaType,
    String? mediaMimeType,
    String? priority,
    String? posterTitle,
    String? outlink,
    String? partner,
    int? points,
    int? seconds,
    List<String>? categories,
    int? organizationFk,
    double? costPerClick,
    double? costPerImpression,
    double? ratio,
    int? pointsPerClick,
    int? pointsDollarConversionFactor,
  }) {
    return Ad(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      videoUrl: videoUrl ?? this.videoUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      categoryImageUrl: categoryImageUrl ?? this.categoryImageUrl,
      createdAt: createdAt ?? this.createdAt,
      posterCreatedAt: posterCreatedAt ?? this.posterCreatedAt,
      mediaType: mediaType ?? this.mediaType,
      mediaMimeType: mediaMimeType ?? this.mediaMimeType,
      priority: priority ?? this.priority,
      posterTitle: posterTitle ?? this.posterTitle,
      outlink: outlink ?? this.outlink,
      partner: partner ?? this.partner,
      points: points ?? this.points,
      seconds: seconds ?? this.seconds,
      categories: categories ?? this.categories,
      organizationFk: organizationFk ?? this.organizationFk,
      costPerClick: costPerClick ?? this.costPerClick,
      costPerImpression: costPerImpression ?? this.costPerImpression,
      ratio: ratio ?? this.ratio,
      pointsPerClick: pointsPerClick ?? this.pointsPerClick,
      pointsDollarConversionFactor: pointsDollarConversionFactor ?? this.pointsDollarConversionFactor,
    );
  }
}

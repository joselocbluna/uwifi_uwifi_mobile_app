import '../../domain/entities/ad.dart';
import 'metadata_json.dart';

/// Modelo de datos para la vista media_library.vw_media_files_with_posters de Supabase
class AdModel extends Ad {
  const AdModel({
    required super.id,
    required super.title,
    required super.description,
    required super.videoUrl,
    required super.createdAt,
    required super.mediaType,
    required super.mediaMimeType,
    required super.priority,
    super.thumbnailUrl,
    super.categoryId,
    super.categoryName,
    super.categoryImageUrl,
    super.posterCreatedAt,
    super.posterTitle,
    super.metadata,
    super.outlink,
    super.partner,
    super.points,
    super.seconds,
    super.categories,
    super.organizationFk,
    super.costPerClick,
    super.costPerImpression,
    super.ratio,
    super.pointsPerClick,
    super.pointsDollarConversionFactor,
  });

  /// Crea una instancia desde un mapa de datos (JSON de Supabase)
  factory AdModel.fromJson(Map<String, dynamic> json) {
    final createdAtValue = json['media_created_at'] ??
        json['created_at_timestamp'] ??
        json['created_at'];
    final mediaTypeValue = json['media_type'] ?? json['file_type'] ?? '';
    final mediaMimeTypeValue =
        json['media_mime_type'] ?? json['mime_type'] ?? '';
    final titleValue =
        json['media_title'] ?? json['title'] ?? json['name'] ?? '';
    final descriptionValue =
        json['file_description'] ?? json['description'] ?? '';
    final mediaUrlValue = json['media_url'] ?? json['file_url'] ?? '';
    final categoriesValue = json['categories'];

    return AdModel(
      id: (json['media_file_id'] ?? json['id'] ?? '').toString(),
      title: titleValue.toString(),
      description: descriptionValue.toString(),
      videoUrl: mediaUrlValue.toString(),
      thumbnailUrl:
          json['poster_url']?.toString() ?? json['poster_img']?.toString(),
      categoryId: json['category_id'] ?? json['media_category_fk'],
      categoryName: json['category_name'] ?? json['name'],
      categoryImageUrl: json['category_image_url'],
      createdAt: createdAtValue != null
          ? DateTime.parse(createdAtValue.toString())
          : DateTime.now(),
      posterCreatedAt: json['poster_created_at'] != null
          ? DateTime.parse(json['poster_created_at'])
          : null,
      mediaType: mediaTypeValue.toString(),
      mediaMimeType: mediaMimeTypeValue.toString(),
      priority: json['priority']?.toString() ?? '',
      posterTitle: json['poster_title'],
      metadata: json['metadata_json'] != null
          ? MetadataJson.fromJson(json['metadata_json'])
          : null,
      outlink: json['outlink'],
      partner: json['partner'],
      points: json['points'],
      seconds: json['seconds'],
      categories: categoriesValue != null
          ? List<String>.from(categoriesValue as List)
          : null,
      organizationFk: json['organization_fk'],
      costPerClick: json['cost_per_click'] != null
          ? (json['cost_per_click'] as num).toDouble()
          : null,
      costPerImpression: json['cost_per_impression'] != null
          ? (json['cost_per_impression'] as num).toDouble()
          : null,
      ratio: json['ratio'] != null ? (json['ratio'] as num).toDouble() : null,
      pointsPerClick: json['points_per_click'],
      pointsDollarConversionFactor: json['points_dollar_conversion_factor'],
    );
  }

  /// Convierte la instancia a JSON
  Map<String, dynamic> toJson() {
    return {
      'media_file_id': id,
      'media_title': title,
      'file_description': description,
      'media_url': videoUrl,
      'poster_url': thumbnailUrl,
      'category_id': categoryId,
      'category_name': categoryName,
      'category_image_url': categoryImageUrl,
      'media_created_at': createdAt.toIso8601String(),
      'poster_created_at': posterCreatedAt?.toIso8601String(),
      'media_type': mediaType,
      'media_mime_type': mediaMimeType,
      'priority': priority,
      'poster_title': posterTitle,
      'metadata_json': metadata?.toJson(),
      'outlink': outlink,
      'partner': partner,
      'points': points,
      'seconds': seconds,
      'categories': categories,
      'organization_fk': organizationFk,
      'cost_per_click': costPerClick,
      'cost_per_impression': costPerImpression,
      'ratio': ratio,
      'points_per_click': pointsPerClick,
      'points_dollar_conversion_factor': pointsDollarConversionFactor,
    };
  }

  /// Crea una copia con algunos campos modificados
  @override
  AdModel copyWith({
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
    MetadataJson? metadata,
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
    return AdModel(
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
      metadata: metadata ?? this.metadata,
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
      pointsDollarConversionFactor:
          pointsDollarConversionFactor ?? this.pointsDollarConversionFactor,
    );
  }
}

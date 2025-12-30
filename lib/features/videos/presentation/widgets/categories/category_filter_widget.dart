import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uwifiapp/core/presentation/widgets/loading_view.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/app_localizations.dart';
import '../../../../../core/utils/app_logger.dart';
import '../../../../../core/utils/responsive_font_sizes_screen.dart';
import '../../../domain/entities/genre_with_videos.dart';

/// Widget para filtrar videos por categorías
class CategoryFilterWidget extends StatefulWidget {
  final List<GenreWithVideos> categories;
  final GenreWithVideos? selectedCategory;
  final Function(GenreWithVideos?) onCategorySelected;
  final int totalUniqueVideos; // Total de videos únicos (sin duplicados)

  const CategoryFilterWidget({
    required this.categories,
    required this.onCategorySelected,
    required this.totalUniqueVideos,
    super.key,
    this.selectedCategory,
  });

  @override
  State<CategoryFilterWidget> createState() => _CategoryFilterWidgetState();
}

class _CategoryFilterWidgetState extends State<CategoryFilterWidget> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onCategoryTap(GenreWithVideos? category) {
    HapticFeedback.lightImpact();
    widget.onCategorySelected(category);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100, // Aumentar altura para acomodar el nuevo diseño
      margin: const EdgeInsets.only(bottom: 8),
      child: ListView.separated(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: widget.categories.length + 1, // +1 para "Todos"
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          if (index == 0) {
            // Opción "Todos"
            final isAllSelected = widget.selectedCategory == null;

            // Log para depurar el estado de selección de "All"
            AppLogger.videoInfo(
              '📍 Estado de selección de "All": $isAllSelected (selectedCategory: ${widget.selectedCategory?.name ?? "null"})',
            );

            return _buildCategoryChip(
              label: AppLocalizations.of(
                context,
              ).translate('videos.explorer.allCategory'),
              isSelected: isAllSelected,
              videoCount:
                  widget.totalUniqueVideos, // Usar total de videos únicos
              onTap: () => _onCategoryTap(null),
            );
          }

          final category = widget.categories[index - 1];

          // Verificar si esta categoría está seleccionada
          // Si selectedCategory es null, significa que "All" está seleccionado
          // por lo tanto, ninguna categoría específica está seleccionada
          final isSelected =
              widget.selectedCategory != null &&
              widget.selectedCategory?.id == category.id;

          // Log para depurar el estado de selección de cada categoría
          AppLogger.videoInfo(
            '📍 Estado de selección de "${category.name}": $isSelected',
          );

          return _buildCategoryChip(
            label: category.name,
            posterImageUrl: category.posterImg, // Agregar poster image
            isSelected: isSelected,
            videoCount: category.totalVideos,
            onTap: () => _onCategoryTap(category),
          );
        },
      ),
    );
  }

  Widget _buildCategoryChip({
    required String label,
    required bool isSelected,
    required int videoCount,
    required VoidCallback onTap,
    String? posterImageUrl,
  }) {
    // Log para indicar el estado de selección del filtro
    if (isSelected) {
      AppLogger.videoInfo(
        '🔵 Filtro de categoría "$label" está SELECCIONADO (videos: $videoCount)',
      );
    }

    return GestureDetector(
      onTap: () {
        // Log al hacer tap en un filtro
        AppLogger.videoInfo(
          '🔎 Tap en filtro de categoría: "$label" (videos: $videoCount)',
        );
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        width: 120, // Hacer botones más anchos
        height: 70,
        margin: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppTheme.getPrimaryColor(context).withValues(
                    alpha: 0.8,
                  ) // ✅ CAMBIADO: Verde para seleccionado
                : AppTheme.getPrimaryColor(context).withValues(
                    alpha: 0.4,
                  ), // ✅ CAMBIADO: Verde claro para no seleccionado
            width: isSelected ? 2.5 : 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppTheme.getPrimaryColor(
                      context,
                    ).withValues(alpha: 0.4), // ✅ CAMBIADO: Sombra verde
                    blurRadius: 12,
                    spreadRadius: 2,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [
                  BoxShadow(
                    color: AppTheme.getBoxShadowColor(
                      context,
                    ).withValues(alpha: 0.6),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Imagen de fondo
              if (posterImageUrl != null)
                CachedNetworkImage(
                  imageUrl: posterImageUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.getTertiaryColor(
                            context,
                          ).withValues(alpha: 0.3),
                          AppTheme.getTertiaryColor(
                            context,
                          ).withValues(alpha: 0.1),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: const Center(child: LoadingView(size: 80)),
                  ),
                  errorWidget: (context, url, error) => Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.getPrimaryColor(
                            context,
                          ).withValues(alpha: 0.4), // ✅ CAMBIADO: Verde
                          AppTheme.getPrimaryColor(
                            context,
                          ).withValues(alpha: 0.2), // ✅ CAMBIADO: Verde
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.category,
                        color: AppTheme.getInfoColor(
                          context,
                        ).withValues(alpha: 0.70),
                        size: 32,
                      ),
                    ),
                  ),
                )
              else
                // Fondo para "Todos" con gradiente verde
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.getPrimaryColor(
                          context,
                        ).withValues(alpha: 0.6), // ✅ CAMBIADO: Verde
                        AppTheme.getPrimaryColor(
                          context,
                        ).withValues(alpha: 0.3), // ✅ CAMBIADO: Verde
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.apps,
                      color: AppTheme.getInfoColor(context),
                      size: 28,
                    ),
                  ),
                ),

              // Overlay con gradiente para mejorar legibilidad del texto
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.getBoxShadowColor(
                        context,
                      ).withValues(alpha: 0.2),
                      AppTheme.getBoxShadowColor(
                        context,
                      ).withValues(alpha: 0.6),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),

              // Overlay de selección
              if (isSelected)
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.getBlueColor(context).withValues(alpha: 0.2),
                        AppTheme.getBlueColor(context).withValues(alpha: 0.4),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),

              // Contenido de texto
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.bottomCenter,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Nombre de la categoría
                        Text(
                          label,
                          style: TextStyle(
                            color: AppTheme.getTertiaryTextColor(context),
                            fontSize: responsiveFontSizesScreen.bodyMedium(
                              context,
                            ),
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.w600,
                            shadows: [
                              Shadow(
                                color: isSelected
                                    ? AppTheme.getBoxShadowColor(
                                        context,
                                      ).withValues(alpha: 0.8)
                                    : AppTheme.getBoxShadowColor(
                                        context,
                                      ).withValues(alpha: 0.8),
                                blurRadius: 2,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.visible,
                        ),

                        // Contador de videos
                        if (videoCount > 0) ...[
                          const SizedBox(height: 2),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppTheme.getInfoColor(
                                      context,
                                    ).withValues(alpha: 0.9)
                                  : AppTheme.getBoxShadowColor(
                                      context,
                                    ).withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppTheme.getInfoColor(
                                  context,
                                ).withValues(alpha: 0.3),
                                width: 0.5,
                              ),
                            ),
                            child: Text(
                              '$videoCount',
                              style: TextStyle(
                                color: isSelected
                                    ? AppTheme.getPrimaryColor(context)
                                    : AppTheme.getTertiaryTextColor(context),
                                fontSize: responsiveFontSizesScreen.bodySmall(
                                  context,
                                ),
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

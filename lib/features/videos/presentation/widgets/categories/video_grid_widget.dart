import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/app_localizations.dart';
import '../../../../../core/utils/responsive_font_sizes_screen.dart';
import '../../../domain/entities/ad.dart';

/// Widget de grid para mostrar videos con miniaturas - CONSOLIDADO
class VideoGridWidget extends StatelessWidget {
  final List<Ad> videos;
  final ScrollController? scrollController;
  final Function(Ad video, int index) onVideoTap;
  final bool isLoadingMore;
  final bool isRefreshing;
  final VoidCallback? onRefresh;
  final String? title; // ✅ NUEVO: Título opcional para categorías
  final bool showHeader; // ✅ NUEVO: Mostrar header o no
  final bool enableRefresh; // ✅ NUEVO: Habilitar refresh o no
  final EdgeInsets? padding; // ✅ NUEVO: Padding personalizable
  final int crossAxisCount; // ✅ NUEVO: Número de columnas personalizable

  const VideoGridWidget({
    required this.videos,
    required this.onVideoTap,
    super.key,
    this.scrollController,
    this.isLoadingMore = false,
    this.isRefreshing = false,
    this.onRefresh,
    this.title,
    this.showHeader = false,
    this.enableRefresh = true,
    this.padding,
    this.crossAxisCount = 2,
  });

  @override
  Widget build(BuildContext context) {
    // Si no hay videos, mostrar estado vacío
    if (videos.isEmpty) {
      return _buildEmptyState(context);
    }

    // Determinar el número de columnas basado en el tamaño de pantalla
    final effectiveCrossAxisCount = _getEffectiveCrossAxisCount(context);

    Widget gridContent = CustomScrollView(
      controller: scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        // Header opcional para categorías
        if (showHeader && title != null) _buildHeaderSliver(context),

        // Grid de videos
        SliverPadding(
          padding: padding ?? const EdgeInsets.fromLTRB(20, 16, 20, 20),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: effectiveCrossAxisCount,
              childAspectRatio: 0.7, // Aspecto optimizado para videos
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            delegate: SliverChildBuilderDelegate((context, index) {
              if (index >= videos.length) return null;

              final video = videos[index];
              return VideoThumbnailCard(
                video: video,
                index: index,
                onTap: () => onVideoTap(video, index),
              );
            }, childCount: videos.length),
          ),
        ),

        // Indicador de carga más videos
        if (isLoadingMore) _buildLoadingMoreSliver(),

        // Espaciado final
        const SliverToBoxAdapter(child: SizedBox(height: 20)),
      ],
    );

    // Envolver con RefreshIndicator si está habilitado
    if (enableRefresh && onRefresh != null) {
      return RefreshIndicator(
        onRefresh: () async {
          HapticFeedback.mediumImpact();
          onRefresh!.call();
        },
        color: AppTheme.getInfoColor(context),
        backgroundColor: AppTheme.getDetailsGreyColor(
          context,
        ).withValues(alpha: 0.8),
        child: gridContent,
      );
    }

    return gridContent;
  }

  int _getEffectiveCrossAxisCount(BuildContext context) {
    if (crossAxisCount > 0) return crossAxisCount;

    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600) {
      return 3; // Tablets
    } else {
      return 2; // Teléfonos
    }
  }

  Widget _buildHeaderSliver(BuildContext context) {
    return SliverToBoxAdapter(
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title!,
                    style: TextStyle(
                      color: AppTheme.getInfoColor(context),
                      fontSize: responsiveFontSizesScreen.headingMedium(
                        context,
                      ),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Builder(
                    builder: (context) => Text(
                      AppLocalizations.of(context)
                          .translate('videos.explorer.availableVideos')
                          .replaceAll('{count}', '${videos.length}'),
                      style: TextStyle(
                        color: AppTheme.getInfoColor(
                          context,
                        ).withValues(alpha: 0.7),
                        fontSize: responsiveFontSizesScreen.bodyMedium(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.getBlueColor(context).withAlpha(51),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.video_library,
                color: AppTheme.getBackgroundBlueColor(context),
                size: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingMoreSliver() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Column(
            children: [
              Builder(
                builder: (context) => CircularProgressIndicator(
                  color: AppTheme.getInfoColor(context),
                  strokeWidth: 2,
                ),
              ),
              const SizedBox(height: 8),
              Builder(
                builder: (context) => Text(
                  AppLocalizations.of(
                    context,
                  ).translate('videos.explorer.loadingMoreVideos'),
                  style: TextStyle(
                    color: AppTheme.getInfoColor(
                      context,
                    ).withValues(alpha: 0.7),
                    fontSize: responsiveFontSizesScreen.bodyMedium(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.video_library_outlined,
            size: 64,
            color: AppTheme.getInfoColor(context).withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Builder(
            builder: (context) => Text(
              AppLocalizations.of(
                context,
              ).translate('videos.explorer.noVideosAvailable'),
              style: TextStyle(
                color: AppTheme.getInfoColor(context).withValues(alpha: 0.7),
                fontSize: responsiveFontSizesScreen.bodyLarge(context),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (title != null) ...[
            const SizedBox(height: 8),
            Builder(
              builder: (context) => Text(
                AppLocalizations.of(context)
                    .translate('videos.explorer.inCategory')
                    .replaceAll('{title}', title!),
                style: TextStyle(
                  color: AppTheme.getInfoColor(context).withValues(alpha: 0.5),
                  fontSize: responsiveFontSizesScreen.bodyMedium(context),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Card individual para cada video con miniatura
class VideoThumbnailCard extends StatefulWidget {
  final Ad video;
  final int index;
  final VoidCallback onTap;

  const VideoThumbnailCard({
    required this.video,
    required this.index,
    required this.onTap,
    super.key,
  });

  @override
  State<VideoThumbnailCard> createState() => _VideoThumbnailCardState();
}

class _VideoThumbnailCardState extends State<VideoThumbnailCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    // Animación de entrada
    Future.delayed(Duration(milliseconds: widget.index * 50), () {
      if (mounted) {
        _animationController.forward();
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    setState(() => _isPressed = true);
    _animationController.forward();
  }

  void _onTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
    _animationController.reverse();
    widget.onTap();
  }

  void _onTapCancel() {
    setState(() => _isPressed = false);
    _animationController.reverse();
  }

  // Método _formatDuration eliminado ya que ya no se usa

  String _generateThumbnailUrl(String videoUrl) {
    // Generar miniatura basada en la URL del video
    // Por ahora retornamos un placeholder, pero aquí podrías implementar
    // la lógica para generar thumbnails reales
    if (widget.video.thumbnailUrl != null &&
        widget.video.thumbnailUrl!.isNotEmpty) {
      return widget.video.thumbnailUrl!;
    }

    // Placeholder basado en el ID del video para consistencia
    return 'https://picsum.photos/400/600?random=${widget.video.id}';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _isPressed ? _scaleAnimation.value : 1.0,
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: GestureDetector(
              onTapDown: _onTapDown,
              onTapUp: _onTapUp,
              onTapCancel: _onTapCancel,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.getDetailsGreyColor(
                        context,
                      ).withValues(alpha: 0.3),
                      blurRadius: 8,
                      spreadRadius: 2,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Imagen de miniatura
                      CachedNetworkImage(
                        imageUrl: _generateThumbnailUrl(widget.video.videoUrl),
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: AppTheme.getTertiaryColor(context),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppTheme.getInfoColor(context),
                              strokeWidth: 2,
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: AppTheme.getTertiaryColor(context),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.video_library_outlined,
                                color: AppTheme.getInfoColor(
                                  context,
                                ).withValues(alpha: 0.5),
                                size: 32,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Video ${widget.video.id}',
                                style: TextStyle(
                                  color: AppTheme.getInfoColor(
                                    context,
                                  ).withValues(alpha: 0.7),
                                  fontSize: responsiveFontSizesScreen
                                      .buttonSmall(context),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Gradiente overlay
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.transparent,
                              AppTheme.getDetailsGreyColor(
                                context,
                              ).withValues(alpha: 0.3),
                              AppTheme.getDetailsGreyColor(
                                context,
                              ).withValues(alpha: 0.8),
                            ],
                            stops: const [0.0, 0.4, 0.7, 1.0],
                          ),
                        ),
                      ),

                      // Información del video
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Título
                              Builder(
                                builder: (context) => Text(
                                  widget.video.title,
                                  style: TextStyle(
                                    color: AppTheme.getInfoColor(context),
                                    fontSize: responsiveFontSizesScreen
                                        .bodyMedium(context),
                                    fontWeight: FontWeight.w600,
                                    height: 1.2,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(height: 6),

                              // Metadatos
                              Row(
                                children: [
                                  // Duración
                                  // Nota: Se eliminó la visualización de duración ya que el campo durationVideo ya no existe
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.getDetailsGreyColor(
                                        context,
                                      ).withValues(alpha: 0.6),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Builder(
                                      builder: (context) => Text(
                                        AppLocalizations.of(context).translate(
                                          'videos.explorer.videoLabel',
                                        ),
                                        style: TextStyle(
                                          color: AppTheme.getInfoColor(context),
                                          fontSize: responsiveFontSizesScreen
                                              .bodySmall(context),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Icono de play
                      Center(
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppTheme.getInfoColor(
                              context,
                            ).withValues(alpha: 0.9),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.getDetailsGreyColor(
                                  context,
                                ).withValues(alpha: 0.3),
                                blurRadius: 8,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.play_arrow,
                            color: AppTheme.getDetailsGreyColor(context),
                            size: 24,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

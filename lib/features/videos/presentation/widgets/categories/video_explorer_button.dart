import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/video_explorer_bloc.dart';
import '../../../domain/entities/ad.dart';
import 'video_explorer_page.dart';
import '../../../../../injection_container.dart' as di;

/// Botón moderno para abrir el explorador de videos
class VideoExplorerButton extends StatefulWidget {
  final Function(Ad video, List<Ad> playlist, int startIndex, {int? categoryId, String? categoryName})? onVideoSelected;
  final VoidCallback? onExplorerOpened;
  final VoidCallback? onExplorerClosed;
  final bool isActive;

  const VideoExplorerButton({
    super.key,
    this.onVideoSelected,
    this.onExplorerOpened,
    this.onExplorerClosed,
    this.isActive = false,
  });

  @override
  State<VideoExplorerButton> createState() => _VideoExplorerButtonState();
}

class _VideoExplorerButtonState extends State<VideoExplorerButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _rotationAnimation = Tween<double>(begin: 0.0, end: 0.1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onPressed() {
    HapticFeedback.mediumImpact();
    _animationController.forward().then((_) {
      _animationController.reverse();
    });

    _showVideoExplorer();
  }

  void _showVideoExplorer() {
    // Notificar que se está abriendo el explorador
    if (widget.onExplorerOpened != null) {
      widget.onExplorerOpened!();
    }
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      builder: (context) => BlocProvider(
        create: (context) => di.getIt<VideoExplorerBloc>(),
        child: VideoExplorerPage(
          onVideoSelected: (video, playlist, startIndex, {categoryId, categoryName}) {
            if (widget.onVideoSelected != null) {
              widget.onVideoSelected!(video, playlist, startIndex, categoryId: categoryId, categoryName: categoryName);
            }
          },
          onClose: () => Navigator.of(context).pop(),
        ),
      ),
    ).then((_) {
      // Notificar que se cerró el explorador
      if (widget.onExplorerClosed != null) {
        widget.onExplorerClosed!();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Transform.rotate(
            angle: _rotationAnimation.value,
            child: GestureDetector(
              onTap: _onPressed,
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: widget.isActive
                        ? [
                            Colors.blue.withValues(alpha: 0.9),
                            Colors.purple.withValues(alpha: 0.8),
                          ]
                        : [
                            Colors.white.withValues(alpha: 0.15),
                            Colors.white.withValues(alpha: 0.1),
                          ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: widget.isActive
                        ? Colors.white.withValues(alpha: 0.3)
                        : Colors.white.withValues(alpha: 0.2),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: widget.isActive
                          ? Colors.blue.withValues(alpha: 0.3)
                          : Colors.black.withValues(alpha: 0.2),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Icono principal
                    const Icon(Icons.video_library, color: Colors.white, size: 24),

                    // Badge de notificación (opcional)
                    if (widget.isActive)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Colors.orange,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

import 'package:equatable/equatable.dart';

/// Entidad que representa una visualización de video por un usuario
class MediaVisualization extends Equatable {
  final String mediaFileId;
  final int customerId;
  final int pointsEarned;
  final int customerAfiliateId;
  final int? secondsWatched;
  final bool isComplete;
  final double dollarsEarned; // dollars_earned

  const MediaVisualization({
    required this.mediaFileId,
    required this.customerId,
    required this.pointsEarned,
    required this.customerAfiliateId,
    required this.dollarsEarned,
    this.secondsWatched,
    this.isComplete = true,
  });

  @override
  List<Object?> get props => [
        mediaFileId,
        customerId,
        pointsEarned,
        customerAfiliateId,
        secondsWatched,
        isComplete,
        dollarsEarned,
      ];
}

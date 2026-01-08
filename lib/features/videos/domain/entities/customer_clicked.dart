import 'package:equatable/equatable.dart';

/// Entidad que representa un click de usuario en un enlace de video
class CustomerClicked extends Equatable {
  final String mediaFileId;
  final int customerId;
  final int pointsEarned; // points_earned
  final double dollarsEarned; // dollars_earned
  final int customerAfiliateId; // customer_afiliate_id

  const CustomerClicked({
    required this.mediaFileId,
    required this.customerId,
    required this.pointsEarned,
    required this.dollarsEarned,
    required this.customerAfiliateId,
  });

  @override
  List<Object?> get props => [
        mediaFileId,
        customerId,
        pointsEarned,
        dollarsEarned,
        customerAfiliateId,
      ];
}

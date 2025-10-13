import 'package:equatable/equatable.dart';

/// Entidad que representa un click de usuario en un enlace de video
class CustomerClicked extends Equatable {
  final String mediaFileId;
  final int customerId;

  const CustomerClicked({
    required this.mediaFileId,
    required this.customerId,
  });

  @override
  List<Object?> get props => [
        mediaFileId,
        customerId,
      ];
}

import 'package:equatable/equatable.dart';

abstract class DataUsageEvent extends Equatable {
  const DataUsageEvent();

  @override
  List<Object?> get props => [];
}

class GetDataUsageEvent extends DataUsageEvent {
  final String customerId;
  final String? serialNumber; // ✅ NUEVO: Para fallback

  const GetDataUsageEvent({
    required this.customerId,
    this.serialNumber,
  });

  @override
  List<Object?> get props => [customerId, serialNumber];
}

class ResetDataUsageEvent extends DataUsageEvent {}

class ForceRefreshDataUsageEvent extends DataUsageEvent {
  final String customerId;

  const ForceRefreshDataUsageEvent({required this.customerId});

  @override
  List<Object> get props => [customerId];
}

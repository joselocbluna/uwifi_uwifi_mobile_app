import 'package:equatable/equatable.dart';

abstract class TrafficEvent extends Equatable {
  const TrafficEvent();

  @override
  List<Object?> get props => [];
}

class GetTrafficInformationEvent extends TrafficEvent {
  final String customerId;
  final String startDate;
  final String endDate;
  final String? serialNumber; // ✅ NUEVO: Para fallback

  const GetTrafficInformationEvent({
    required this.customerId,
    required this.startDate,
    required this.endDate,
    this.serialNumber,
  });

  @override
  List<Object?> get props => [customerId, startDate, endDate, serialNumber];
}

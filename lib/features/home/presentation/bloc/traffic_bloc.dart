import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uwifiapp/core/utils/app_logger.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/traffic_data.dart';
import '../../domain/usecases/get_traffic_information.dart';
import '../../domain/usecases/get_traffic_information_with_fallback.dart';
import 'traffic_event.dart';
import 'traffic_state.dart';

class TrafficBloc extends Bloc<TrafficEvent, TrafficState> {
  final GetTrafficInformation getTrafficInformation;
  final GetTrafficInformationWithFallback getTrafficInformationWithFallback;

  TrafficBloc({
    required this.getTrafficInformation,
    required this.getTrafficInformationWithFallback,
  }) : super(TrafficInitial()) {
    on<GetTrafficInformationEvent>(_onGetTrafficInformation);
  }

  Future<void> _onGetTrafficInformation(
    GetTrafficInformationEvent event,
    Emitter<TrafficState> emit,
  ) async {
    AppLogger.navInfo(
      '[DEBUG] 📡 TrafficBloc: Iniciando petición de datos de tráfico',
    );
    AppLogger.navInfo(
      '[DEBUG] 📡 TrafficBloc: customerId=${event.customerId}, startDate=${event.startDate}, endDate=${event.endDate}, serialNumber=${event.serialNumber}',
    );

    emit(TrafficLoading());

    // ✅ NUEVO: Usar fallback si se proporciona serialNumber
    final Either<Failure, List<TrafficData>> result;
    if (event.serialNumber != null && event.serialNumber!.isNotEmpty) {
      AppLogger.navInfo(
        '🔄 [TRAFFIC BLOC] Usando método con fallback (serialNumber: ${event.serialNumber})',
      );
      result = await getTrafficInformationWithFallback(
        TrafficWithFallbackParams(
          customerId: event.customerId,
          startDate: event.startDate,
          endDate: event.endDate,
          serialNumber: event.serialNumber,
        ),
      );
    } else {
      AppLogger.navInfo(
        '📡 [TRAFFIC BLOC] Usando método estándar (sin fallback)',
      );
      result = await getTrafficInformation(
        TrafficParams(
          customerId: event.customerId,
          startDate: event.startDate,
          endDate: event.endDate,
        ),
      );
    }

    result.fold(
      (failure) {
        AppLogger.navError(
          '[DEBUG] ❌ TrafficBloc: Error al obtener datos de tráfico: ${_mapFailureToMessage(failure)}',
        );
        emit(TrafficError(message: _mapFailureToMessage(failure)));
      },
      (trafficData) {
        AppLogger.navInfo(
          '[DEBUG] ✅ TrafficBloc: Datos de tráfico obtenidos con éxito: ${trafficData.length} registros',
        );
        if (trafficData.isEmpty) {
          AppLogger.navInfo(
            '[DEBUG] ⚠️ TrafficBloc: La lista de datos de tráfico está vacía',
          );
        } else {
          for (final data in trafficData) {
            AppLogger.navInfo(
              '[DEBUG] 💾 TrafficBloc: Mes: ${data.month}, Download: ${data.downloadGB} GB, Upload: ${data.uploadGB} GB',
            );
          }
        }
        emit(TrafficLoaded(trafficData: trafficData));
      },
    );
  }

  String _mapFailureToMessage(Failure failure) {
    switch (failure.runtimeType) {
      case ServerFailure():
        return failure.toString();
      case NetworkFailure():
        return 'No hay conexión a internet';
      default:
        return 'Error inesperado';
    }
  }
}

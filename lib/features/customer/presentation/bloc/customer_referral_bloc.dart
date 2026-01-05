import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/customer_referral_log.dart';
import '../../domain/entities/customer_referral_summary.dart';
import '../../domain/usecases/get_referral_log.dart';
import '../../domain/usecases/get_referral_summary.dart';

part 'customer_referral_event.dart';
part 'customer_referral_state.dart';

/// Bloc para manejar el estado de los referrals de un cliente
class CustomerReferralBloc
    extends Bloc<CustomerReferralEvent, CustomerReferralState> {
  final GetReferralSummary getReferralSummary;
  final GetReferralLog getReferralLog;

  CustomerReferralBloc({
    required this.getReferralSummary,
    required this.getReferralLog,
  }) : super(CustomerReferralInitial()) {
    on<FetchCustomerReferrals>(_onFetchCustomerReferrals);
    on<RefreshCustomerReferrals>(_onRefreshCustomerReferrals);
  }

  /// Handler para cargar los referrals
  Future<void> _onFetchCustomerReferrals(
    FetchCustomerReferrals event,
    Emitter<CustomerReferralState> emit,
  ) async {
    emit(CustomerReferralLoading());
    await _loadReferrals(event.customerId, emit);
  }

  /// Handler para refrescar los referrals
  Future<void> _onRefreshCustomerReferrals(
    RefreshCustomerReferrals event,
    Emitter<CustomerReferralState> emit,
  ) async {
    // No emitir loading para no mostrar spinner en refresh
    await _loadReferrals(event.customerId, emit);
  }

  /// Método común para cargar los referrals
  Future<void> _loadReferrals(
    int customerId,
    Emitter<CustomerReferralState> emit,
  ) async {
    try {
      AppLogger.navInfo('🔄 Loading referrals for customer: $customerId');

      // Cargar summary
      final summaryResult = await getReferralSummary(
        ReferralParams(customerId: customerId),
      );

      // Cargar log
      final logResult = await getReferralLog(
        ReferralParams(customerId: customerId),
      );

      // Procesar resultados
      summaryResult.fold(
        (failure) {
          AppLogger.navError('❌ Error loading summary: $failure');
          emit(CustomerReferralError(failure.toString()));
        },
        (summary) {
          logResult.fold(
            (failure) {
              AppLogger.navError('❌ Error loading log: $failure');
              emit(CustomerReferralError(failure.toString()));
            },
            (logs) {
              AppLogger.navInfo(
                '✅ Referrals loaded: ${logs.length} logs, ${summary.totalReferralsSent} total sent',
              );
              emit(CustomerReferralLoaded(
                summary: summary,
                logs: logs,
              ));
            },
          );
        },
      );
    } catch (e) {
      AppLogger.navError('❌ Unexpected error loading referrals: $e');
      emit(CustomerReferralError('Unexpected error: $e'));
    }
  }
}

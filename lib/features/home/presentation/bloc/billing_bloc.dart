import 'package:bloc/bloc.dart';
import 'package:uwifiapp/core/utils/app_logger.dart';

import '../../domain/usecases/create_manual_billing.dart';
import '../../domain/usecases/get_current_billing_period.dart';
import '../../domain/usecases/get_customer_balance.dart';
import '../../domain/usecases/reactivate_expired_customer.dart';
import '../../domain/usecases/update_automatic_charge.dart';
import 'billing_event.dart';
import 'billing_state.dart';

class BillingBloc extends Bloc<BillingEvent, BillingState> {
  final GetCurrentBillingPeriod getCurrentBillingPeriod;
  final GetCustomerBalance getCustomerBalance;
  final UpdateAutomaticCharge updateAutomaticCharge;
  // final ProcessPaymentNewCard processPaymentNewCard; // Solo onboarding web
  final ChargeExistingCard chargeExistingCard;
  final ReactivateExpiredCustomer reactivateExpiredCustomer;

  BillingBloc({
    required this.getCurrentBillingPeriod,
    required this.getCustomerBalance,
    required this.updateAutomaticCharge,
    // required this.processPaymentNewCard, // Solo onboarding web
    required this.chargeExistingCard,
    required this.reactivateExpiredCustomer,
  }) : super(BillingInitial()) {
    on<GetBillingPeriodEvent>(_onGetBillingPeriod);
    on<GetCustomerBalanceEvent>(_onGetCustomerBalance);
    on<UpdateAutomaticChargeEvent>(_onUpdateAutomaticCharge);
    // on<ProcessPaymentNewCardEvent>(_onProcessPaymentNewCard); // Solo onboarding web
    on<ChargeExistingCardEvent>(_onChargeExistingCard);
    on<ReactivateExpiredCustomerEvent>(_onReactivateExpiredCustomer);
  }

  Future<void> _onGetBillingPeriod(
    GetBillingPeriodEvent event,
    Emitter<BillingState> emit,
  ) async {
    emit(BillingLoading());

    final result = await getCurrentBillingPeriod(event.customerId);

    result.fold(
      (failure) => emit(BillingError(message: failure.message)),
      (billingPeriod) => emit(BillingLoaded(billingPeriod: billingPeriod)),
    );

    // Después de cargar el período de facturación, también cargamos el balance
    if (state is BillingLoaded) {
      add(GetCustomerBalanceEvent(customerId: event.customerId));
    }
  }

  Future<void> _onGetCustomerBalance(
    GetCustomerBalanceEvent event,
    Emitter<BillingState> emit,
  ) async {
    // Solo actualizamos el balance si ya tenemos un estado cargado
    if (state is BillingLoaded) {
      final currentState = state as BillingLoaded;

      final result = await getCustomerBalance(event.customerId);

      result.fold(
        (failure) {
          // Si hay un error al obtener el balance, mantenemos el estado actual
          // pero podríamos loguear el error
          AppLogger.navError('Error al obtener el balance: ${failure.message}');
        },
        (balance) {
          // Actualizamos el estado con el nuevo balance
          emit(currentState.copyWith(balance: balance));
        },
      );
    }
  }

  Future<void> _onUpdateAutomaticCharge(
    UpdateAutomaticChargeEvent event,
    Emitter<BillingState> emit,
  ) async {
    // Solo actualizamos el estado de AutoPay si ya tenemos un estado cargado
    if (state is BillingLoaded) {
      final currentState = state as BillingLoaded;

      // Optimistic update - actualizamos inmediatamente la UI
      emit(currentState.copyWith(automaticCharge: event.value));

      AppLogger.navInfo(
        'Actualizando AutoPay para customerId: ${event.customerId}, valor: ${event.value}',
      );

      final params = UpdateAutomaticChargeParams(
        customerId: event.customerId,
        value: event.value,
      );

      final result = await updateAutomaticCharge(params);

      result.fold(
        (failure) {
          // Si hay un error, revertimos al estado anterior
          AppLogger.navError('Error al actualizar AutoPay: ${failure.message}');
          emit(currentState.copyWith(automaticCharge: !event.value));
        },
        (success) {
          // La actualización fue exitosa, mantenemos el estado actualizado
          AppLogger.navInfo('AutoPay actualizado exitosamente');
        },
      );
    }
  }

  // Future<void> _onProcessPaymentNewCard(
  //   ProcessPaymentNewCardEvent event,
  //   Emitter<BillingState> emit,
  // ) async {
  //   emit(BillingProcessing());

  //   AppLogger.navInfo(
  //     'Procesando pago con tarjeta nueva para customerId: ${event.customerId}, fecha: ${event.billingDate}, descuento: ${event.discount}, autoPay: ${event.autoPayment}',
  //   );

  //   final params = ProcessPaymentNewCardParams(
  //     customerId: event.customerId,
  //     billingDate: event.billingDate,
  //     discount: event.discount,
  //     autoPayment: event.autoPayment,
  //     cardData: event.cardData,
  //   );

  //   final result = await processPaymentNewCard(params);

  //   result.fold(
  //     (failure) {
  //       AppLogger.navError(
  //         'Error al procesar pago con tarjeta nueva: ${failure.toString()}',
  //       );
  //       emit(BillingError(failure.toString()));
  //     },
  //     (success) {
  //       AppLogger.navInfo('Pago con tarjeta nueva procesado exitosamente');
  //       emit(BillingSuccess());
  //     },
  //   );
  // }

  Future<void> _onChargeExistingCard(
    ChargeExistingCardEvent event,
    Emitter<BillingState> emit,
  ) async {
    emit(BillingProcessing());

    AppLogger.navInfo(
      'Cobrando con tarjeta existente (ID: ${event.cardId}) para customerId: ${event.customerId}, fecha: ${event.billingDate}, descuento: ${event.discount}, autoPay: ${event.autoPayment}',
    );

    final params = ChargeExistingCardParams(
      customerId: event.customerId,
      billingDate: event.billingDate,
      discount: event.discount,
      autoPayment: event.autoPayment,
      cardId: event.cardId,
    );

    final result = await chargeExistingCard(params);

    result.fold(
      (failure) {
        AppLogger.navError(
          'Error al cobrar con tarjeta existente: ${failure.message}',
        );
        emit(BillingError(message: failure.message));
      },
      (success) {
        AppLogger.navInfo('Cobro con tarjeta existente exitoso');
        emit(const BillingSuccess(message: 'Pago procesado exitosamente'));

        final customerIdStr = event.customerId.toString();
        add(GetBillingPeriodEvent(customerId: customerIdStr));
      },
    );
  }

  Future<void> _onReactivateExpiredCustomer(
    ReactivateExpiredCustomerEvent event,
    Emitter<BillingState> emit,
  ) async {
    emit(BillingProcessing());

    AppLogger.navInfo(
      'Reactivando cliente Expired (ID: ${event.customerId}) con tarjeta (ID: ${event.cardId})',
    );

    final params = ReactivateExpiredCustomerParams(
      customerId: event.customerId,
      cardId: event.cardId,
    );

    final result = await reactivateExpiredCustomer(params);

    result.fold(
      (failure) {
        AppLogger.navError('Error al reactivar cliente: ${failure.message}');
        emit(BillingError(message: failure.message));
      },
      (success) {
        AppLogger.navInfo('Cliente reactivado exitosamente');
        emit(
          const BillingSuccess(
            message: 'Cliente reactivado y servicio habilitado',
          ),
        );

        // Recargar el balance después de la reactivación
        final customerIdStr = event.customerId.toString();
        add(GetCustomerBalanceEvent(customerId: customerIdStr));
      },
    );
  }
}

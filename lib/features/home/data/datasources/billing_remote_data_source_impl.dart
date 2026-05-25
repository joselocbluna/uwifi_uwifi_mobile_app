import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uwifiapp/core/constants/api_endpoints.dart';
import 'package:uwifiapp/core/utils/app_logger.dart';

import '../../../../core/errors/failures.dart';
import '../models/billing_period_model.dart';
import 'billing_remote_data_source.dart';

class BillingRemoteDataSourceImpl implements BillingRemoteDataSource {
  final SupabaseClient supabaseClient;

  BillingRemoteDataSourceImpl({required this.supabaseClient});

  @override
  Future<Either<Failure, BillingPeriodModel>> getCurrentBillingPeriod(
    String customerId,
  ) async {
    try {
      // Preparar el cuerpo de la solicitud
      final requestBody = {'customer_id': customerId};

      // Realizar la solicitud POST a la función RPC de Supabase
      final response = await supabaseClient.rpc(
        'get_current_billing_period',
        params: requestBody,
      );

      if (response == null) {
        return const Left(
          ServerFailure('Error al obtener el período de facturación'),
        );
      }

      final billingPeriodModel = BillingPeriodModel.fromJson(response);

      return Right(billingPeriodModel);
    } catch (e) {
      return Left(
        ServerFailure('Error al obtener el período de facturación: $e'),
      );
    }
  }

  @override
  Future<Either<Failure, double>> getCustomerBalance(String customerId) async {
    try {
      // Preparar el cuerpo de la solicitud
      final requestBody = {'customer_id_param': customerId};

      // Realizar la solicitud RPC a Supabase
      final response = await supabaseClient.rpc(
        'get_customer_balance',
        params: requestBody,
      );

      if (response == null) {
        return const Left(
          ServerFailure('Error al obtener el balance del cliente'),
        );
      }

      // Convertir el resultado a double
      final balance = (response as num).toDouble();

      return Right(balance);
    } catch (e) {
      return Left(ServerFailure('Error al obtener el balance del cliente: $e'));
    }
  }

  @override
  Future<Either<Failure, bool>> updateAutomaticCharge({
    required String customerId,
    required bool value,
  }) async {
    try {
      // Preparar el cuerpo de la solicitud
      final requestBody = {
        'customerid': int.tryParse(customerId) ?? 0,
        'value': value,
      };

      // Log para depuración
      AppLogger.navInfo(
        'Actualizando AutoPay para customerId: $customerId, valor: $value',
      );

      // Realizar la solicitud RPC a Supabase
      final response = await supabaseClient.rpc(
        'update_automatic_charge',
        params: requestBody,
      );

      if (response == null) {
        return const Left(
          ServerFailure('Error al actualizar el estado de AutoPay'),
        );
      }

      // Verificar si la respuesta indica éxito
      if (response is Map<String, dynamic> && response['success'] == true) {
        return const Right(true);
      } else {
        return const Left(
          ServerFailure(
            'Error al actualizar el estado de AutoPay: respuesta inválida',
          ),
        );
      }
    } catch (e) {
      return Left(
        ServerFailure('Error al actualizar el estado de AutoPay: $e'),
      );
    }
  }

  // @override
  // Future<Either<Failure, bool>> processPaymentNewCard({
  //   required int customerId,
  //   required String billingDate,
  //   required double discount,
  //   required bool autoPayment,
  //   required Map<String, dynamic> cardData,
  // }) async {
  //   try {
  //     // Convertir el monto a centavos (amount debe ser integer en centavos)
  //     final amountInCents = (discount * 100).round();

  //     // Preparar el cuerpo de la solicitud según swagger.yaml
  //     final requestBody = {
  //       'customer_id': customerId,
  //       'amount': amountInCents, // Monto en centavos
  //       'credit_card': {
  //         'card_number': cardData['card_number'],
  //         'exp_month': cardData['exp_month'],
  //         'exp_year': cardData['exp_year'],
  //         'cvv': cardData['cvv'],
  //         'card_holder': cardData['cardholder_name'],
  //       },
  //       'set_as_default': true,
  //     };

  //     AppLogger.navInfo(
  //       'Procesando pago con tarjeta nueva para customerId: $customerId, amount: $amountInCents centavos (\$$discount)',
  //     );

  //     // Llamar al endpoint de IPPAY para procesar pago con tarjeta nueva
  //     final response = await http.post(
  //       Uri.parse(ApiEndpoints.processPaymentNewCreditCard),
  //       headers: {'Content-Type': 'application/json'},
  //       body: jsonEncode(requestBody),
  //     );

  //     if (response.statusCode != 200) {
  //       return Left(
  //         ServerFailure(
  //           'Error al procesar pago con tarjeta nueva: ${response.body}',
  //         ),
  //       );
  //     }

  //     AppLogger.navInfo('Pago con tarjeta nueva procesado exitosamente');
  //     return const Right(true);
  //   } catch (e) {
  //     return Left(
  //       ServerFailure('Error al procesar pago con tarjeta nueva: $e'),
  //     );
  //   }
  // }
  // NOTA: processPaymentNewCard solo se usa en onboarding web, no en app móvil

  @override
  Future<Either<Failure, bool>> chargeExistingCard({
    required int customerId,
    required String billingDate,
    required double discount,
    required bool autoPayment,
    required String cardId,
  }) async {
    try {
      // Convertir cardId a integer y amount a centavos
      final cardIdInt = int.parse(cardId);
      final amountInCents = (discount * 100).round();

      // Preparar el cuerpo de la solicitud según swagger.yaml
      final requestBody = {
        'customer_id': customerId,
        'credit_card_id': cardIdInt, // Debe ser integer
        'amount': amountInCents, // Monto en centavos
      };

      AppLogger.navInfo(
        'Cobrando con tarjeta existente (ID: $cardIdInt) para customerId: $customerId, amount: $amountInCents centavos (\$$discount)',
      );

      // Llamar al endpoint de IPPAY para cobrar con tarjeta existente
      final response = await http.post(
        Uri.parse(ApiEndpoints.chargeExistingCard),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      if (response.statusCode != 200) {
        return Left(
          ServerFailure(
            'Error al cobrar con tarjeta existente: ${response.body}',
          ),
        );
      }

      AppLogger.navInfo('Cobro con tarjeta existente exitoso');
      return const Right(true);
    } catch (e) {
      return Left(ServerFailure('Error al cobrar con tarjeta existente: $e'));
    }
  }

  @override
  Future<Either<Failure, bool>> reactivateExpiredCustomer({
    required int customerId,
    required String cardId,
  }) async {
    try {
      // Convertir cardId a integer
      final cardIdInt = int.parse(cardId);

      // Preparar el cuerpo de la solicitud según swagger.yaml
      final requestBody = {
        'customer_id': customerId,
        'credit_card_id': cardIdInt, // Debe ser integer
      };

      AppLogger.navInfo(
        'Reactivando cliente Expired (ID: $customerId) con tarjeta (ID: $cardIdInt)',
      );

      // Llamar al endpoint para reactivar cliente Expired
      final response = await http.post(
        Uri.parse(ApiEndpoints.reactivateExpiredCustomer),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      if (response.statusCode != 200) {
        return Left(
          ServerFailure('Error al reactivar cliente: ${response.body}'),
        );
      }

      AppLogger.navInfo('Cliente reactivado exitosamente');
      return const Right(true);
    } catch (e) {
      return Left(ServerFailure('Error al reactivar cliente: $e'));
    }
  }
}

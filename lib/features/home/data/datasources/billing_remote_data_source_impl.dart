import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:http/http.dart' as http;
import 'package:uwifiapp/core/constants/api_endpoints.dart';
import 'package:uwifiapp/core/api/postgrest_api_client.dart';
import 'package:uwifiapp/core/utils/app_logger.dart';

import '../../../../core/errors/failures.dart';
import '../models/billing_period_model.dart';
import 'billing_remote_data_source.dart';

class BillingRemoteDataSourceImpl implements BillingRemoteDataSource {
  final PostgrestApiClient apiClient;

  BillingRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<Either<Failure, BillingPeriodModel>> getCurrentBillingPeriod(
    String customerId,
  ) async {
    try {
      final response = await apiClient.getSingle(
        'invoice_media_file',
        queryParameters: {
          'customer_id': customerId,
          'sort_by': 'created_at',
          'order': 'desc',
          'limit': 1,
        },
      );

      if (response == null) {
        return const Left(
          ServerFailure('Error al obtener el período de facturación'),
        );
      }

      final billingPeriodModel = BillingPeriodModel.fromJson({
        'due_date': response['due_date'] ?? '',
        'current_billing_period':
            response['current_billing_period'] ?? const {},
      });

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
      final response = await apiClient.rpc(
        'get_customer_balance',
        body: {'customer_id_param': customerId},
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
      // Log para depuración
      AppLogger.navInfo(
        'Actualizando AutoPay para customerId: $customerId, valor: $value',
      );

      final billingAccount = await apiClient.getSingle(
        'billing_account',
        queryParameters: {'customer_fk': customerId, 'limit': 1},
      );

      if (billingAccount == null ||
          billingAccount['billing_account_id'] == null) {
        return const Left(
          ServerFailure('Error al actualizar el estado de AutoPay'),
        );
      }

      await apiClient.patch(
        'billing_account',
        queryParameters: {
          'billing_account_id': billingAccount['billing_account_id'],
        },
        body: {'autopay_enabled': value},
      );

      return const Right(true);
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

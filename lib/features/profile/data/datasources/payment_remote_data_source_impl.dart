import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:http/http.dart' as http;
import 'package:uwifiapp/core/api/postgrest_api_client.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/credit_card_model.dart';
import 'payment_remote_data_source.dart';

class PaymentRemoteDataSourceImpl implements PaymentRemoteDataSource {
  final PostgrestApiClient apiClient;
  final http.Client client;

  PaymentRemoteDataSourceImpl({
    required this.apiClient,
    required this.client,
  });

  @override
  Future<Either<Failure, List<CreditCardModel>>> getCreditCards(
    String customerId,
  ) async {
    try {
      AppLogger.navInfo(
        'Obteniendo tarjetas de crédito para customerId: $customerId',
      );

      // Realizar la solicitud GET a la tabla credit_card
      final response = await apiClient.getList(
        'credit_card',
        queryParameters: {
          'customer_fk': customerId,
          'is_active': true,
          'sort_by': 'created_at',
          'order': 'desc',
          'limit': 50,
        },
      );

      // Convertir la respuesta a una lista de modelos
      final creditCards = response
          .map((item) => CreditCardModel.fromJson(item as Map<String, dynamic>))
          .toList();

      AppLogger.navInfo('Tarjetas de crédito obtenidas: ${creditCards.length}');

      return Right(creditCards);
    } catch (e) {
      AppLogger.navError('Error al obtener tarjetas de crédito: $e');
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> setDefaultCard({
    required String customerId,
    required String cardId,
  }) async {
    try {
      AppLogger.navInfo(
        'Estableciendo tarjeta $cardId como predeterminada para customerId: $customerId',
      );

      // Convertir customerId y cardId a enteros
      final customerIdInt = int.parse(customerId);
      final cardIdInt = int.parse(cardId);

      AppLogger.navInfo(
        'Enviando request para establecer tarjeta $cardIdInt como default para customer $customerIdInt',
      );

      // Construir URL con cardId en el path: /cards/{cardId}/set-default
      final url =
          '${ApiEndpoints.updateDefaultCreditCard}/$cardIdInt/set-default';

      final response = await client.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'customer_id': customerIdInt}),
      );

      if (response.statusCode != 200) {
        AppLogger.navError(
          'Error al establecer tarjeta como predeterminada. Código: ${response.statusCode}, Respuesta: ${response.body}',
        );
        return const Left(ServerFailure('Failed to set default card'));
      }

      AppLogger.navInfo(
        'Tarjeta establecida como predeterminada correctamente',
      );
      return const Right(true);
    } catch (e) {
      AppLogger.navError('Error al establecer tarjeta como predeterminada: $e');
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteCreditCard({
    required String customerId,
    required String cardId,
  }) async {
    try {
      AppLogger.navInfo(
        'Eliminando tarjeta $cardId para customerId: $customerId',
      );

      // Convertir IDs a enteros
      final cardIdInt = int.parse(cardId);
      final customerIdInt = int.parse(customerId);

      AppLogger.navInfo(
        'Enviando request para eliminar tarjeta $cardIdInt del customer $customerIdInt',
      );

      // Construir URL con cardId en el path: /cards/{cardId}/delete
      final url = '${ApiEndpoints.deleteCreditCard}/$cardIdInt/delete';

      final response = await client.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'customer_id': customerIdInt}),
      );

      if (response.statusCode != 200) {
        AppLogger.navError(
          'Error al eliminar tarjeta. Código: ${response.statusCode}, Respuesta: ${response.body}',
        );
        return const Left(ServerFailure('Error al eliminar tarjeta'));
      }

      AppLogger.navInfo('Tarjeta eliminada correctamente');
      return const Right(true);
    } catch (e) {
      AppLogger.navError('Error al eliminar tarjeta: $e');
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> registerNewCreditCard({
    required String customerId,
    required String cardNumber,
    required String expMonth,
    required String expYear,
    required String cvv,
    required String cardHolder,
  }) async {
    try {
      AppLogger.navInfo(
        'Registrando nueva tarjeta para customerId: $customerId',
      );

      // Convertir customerId a entero
      final customerIdInt = int.parse(customerId);

      AppLogger.navInfo(
        'Enviando request para registrar nueva tarjeta con customer_id: $customerIdInt',
      );

      final response = await client.post(
        Uri.parse(ApiEndpoints.registerNewCreditCard),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'customer_id': customerIdInt,
          'credit_card': {
            'card_number': cardNumber,
            'exp_month': expMonth,
            'exp_year': expYear,
            'cvv': cvv,
            'card_holder': cardHolder,
          },
          'set_as_default': false, // Establecer como tarjeta por defecto
        }),
      );

      if (response.statusCode != 200) {
        AppLogger.navError(
          'Error al registrar nueva tarjeta. Código: ${response.statusCode}, Respuesta: ${response.body}',
        );

        // Intentar parsear el mensaje de error del API
        try {
          final errorData = jsonDecode(response.body);
          final errorMessage =
              errorData['message'] ?? 'Error al registrar nueva tarjeta';
          return Left(ServerFailure(errorMessage.toString().trim()));
        } catch (e) {
          return const Left(ServerFailure('Error al registrar nueva tarjeta'));
        }
      }

      AppLogger.navInfo('Tarjeta registrada correctamente');
      return const Right(true);
    } catch (e) {
      AppLogger.navError('Error al registrar nueva tarjeta: $e');
      return Left(ServerFailure(e.toString()));
    }
  }
}

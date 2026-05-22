import 'package:dartz/dartz.dart';
import 'package:uwifiapp/core/api/postgrest_api_client.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/invoice_model.dart';
import '../models/transaction_model.dart';
import 'transaction_remote_data_source.dart';

class TransactionRemoteDataSourceImpl implements TransactionRemoteDataSource {
  final PostgrestApiClient apiClient;

  TransactionRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<Either<Failure, List<TransactionModel>>> getTransactionHistory(
    String customerId,
  ) async {
    try {
      AppLogger.navInfo(
        'Obteniendo historial de facturas para customerId: $customerId',
      );

      // Realizar la solicitud GET a la vista invoice_media_file
      final response = await apiClient.getList(
        'invoice_media_file',
        queryParameters: {
          'customer_id': customerId,
          'sort_by': 'created_at',
          'order': 'desc',
          'limit': 200,
        },
      );

      // Convertir la respuesta a una lista de modelos de Invoice
      final invoices = response
          .map((item) => InvoiceModel.fromJson(item as Map<String, dynamic>))
          .toList();

      // Convertir invoices a transactions para mantener compatibilidad
      final transactions = invoices.map((invoice) {
        AppLogger.navInfo(
          'Procesando invoice ${invoice.invoiceNumber}: services=${invoice.services.length}, metadata=${invoice.metadataJson}, balance=${invoice.balance}',
        );

        // Calcular el monto total de los servicios
        double totalAmount = 0;
        for (var service in invoice.services) {
          final amount = service['amount'];
          AppLogger.navInfo(
            'Service amount: $amount (type: ${amount.runtimeType})',
          );
          if (amount != null) {
            if (amount is int) {
              totalAmount += amount.toDouble();
            } else if (amount is double) {
              totalAmount += amount;
            } else if (amount is num) {
              totalAmount += amount.toDouble();
            }
          }
        }

        AppLogger.navInfo('Total de servicios: $totalAmount');

        // Si no hay servicios o el total es 0, intentar obtener de metadata_json
        if (totalAmount == 0 && invoice.metadataJson != null) {
          final metadataAmount = invoice.metadataJson!['total_amount'];
          AppLogger.navInfo(
            'Usando metadata_json.total_amount: $metadataAmount (type: ${metadataAmount?.runtimeType})',
          );
          if (metadataAmount != null) {
            if (metadataAmount is int) {
              totalAmount = metadataAmount.toDouble();
            } else if (metadataAmount is double) {
              totalAmount = metadataAmount;
            } else if (metadataAmount is num) {
              totalAmount = metadataAmount.toDouble();
            }
          }
        }

        // Si aún es 0, usar el balance de la factura como último recurso
        if (totalAmount == 0) {
          AppLogger.navInfo('Usando balance: ${invoice.balance}');
          totalAmount = invoice.balance;
        }

        AppLogger.navInfo(
          'Monto final para invoice ${invoice.invoiceNumber}: $totalAmount',
        );

        return TransactionModel(
          transactionId: invoice.invoiceId,
          customerId: invoice.customerId,
          createdAt: invoice.createdAt,
          transactionTypeFk:
              invoice.paymentId != null ? 1 : 2, // 1=Payment, 2=Pending
          amount: totalAmount,
          // Campos adicionales para invoice
          invoiceNumber: invoice.invoiceNumber,
          invoiceData: invoice,
        );
      }).toList();

      AppLogger.navInfo('Facturas obtenidas: ${transactions.length}');

      return Right(transactions);
    } catch (e) {
      AppLogger.navError('Error al obtener facturas: $e');
      return Left(ServerFailure(e.toString()));
    }
  }
}

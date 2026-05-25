import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/invoice_model.dart';
import '../models/transaction_model.dart';
import 'transaction_remote_data_source.dart';

class TransactionRemoteDataSourceImpl implements TransactionRemoteDataSource {
  final SupabaseClient supabaseClient;

  TransactionRemoteDataSourceImpl({required this.supabaseClient});

  double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) {
      return double.tryParse(value.replaceAll(',', '').trim());
    }
    return null;
  }

  double? _extractFirstNumeric(
    Map<String, dynamic>? source,
    List<String> keys,
  ) {
    if (source == null) return null;

    for (final key in keys) {
      final value = _toDouble(source[key]);
      if (value != null) {
        return value;
      }
    }

    return null;
  }

  double _extractServicesAmount(List<Map<String, dynamic>> services) {
    double total = 0;

    for (final service in services) {
      final directAmount = _extractFirstNumeric(service, [
        'amount',
        'price',
        'total',
        'total_amount',
        'monthly_charge',
        'charge',
      ]);

      final unitPrice = _extractFirstNumeric(service, [
        'unit_price',
        'price',
        'amount',
      ]);
      final quantity = _extractFirstNumeric(service, ['quantity', 'qty']);

      if (unitPrice != null && quantity != null && quantity > 0) {
        total += unitPrice * quantity;
        continue;
      }

      if (directAmount != null) {
        total += directAmount;
      }
    }

    return total;
  }

  @override
  Future<Either<Failure, List<TransactionModel>>> getTransactionHistory(
    String customerId,
  ) async {
    try {
      AppLogger.navInfo(
        'Obteniendo historial de facturas para customerId: $customerId',
      );

      // Realizar la solicitud GET a la vista invoice_media_file
      final response = await supabaseClient
          .from('invoice_media_file')
          .select()
          .eq('customer_id', int.parse(customerId))
          .order('created_at', ascending: false);

      // Convertir la respuesta a una lista de modelos de Invoice
      final responseList = List<Map<String, dynamic>>.from(response);
      final invoices =
          responseList.map((item) => InvoiceModel.fromJson(item)).toList();

      // Convertir invoices a transactions para mantener compatibilidad
      final transactions = invoices.map((invoice) {
        AppLogger.navInfo(
          'Procesando invoice ${invoice.invoiceNumber}: services=${invoice.services.length}, metadata=${invoice.metadataJson}, balance=${invoice.balance}',
        );

        double displayAmount = 0;

        final paymentAmount = _extractFirstNumeric(invoice.metadataJson, [
          'payment_received',
          'paymentReceived',
          'paid_amount',
          'amount_paid',
          'payment_amount',
          'amount_charged',
          'amountCharged',
        ]);

        if (paymentAmount != null && paymentAmount != 0) {
          displayAmount = paymentAmount.abs();
          AppLogger.navInfo(
            'Usando monto de pago desde metadata para ${invoice.invoiceNumber}: $displayAmount',
          );
        }

        if (displayAmount == 0) {
          displayAmount = _extractServicesAmount(invoice.services);
          AppLogger.navInfo(
            'Monto calculado desde servicios para ${invoice.invoiceNumber}: $displayAmount',
          );
        }

        if (displayAmount == 0) {
          final metadataAmount = _extractFirstNumeric(invoice.metadataJson, [
            'total_amount',
            'amount',
            'invoice_amount',
            'service_amount',
            'subtotal',
            'regular_monthly_charges',
            'previous_balance',
          ]);

          if (metadataAmount != null) {
            displayAmount = metadataAmount.abs();
            AppLogger.navInfo(
              'Usando metadata_json para ${invoice.invoiceNumber}: $displayAmount',
            );
          }
        }

        if (displayAmount == 0 && invoice.balance != 0) {
          displayAmount = invoice.balance.abs();
          AppLogger.navInfo(
            'Usando balance para ${invoice.invoiceNumber}: $displayAmount',
          );
        }

        if (displayAmount == 0 && invoice.closingBalance != 0) {
          displayAmount = invoice.closingBalance.abs();
          AppLogger.navInfo(
            'Usando closing_balance para ${invoice.invoiceNumber}: $displayAmount',
          );
        }

        AppLogger.navInfo(
          'Monto final para invoice ${invoice.invoiceNumber}: $displayAmount',
        );

        return TransactionModel(
          transactionId: invoice.invoiceId,
          customerId: invoice.customerId,
          createdAt: invoice.createdAt,
          transactionTypeFk:
              invoice.paymentId != null ? 1 : 2, // 1=Payment, 2=Pending
          amount: displayAmount,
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

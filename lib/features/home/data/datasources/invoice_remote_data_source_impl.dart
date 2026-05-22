import 'package:dartz/dartz.dart';
import 'package:uwifiapp/core/api/postgrest_api_client.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/invoice_model.dart';
import 'invoice_remote_data_source.dart';

class InvoiceRemoteDataSourceImpl implements InvoiceRemoteDataSource {
  final PostgrestApiClient apiClient;

  InvoiceRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<Either<Failure, List<InvoiceModel>>> getInvoiceHistory(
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

      // Convertir la respuesta a una lista de modelos
      final invoices = response
          .map((item) => InvoiceModel.fromJson(item as Map<String, dynamic>))
          .toList();

      AppLogger.navInfo(
        'Facturas obtenidas: ${invoices.length}',
      );

      return Right(invoices);
    } catch (e) {
      AppLogger.navError('Error al obtener facturas: $e');
      return Left(ServerFailure(e.toString()));
    }
  }
}

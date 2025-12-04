import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/invoice_model.dart';
import 'invoice_remote_data_source.dart';

class InvoiceRemoteDataSourceImpl implements InvoiceRemoteDataSource {
  final SupabaseClient supabaseClient;

  InvoiceRemoteDataSourceImpl({required this.supabaseClient});

  @override
  Future<Either<Failure, List<InvoiceModel>>> getInvoiceHistory(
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

      // Convertir la respuesta a una lista de modelos
      final invoices = (response as List)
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

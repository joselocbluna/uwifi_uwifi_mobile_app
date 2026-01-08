import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/customer_clicked_model.dart';
import 'customer_clicked_remote_data_source.dart';

/// Implementación de la fuente de datos remota para manejar los clicks de usuarios
class CustomerClickedRemoteDataSourceImpl implements CustomerClickedRemoteDataSource {
  final SupabaseClient transactionsClient;

  CustomerClickedRemoteDataSourceImpl({required this.transactionsClient});

  @override
  Future<bool> registerCustomerClicked(CustomerClickedModel clicked) async {
    try {
      // Insertar en la tabla customer_clicked (ya estamos en el esquema transactions)
      await transactionsClient
          .from('customer_clicked')
          .insert(clicked.toJson());

      AppLogger.videoInfo(
        '✅ Customer clicked registered successfully: ${clicked.mediaFileId} - Points: ${clicked.pointsEarned} - Dollars: \$${clicked.dollarsEarned.toStringAsFixed(4)}',
      );
      
      return true;
    } catch (e) {
      AppLogger.videoError('❌ Error registering customer clicked: $e');
      throw ServerException('Error registering customer clicked: $e');
    }
  }
}

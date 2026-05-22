import 'package:uwifiapp/core/api/postgrest_api_client.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/ticket_category_model.dart';

abstract class TicketCategoryRemoteDataSource {
  /// Obtiene las categorías de tickets de soporte desde la API
  ///
  /// Lanza [ServerException] si ocurre un error
  Future<List<TicketCategoryModel>> getTicketCategories();
}

class TicketCategoryRemoteDataSourceImpl
    implements TicketCategoryRemoteDataSource {
  final PostgrestApiClient apiClient;

  TicketCategoryRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<TicketCategoryModel>> getTicketCategories() async {
    try {
      AppLogger.navInfo('Getting support ticket categories');

      final response = await apiClient.getList(
        'support_ticket_category',
        queryParameters: {'limit': 100},
      );

      AppLogger.navInfo('Response received: $response');

      // Procesar la respuesta
      final List<dynamic> responseData = response;

      // Convertir cada elemento de la lista a un modelo
      return responseData
          .map((item) => TicketCategoryModel.fromJson(item))
          .toList();
    } catch (e) {
      AppLogger.navError('Error in getTicketCategories: $e');
      throw ServerException(e.toString());
    }
  }
}

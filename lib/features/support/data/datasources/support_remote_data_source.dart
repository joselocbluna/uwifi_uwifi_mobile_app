import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:uwifiapp/core/api/postgrest_api_client.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/support_ticket_model.dart';

abstract class SupportRemoteDataSource {
  /// Crea un ticket de soporte
  /// Throws [ServerException] si hay un error en el servidor
  Future<void> createSupportTicket(SupportTicketModel ticket);

  /// Sube archivos para un ticket de soporte
  /// Throws [ServerException] si hay un error en el servidor
  Future<List<String>> uploadTicketFiles(List<dynamic> files);

  /// Obtiene las categorías de tickets disponibles
  /// Throws [ServerException] si hay un error en el servidor
  Future<List<dynamic>> getTicketCategories();

  /// Obtiene los tickets de un cliente específico
  /// Throws [ServerException] si hay un error en el servidor
  Future<List<SupportTicketModel>> getCustomerTickets({
    required int customerId,
    String? status,
  });
}

class SupportRemoteDataSourceImpl implements SupportRemoteDataSource {
  final http.Client client;
  final PostgrestApiClient apiClient;

  SupportRemoteDataSourceImpl({
    required this.client,
    required this.apiClient,
  });

  @override
  Future<void> createSupportTicket(SupportTicketModel ticket) async {
    final response = await client.post(
      Uri.parse(ApiEndpoints.createSupportTicket),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(ticket.toJson()),
    );

    if (response.statusCode != 200) {
      throw ServerException('Error creating support ticket: ${response.body}');
    }
  }

  @override
  Future<List<String>> uploadTicketFiles(List files) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(ApiEndpoints.uploadTicketFiles),
      );

      for (final item in files) {
        if (item is! File) {
          continue;
        }

        request.files.add(
          await http.MultipartFile.fromPath(
            'files',
            item.path,
          ),
        );
      }

      final streamedResponse = await client.send(request);
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode != 200) {
        throw ServerException('Error uploading files: ${response.body}');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is List) {
        return decoded.map((item) => item.toString()).toList();
      }
      if (decoded is Map<String, dynamic>) {
        final filesValue =
            decoded['files'] ?? decoded['urls'] ?? decoded['data'];
        if (filesValue is List) {
          return filesValue.map((item) => item.toString()).toList();
        }
      }

      return const [];
    } catch (e) {
      throw ServerException('Error uploading files: $e');
    }
  }

  @override
  Future<List> getTicketCategories() async {
    return apiClient.getList(
      'support_ticket_category',
      queryParameters: {'limit': 100},
    );
  }

  @override
  Future<List<SupportTicketModel>> getCustomerTickets({
    required int customerId,
    String? status,
  }) async {
    try {
      AppLogger.navInfo(
        'Getting tickets for customerId: $customerId, status: $status',
      );

      final queryParameters = {
        'customer_id_fk': customerId,
        'sort_by': 'created_at',
        'order': 'desc',
        'limit': 200,
      };
      final response = await apiClient.getList(
        'support_tickets',
        queryParameters: queryParameters,
      );

      AppLogger.navInfo('Response received: $response');

      final List<dynamic> ticketsJson = response;

      // Filtrar por estado si se especificó
      final filteredTickets = status != null
          ? ticketsJson.where((ticket) => ticket['status'] == status).toList()
          : ticketsJson;

      return filteredTickets.map((ticketJson) {
        // Manejar el campo 'file' que puede ser null, string vacío o array
        var files = ticketJson['file'];
        List<String>? filesList;

        if (files is String && files.isNotEmpty) {
          filesList = [files];
        } else if (files is List) {
          filesList = List<String>.from(files);
        }

        // Crear un mapa con las claves correctas para el modelo
        final Map<String, dynamic> mappedJson = {
          'id': ticketJson['ticket_id'],
          'customer_name': ticketJson['customer_name'],
          'category': ticketJson['category'],
          'type': ticketJson['type'],
          'description': ticketJson['description'],
          'customer_id_fk': ticketJson['customer_id_fk'],
          'file': filesList,
          'created_at': ticketJson['created_at'],
          'status': ticketJson['status'],
          'title': null, // No parece estar en la respuesta
          'assigned_to': ticketJson['agent_name'],
        };

        return SupportTicketModel.fromJson(mappedJson);
      }).toList();
    } catch (e) {
      AppLogger.navError('Error getting customer tickets: $e');
      throw ServerException('Error getting customer tickets: $e');
    }
  }
}

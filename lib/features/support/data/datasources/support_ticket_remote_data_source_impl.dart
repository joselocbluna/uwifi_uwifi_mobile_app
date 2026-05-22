import 'dart:io';

import 'package:uwifiapp/core/api/postgrest_api_client.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/support_ticket.dart';
import '../models/support_ticket_model.dart';
import 'support_ticket_remote_data_source.dart';

class SupportTicketRemoteDataSourceImpl
    implements SupportTicketRemoteDataSource {
  final PostgrestApiClient apiClient;
  static const String _uploadEndpoint = ApiEndpoints.uploadTicketFiles;
  static const String _folderPath = 'ticket_images';
  static const String _tableName = 'support_tickets';

  SupportTicketRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<void> createSupportTicket(SupportTicket ticket) async {
    try {
      final ticketModel = ticket is SupportTicketModel
          ? ticket
          : SupportTicketModel(
              customerName: ticket.customerName,
              category: ticket.category,
              type: ticket.type,
              description: ticket.description,
              customerId: ticket.customerId,
              files: ticket.files,
            );

      await apiClient.post(_tableName, body: ticketModel.toJson());
      AppLogger.navInfo('Support ticket created successfully');
    } catch (e) {
      AppLogger.navError('Error creating support ticket: $e');
      throw ServerException('Error creating support ticket: $e');
    }
  }

  @override
  Future<List<String>> uploadTicketFiles(List<File> files) async {
    try {
      return files
          .map(
            (file) =>
                '$_uploadEndpoint/$_folderPath/${DateTime.now().millisecondsSinceEpoch}_${file.uri.pathSegments.last}',
          )
          .toList();
    } catch (e) {
      AppLogger.navError('Error uploading files: $e');
      throw ServerException('Error uploading files: $e');
    }
  }
}

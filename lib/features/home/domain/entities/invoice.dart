import 'package:equatable/equatable.dart';

class Invoice extends Equatable {
  final int invoiceId;
  final DateTime createdAt;
  final int customerId;
  final String invoiceNumber;
  final Map<String, dynamic> customer;
  final List<Map<String, dynamic>> services;
  final Map<String, dynamic> currentBillingPeriod;
  final int? paymentId;
  final double balance;
  final double closingBalance;
  final String dueDate;
  final double uPoints;
  final double discount;
  final int invoiceTypeId;
  final Map<String, dynamic>? enterpriseMetadata;
  final String? mediaFileId;
  final int? id;
  final String? fileName;
  final String? title;
  final String? fileDescription;
  final String? fileType;
  final String? mimeType;
  final String? fileExtension;
  final String? fileUrl;
  final String? storagePath;
  final DateTime? createdAtTimestamp;
  final Map<String, dynamic>? metadataJson;
  final int? organizationId;

  const Invoice({
    required this.invoiceId,
    required this.createdAt,
    required this.customerId,
    required this.invoiceNumber,
    required this.customer,
    required this.services,
    required this.currentBillingPeriod,
    this.paymentId,
    required this.balance,
    required this.closingBalance,
    required this.dueDate,
    required this.uPoints,
    required this.discount,
    required this.invoiceTypeId,
    this.enterpriseMetadata,
    this.mediaFileId,
    this.id,
    this.fileName,
    this.title,
    this.fileDescription,
    this.fileType,
    this.mimeType,
    this.fileExtension,
    this.fileUrl,
    this.storagePath,
    this.createdAtTimestamp,
    this.metadataJson,
    this.organizationId,
  });

  @override
  List<Object?> get props => [
        invoiceId,
        createdAt,
        customerId,
        invoiceNumber,
        customer,
        services,
        currentBillingPeriod,
        paymentId,
        balance,
        closingBalance,
        dueDate,
        uPoints,
        discount,
        invoiceTypeId,
        enterpriseMetadata,
        mediaFileId,
        id,
        fileName,
        title,
        fileDescription,
        fileType,
        mimeType,
        fileExtension,
        fileUrl,
        storagePath,
        createdAtTimestamp,
        metadataJson,
        organizationId,
      ];
}

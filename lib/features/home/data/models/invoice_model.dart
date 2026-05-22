import '../../domain/entities/invoice.dart';

class InvoiceModel extends Invoice {
  const InvoiceModel({
    required super.invoiceId,
    required super.createdAt,
    required super.customerId,
    required super.invoiceNumber,
    required super.customer,
    required super.services,
    required super.currentBillingPeriod,
    required super.balance,
    required super.closingBalance,
    required super.dueDate,
    required super.uPoints,
    required super.discount,
    required super.invoiceTypeId,
    super.paymentId,
    super.enterpriseMetadata,
    super.mediaFileId,
    super.id,
    super.fileName,
    super.title,
    super.fileDescription,
    super.fileType,
    super.mimeType,
    super.fileExtension,
    super.fileUrl,
    super.storagePath,
    super.createdAtTimestamp,
    super.metadataJson,
    super.organizationId,
  });

  factory InvoiceModel.fromJson(Map<String, dynamic> json) {
    // Helper para convertir a double manejando null
    double toDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is int) return value.toDouble();
      if (value is double) return value;
      return 0.0;
    }

    return InvoiceModel(
      invoiceId: json['invoice_id'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
      customerId: json['customer_id'] as int,
      invoiceNumber: json['invoice_number']?.toString() ?? '',
      customer: (json['customer'] as Map<String, dynamic>?) ?? const {},
      services: ((json['services'] as List?) ?? const [])
          .map((e) => e as Map<String, dynamic>)
          .toList(),
      currentBillingPeriod:
          (json['current_billing_period'] as Map<String, dynamic>?) ?? const {},
      paymentId: json['payment_id'] as int?,
      balance: toDouble(json['balance']),
      closingBalance: toDouble(json['closing_balance']),
      dueDate: json['due_date']?.toString() ?? '',
      uPoints: toDouble(json['u_points']),
      discount: toDouble(json['discount']),
      invoiceTypeId: json['invoice_type_id'] as int? ?? 0,
      enterpriseMetadata: json['enterprise_metadata'] as Map<String, dynamic>?,
      mediaFileId: json['media_file_id'] as String?,
      id: json['id'] as int?,
      fileName: json['file_name'] as String?,
      title: json['title'] as String?,
      fileDescription: json['file_description'] as String?,
      fileType: json['file_type'] as String?,
      mimeType: json['mime_type'] as String?,
      fileExtension: json['file_extension'] as String?,
      fileUrl: json['file_url'] as String?,
      storagePath: json['storage_path'] as String?,
      createdAtTimestamp: json['created_at_timestamp'] != null
          ? DateTime.parse(json['created_at_timestamp'] as String)
          : null,
      metadataJson: json['metadata_json'] as Map<String, dynamic>?,
      organizationId: json['organization_id'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'invoice_id': invoiceId,
      'created_at': createdAt.toIso8601String(),
      'customer_id': customerId,
      'invoice_number': invoiceNumber,
      'customer': customer,
      'services': services,
      'current_billing_period': currentBillingPeriod,
      'payment_id': paymentId,
      'balance': balance,
      'closing_balance': closingBalance,
      'due_date': dueDate,
      'u_points': uPoints,
      'discount': discount,
      'invoice_type_id': invoiceTypeId,
      'enterprise_metadata': enterpriseMetadata,
      'media_file_id': mediaFileId,
      'id': id,
      'file_name': fileName,
      'title': title,
      'file_description': fileDescription,
      'file_type': fileType,
      'mime_type': mimeType,
      'file_extension': fileExtension,
      'file_url': fileUrl,
      'storage_path': storagePath,
      'created_at_timestamp': createdAtTimestamp?.toIso8601String(),
      'metadata_json': metadataJson,
      'organization_id': organizationId,
    };
  }
}

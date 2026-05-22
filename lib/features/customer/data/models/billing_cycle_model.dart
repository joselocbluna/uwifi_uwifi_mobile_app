import '../../domain/entities/billing_cycle.dart';

class BillingCycleModel extends BillingCycle {
  const BillingCycleModel({
    required super.customerId,
    required super.createdAt,
    required super.day,
    required super.billDueDay,
    required super.frequency,
    required super.automaticCharge,
    required super.graceDays,
  });

  factory BillingCycleModel.fromJson(Map<String, dynamic> json) {
    return BillingCycleModel(
      customerId: json['customer_id'],
      createdAt: DateTime.parse(json['created_at']),
      day: json['day'] ?? 0,
      billDueDay: json['bill_due_day'] ?? 0,
      frequency: json['frequency'] is int
          ? json['frequency'] as int
          : int.tryParse(json['frequency']?.toString() ?? '') ?? 0,
      automaticCharge: json['automatic_charge'] == true,
      graceDays: json['grace_days'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'customer_id': customerId,
      'created_at': createdAt.toIso8601String(),
      'day': day,
      'bill_due_day': billDueDay,
      'frequency': frequency,
      'automatic_charge': automaticCharge,
      'grace_days': graceDays,
    };
  }

  Map<String, dynamic> toJson() => toMap();
}

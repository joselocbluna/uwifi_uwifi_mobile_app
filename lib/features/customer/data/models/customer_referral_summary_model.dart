import '../../domain/entities/customer_referral_summary.dart';

/// Modelo que mapea los datos de la vista customer_referrals_summary
class CustomerReferralSummaryModel extends CustomerReferralSummary {
  const CustomerReferralSummaryModel({
    required super.customerId,
    required super.firstName,
    required super.lastName,
    required super.email,
    required super.totalReferralsSent,
    required super.referralsPending,
    required super.referralsCredited,
    required super.totalCreditAmount,
    required super.totalCreditRedeemed,
    required super.totalCreditPending,
  });

  /// Crea una instancia desde JSON (respuesta de Supabase)
  factory CustomerReferralSummaryModel.fromJson(Map<String, dynamic> json) {
    return CustomerReferralSummaryModel(
      customerId: json['customer_id'] as int,
      firstName: json['first_name'] as String? ?? '',
      lastName: json['last_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      totalReferralsSent: json['total_referrals_sent'] as int? ?? 0,
      referralsPending: json['referrals_pending'] as int? ?? 0,
      referralsCredited: json['referrals_credited'] as int? ?? 0,
      totalCreditAmount: _parseDouble(json['total_credit_amount']),
      totalCreditRedeemed: _parseDouble(json['total_credit_redeemed']),
      totalCreditPending: _parseDouble(json['total_credit_pending']),
    );
  }

  /// Convierte a JSON para enviar al backend (si es necesario)
  Map<String, dynamic> toJson() {
    return {
      'customer_id': customerId,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'total_referrals_sent': totalReferralsSent,
      'referrals_pending': referralsPending,
      'referrals_credited': referralsCredited,
      'total_credit_amount': totalCreditAmount,
      'total_credit_redeemed': totalCreditRedeemed,
      'total_credit_pending': totalCreditPending,
    };
  }

  /// Convierte a Entity
  CustomerReferralSummary toEntity() {
    return CustomerReferralSummary(
      customerId: customerId,
      firstName: firstName,
      lastName: lastName,
      email: email,
      totalReferralsSent: totalReferralsSent,
      referralsPending: referralsPending,
      referralsCredited: referralsCredited,
      totalCreditAmount: totalCreditAmount,
      totalCreditRedeemed: totalCreditRedeemed,
      totalCreditPending: totalCreditPending,
    );
  }

  /// Helper para parsear números a double de forma segura
  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}

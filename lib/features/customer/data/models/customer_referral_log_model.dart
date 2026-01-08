import '../../domain/entities/customer_referral_log.dart';

/// Modelo que mapea los datos de la vista customer_referrals_log
class CustomerReferralLogModel extends CustomerReferralLog {
  const CustomerReferralLogModel({
    required super.customerId,
    required super.customerFirstName,
    required super.customerLastName,
    required super.customerEmail,
    required super.customerReferralsId,
    required super.customerReferralId,
    required super.referralFirstName,
    required super.referralLastName,
    required super.referralEmail,
    required super.referralStatus,
    required super.referralCreatedAt,
    required super.creditAmount,
    required super.creditAmountRedeemed,
    required super.creditPending,
    required super.referralCreditStatus,
    required super.referralDate,
    required super.referralPhone,
  });

  /// Crea una instancia desde JSON (respuesta de Supabase)
  factory CustomerReferralLogModel.fromJson(Map<String, dynamic> json) {
    return CustomerReferralLogModel(
      customerId: json['customer_id'] as int,
      customerFirstName: json['customer_first_name'] as String? ?? '',
      customerLastName: json['customer_last_name'] as String? ?? '',
      customerEmail: json['customer_email'] as String? ?? '',
      customerReferralsId: json['customer_referrals_id'] as int,
      customerReferralId: json['customer_referral_id'] as int,
      referralFirstName: json['referral_first_name'] as String? ?? '',
      referralLastName: json['referral_last_name'] as String? ?? '',
      referralEmail: json['referral_email'] as String? ?? '',
      referralPhone: json['referral_phone'] as String?,
      referralStatus: json['referral_status'] as String? ?? 'Lead',
      referralCreatedAt: _parseDateTime(json['referral_created_at']),
      creditAmount: json['credit_amount'] as int? ?? 0,
      creditAmountRedeemed: json['credit_amount_redeemed'] as int? ?? 0,
      creditPending: json['credit_pending'] as int? ?? 0,
      referralCreditStatus:
          json['referral_credit_status'] as String? ?? 'pending',
      referralDate: _parseDateTime(json['referral_date']),
    );
  }

  /// Convierte a JSON para enviar al backend (si es necesario)
  Map<String, dynamic> toJson() {
    return {
      'customer_id': customerId,
      'customer_first_name': customerFirstName,
      'customer_last_name': customerLastName,
      'customer_email': customerEmail,
      'customer_referrals_id': customerReferralsId,
      'customer_referral_id': customerReferralId,
      'referral_first_name': referralFirstName,
      'referral_last_name': referralLastName,
      'referral_email': referralEmail,
      'referral_phone': referralPhone,
      'referral_status': referralStatus,
      'referral_created_at': referralCreatedAt.toIso8601String(),
      'credit_amount': creditAmount,
      'credit_amount_redeemed': creditAmountRedeemed,
      'credit_pending': creditPending,
      'referral_credit_status': referralCreditStatus,
      'referral_date': referralDate.toIso8601String(),
    };
  }

  /// Convierte a Entity
  CustomerReferralLog toEntity() {
    return CustomerReferralLog(
      customerId: customerId,
      customerFirstName: customerFirstName,
      customerLastName: customerLastName,
      customerEmail: customerEmail,
      customerReferralsId: customerReferralsId,
      customerReferralId: customerReferralId,
      referralFirstName: referralFirstName,
      referralLastName: referralLastName,
      referralEmail: referralEmail,
      referralPhone: referralPhone,
      referralStatus: referralStatus,
      referralCreatedAt: referralCreatedAt,
      creditAmount: creditAmount,
      creditAmountRedeemed: creditAmountRedeemed,
      creditPending: creditPending,
      referralCreditStatus: referralCreditStatus,
      referralDate: referralDate,
    );
  }

  /// Helper para parsear fechas de forma segura
  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        return DateTime.now();
      }
    }
    return DateTime.now();
  }
}

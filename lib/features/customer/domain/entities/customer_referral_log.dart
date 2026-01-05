import 'package:equatable/equatable.dart';

/// Entity que representa un registro individual de referral
/// Consumida desde la vista: customer_referrals_log
class CustomerReferralLog extends Equatable {
  /// ID del cliente que hizo el referral
  final int customerId;

  /// Nombre del cliente que hizo el referral
  final String customerFirstName;

  /// Apellido del cliente que hizo el referral
  final String customerLastName;

  /// Email del cliente que hizo el referral
  final String customerEmail;

  /// ID único del registro de referral
  final int customerReferralsId;

  /// ID del cliente referido
  final int customerReferralId;

  /// Nombre del cliente referido
  final String referralFirstName;

  /// Apellido del cliente referido
  final String referralLastName;

  /// Email del cliente referido
  final String referralEmail;

  /// Teléfono del cliente referido
  final String? referralPhone;

  /// Estado del cliente referido (Lead, Active, Inactive, etc.)
  final String referralStatus;

  /// Fecha de creación del cliente referido
  final DateTime referralCreatedAt;

  /// Monto de crédito otorgado por este referral
  final int creditAmount;

  /// Monto de crédito ya redimido
  final int creditAmountRedeemed;

  /// Monto de crédito pendiente por redimir
  final int creditPending;

  /// Estado del crédito del referral (credited, pending, inactive)
  final String referralCreditStatus;

  /// Fecha en que se realizó el referral
  final DateTime referralDate;

  const CustomerReferralLog({
    required this.customerId,
    required this.customerFirstName,
    required this.customerLastName,
    required this.customerEmail,
    required this.customerReferralsId,
    required this.customerReferralId,
    required this.referralFirstName,
    required this.referralLastName,
    required this.referralEmail,
    this.referralPhone,
    required this.referralStatus,
    required this.referralCreatedAt,
    required this.creditAmount,
    required this.creditAmountRedeemed,
    required this.creditPending,
    required this.referralCreditStatus,
    required this.referralDate,
  });

  /// Nombre completo del cliente que hizo el referral
  String get customerFullName => '$customerFirstName $customerLastName';

  /// Nombre completo del cliente referido
  String get referralFullName => '$referralFirstName $referralLastName';

  /// Indica si el crédito fue acreditado
  bool get isCredited => referralCreditStatus == 'credited';

  /// Indica si el crédito está pendiente
  bool get isPending => referralCreditStatus == 'pending';

  /// Indica si el referral está inactivo
  bool get isInactive => referralCreditStatus == 'inactive';

  /// Indica si hay crédito disponible
  bool get hasCredit => creditAmount > 0;

  /// Indica si el crédito fue completamente redimido
  bool get isFullyRedeemed => creditAmount > 0 && creditPending == 0;

  /// Porcentaje de crédito redimido (0-100)
  double get redemptionPercentage {
    if (creditAmount == 0) return 0.0;
    return (creditAmountRedeemed / creditAmount) * 100;
  }

  @override
  List<Object?> get props => [
        customerId,
        customerFirstName,
        customerLastName,
        customerEmail,
        customerReferralsId,
        customerReferralId,
        referralFirstName,
        referralLastName,
        referralEmail,
        referralPhone,
        referralStatus,
        referralCreatedAt,
        creditAmount,
        creditAmountRedeemed,
        creditPending,
        referralCreditStatus,
        referralDate,
      ];

  /// Crea una copia con valores modificados
  CustomerReferralLog copyWith({
    int? customerId,
    String? customerFirstName,
    String? customerLastName,
    String? customerEmail,
    int? customerReferralsId,
    int? customerReferralId,
    String? referralFirstName,
    String? referralLastName,
    String? referralEmail,
    String? referralPhone,
    String? referralStatus,
    DateTime? referralCreatedAt,
    int? creditAmount,
    int? creditAmountRedeemed,
    int? creditPending,
    String? referralCreditStatus,
    DateTime? referralDate,
  }) {
    return CustomerReferralLog(
      customerId: customerId ?? this.customerId,
      customerFirstName: customerFirstName ?? this.customerFirstName,
      customerLastName: customerLastName ?? this.customerLastName,
      customerEmail: customerEmail ?? this.customerEmail,
      customerReferralsId: customerReferralsId ?? this.customerReferralsId,
      customerReferralId: customerReferralId ?? this.customerReferralId,
      referralFirstName: referralFirstName ?? this.referralFirstName,
      referralLastName: referralLastName ?? this.referralLastName,
      referralEmail: referralEmail ?? this.referralEmail,
      referralPhone: referralPhone ?? this.referralPhone,
      referralStatus: referralStatus ?? this.referralStatus,
      referralCreatedAt: referralCreatedAt ?? this.referralCreatedAt,
      creditAmount: creditAmount ?? this.creditAmount,
      creditAmountRedeemed: creditAmountRedeemed ?? this.creditAmountRedeemed,
      creditPending: creditPending ?? this.creditPending,
      referralCreditStatus: referralCreditStatus ?? this.referralCreditStatus,
      referralDate: referralDate ?? this.referralDate,
    );
  }
}

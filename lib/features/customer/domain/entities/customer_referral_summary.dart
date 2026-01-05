import 'package:equatable/equatable.dart';

/// Entity que representa el resumen agregado de referrals de un cliente
/// Consumida desde la vista: customer_referrals_summary
class CustomerReferralSummary extends Equatable {
  /// ID del cliente
  final int customerId;

  /// Nombre del cliente
  final String firstName;

  /// Apellido del cliente
  final String lastName;

  /// Email del cliente
  final String email;

  /// Total de referrals enviados por el cliente
  final int totalReferralsSent;

  /// Referrals que aún están pendientes (no activos)
  final int referralsPending;

  /// Referrals que ya fueron acreditados (activos)
  final int referralsCredited;

  /// Monto total de créditos otorgados
  final double totalCreditAmount;

  /// Monto total de créditos ya redimidos
  final double totalCreditRedeemed;

  /// Monto total de créditos pendientes por redimir
  final double totalCreditPending;

  const CustomerReferralSummary({
    required this.customerId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.totalReferralsSent,
    required this.referralsPending,
    required this.referralsCredited,
    required this.totalCreditAmount,
    required this.totalCreditRedeemed,
    required this.totalCreditPending,
  });

  /// Nombre completo del cliente
  String get fullName => '$firstName $lastName';

  /// Indica si el cliente tiene referrals
  bool get hasReferrals => totalReferralsSent > 0;

  /// Indica si hay créditos disponibles
  bool get hasCredits => totalCreditPending > 0;

  @override
  List<Object?> get props => [
        customerId,
        firstName,
        lastName,
        email,
        totalReferralsSent,
        referralsPending,
        referralsCredited,
        totalCreditAmount,
        totalCreditRedeemed,
        totalCreditPending,
      ];

  /// Crea una instancia vacía (sin referrals)
  factory CustomerReferralSummary.empty(int customerId) {
    return CustomerReferralSummary(
      customerId: customerId,
      firstName: '',
      lastName: '',
      email: '',
      totalReferralsSent: 0,
      referralsPending: 0,
      referralsCredited: 0,
      totalCreditAmount: 0.0,
      totalCreditRedeemed: 0.0,
      totalCreditPending: 0.0,
    );
  }

  /// Crea una copia con valores modificados
  CustomerReferralSummary copyWith({
    int? customerId,
    String? firstName,
    String? lastName,
    String? email,
    int? totalReferralsSent,
    int? referralsPending,
    int? referralsCredited,
    double? totalCreditAmount,
    double? totalCreditRedeemed,
    double? totalCreditPending,
  }) {
    return CustomerReferralSummary(
      customerId: customerId ?? this.customerId,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      totalReferralsSent: totalReferralsSent ?? this.totalReferralsSent,
      referralsPending: referralsPending ?? this.referralsPending,
      referralsCredited: referralsCredited ?? this.referralsCredited,
      totalCreditAmount: totalCreditAmount ?? this.totalCreditAmount,
      totalCreditRedeemed: totalCreditRedeemed ?? this.totalCreditRedeemed,
      totalCreditPending: totalCreditPending ?? this.totalCreditPending,
    );
  }
}

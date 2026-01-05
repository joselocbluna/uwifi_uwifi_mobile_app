import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/customer_referral_log_model.dart';
import '../models/customer_referral_summary_model.dart';

/// Data source abstracto para operaciones remotas de referrals
abstract class CustomerReferralRemoteDataSource {
  /// Obtiene el resumen de referrals de un cliente
  /// 
  /// Consulta la vista: customer_referrals_summary
  /// Throws [ServerException] si hay algún error
  Future<CustomerReferralSummaryModel> getReferralSummary(int customerId);

  /// Obtiene el log detallado de referrals de un cliente
  /// 
  /// Consulta la vista: customer_referrals_log
  /// Throws [ServerException] si hay algún error
  Future<List<CustomerReferralLogModel>> getReferralLog(int customerId);
}

/// Implementación del data source para referrals usando Supabase
class CustomerReferralRemoteDataSourceImpl
    implements CustomerReferralRemoteDataSource {
  final SupabaseClient supabaseClient;

  CustomerReferralRemoteDataSourceImpl({required this.supabaseClient});

  @override
  Future<CustomerReferralSummaryModel> getReferralSummary(
    int customerId,
  ) async {
    try {
      AppLogger.navInfo(
        '📊 Getting referral summary for customerId: $customerId',
      );

      // Consultar la vista customer_referrals_summary
      final response = await supabaseClient
          .from('customer_referrals_summary')
          .select()
          .eq('customer_id', customerId)
          .maybeSingle();

      AppLogger.navInfo('📊 Referral summary response: $response');

      // Si no hay datos, retornar un summary vacío
      if (response == null) {
        AppLogger.navInfo(
          '📊 No referral summary found, returning empty summary',
        );
        return CustomerReferralSummaryModel(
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

      // Convertir la respuesta a modelo
      return CustomerReferralSummaryModel.fromJson(response);
    } catch (e) {
      AppLogger.navError('❌ Error in getReferralSummary: $e');
      throw ServerException('Error getting referral summary: $e');
    }
  }

  @override
  Future<List<CustomerReferralLogModel>> getReferralLog(
    int customerId,
  ) async {
    try {
      AppLogger.navInfo(
        '📋 Getting referral log for customerId: $customerId',
      );

      // Consultar la vista customer_referrals_log
      final response = await supabaseClient
          .from('customer_referrals_log')
          .select()
          .eq('customer_id', customerId)
          .order('referral_date', ascending: false);

      AppLogger.navInfo('📋 Referral log response count: ${response.length}');

      // Si no hay datos, retornar lista vacía
      if (response.isEmpty) {
        AppLogger.navInfo('📋 No referral log found, returning empty list');
        return [];
      }

      // Convertir cada elemento a modelo
      final referralLogs = (response as List)
          .map((json) => CustomerReferralLogModel.fromJson(json))
          .toList();

      AppLogger.navInfo(
        '📋 Successfully parsed ${referralLogs.length} referral logs',
      );

      return referralLogs;
    } catch (e) {
      AppLogger.navError('❌ Error in getReferralLog: $e');
      throw ServerException('Error getting referral log: $e');
    }
  }
}

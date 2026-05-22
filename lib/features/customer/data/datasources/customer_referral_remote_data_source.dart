import 'package:uwifiapp/core/api/postgrest_api_client.dart';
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
  final PostgrestApiClient apiClient;

  CustomerReferralRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<CustomerReferralSummaryModel> getReferralSummary(
    int customerId,
  ) async {
    try {
      AppLogger.navInfo(
        '📊 Getting referral summary for customerId: $customerId',
      );

      final customer = await apiClient.getSingle(
        'customer',
        queryParameters: {'customer_id': customerId, 'limit': 1},
      );
      final referrals = await apiClient.getList(
        'customer_affiliated',
        queryParameters: {
          'affiliate_fk': customerId,
          'limit': 500,
        },
      );

      if (customer == null) {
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

      return CustomerReferralSummaryModel.fromJson({
        'customer_id': customerId,
        'first_name': customer['first_name'],
        'last_name': customer['last_name'],
        'email': customer['email'],
        'total_referrals_sent': referrals.length,
        'referrals_pending': referrals.length,
        'referrals_credited': 0,
        'total_credit_amount': 0.0,
        'total_credit_redeemed': 0.0,
        'total_credit_pending': 0.0,
      });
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

      final customer = await apiClient.getSingle(
        'customer',
        queryParameters: {'customer_id': customerId, 'limit': 1},
      );
      final response = await apiClient.getList(
        'customer_affiliated',
        queryParameters: {
          'affiliate_fk': customerId,
          'sort_by': 'created_at',
          'order': 'desc',
          'limit': 500,
        },
      );

      AppLogger.navInfo('📋 Referral log response count: ${response.length}');

      // Si no hay datos, retornar lista vacía
      if (response.isEmpty || customer == null) {
        AppLogger.navInfo('📋 No referral log found, returning empty list');
        return [];
      }

      // Convertir cada elemento a modelo
      final referralLogs = <CustomerReferralLogModel>[];
      for (final json in response) {
        final item = json as Map<String, dynamic>;
        final referredCustomer = await apiClient.getSingle(
          'customer',
          queryParameters: {
            'customer_id': item['customer_fk'],
            'limit': 1,
          },
        );
        if (referredCustomer == null) {
          continue;
        }

        referralLogs.add(
          CustomerReferralLogModel.fromJson({
            'customer_id': customerId,
            'customer_first_name': customer['first_name'],
            'customer_last_name': customer['last_name'],
            'customer_email': customer['email'],
            'customer_referrals_id': item['id'],
            'customer_referral_id': referredCustomer['customer_id'],
            'referral_first_name': referredCustomer['first_name'],
            'referral_last_name': referredCustomer['last_name'],
            'referral_email': referredCustomer['email'],
            'referral_phone': referredCustomer['mobile_phone'],
            'referral_status': referredCustomer['status'] ?? 'Lead',
            'referral_created_at':
                referredCustomer['created_at'] ?? item['created_at'],
            'credit_amount': 0,
            'credit_amount_redeemed': 0,
            'credit_pending': 0,
            'referral_credit_status': 'pending',
            'referral_date': item['created_at'],
          }),
        );
      }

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

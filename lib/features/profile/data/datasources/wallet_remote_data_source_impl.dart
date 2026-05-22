import 'package:dartz/dartz.dart';
import 'package:uwifiapp/core/api/postgrest_api_client.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/affiliated_user_model.dart';
import '../models/customer_points_model.dart';
import 'wallet_remote_data_source.dart';

class WalletRemoteDataSourceImpl implements WalletRemoteDataSource {
  final PostgrestApiClient apiClient;

  WalletRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<Either<Failure, List<AffiliatedUserModel>>> getAffiliatedUsers(
    String customerId,
  ) async {
    try {
      AppLogger.navInfo(
        'Obteniendo usuarios afiliados para customerId: $customerId',
      );

      final links = await apiClient.getList(
        'customer_affiliated',
        queryParameters: {
          'affiliate_fk': customerId,
          'limit': 500,
        },
      );

      // Log de la respuesta completa para diagnóstico
      AppLogger.navInfo('Respuesta afiliados raw: $links');

      if (links.isEmpty) {
        AppLogger.navInfo(
            'No se encontraron usuarios afiliados para este cliente');
        return const Right([]);
      }

      try {
        final affiliatedUsers = <AffiliatedUserModel>[];
        for (final item in links) {
          final link = item as Map<String, dynamic>;
          final customer = await apiClient.getSingle(
            'customer',
            queryParameters: {
              'customer_id': link['customer_fk'],
              'limit': 1,
            },
          );
          if (customer == null) {
            continue;
          }
          affiliatedUsers.add(
            AffiliatedUserModel.fromJson({
              'customer_id': customer['customer_id'],
              'customer_name':
                  '${customer['first_name'] ?? ''} ${customer['last_name'] ?? ''}'
                      .trim(),
              'is_affiliate': true,
            }),
          );
        }

        AppLogger.navInfo(
          'Usuarios afiliados obtenidos y procesados: ${affiliatedUsers.length}',
        );

        return Right(affiliatedUsers);
      } catch (parseError) {
        AppLogger.navError('Error al parsear usuarios afiliados: $parseError');
        AppLogger.navError('Contenido de la respuesta: $links');
        return Left(ServerFailure(
            'Error al procesar datos de usuarios afiliados: $parseError'));
      }
    } catch (e) {
      AppLogger.navError('Error al obtener usuarios afiliados: $e');
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, CustomerPointsModel>> getCustomerPoints(
    String customerId,
    String customerAfiliateId,
  ) async {
    try {
      AppLogger.navInfo(
        'Obteniendo puntos del cliente para customerId: $customerId',
      );

      final currentPoints = await apiClient.getSingle(
        'view_customer_current_point',
        queryParameters: {
          'customer_id': customerAfiliateId,
          'limit': 1,
        },
      );
      final walletRows = await apiClient.getList(
        'transactions.customer_wallet',
        queryParameters: {
          'customer_fk': customerAfiliateId,
          'limit': 500,
        },
      );

      final totalDollars = walletRows.fold<double>(0.0, (sum, item) {
        final map = item as Map<String, dynamic>;
        final earned = (map['dollars_earned'] as num?)?.toDouble() ?? 0.0;
        final used = (map['dollars_used'] as num?)?.toDouble() ?? 0.0;
        return sum + earned - used;
      });

      final totalPoints =
          (currentPoints?['points_earned'] as num?)?.toInt() ?? 0;
      final secondsWatched =
          (currentPoints?['seconds_watched'] as num?)?.toInt() ?? 0;
      final adsWatchedRaw = currentPoints?['array_agg'];

      final customerPoints = CustomerPointsModel.fromJson({
        'customer_id': int.parse(customerId),
        'principal_impression_points': totalPoints,
        'affiliate_impression_points': 0,
        'total_impression_points': totalPoints,
        'principal_click_points': 0,
        'affiliate_click_points': 0,
        'total_click_points': 0,
        'total_points': totalPoints,
        'principal_dollars': totalDollars,
        'affiliate_dollars': 0.0,
        'total_dollars': totalDollars,
        'seconds_watched': secondsWatched,
        'ads_watched': adsWatchedRaw is List ? adsWatchedRaw : const <String>[],
        'ads_clicked': const <String>[],
        'ads_liked': const <String>[],
        'affiliates_array': const <int>[],
        'billing_start': '',
        'billing_end': '',
      });

      AppLogger.navInfo(
        'Puntos del cliente obtenidos correctamente: ${customerPoints.totalPointsEarned}',
      );

      return Right(customerPoints);
    } catch (e) {
      AppLogger.navError('Error al obtener puntos del cliente: $e');
      return Left(ServerFailure('Error al obtener puntos del cliente: $e'));
    }
  }
}

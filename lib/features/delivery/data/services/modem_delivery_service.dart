import 'package:flutter/material.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../injection_container.dart' as di;
import '../../../auth/domain/entities/user.dart';
import '../../../home/domain/repositories/customer_bundle_repository.dart';

/// Servicio para verificar el estado de entrega del módem
class ModemDeliveryService {
  /// Verifica si el usuario tiene bundles (módem) asignados
  /// Si no tiene bundles, redirige a la pantalla de progreso de entrega
  /// Si tiene bundles, redirige a la pantalla principal
  Future<void> checkBundlesAndRedirect(BuildContext context, User user) async {
    try {
      // Verificar si el usuario tiene customerId
      if (user.customerId == null) {
        AppLogger.navError(
          'User ${user.id} has no customerId - redirecting to home page',
        );
        Navigator.of(context).pushReplacementNamed(AppRouter.home);
        return;
      }

      final customerId = user.customerId!;
      AppLogger.navInfo(
        'Checking customer bundles for customerId: $customerId',
      );

      // Obtener el repositorio de bundles
      final customerBundleRepository = di.getIt<CustomerBundleRepository>();

      // Consultar los bundles del cliente
      final bundlesResult = await customerBundleRepository.getCustomerBundle(
        customerId,
      );

      // Procesar el resultado usando fold de Either
      bundlesResult.fold(
        (failure) {
          // En caso de error, ir al flujo normal por seguridad
          AppLogger.navError(
            'Error checking customer bundles: ${failure.message}',
          );
          Navigator.of(context).pushReplacementNamed(AppRouter.home);
        },
        (bundles) {
          // Verificar si el cliente tiene bundles
          if (bundles.isEmpty) {
            AppLogger.navInfo(
              'No bundles found for customer - redirecting to modem delivery progress',
            );
            // No tiene módem, redirigir a la pantalla de progreso de entrega
            Navigator.of(
              context,
            ).pushReplacementNamed(AppRouter.modemDeliveryProgress);
          } else {
            AppLogger.navInfo(
              'Customer has bundles - redirecting to home page',
            );
            // Tiene módem, continuar al flujo normal
            Navigator.of(context).pushReplacementNamed(AppRouter.home);
          }
        },
      );
    } catch (e) {
      // En caso de error, ir al flujo normal por seguridad
      if (!context.mounted) return;
      AppLogger.navError('Exception checking customer bundles: $e');
      Navigator.of(context).pushReplacementNamed(AppRouter.home);
    }
  }
}

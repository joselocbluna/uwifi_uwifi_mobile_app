import '../entities/user.dart';
import '../entities/user_role.dart';

/// Servicio para verificar permisos y restricciones basadas en el rol del usuario
class UserPermissionsService {
  /// Verifica si el usuario tiene acceso a una funcionalidad específica
  static bool hasAccessTo(User? user, String feature) {
    if (user == null || user.role == null) return false;

    final role = user.role!;

    // Definir restricciones por feature
    switch (feature) {
      // Features disponibles solo para usuarios residenciales
      case 'manage_subscription':
      case 'view_billing_history':
      case 'manage_payment_methods':
      case 'view_invoices':
      case 'manage_user_group':
        return role.isResidential;

      // Features disponibles para ambos tipos (residencial y afiliado)
      case 'view_videos':
      case 'earn_coins':
      case 'view_profile':
      case 'change_password':
      case 'view_support':
        return role.isAllowedInMobileApp;

      // Features restringidas solo para afiliados
      case 'affiliate_dashboard':
      case 'affiliate_earnings':
        return role.isAffiliate;

      default:
        // Por defecto, permitir acceso si el usuario está permitido en la app
        return role.isAllowedInMobileApp;
    }
  }

  /// Obtiene el mensaje de restricción apropiado para una feature
  static String getRestrictionMessage(String feature, UserRole? role) {
    if (role == null) {
      return 'Debes iniciar sesión para acceder a esta funcionalidad.';
    }

    if (role.isAffiliate) {
      switch (feature) {
        case 'manage_subscription':
        case 'view_billing_history':
        case 'manage_payment_methods':
        case 'view_invoices':
        case 'manage_user_group':
          return 'Esta funcionalidad no está disponible para usuarios afiliados.';
        default:
          return 'No tienes permisos para acceder a esta funcionalidad.';
      }
    }

    return 'No tienes permisos para acceder a esta funcionalidad.';
  }

  /// Lista de tabs/secciones disponibles según el rol
  static List<String> getAvailableTabs(User? user) {
    if (user == null || user.role == null) return [];

    final role = user.role!;

    if (role.isResidential) {
      return [
        'home',
        'videos',
        'profile',
        'support',
      ];
    } else if (role.isAffiliate) {
      return [
        'videos',
        'profile',
        'support',
      ];
    }

    return [];
  }

  /// Verifica si debe mostrar una sección específica en el perfil
  static bool shouldShowProfileSection(User? user, String section) {
    if (user == null || user.role == null) return false;

    final role = user.role!;

    switch (section) {
      case 'subscription':
      case 'billing':
      case 'payment_methods':
      case 'user_group':
        return role.isResidential;

      case 'affiliate_info':
      case 'affiliate_earnings':
        return role.isAffiliate;

      case 'settings':
      case 'support':
      case 'about':
        return role.isAllowedInMobileApp;

      default:
        return true;
    }
  }

  /// Verifica si el usuario puede realizar una acción específica
  static bool canPerformAction(User? user, String action) {
    if (user == null || user.role == null) return false;

    final role = user.role!;

    switch (action) {
      case 'add_payment_method':
      case 'remove_payment_method':
      case 'change_subscription':
      case 'cancel_subscription':
      case 'add_user_to_group':
      case 'remove_user_from_group':
        return role.isResidential;

      case 'watch_videos':
      case 'earn_coins':
      case 'redeem_coins':
        return role.isAllowedInMobileApp;

      case 'view_affiliate_stats':
      case 'withdraw_earnings':
        return role.isAffiliate;

      default:
        return false;
    }
  }
}

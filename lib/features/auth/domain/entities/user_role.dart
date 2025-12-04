/// Enum que representa los roles/categorías de usuario en la aplicación
/// Basado en la tabla customer_category
enum UserRole {
  /// Cliente empresarial (customer_category_id = 1)
  /// NO PERMITIDO en la app móvil
  enterpriseClient(1, 'Enterprise Client'),

  /// Cliente de sucursal empresarial (customer_category_id = 2)
  /// NO PERMITIDO en la app móvil
  enterpriseBranchClient(2, 'Enterprise Branch Client'),

  /// Cliente residencial (customer_category_id = 3)
  /// PERMITIDO - Acceso completo a todas las funcionalidades
  residentialCustomer(3, 'Residential Customer'),

  /// Cliente afiliado (customer_category_id = 4)
  /// PERMITIDO - Acceso restringido a ciertas funcionalidades
  affiliateCustomer(4, 'Affiliate Customer');

  const UserRole(this.id, this.displayName);

  final int id;
  final String displayName;

  /// Retorna el UserRole correspondiente al customer_category_id
  /// Si no se encuentra, retorna null
  static UserRole? fromId(int? id) {
    if (id == null) return null;
    
    try {
      return UserRole.values.firstWhere((role) => role.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Verifica si este rol tiene permitido acceder a la aplicación móvil
  bool get isAllowedInMobileApp {
    return this == UserRole.residentialCustomer || 
           this == UserRole.affiliateCustomer;
  }

  /// Verifica si este rol es de tipo afiliado
  bool get isAffiliate {
    return this == UserRole.affiliateCustomer;
  }

  /// Verifica si este rol es de tipo residencial
  bool get isResidential {
    return this == UserRole.residentialCustomer;
  }

  /// Verifica si este rol es de tipo empresarial
  bool get isEnterprise {
    return this == UserRole.enterpriseClient || 
           this == UserRole.enterpriseBranchClient;
  }

  /// Obtiene el mensaje de error apropiado cuando el acceso es denegado
  String get accessDeniedMessage {
    switch (this) {
      case UserRole.enterpriseClient:
      case UserRole.enterpriseBranchClient:
        return 'Los usuarios empresariales no tienen acceso a la aplicación móvil. Por favor, contacte a soporte.';
      default:
        return 'No tienes permisos para acceder a esta aplicación.';
    }
  }
}

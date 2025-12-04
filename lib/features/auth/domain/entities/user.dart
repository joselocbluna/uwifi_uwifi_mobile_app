import 'package:equatable/equatable.dart';
import 'user_role.dart';

class User extends Equatable {
  final String id; // auth_id (UUID)
  final String email;
  final String? name;
  final String? profileImageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int? customerId; // customer_id (bigint)
  final int? customerAfiliateId; // customer_afiliate_id (bigint)
  final String? sharedLinkId; // shared_link_id (text)
  final int? customerCategoryId; // customer_category_fk (bigint)

  const User({
    required this.id,
    required this.email,
    required this.createdAt,
    required this.updatedAt,
    this.name,
    this.profileImageUrl,
    this.customerId,
    this.customerAfiliateId,
    this.sharedLinkId,
    this.customerCategoryId,
  });

  /// Obtiene el rol del usuario basado en customer_category_id
  UserRole? get role => UserRole.fromId(customerCategoryId);

  /// Verifica si el usuario tiene permitido acceder a la app móvil
  bool get isAllowedInMobileApp => role?.isAllowedInMobileApp ?? false;

  /// Verifica si el usuario es de tipo afiliado
  bool get isAffiliate => role?.isAffiliate ?? false;

  /// Verifica si el usuario es de tipo residencial
  bool get isResidential => role?.isResidential ?? false;

  /// Verifica si el usuario es de tipo empresarial
  bool get isEnterprise => role?.isEnterprise ?? false;

  @override
  List<Object?> get props => [
    id,
    email,
    name,
    profileImageUrl,
    createdAt,
    updatedAt,
    customerId,
    customerAfiliateId,
    sharedLinkId,
    customerCategoryId,
  ];
}

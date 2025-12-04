# Sistema de Roles de Usuario - Guía de Uso

## 📋 Descripción General

El sistema de roles permite diferenciar entre tipos de usuarios y aplicar restricciones de acceso basadas en `customer_category_fk`.

## 🎭 Roles Disponibles

| ID | Nombre | Acceso Móvil | Descripción |
|----|--------|--------------|-------------|
| 1 | Enterprise Client | ❌ NO | Cliente empresarial - Bloqueado |
| 2 | Enterprise Branch Client | ❌ NO | Cliente sucursal empresarial - Bloqueado |
| 3 | Residential Customer | ✅ SÍ | Cliente residencial - Acceso completo |
| 4 | Affiliate Customer | ✅ SÍ | Cliente afiliado - Acceso restringido |

## 🔐 Validación en Login

El sistema valida automáticamente el rol durante el login:

```dart
// En AuthRemoteDataSource.login()
// Solo permite customer_category_fk = 3 (Residential) o 4 (Affiliate)
// Si el usuario tiene otro rol, se cierra la sesión y se lanza una excepción
```

## 💡 Cómo Usar en la UI

### 1. Verificar el rol del usuario

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uwifiapp/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:uwifiapp/features/auth/presentation/bloc/auth_state.dart';

// En cualquier widget
final authState = context.watch<AuthBloc>().state;

if (authState is AuthAuthenticated) {
  final user = authState.user;
  
  // Verificar si es afiliado
  if (user.isAffiliate) {
    // Mostrar UI para afiliados
  }
  
  // Verificar si es residencial
  if (user.isResidential) {
    // Mostrar UI para residenciales
  }
  
  // Obtener el rol completo
  final role = user.role; // UserRole?
  if (role != null) {
    print('Rol: ${role.displayName}');
  }
}
```

### 2. Restringir acceso a features

```dart
import 'package:uwifiapp/features/auth/domain/services/user_permissions_service.dart';

// Verificar si el usuario tiene acceso a una feature
final hasAccess = UserPermissionsService.hasAccessTo(user, 'manage_subscription');

if (hasAccess) {
  // Mostrar la funcionalidad
  return SubscriptionManagementWidget();
} else {
  // Mostrar mensaje de restricción
  final message = UserPermissionsService.getRestrictionMessage(
    'manage_subscription',
    user.role,
  );
  return Text(message);
}
```

### 3. Mostrar/ocultar secciones del perfil

```dart
// Verificar si debe mostrar una sección
final shouldShow = UserPermissionsService.shouldShowProfileSection(
  user,
  'subscription',
);

if (shouldShow) {
  return ListTile(
    title: Text('Subscription'),
    onTap: () => Navigator.push(...),
  );
}
```

### 4. Verificar permisos para acciones

```dart
// Verificar si puede realizar una acción
final canAdd = UserPermissionsService.canPerformAction(
  user,
  'add_payment_method',
);

ElevatedButton(
  onPressed: canAdd ? _addPaymentMethod : null,
  child: Text('Add Payment Method'),
)
```

## 📱 Features por Rol

### Residential Customer (ID: 3) - Acceso Completo
- ✅ Ver y gestionar suscripción
- ✅ Ver historial de facturación
- ✅ Gestionar métodos de pago
- ✅ Ver facturas (PDFs)
- ✅ Gestionar grupo de usuarios
- ✅ Ver videos y ganar monedas
- ✅ Soporte y configuración

### Affiliate Customer (ID: 4) - Acceso Restringido
- ❌ NO puede gestionar suscripción
- ❌ NO puede ver historial de facturación
- ❌ NO puede gestionar métodos de pago
- ❌ NO puede ver facturas
- ❌ NO puede gestionar grupo de usuarios
- ✅ Ver videos y ganar monedas
- ✅ Dashboard de afiliado
- ✅ Ver ganancias de afiliado
- ✅ Soporte y configuración

## 🛡️ Ejemplo Completo: Página de Suscripción

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uwifiapp/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:uwifiapp/features/auth/presentation/bloc/auth_state.dart';
import 'package:uwifiapp/features/auth/domain/services/user_permissions_service.dart';

class SubscriptionPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is! AuthAuthenticated) {
          return Center(child: Text('Please login'));
        }

        final user = state.user;

        // Verificar acceso
        if (!UserPermissionsService.hasAccessTo(user, 'manage_subscription')) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  UserPermissionsService.getRestrictionMessage(
                    'manage_subscription',
                    user.role,
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
              ],
            ),
          );
        }

        // Usuario tiene acceso - mostrar contenido
        return Scaffold(
          appBar: AppBar(title: Text('Subscription')),
          body: Column(
            children: [
              // Contenido de suscripción
              Text('Manage your subscription here'),
              // ...
            ],
          ),
        );
      },
    );
  }
}
```

## 🔄 Actualizar Restricciones

Para agregar o modificar restricciones, edita:
- `lib/features/auth/domain/services/user_permissions_service.dart`

## 🧪 Testing

```dart
// Crear usuario de prueba
final residentialUser = User(
  id: 'test-id',
  email: 'test@example.com',
  createdAt: DateTime.now(),
  updatedAt: DateTime.now(),
  customerCategoryId: 3, // Residential
);

final affiliateUser = User(
  id: 'test-id',
  email: 'test@example.com',
  createdAt: DateTime.now(),
  updatedAt: DateTime.now(),
  customerCategoryId: 4, // Affiliate
);

// Verificar permisos
assert(residentialUser.isResidential == true);
assert(affiliateUser.isAffiliate == true);
assert(UserPermissionsService.hasAccessTo(residentialUser, 'manage_subscription') == true);
assert(UserPermissionsService.hasAccessTo(affiliateUser, 'manage_subscription') == false);
```

## 📝 Notas Importantes

1. **Validación automática**: El sistema valida el rol durante el login y rechaza usuarios empresariales
2. **Sesión cerrada**: Si un usuario no permitido intenta hacer login, su sesión se cierra automáticamente
3. **Mensaje claro**: Se muestra un mensaje específico indicando por qué no puede acceder
4. **Extensible**: Fácil agregar nuevos roles o modificar permisos en `UserPermissionsService`
5. **Type-safe**: Usa enums para evitar errores de tipeo en nombres de roles

## 🚀 Próximos Pasos

Después de implementar este sistema, deberás:

1. Actualizar las páginas existentes para verificar permisos
2. Ocultar/mostrar elementos de UI según el rol
3. Agregar mensajes informativos para usuarios afiliados
4. Considerar crear un widget reutilizable `RoleRestrictedWidget`

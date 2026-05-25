# Prompt para Codex — Migración API v2 → v3

> **Instrucción**: Copia este prompt completo y pégalo en Codex como contexto inicial de la tarea.

---

## Contexto del Proyecto

Estás trabajando en **UWifi Mobile App**, una aplicación Flutter que permite a clientes gestionar sus servicios de internet, monitorear gateways, administrar suscripciones y pagos.

### Stack Técnico
- **Framework**: Flutter 3.8.0+ / Dart
- **Backend**: Supabase (PostgreSQL + Realtime + Auth)
- **Estado**: BLoC Pattern (`flutter_bloc`)
- **DI**: GetIt (`injection_container.dart`)
- **Arquitectura**: Clean Architecture (Data → Domain → Presentation)
- **HTTP**: `http` package + `dio` (chatbot)

### Documentación disponible en el repo

Lee estos archivos **antes** de hacer cualquier cambio:

1. `docs/technical/README.md` — Arquitectura general, módulos, servicios, estructura de carpetas
2. `docs/technical/setup_guide.md` — Configuración del entorno de desarrollo
3. `docs/technical/multi_gateway_architecture.md` — Feature de múltiples gateways (ya implementada)
4. `docs/swagger_v3.yaml` — Especificación OpenAPI de la nueva API v3 (la fuente de verdad)
5. `docs/swagger_v2.yaml` — Especificación de la API v2 actual (referencia de cómo funciona hoy)
6. `docs/v3_migration_action_plan.md` — Plan de migración detallado con decisiones ya tomadas

### Rama de trabajo
- Trabaja en la rama **`v3`**
- La rama `dev` y `prod` tienen la versión v2 estable como fallback

---

## Tu Tarea

Ejecutar la migración de la app de API v2 a v3 siguiendo el plan en `docs/v3_migration_action_plan.md`. El plan tiene 5 fases. Ejecuta las fases 1, 2 y 3 en orden. Las fases 4 y 5 no se implementan aún.

---

## Fase 1: Migración de URL base

**Archivo principal**: `lib/core/constants/api_endpoints.dart`

### Qué hacer:
1. Agregar nueva constante `apiGatewayBaseUrlV3`:
   ```dart
   static const String apiGatewayBaseUrlV3 = '${AppConstants.baseUrl}/uapi/v3';
   ```
2. Migrar TODAS las constantes que apuntan a `apiGatewayBaseUrlV2` para que apunten a `apiGatewayBaseUrlV3`
3. El endpoint `reactivateExpiredCustomer` cambia de nombre:
   - **Antes**: `$apiGatewayBaseUrlV2/payments/reactivate-expired`
   - **Después**: `$apiGatewayBaseUrlV3/payments/reactivate`
4. Agregar los siguientes endpoints nuevos:
   ```dart
   // Invoices v3
   static const String getInvoices = '$apiGatewayBaseUrlV3/invoices';
   // Gateways v3
   static const String getGatewaysByAccount = '$apiGatewayBaseUrlV3/gateways/by-account';
   ```
5. NO eliminar `apiGatewayBaseUrlV2` todavía — dejarlo comentado como referencia

---

## Fase 2: Verificar compatibilidad de responses

v3 simplifica varios responses a `GenericSuccessResponse`:
```json
{ "success": true, "message": "Operation completed", "data": {} }
```

### Archivos a revisar:

**`lib/features/home/data/datasources/billing_remote_data_source_impl.dart`**:
- Método `reactivateExpiredCustomer()` — actualmente solo verifica `response.statusCode != 200` y retorna `Right(true)`. **No parsea campos detallados**, así que es compatible. Solo actualizar si parsea campos como `amount_charged`, `new_status`, etc.
- Método `chargeExistingCard()` — misma verificación, solo checa status code. Compatible.

**`lib/features/profile/data/datasources/payment_remote_data_source_impl.dart`**:
- Método `registerNewCreditCard()` — verifica status code, parsea `message` en caso de error. El campo `message` sigue existiendo en `ErrorResponse` de v3. Compatible.

### Regla general:
- Si el data source solo verifica `statusCode == 200` → compatible, no requiere cambios
- Si parsea campos específicos del response body → actualizar `fromJson` al nuevo formato

---

## Fase 3: Adopción de nuevos endpoints (CONFIRMADO)

### 3.1 Migrar Invoices a endpoint REST v3

**Archivos**:
- `lib/features/home/data/datasources/invoice_remote_data_source.dart` (interfaz)
- `lib/features/home/data/datasources/invoice_remote_data_source_impl.dart` (implementación)
- `lib/features/home/data/models/invoice_model.dart`
- `lib/features/home/domain/entities/invoice.dart`

**Situación actual**: La app consulta facturas directamente de la tabla Supabase `invoice_media_file`:
```dart
final response = await supabaseClient
    .from('invoice_media_file')
    .select()
    .eq('customer_id', int.parse(customerId))
    .order('created_at', ascending: false);
```

**Qué hacer**:
1. Cambiar la implementación para usar `GET /invoices?customer_id={id}` vía HTTP en lugar del query directo a Supabase
2. El response de v3 es:
   ```json
   { "success": true, "count": 5, "invoices": [ { ... }, ... ] }
   ```
   Cada invoice en el array contiene `additionalProperties: true`, lo que significa que puede tener campos variables. **El response incluye el id de `invoice_media_file`** para que la app pueda seguir recuperando el PDF.
3. Actualizar `InvoiceModel.fromJson()` para mapear el nuevo formato
4. La implementación necesita usar `http.Client` en lugar de `SupabaseClient`. Actualizar el constructor y el `injection_container.dart` si es necesario.

**Referencia en swagger**: `GET /invoices` en `docs/swagger_v3.yaml` (buscar tag `Invoices`)

---

### 3.2 Reemplazar RPC `customer_bundle` con endpoint v3

**Archivos**:
- `lib/features/home/data/datasources/customer_bundle_remote_data_source.dart` (interfaz)
- `lib/features/home/data/datasources/customer_bundle_remote_data_source_impl.dart` (implementación)
- `lib/features/home/data/models/customer_bundle_model.dart`
- `lib/features/home/domain/entities/customer_bundle.dart`

**Situación actual**: Usa RPC de Supabase:
```dart
final response = await supabaseClient.rpc(
  'customer_bundle',
  params: {'customer_id': customerId},
);
```

**Qué hacer**:
1. Reemplazar el RPC con `GET /gateways/by-account/{billing_account_id}` vía HTTP
2. El `billing_account_id` se obtiene previamente desde `get_customer_details` (verificar que ese RPC ya lo retorna)
3. Actualizar `CustomerBundleModel.fromJson()` para mapear el response de `gateway_subscription`
4. **IMPORTANTE**: Verificar que el `serial_number` del gateway siga disponible en el nuevo response — es necesario para las llamadas a Zequence (n8n webhooks)
5. Si el modelo de datos cambia significativamente, actualizar también `CustomerBundle` (entity) y los widgets que lo consumen (`gateway_selector.dart`, `connection_bloc.dart`)

**Referencia en swagger**: `GET /gateways/by-account/{billing_account_id}` en `docs/swagger_v3.yaml` (buscar tag `Gateways`)

---

### 3.3–3.5 Migrar Wallet de puntos a USD

**Archivos**:
- `lib/features/profile/data/datasources/wallet_remote_data_source.dart`
- `lib/features/profile/data/datasources/wallet_remote_data_source_impl.dart`
- `lib/features/profile/data/repositories/wallet_repository_impl.dart`
- `lib/features/profile/presentation/bloc/wallet_bloc.dart`
- `lib/features/profile/presentation/bloc/wallet_state.dart`
- `lib/features/profile/presentation/bloc/wallet_event.dart`
- `lib/features/profile/presentation/widgets/mywallet/wallet_page.dart`
- `lib/features/videos/presentation/widgets/coins/points_info_bottom_sheet.dart`

**Situación actual**: El sistema usa "Free-U Points" con tiers de conversión:
```
>= 55,000 pts → $55 | >= 40,000 pts → $40 | >= 30,000 pts → $30
>= 20,000 pts → $20 | >= 10,000 pts → $10 | < 10,000 pts → $0
```

**Qué hacer**:
1. Las RPCs de Supabase de wallet **ya fueron actualizadas** al nuevo modelo USD
2. Actualizar modelos para manejar montos en USD (`double`) en lugar de puntos (`int`)
3. Actualizar la UI:
   - Mostrar `$10.00` en lugar de `10,000 pts`
   - Cambiar labels: "Free-U Points" → "Wallet Balance" o "Crédito disponible"
   - Adaptar `points_info_bottom_sheet.dart` — eliminar tabla de tiers, mostrar lógica de USD
4. Actualizar Bloc/State para reflejar el nuevo modelo
5. Si existe endpoint `POST /invoices/{invoice_id}/apply-wallet` con `allocation_amount`, evaluar si integrarlo

**Referencia en swagger**: `POST /invoices/{invoice_id}/apply-wallet` en `docs/swagger_v3.yaml` (buscar `ApplyWalletRequest`)

---

## Reglas Importantes

1. **NO modifiques** archivos fuera del alcance del plan — no toques auth, support, chatbot, videos, notificaciones
2. **NO elimines** comentarios ni documentación existente a menos que sea necesario
3. **Sigue la arquitectura Clean Architecture** existente: si creas un nuevo data source, crea también la interfaz abstracta correspondiente
4. **Mantén la inyección de dependencias** actualizada en `lib/injection_container.dart`
5. **No hardcodees URLs** — usa siempre las constantes de `ApiEndpoints`
6. **El entorno actual es desarrollo** — las URLs base están en `lib/core/constants/app_constants.dart` (dev) con las de producción comentadas arriba
7. **Haz commits descriptivos** en la rama `v3` con prefijo `feat:` o `refactor:`
8. Si no estás seguro de un campo del response, consulta `docs/swagger_v3.yaml` — es la fuente de verdad

---

## Orden de ejecución sugerido

```
1. Lee docs/technical/README.md (entender arquitectura)
2. Lee docs/v3_migration_action_plan.md (entender alcance)
3. Lee docs/swagger_v3.yaml (entender API)
4. Ejecuta Fase 1 (api_endpoints.dart)
5. Ejecuta Fase 2 (verificar responses)
6. Ejecuta Fase 3.1 (invoices)
7. Ejecuta Fase 3.2 (gateways)
8. Ejecuta Fase 3.3-3.5 (wallet)
9. Verifica que no haya errores de compilación: flutter analyze
10. Commit y push a rama v3
```

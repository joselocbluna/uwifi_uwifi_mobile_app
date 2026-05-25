# UWiFi Mobile: Supabase -> Postgres-Go / Swagger v3 Gap Matrix

Fecha: 2026-05-22

## Propósito

Este documento sirve para alinear Mobile + Backend durante la migración fuera de Supabase/n8n.

La idea es responder, para cada dependencia histórica de la app:

1. Qué consumía antes en Supabase.
2. Si ya existe un reemplazo directo en la nueva base PostgreSQL.
3. Si ya existe un endpoint equivalente en `docs/swagger_version3.yaml`.
4. Si todavía falta crear algo en PostgreSQL o en el servidor de Go.

## Regla práctica acordada

- Si el caso de uso es una lectura/proyección simple: preferir **vista SQL**.
- Si el caso de uso encapsula reglas de negocio, side effects o agregados complejos: preferir **endpoint en Go**.
- Si ya existe en PostgreSQL y `Postgres-Go` lo expone:
  - vistas/tablas: `GET /tables` y `GET /:table`
  - funciones: `POST /rpc/:function`

Fuente de verdad usada para este documento:

- [Postgres-Go-README.md](/Users/uzzie/Documents/Trabajo/UWIFI/uwifi_uwifi_mobile_app/docs/Postgres-Go-README.md)
- [swagger_version3.yaml](/Users/uzzie/Documents/Trabajo/UWIFI/uwifi_uwifi_mobile_app/docs/swagger_version3.yaml)
- Inspección directa de la base nueva `uwifi_db`
- Código actual de mobile en `lib/`

## Resumen corto

### Vistas ya presentes en la nueva base

- `public.customer_router_view`
- `public.customer_traffic_information_view`
- `public.invoice_media_file`
- `public.view_customer_current_point`
- `public.wallet_allocation`

### Funciones ya presentes en la nueva base

- `public.get_customer_active_services`
- `public.get_customer_balance`
- `public.get_customer_billing`
- `public.get_customer_billing_period`
- `public.get_traffic_information`
- `public.apply_wallet_to_gateway_invoice`

### Funciones históricas que no aparecen en la nueva base

- `customer_bundle`
- `get_customer_details`
- `customer_current_point`
- `get_afiliate_customers`
- `get_customer_tickets`
- `search_videos`
- `get_random_videos_by_genre`
- `update_automatic_charge`
- `get_current_billing_period` como nombre legado
- `customer_orders` como RPC legado

## Matriz exacta

| Módulo / uso móvil | RPC / vista antigua de Supabase | Reemplazo actual en PostgreSQL | Reemplazo actual en Swagger v3 | Estado actual | Recomendación |
| --- | --- | --- | --- | --- | --- |
| Auth login | `supabase.auth.signInWithPassword` | `public.users` + `POST /auth/login` de Postgres-Go | No aplica en swagger v3 | Resuelto | Mantener en Postgres-Go |
| Auth refresh/logout | Supabase Auth session | `public.refresh_tokens` + `POST /auth/refresh` / `POST /auth/logout` | No aplica en swagger v3 | Resuelto | Mantener en Postgres-Go |
| Reset password customer | Workflow `uwifi_customer_reset_password` vía n8n | No es una vista/función SQL; hoy no existe reemplazo nativo en PG | Sí existe `POST /webhooks/uwifi_customer_reset_password` en swagger v3 como compatibilidad | Parcial / dependiente de webhook | Crear endpoint real en Go para reset/change password y retirar dependencia a n8n |
| Customer details | RPC `get_customer_details` | No existe la función; hoy mobile reconstruye desde `customer`, `billing_account`, `address`, `customer_service`, `service` | No encontré endpoint dedicado en swagger v3 | Faltante como contrato formal | Crear vista agregada o endpoint Go `GET /customers/{id}/details` |
| Customer bundle / gateway summary | RPC `customer_bundle` | No existe la función; hoy mobile reconstruye desde `billing_account`, `gateway_subscription`, `customer_router_view` | Sí existe `GET /gateways/by-account/{billing_account_id}` | Parcial | Preferir consolidar este caso en Go si falta shape exacto para mobile |
| Customer active services | RPC `get_customer_active_services` | Sí existe `public.get_customer_active_services` | No hace falta en swagger si se usará `Postgres-Go /rpc` | Resuelto | Mantener como RPC SQL expuesta por Postgres-Go |
| Customer balance | RPC `get_customer_balance` | Sí existe `public.get_customer_balance` | No hace falta en swagger si se usará `Postgres-Go /rpc` | Resuelto | Mantener como RPC SQL expuesta por Postgres-Go |
| Billing period | RPC `get_current_billing_period` / flujo legado | Sí existe `public.get_customer_billing_period`, pero el nombre no coincide con el legado | No encontré endpoint dedicado en swagger v3 | Parcial | Decidir si mobile consume `get_customer_billing_period` directo o si Go lo envuelve con contrato estable |
| Update automatic charge | RPC `update_automatic_charge` | No existe la función; hoy mobile hace `PATCH billing_account.autopay_enabled` | No encontré endpoint específico en swagger v3 | Funciona sin RPC | Si desean reglas/validaciones, moverlo a endpoint Go; si no, el `PATCH` actual puede quedarse |
| Invoices list | Query/view `invoice_media_file` en Supabase | Sí existe vista `public.invoice_media_file` | Sí existe `GET /invoices` | Doble opción disponible | Preferir `GET /invoices` para contrato estable; dejar vista sólo como fallback o uso interno |
| Invoice PDF/media support | `invoice_media_file` | Sí existe `public.invoice_media_file` | `GET /invoices` debería incluir `invoice_media_file_id` según definición compartida | Parcial | Confirmar que v3 entregue siempre el identificador/media que la app necesita |
| Apply wallet to invoice | Lógica local / RPCs varias de wallet | Sí existe `public.apply_wallet_to_gateway_invoice` y `wallet_allocation` | Sí existe `POST /invoices/{invoice_id}/apply-wallet` | Parcial | Preferir endpoint v3 para flujo de negocio; dejar RPC SQL como soporte interno |
| Traffic info | RPC `get_traffic_information` | Sí existe `public.get_traffic_information`; además existe `customer_traffic_information_view` | No hace falta en swagger si se usará `Postgres-Go /rpc` | Resuelto | Mantener RPC SQL; usar vista como fallback de lectura |
| Payment methods list | Tabla `credit_card` en Supabase | Sí existe `public.credit_card` | Sí existe `GET /cards/customer/{customer_id}` | Doble opción disponible | Preferir swagger v3 para mantener contrato de pagos centralizado |
| Set default card | Escritura a tarjeta / RPCs antiguas | Tabla existe, pero la operación es de negocio | Sí existe `POST /cards/{card_id}/set-default` | Resuelto | Mantener en swagger v3 |
| Register new card | Flujo híbrido Supabase + HTTP | Tabla existe, pero la operación es de negocio | Sí existe `POST /cards/register` | Resuelto | Mantener en swagger v3 |
| Delete card | Escritura a `credit_card` | Tabla existe, pero la operación es de negocio | Sí existe endpoint de cards en v3 | Resuelto | Mantener en swagger v3 |
| Reactivate expired customer | n8n / flujos anteriores | No es candidato a vista | Sí existe `POST /payments/reactivate` y alias `POST /payments/reactivate-expired` | Resuelto | Mantener en swagger v3 |
| Wallet current summary | RPC `customer_current_point` | No existe esa función; sí existen `view_customer_current_point`, `wallet_allocation`, `transactions.customer_wallet` | Sí existe `POST /invoices/{invoice_id}/apply-wallet`; no vi endpoint de lectura de wallet completo | Parcial | Crear vista agregada o endpoint Go para saldo, histórico y estado actual en formato móvil |
| Wallet affiliated users | RPC `get_afiliate_customers` | No existe esa función; sí existe `customer_affiliated` | No encontré endpoint dedicado en swagger v3 | Faltante como contrato formal | Crear vista o endpoint Go para lista de afiliados con shape estable |
| Invite / referrals stats | Lecturas directas + sesión Supabase | Existen `customer_affiliated` y datos de customer | No vi endpoint formal en swagger v3 para stats de referidos móvil | Parcial | Crear vista agregada o endpoint Go si el shape actual de mobile se mantiene |
| Notifications list | Tabla + realtime Supabase | Existen `notification`, `notification_template`, `notification_type` | No vi endpoint de listado en swagger v3; sólo `process-pending` interno | Parcial | Mantener lectura directa temporal; a mediano plazo crear endpoints Go de listado/unread/mark-as-read |
| Notifications realtime | Supabase Realtime | No hay equivalente en PostgreSQL expuesto por Postgres-Go | No vi reemplazo en swagger v3 | Faltante | Definir si mobile se queda en pull-only o si backend ofrecerá canal alterno |
| Support tickets list | RPC `get_customer_tickets` | No existe la función; sí existe tabla `support_tickets` | No vi endpoint de listado específico en swagger v3 | Parcial | Crear vista o endpoint Go para listado filtrado por customer con shape estable |
| Support ticket create | Insert en tabla + n8n/storage | Sí existe tabla `support_tickets` | Existe compatibilidad por webhook para ticket/upload en endpoints heredados de la app | Parcial | Idealmente mover create/upload a Go con contrato documentado y retirar n8n |
| Support ticket upload files | Supabase Storage / n8n webhook | No es vista ni función SQL | Sigue endpoint heredado de upload | Faltante como solución final | Crear endpoint de upload formal en Go |
| Customer orders / modem delivery | RPC `customer_orders` o agregado similar | No vi esa función; hoy mobile reconstruye desde `order`, `order_type`, `order_status`, `order_action` | No encontré endpoint dedicado en swagger v3 | Parcial | Crear endpoint Go si el agregado crece o si se necesita contrato estable |
| Videos catalog | tablas/vistas `media_library.*` | Sí existen tablas en `media_library`; no todas las vistas antiguas están presentes | No vi endpoints v3 para catálogo de videos | Parcial | Mantener temporalmente con Postgres-Go; crear endpoints Go sólo si hace falta negocio extra |
| Video search | RPC `search_videos` | No existe en la nueva base | No encontré endpoint dedicado en swagger v3 | Faltante | Crear función SQL si sólo es búsqueda textual; crear endpoint Go si requiere ranking/reglas |
| Random videos by genre | RPC `get_random_videos_by_genre` | No existe en la nueva base | No encontré endpoint dedicado en swagger v3 | Faltante | Crear función SQL si el algoritmo es simple; endpoint Go si requiere reglas editoriales |
| Video likes | Tabla `transactions.customer_liked` | Sí existe `transactions.customer_liked` | No vi endpoint v3 formal | Resuelto a nivel DB | Puede seguir por Postgres-Go mientras no se requiera lógica adicional |
| Customer clicked | Tabla `transactions.customer_clicked` | Sí existe `transactions.customer_clicked` | No vi endpoint v3 formal | Resuelto a nivel DB | Puede seguir por Postgres-Go |
| Media visualization | Tabla `transactions.customer_media_visualization` | Sí existe `transactions.customer_media_visualization` | No vi endpoint v3 formal | Resuelto a nivel DB | Puede seguir por Postgres-Go |

## Qué ya puede consultar backend/mobile hoy por Postgres-Go

### Metadata

- `GET /tables`

Sirve para listar tablas y vistas ya expuestas en la base.

### Vistas

Ejemplos viables:

- `GET /customer_router_view`
- `GET /invoice_media_file?customer_id=848`
- `GET /view_customer_current_point?customer_id=848`

### Funciones SQL

Ejemplos viables:

- `POST /rpc/get_customer_active_services`
- `POST /rpc/get_customer_balance`
- `POST /rpc/get_customer_billing_period`
- `POST /rpc/get_traffic_information`

## Backlog sugerido para backend

### Alta prioridad

- `get_customer_details` equivalente formal
- `customer_bundle` equivalente formal o cerrar `GET /gateways/by-account/{billing_account_id}`
- lectura formal de wallet para mobile
- `get_customer_tickets` equivalente formal
- reset/change password sin n8n
- upload de archivos de soporte sin n8n

### Media prioridad

- búsqueda de videos
- random por género
- endpoints de notifications para listado/unread/update
- contrato formal de referrals/affiliates

### Baja prioridad

- encapsular likes/clicks/media_visualization en Go si se requieren validaciones o auditoría adicional

## Recomendación operativa

Antes de crear nada nuevo, conviene validar cada faltante con esta pregunta:

> ¿Esto es una simple proyección de lectura, o es lógica de negocio?

Usar esta regla:

- **Proyección simple** -> crear **vista SQL**
- **Regla de negocio / agregado / side effects** -> crear **endpoint Go**

## Conclusión

La nueva plataforma sí permite reutilizar vistas y funciones de la base, pero sólo si ya fueron recreadas en PostgreSQL.

`Postgres-Go` no reemplaza mágicamente las RPCs/vistas de Supabase; lo que hace es:

- exponer tablas y vistas existentes como REST
- exponer funciones SQL existentes como `/rpc/:function`

Por eso el trabajo que sigue es identificar, uno por uno, cuáles dependencias móviles:

1. ya existen en la base,
2. ya existen en swagger v3,
3. o todavía faltan por crear.

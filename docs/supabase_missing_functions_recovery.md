# Recover Missing Supabase Functions

Fecha: 2026-05-25

## Objetivo

Recuperar desde el proyecto viejo de Supabase las definiciones SQL de las funciones
que no aparecen en la nueva base PostgreSQL, para poder recrearlas en el nuevo
entorno y exponerlas luego por `Postgres-Go`.

## Estado actual

Se intentó conectar desde este workspace al Postgres viejo de Supabase usando las
credenciales documentadas en [README.md](/Users/uzzie/Documents/Trabajo/UWIFI/uwifi_uwifi_mobile_app/README.md), pero la conexion quedó colgada y no fue posible confirmar acceso operativo al catalogo SQL desde aquí.

Por eso, este documento deja:

1. La lista exacta de funciones a recuperar.
2. Los queries que tú o tu compañero pueden correr en el entorno viejo.
3. El formato recomendado para devolver y persistir esas definiciones.

## Funciones faltantes

- `customer_bundle`
- `get_customer_details`
- `customer_current_point`
- `get_afiliate_customers`
- `get_customer_tickets`
- `search_videos`
- `get_random_videos_by_genre`
- `update_automatic_charge`
- `get_current_billing_period`
- `customer_orders`

## Query recomendado para recuperar definiciones SQL

Ejecutar esto en el Postgres viejo de Supabase:

```sql
SELECT
  n.nspname AS schema_name,
  p.proname AS function_name,
  pg_get_functiondef(p.oid) AS function_sql
FROM pg_proc p
JOIN pg_namespace n
  ON n.oid = p.pronamespace
WHERE n.nspname IN ('public', 'transactions', 'media_library')
  AND p.proname IN (
    'customer_bundle',
    'get_customer_details',
    'customer_current_point',
    'get_afiliate_customers',
    'get_customer_tickets',
    'search_videos',
    'get_random_videos_by_genre',
    'update_automatic_charge',
    'get_current_billing_period',
    'customer_orders'
  )
ORDER BY n.nspname, p.proname;
```

## Query alternativo para una sola funcion

```sql
SELECT pg_get_functiondef(p.oid)
FROM pg_proc p
JOIN pg_namespace n
  ON n.oid = p.pronamespace
WHERE n.nspname = 'public'
  AND p.proname = 'get_customer_details';
```

## Verificar si alguna funcion está sobrecargada

Esto sirve para saber si existe más de una version con firmas diferentes:

```sql
SELECT
  n.nspname AS schema_name,
  p.proname AS function_name,
  pg_get_function_identity_arguments(p.oid) AS args
FROM pg_proc p
JOIN pg_namespace n
  ON n.oid = p.pronamespace
WHERE n.nspname IN ('public', 'transactions', 'media_library')
  AND p.proname IN (
    'customer_bundle',
    'get_customer_details',
    'customer_current_point',
    'get_afiliate_customers',
    'get_customer_tickets',
    'search_videos',
    'get_random_videos_by_genre',
    'update_automatic_charge',
    'get_current_billing_period',
    'customer_orders'
  )
ORDER BY n.nspname, p.proname;
```

## Recomendación para exportarlas

Lo ideal es guardar el resultado como archivos `.sql`, uno por funcion, por ejemplo:

- `customer_bundle.sql`
- `get_customer_details.sql`
- `customer_current_point.sql`
- `get_afiliate_customers.sql`
- `get_customer_tickets.sql`
- `search_videos.sql`
- `get_random_videos_by_genre.sql`
- `update_automatic_charge.sql`
- `get_current_billing_period.sql`
- `customer_orders.sql`

## Qué revisar antes de insertarlas en la nueva base

Antes de ejecutar el SQL en la nueva base, validar:

- referencias a esquemas Supabase que ya no existan
- dependencias a `auth.users`
- dependencias a `storage`
- uso de RLS o helpers propios de Supabase
- nombres de columnas/tablas que hayan cambiado
- funciones auxiliares llamadas internamente
- `SECURITY DEFINER`
- `search_path`
- tipos de retorno

## Siguiente paso recomendado

Una vez que recuperen las definiciones:

1. Pegarlas o guardarlas en un folder de migraciones SQL.
2. Revisarlas una por una contra la nueva base.
3. Ejecutarlas en PostgreSQL nuevo.
4. Validarlas por `Postgres-Go` usando:
   - `GET /tables` para vistas
   - `POST /rpc/:function` para funciones
5. Ajustar mobile sólo si cambia el shape del contrato.

## Si quieres que yo continúe

En cuanto me compartas cualquiera de estas opciones:

- el output SQL de `pg_get_functiondef(...)`
- un dump `.sql`
- acceso operativo al Supabase viejo

yo te ayudo a:

1. limpiar/adaptar cada funcion,
2. convertirlas en scripts listos para la nueva base,
3. y generar el paquete final de migración.

### Resultado de consultas

## Query recomendado para recuperar definiciones SQL

[
{
"schema_name": "media_library",
"function_name": "search_videos",
"function_sql": "CREATE OR REPLACE FUNCTION media_library.search_videos(search_term text)\n RETURNS SETOF media_library.vw_media_files_with_posters\n LANGUAGE plpgsql\n SECURITY DEFINER\nAS $function$\nBEGIN\n RETURN QUERY\n SELECT _\n FROM media_library.vw_media_files_with_posters\n WHERE \n -- Búsqueda en título\n media_title ILIKE '%' || search_term || '%'\n -- Búsqueda en descripción\n OR file_description ILIKE '%' || search_term || '%'\n -- Búsqueda en categoría\n OR category_name ILIKE '%' || search_term || '%'\n -- Búsqueda en partner dentro de metadata_json\n OR (metadata_json->>'partner' IS NOT NULL AND metadata_json->>'partner' ILIKE '%' || search_term || '%')\n ORDER BY \n -- Prioridad a coincidencias en título\n CASE WHEN media_title ILIKE '%' || search_term || '%' THEN 0\n WHEN category_name ILIKE '%' || search_term || '%' THEN 1\n WHEN file_description ILIKE '%' || search_term || '%' THEN 2\n ELSE 3\n END,\n -- Luego por prioridad del video\n CASE \n WHEN priority = 'high' THEN 0\n WHEN priority = 'medium' THEN 1\n ELSE 2\n END,\n -- Finalmente por fecha de creación (más recientes primero)\n media_created_at DESC;\nEND;\n$function$\n"
},
{
"schema_name": "public",
"function_name": "customer_bundle",
"function_sql": "CREATE OR REPLACE FUNCTION public.customer_bundle(customer_id bigint)\n RETURNS TABLE(inventory_product_id bigint, product_created date, product_status_id bigint, product_status text, product_id bigint, product_name text, product_description text, product_price double precision, provider_id bigint, provider_name text, product_type_id bigint, product_type text, product_type_description text, orders jsonb, gateway jsonb, sim jsonb)\n LANGUAGE sql\nAS $function$/_ --v1\nSELECT\n inventory_product.inventory_product_id,\n inventory_product.created_at::date,\n --\n inventory_product.inventory_product_status_fk,\n inventory_product_status.status,\n --\n inventory_product.product_fk as product_id,\n product.name as product_name,\n product.description as product_description,\n product.price as product_price,\n --\n product.provider_fk as provider_id,\n provider.name as provider_name,\n --\n product.product_type_fk as product_type_id,\n product_type.type as product_type,\n product_type.description as product_type_description,\n --\n CASE\n WHEN order_product.inventory_product_fk IS NULL THEN '[]'\n ELSE jsonb_agg(\n DISTINCT jsonb_build_object(\n 'order_id',\n public.order.order_id,\n 'order_created_at',\n public.order.created_at,\n 'order_finished_at',\n public.order.finished_at,\n --\n 'order_type_id',\n public.order.order_type_fk,\n 'order_type_description',\n order_type.description,\n --\n 'customer_id',\n public.order.customer_fk,\n 'customer_first_name',\n customer.first_name,\n 'customer_last_name',\n customer.last_name,\n 'customer_email',\n customer.email,\n 'customer_mobile_phone',\n customer.mobile_phone,\n 'customer_status',\n customer.status,\n 'customer_physical_address',\n concat(address.address_1 || ', ' || address.city || ', ' || address.zipcode || ', ' || address.country)\n )\n )\n END as orders,\n jsonb_build_object(\n 'inventory_product_fk',\n router_detail.inventory_product_fk,\n 'router_detail_id',\n router_detail.router_detail_id,\n 'created_at',\n router_detail.created_at,\n 'created_by',\n router_detail.created_by,\n 'network_configuration',\n router_detail.network_configuration,\n 'serie_no',\n router_detail.serie_no,\n 'mac',\n router_detail.mac,\n 'imei',\n router_detail.imei,\n 'model',\n router_detail.model,\n 'software_version',\n router_detail.software_version,\n 'ip',\n router_detail.ip\n ) gateway,\n CASE\n WHEN MAX(sim_detail.sim_detail_id) IS NULL THEN '[]'\n ELSE\n jsonb_agg(\n DISTINCT jsonb_build_object(\n 'inventory_product_id',\n sim_detail.inventory_product_fk,\n 'created_at',\n sim_detail.created_at,\n 'sim_detail_id',\n sim_detail.sim_detail_id,\n 'created_at',\n sim_detail.created_at,\n 'created_by',\n sim_detail.created_by,\n 'data_plan',\n sim_detail.data_plan,\n 'activatiom_date',\n sim_detail.activation_date,\n 'imei',\n sim_detail.imei,\n 'pin',\n sim_detail.pin,\n 'product_id',\n sim_join.product_id,\n 'product_name',\n sim_join.product_name,\n 'description',\n sim_join.description,\n 'provider_id',\n sim_join.provider_id,\n 'provider',\n sim_join.provider_name,\n 'type_id',\n sim_join.product_type_id,\n 'type',\n sim_join.type,\n 'sap_id',\n sim_detail.sap_id,\n 'port',\n router_sim_connection.port\n )\n )\n END as sim\nFROM inventory_product\n JOIN inventory_product_status ON inventory_product_status.inventory_product_status_id = inventory_product.inventory_product_status_fk\n JOIN product ON product.product_id = inventory_product.product_fk\n JOIN provider ON provider.provider_id = product.provider_fk\n JOIN product_type ON product_type.product_type_id = product.product_type_fk\n LEFT JOIN order_product ON order_product.inventory_product_fk = inventory_product.inventory_product_id\n LEFT JOIN public.order ON public.order.order_id = order_product.order_fk\n LEFT JOIN order_type ON order_type.order_type_id = public.order.order_type_fk\n LEFT JOIN customer ON customer.customer_id = public.order.customer_fk\n LEFT JOIN address on address.customer_fk = customer.customer_id\n JOIN router_detail on router_detail.inventory_product_fk = inventory_product.inventory_product_id\n JOIN router_sim_connection on router_sim_connection.router_detail_fk = router_detail.router_detail_id\n LEFT JOIN sim_detail on sim_detail.sim_detail_id = router_sim_connection.sim_detail_fk\n LEFT JOIN (\n SELECT\n sim_detail.sim_detail_id,\n product.product_id,\n product.name as product_name,\n product.description,\n provider.provider_id,\n provider.name as provider_name,\n product_type.product_type_id,\n product_type.type\n FROM sim_detail\n JOIN inventory_product on inventory_product.inventory_product_id = sim_detail.inventory_product_fk\n JOIN product on product.product_id = inventory_product.product_fk\n JOIN provider on provider.provider_id = product.provider_fk\n JOIN product_type on product_type.product_type_id = product.product_type_fk\n ) as sim_join on sim_join.sim_detail_id = sim_detail.sim_detail_id\nWHERE\n (\n order_product.order_fk = (\n SELECT MAX(public.order.order_id)\n FROM public.order\n WHERE public.order.customer_fk = $1\n      )\n  )\n  and (\n      address.type = 'Physical'\n  )\nGROUP BY\n  router_detail.router_detail_id,\n  inventory_product.inventory_product_id,\n  inventory_product_status.status,\n  product.name,\n  product.description,\n  product.price,\n  product.provider_fk,\n  provider.name,\n  product.product_type_fk,\n  product_type.type,\n  product_type.description,\n  order_product.inventory_product_fk\nORDER BY\n  inventory_product.inventory_product_id desc\n   */\n\n   SELECT\n  inventory_product.inventory_product_id,\n  inventory_product.created_at::date,\n  --\n  inventory_product.inventory_product_status_fk,\n  inventory_product_status.status,\n  --\n  inventory_product.product_fk as product_id,\n  product.name as product_name,\n  product.description as product_description,\n  product.price as product_price,\n  --\n  product.provider_fk as provider_id,\n  provider.name as provider_name,\n  --\n  product.product_type_fk as product_type_id,\n  product_type.type as product_type,\n  product_type.description as product_type_description,\n  --\n  CASE\n    WHEN order_product.inventory_product_fk IS NULL THEN '[]'\n    ELSE jsonb_agg(\n      DISTINCT jsonb_build_object(\n        'order_id',\n        public.order.order_id,\n        'order_created_at',\n        public.order.created_at,\n        'order_finished_at',\n        public.order.finished_at,\n        --\n        'order_type_id',\n        public.order.order_type_fk,\n        'order_type_description',\n        order_type.description,\n        --\n        'customer_id',\n        public.order.customer_fk,\n        'customer_first_name',\n        customer.first_name,\n        'customer_last_name',\n        customer.last_name,\n        'customer_email',\n        customer.email,\n        'customer_mobile_phone',\n        customer.mobile_phone,\n        'customer_status',\n        customer.status,\n        'customer_physical_address',\n        concat(address.address_1 || ', ' || address.city || ', ' || address.zipcode || ', ' || address.country)\n      )\n    )\n  END as orders,\n  jsonb_build_object(\n    'inventory_product_fk',\n    router_detail.inventory_product_fk,\n    'router_detail_id',\n    router_detail.router_detail_id,\n    'created_at',\n    router_detail.created_at,\n    'created_by',\n    router_detail.created_by,\n    'network_configuration',\n    router_detail.network_configuration,\n    'serie_no',\n    router_detail.serie_no,\n    'mac',\n    router_detail.mac,\n    'imei',\n    router_detail.imei,\n    'model',\n    router_detail.model,\n    'software_version',\n    router_detail.software_version,\n    'ip',\n    router_detail.ip\n  ) gateway,\n  CASE\n    WHEN MAX(sim_detail.sim_detail_id) IS NULL THEN '[]'\n    ELSE\n      jsonb_agg(\n        DISTINCT jsonb_build_object(\n          'inventory_product_id',\n          sim_detail.inventory_product_fk,\n          'created_at',\n          sim_detail.created_at,\n          'sim_detail_id',\n          sim_detail.sim_detail_id,\n          'created_at',\n          sim_detail.created_at,\n          'created_by',\n          sim_detail.created_by,\n          'data_plan',\n          sim_detail.data_plan,\n          'activatiom_date',\n          sim_detail.activation_date,\n          'imei',\n          sim_detail.imei,\n          'pin',\n          sim_detail.pin,\n          'product_id',\n          sim_join.product_id,\n          'product_name',\n          sim_join.product_name,\n          'description',\n          sim_join.description,\n          'provider_id',\n          sim_join.provider_id,\n          'provider',\n          sim_join.provider_name,\n          'type_id',\n          sim_join.product_type_id,\n          'type',\n          sim_join.type,\n          'sap_id',\n          sim_detail.sap_id,\n          'port',\n          router_sim_connection.port\n        )\n      )\n  END as sim\nFROM inventory_product\n  JOIN inventory_product_status ON inventory_product_status.inventory_product_status_id = inventory_product.inventory_product_status_fk\n  JOIN product ON product.product_id = inventory_product.product_fk\n  JOIN provider ON provider.provider_id = product.provider_fk\n  JOIN product_type ON product_type.product_type_id = product.product_type_fk\n  LEFT JOIN order_product ON order_product.inventory_product_fk = inventory_product.inventory_product_id\n  LEFT JOIN public.order ON public.order.order_id = order_product.order_fk\n  LEFT JOIN order_type ON order_type.order_type_id = public.order.order_type_fk\n  LEFT JOIN customer ON customer.customer_id = public.order.customer_fk\n  LEFT JOIN address on address.customer_fk = customer.customer_id AND address.type = 'Physical'\n  JOIN router_detail on router_detail.inventory_product_fk = inventory_product.inventory_product_id\n  JOIN router_sim_connection on router_sim_connection.router_detail_fk = router_detail.router_detail_id\n  LEFT JOIN sim_detail on sim_detail.sim_detail_id = router_sim_connection.sim_detail_fk\n  LEFT JOIN (\n    SELECT\n    sim_detail.sim_detail_id,\n    product.product_id,\n    product.name as product_name,\n    product.description,\n    provider.provider_id,\n    provider.name as provider_name,\n    product_type.product_type_id,\n    product_type.type\n    FROM sim_detail\n    JOIN inventory_product on inventory_product.inventory_product_id = sim_detail.inventory_product_fk\n    JOIN product on product.product_id = inventory_product.product_fk\n    JOIN provider on provider.provider_id = product.provider_fk\n    JOIN product_type on product_type.product_type_id = product.product_type_fk\n  ) as sim_join on sim_join.sim_detail_id = sim_detail.sim_detail_id\nWHERE\n  public.order.customer_fk = $1\n  AND address.type = 'Physical'\nGROUP BY\n  router_detail.router_detail_id,\n  inventory_product.inventory_product_id,\n  inventory_product_status.status,\n  product.name,\n  product.description,\n  product.price,\n  product.provider_fk,\n  provider.name,\n  product.product_type_fk,\n  product_type.type,\n  product_type.description,\n  order_product.inventory_product_fk\nORDER BY\n  inventory_product.inventory_product_id desc$function$\n"
  },
  {
    "schema_name": "public",
    "function_name": "customer_current_point",
    "function_sql": "CREATE OR REPLACE FUNCTION public.customer_current_point(var_customer_id bigint, var_customer_afiliate_id bigint)\n RETURNS TABLE(customer_id bigint, principal_impression_points bigint, affiliate_impression_points bigint, total_impression_points bigint, principal_click_points bigint, affiliate_click_points bigint, total_click_points bigint, total_points bigint, principal_dollars numeric, affiliate_dollars numeric, total_dollars numeric, seconds_watched bigint, ads_watched uuid[], ads_clicked uuid[], ads_liked uuid[], affiliates_array bigint[], billing_start date, billing_end date)\n LANGUAGE plpgsql\nAS $function$\n\nDECLARE\n v_billing_start DATE;\n v_billing_end DATE;\n v_is_affiliate BOOLEAN := (var_customer_afiliate_id IS NOT NULL AND var_customer_afiliate_id != var_customer_id);\n v_invoice_customer_id BIGINT;\nBEGIN\n -- Determinar el customer_id para buscar el invoice\n v_invoice_customer_id := CASE WHEN v_is_affiliate THEN var_customer_afiliate_id ELSE var_customer_id END;\n \n -- Obtener período de facturación del invoice correcto\n SELECT \n (invoice.current_billing_period->>'start_date')::DATE,\n (invoice.current_billing_period->>'end_date')::DATE\n INTO v_billing_start, v_billing_end\n FROM invoice\n WHERE customer_fk = v_invoice_customer_id\n ORDER BY created_at DESC\n LIMIT 1;\n\n RETURN QUERY\n WITH \n -- Visualizaciones únicas del cliente principal\n current_customer_views AS (\n SELECT --DISTINCT ON (mf.media_file_id)\n cmv.points_earned,\n mf.seconds,\n mf.media_file_id\n FROM transactions.customer_media_visualization cmv\n JOIN media_library.media_files mf ON mf.media_file_id = cmv.media_file_fk\n WHERE cmv.customer_fk = var_customer_id\n AND cmv.created_at BETWEEN v_billing_start AND v_billing_end\n ),\n -- Visualizaciones únicas de afiliados (por afiliado y media)\n affiliates_views AS (\n SELECT --DISTINCT ON (cmv.customer_fk, mf.media_file_id)\n cmv.points_earned,\n mf.seconds,\n mf.media_file_id\n FROM transactions.customer_media_visualization cmv\n JOIN media_library.media_files mf ON mf.media_file_id = cmv.media_file_fk\n WHERE cmv.customer_afiliate_id = var_customer_id\n AND cmv.customer_fk != var_customer_id\n AND cmv.created_at BETWEEN v_billing_start AND v_billing_end\n AND NOT v_is_affiliate\n ),\n -- Clicks del cliente principal\n current_customer_clicks AS (\n SELECT\n cc.points_earned,\n cc.dollars_earned,\n cc.media_file_fk\n FROM transactions.customer_clicked cc\n WHERE cc.customer_fk = var_customer_id\n AND cc.created_at BETWEEN v_billing_start AND v_billing_end\n ),\n -- Clicks de afiliados\n affiliates_clicks AS (\n SELECT\n cc.points_earned,\n cc.dollars_earned,\n cc.media_file_fk\n FROM transactions.customer_clicked cc\n WHERE cc.customer_afiliate_id = var_customer_id\n AND cc.customer_fk != var_customer_id\n AND cc.created_at BETWEEN v_billing_start AND v_billing_end\n AND NOT v_is_affiliate\n ),\n -- Medios que el cliente ha dado like\n customer_likes AS (\n SELECT DISTINCT ON (cl.media_file_fk)\n cl.media_file_fk as media_file_id\n FROM transactions.customer_liked cl\n WHERE cl.customer_fk = var_customer_id\n ),\n -- Suma de puntos del cliente principal (calculado por separado)\n principal_points AS (\n SELECT COALESCE(SUM(points_earned), 0) AS total\n FROM (\n SELECT --DISTINCT ON (mf.media_file_id) \n cmv.points_earned\n FROM transactions.customer_media_visualization cmv\n JOIN media_library.media_files mf ON mf.media_file_id = cmv.media_file_fk\n WHERE cmv.customer_fk = var_customer_id\n AND cmv.created_at BETWEEN v_billing_start AND v_billing_end\n ) t\n ),\n -- Suma de puntos de afiliados (calculado por separado)\n affiliate_points AS (\n SELECT CASE WHEN v_is_affiliate THEN 0 ELSE COALESCE(SUM(points_earned), 0) END AS total\n FROM (\n SELECT --DISTINCT ON (cmv.customer_fk, mf.media_file_id) \n cmv.points_earned\n FROM transactions.customer_media_visualization cmv\n JOIN media_library.media_files mf ON mf.media_file_id = cmv.media_file_fk\n WHERE cmv.customer_afiliate_id = var_customer_id\n AND cmv.customer_fk != var_customer_id\n AND cmv.created_at BETWEEN v_billing_start AND v_billing_end\n ) t\n ),\n -- Suma de puntos de clicks del cliente principal\n principal_points_clicks AS (\n SELECT COALESCE(SUM(points_earned), 0) AS total\n FROM current_customer_clicks\n ),\n -- Suma de puntos de clicks de afiliados\n affiliate_points_clicks AS (\n SELECT CASE WHEN v_is_affiliate THEN 0 ELSE COALESCE(SUM(points_earned), 0) END AS total\n FROM affiliates_clicks\n ),\n -- Suma de dólares del cliente principal (visualizaciones + clicks)\n principal_dollars AS (\n SELECT (\n COALESCE((SELECT SUM(dollars_earned) FROM transactions.customer_media_visualization \n WHERE customer_fk = var_customer_id \n AND created_at BETWEEN v_billing_start AND v_billing_end), 0) +\n COALESCE((SELECT SUM(dollars_earned) FROM current_customer_clicks), 0)\n ) AS total\n ),\n -- Suma de dólares de afiliados (visualizaciones + clicks)\n affiliate_dollars AS (\n SELECT CASE WHEN v_is_affiliate THEN 0 ELSE (\n COALESCE((SELECT SUM(dollars_earned) FROM transactions.customer_media_visualization \n WHERE customer_afiliate_id = var_customer_id \n AND customer_fk != var_customer_id\n AND created_at BETWEEN v_billing_start AND v_billing_end), 0) +\n COALESCE((SELECT SUM(dollars_earned) FROM affiliates_clicks), 0)\n ) END AS total\n ),\n -- Suma de segundos visualizados\n total_seconds AS (\n SELECT \n COALESCE((\n SELECT SUM(seconds) FROM (\n SELECT --DISTINCT ON (mf.media_file_id) \n mf.seconds\n FROM transactions.customer_media_visualization cmv\n JOIN media_library.media_files mf ON mf.media_file_id = cmv.media_file_fk\n WHERE cmv.customer_fk = var_customer_id\n AND cmv.created_at BETWEEN v_billing_start AND v_billing_end\n ) t\n ), 0) +\n CASE WHEN v_is_affiliate THEN 0 ELSE COALESCE((\n SELECT SUM(seconds) FROM (\n SELECT --DISTINCT ON (cmv.customer_fk, mf.media_file_id) \n mf.seconds\n FROM transactions.customer_media_visualization cmv\n JOIN media_library.media_files mf ON mf.media_file_id = cmv.media_file_fk\n WHERE cmv.customer_afiliate_id = var_customer_id\n AND cmv.customer_fk != var_customer_id\n AND cmv.created_at BETWEEN v_billing_start AND v_billing_end\n ) t\n ), 0) END AS total\n )\n SELECT\n var_customer_id,\n pp.total::BIGINT AS principal_points,\n ap.total::BIGINT AS affiliate_points,\n (pp.total + ap.total)::BIGINT AS total_impression_points_earned,\n ppc.total::BIGINT AS principal_points_from_clicks,\n apc.total::BIGINT AS affiliate_points_from_clicks,\n (ppc.total + apc.total)::BIGINT AS total_points_from_clicks,\n (pp.total + ap.total + ppc.total + apc.total)::BIGINT AS total_points_earned,\n ROUND(pd.total::NUMERIC, 2) AS principal_dollars,\n ROUND(ad.total::NUMERIC, 2) AS affiliate_dollars,\n ROUND((pd.total + ad.total)::NUMERIC, 2) AS total_dollars_earned,\n ts.total::BIGINT AS seconds_watched,\n ARRAY(\n SELECT DISTINCT media_file_id FROM (\n SELECT mf.media_file_id\n FROM transactions.customer_media_visualization cmv\n JOIN media_library.media_files mf ON mf.media_file_id = cmv.media_file_fk\n WHERE cmv.customer_fk = var_customer_id\n AND cmv.created_at BETWEEN v_billing_start AND v_billing_end\n UNION ALL\n SELECT mf.media_file_id\n FROM transactions.customer_media_visualization cmv\n JOIN media_library.media_files mf ON mf.media_file_id = cmv.media_file_fk\n WHERE cmv.customer_afiliate_id = var_customer_id\n AND cmv.customer_fk != var_customer_id\n AND cmv.created_at BETWEEN v_billing_start AND v_billing_end\n AND NOT v_is_affiliate\n ) t WHERE media_file_id IS NOT NULL\n )::UUID[] AS ads_watched,\n ARRAY(\n SELECT DISTINCT media_file_fk FROM (\n SELECT cc.media_file_fk\n FROM transactions.customer_clicked cc\n WHERE cc.customer_fk = var_customer_id\n AND cc.created_at BETWEEN v_billing_start AND v_billing_end\n UNION ALL\n SELECT cc.media_file_fk\n FROM transactions.customer_clicked cc\n WHERE cc.customer_afiliate_id = var_customer_id\n AND cc.customer_fk != var_customer_id\n AND cc.created_at BETWEEN v_billing_start AND v_billing_end\n AND NOT v_is_affiliate\n ) t WHERE media_file_fk IS NOT NULL\n )::UUID[] AS ads_clicked,\n ARRAY(\n SELECT DISTINCT cl.media_file_fk\n FROM transactions.customer_liked cl\n WHERE cl.customer_fk = var_customer_id\n )::UUID[] AS ads_liked,\n CASE WHEN v_is_affiliate THEN NULL ELSE (\n SELECT ARRAY_AGG(DISTINCT customer.customer_id) \n FROM customer \n WHERE customer_afiliate_id = var_customer_id\n ) END::BIGINT[] AS affiliates_array,\n v_billing_start,\n v_billing_end\n FROM \n principal_points pp,\n affiliate_points ap,\n principal_points_clicks ppc,\n affiliate_points_clicks apc,\n principal_dollars pd,\n affiliate_dollars ad,\n total_seconds ts;\nEND;\n$function$\n"
},
{
"schema_name": "public",
"function_name": "customer_orders",
"function_sql": "CREATE OR REPLACE FUNCTION public.customer_orders(search text, customer_id bigint)\n RETURNS TABLE(customer_id bigint, customer_first_name text, customer_last_name text, customer_email text, customer_phone text, customer_status text, customer_creation timestamp without time zone, organization_fk bigint, orders jsonb)\n LANGUAGE sql\nAS $function$\n select\norders_view.customer_id,\norders_view.customer_first_name,\norders_view.customer_last_name,\norders_view.customer_email,\norders_view.customer_phone,\norders_view.customer_status,\norders_view.customer_creation,\norders_view.organization_fk, -- Campo agregado\njsonb_agg(\n DISTINCT jsonb_build_object(\n 'order_id',\n orders_view.order_id,\n 'order_status',\n orders_view.status,\n 'order_creation',\n orders_view.order_creation,\n 'order_finished',\n orders_view.order_finished,\n 'order_creator_id',\n orders_view.order_creator_id,\n 'creator_sequential_id',\n orders_view.creator_sequential_id,\n 'creator_name',\n orders_view.creator_email,\n 'creator_first_name',\n orders_view.creator_first_name,\n 'creator_last_name',\n orders_view.creator_last_name,\n 'order_type_id',\n orders_view.order_type_id,\n 'order_type',\n orders_view.order_type,\n 'order_actions',\n orders_view.order_actions\n )\n)\nfrom orders_view\nwhere\n(\n case \n when $2 is null then true\n    else orders_view.customer_id = $2\n  end\n)\nAND\n(\n  lower(orders_view.customer_first_name) like lower('%' || $1 || '%') or\n  lower(orders_view.customer_last_name) like lower('%' || $1 || '%') or\n  lower(orders_view.customer_email) like lower('%' || $1 || '%') or\n  lower(orders_view.customer_status) like lower('%' || $1 || '%') or\n  --\n  lower(orders_view.order_id::varchar) like lower('%' || $1 || '%') or\n  lower(orders_view.order_type) like lower('%' || $1 || '%') or\n  lower(orders_view.order_creation::date::varchar) like lower('%' || $1 || '%') or\n  lower(orders_view.order_finished::date::varchar) like lower('%' || $1 || '%') or\n  --\n  lower(orders_view.order_actions->>'status') like lower('%' || $1 || '%')\n)\ngroup by \n  orders_view.customer_id,\n  orders_view.customer_first_name,\n  orders_view.customer_last_name,\n  orders_view.customer_email,\n  orders_view.customer_phone,\n  orders_view.customer_status,\n  orders_view.customer_creation,\n  orders_view.organization_fk  -- Agregado al GROUP BY\n\norder by \n  orders_view.customer_id desc\n$function$\n"
  },
  {
    "schema_name": "public",
    "function_name": "get_afiliate_customers",
    "function_sql": "CREATE OR REPLACE FUNCTION public.get_afiliate_customers(customerid bigint)\n RETURNS TABLE(customer_id bigint, customer_name text, is_affiliate boolean)\n LANGUAGE plpgsql\nAS $function$\nBEGIN\n RETURN QUERY\n SELECT\n c.customer_id,\n concat(c.first_name, ' ', c.last_name) as customer_name,\n (c.customer_afiliate_id != c.customer_id) as is_affiliate\n FROM\n customer c\n WHERE\n c.customer_id = customerId\n OR c.customer_afiliate_id = customerId\n ORDER BY\n c.customer_id;\nEND;\n$function$\n"
},
{
"schema_name": "public",
"function_name": "get_current_billing_period",
"function_sql": "CREATE OR REPLACE FUNCTION public.get_current_billing_period(customer_id integer)\n RETURNS jsonb\n LANGUAGE plpgsql\nAS $function$\ndeclare\n result jsonb;\nbegin\n select jsonb_build_object(\n 'current_billing_period', current_billing_period,\n 'due_date', due_date\n )\n INTO result\n from public.invoice\n where customer_fk = customer_id\n order by created_at desc\n limit 1;\n\n return result;\n\nend;\n\n$function$\n"
},
{
"schema_name": "public",
"function_name": "get_customer_details",
"function_sql": "CREATE OR REPLACE FUNCTION public.get_customer_details(customer_id integer)\n RETURNS TABLE(customer_id bigint, created_at timestamp with time zone, first_name text, last_name text, status text, email text, mobile_phone text, shared_link_id text, userphoto text, billing_address json, physical_address json, billing_cycle json, balance numeric, services json, notes json, customer_afiliate_id bigint)\n LANGUAGE sql\nAS $function$\n WITH full_address AS (\n select a._, row_to_json(s._) as state\n from address a join state s\n on a.state_fk = s.state_id\n ), full_service as (\n select _\n from service s\n join transaction_type tt\n on s.transaction_type_fk = tt.transaction_type_id\n )\n SELECT c.customer_id,\n c.created_at,\n c.first_name,\n c.last_name,\n c.status,\n c.email,\n c.mobile_phone,\n c.shared_link_id,\n c.userphoto,\n (select row_to_json(fa._) from full_address fa where fa.customer_fk = c.customer_id and fa.type = 'Billing') as billing_address,\n (select row_to_json(fa._) from full_address fa where fa.customer_fk = c.customer_id and fa.type = 'Physical') as physical_address,\n (select row_to_json(bc._) from bill_cycle bc where bc.customer_id = c.customer_id) as billing_cycle,\n get_customer_balance($1) as balance,\n    COALESCE(json_agg(fs.*) FILTER (WHERE fs.service_id IS NOT NULL), '[]') AS services, \n    COALESCE(json_agg(n.*) FILTER (WHERE n.note_id IS NOT NULL), '[]') AS notes,\n    c.customer_afiliate_id\n  FROM customer c\n  LEFT JOIN customer_service cs\n  ON c.customer_id = cs.customer_fk\n  JOIN full_service fs\n  ON cs.service_fk = fs.service_id\n  LEFT JOIN customer_note n\n  on c.customer_id = n.customer_fk\n  WHERE c.customer_id = $1\n  GROUP BY c.customer_id\n$function$\n"
  },
  {
    "schema_name": "public",
    "function_name": "get_customer_tickets",
    "function_sql": "CREATE OR REPLACE FUNCTION public.get_customer_tickets(p_customer_id bigint)\n RETURNS SETOF support_tickets\n LANGUAGE sql\n SECURITY DEFINER\nAS $function$\n SELECT \n ticket_id,\n created_at,\n customer_id_fk,\n type,\n category,\n description,\n status,\n finish_at,\n agent_id,\n agent_name,\n customer_name,\n file\n FROM \n public.support_tickets\n WHERE \n customer_id_fk = p_customer_id\n ORDER BY \n created_at DESC;\n$function$\n"
},
{
"schema_name": "public",
"function_name": "update_automatic_charge",
"function_sql": "CREATE OR REPLACE FUNCTION public.update_automatic_charge(customerid bigint, value boolean)\n RETURNS json\n LANGUAGE plpgsql\nAS $function$\ndeclare \n update_record JSON;\n affected_rows INTEGER;\nBEGIN\n UPDATE bill_cycle SET \n automatic_charge = value\nwhere customer_id = customerId\nreturning to_json(bill_cycle.\*) into update_record;\n -- Verificar si se actualizó algo\n GET DIAGNOSTICS affected_rows = ROW_COUNT;\n \n IF affected_rows = 0 THEN\n RETURN json_build_object(\n 'success', false,\n 'message', 'Customer ID not found'\n );\n ELSE\n RETURN json_build_object(\n 'success', true,\n 'message', 'Updated successfully',\n 'data', update_record\n );\n END IF;\nEND;\n$function$\n"
}
]

## Verificar si alguna funcion está sobrecargada

[
{
"schema_name": "media_library",
"function_name": "search_videos",
"args": "search_term text"
},
{
"schema_name": "public",
"function_name": "customer_bundle",
"args": "customer_id bigint"
},
{
"schema_name": "public",
"function_name": "customer_current_point",
"args": "var_customer_id bigint, var_customer_afiliate_id bigint"
},
{
"schema_name": "public",
"function_name": "customer_orders",
"args": "search text, customer_id bigint"
},
{
"schema_name": "public",
"function_name": "get_afiliate_customers",
"args": "customerid bigint"
},
{
"schema_name": "public",
"function_name": "get_current_billing_period",
"args": "customer_id integer"
},
{
"schema_name": "public",
"function_name": "get_customer_details",
"args": "customer_id integer"
},
{
"schema_name": "public",
"function_name": "get_customer_tickets",
"args": "p_customer_id bigint"
},
{
"schema_name": "public",
"function_name": "update_automatic_charge",
"args": "customerid bigint, value boolean"
}
]

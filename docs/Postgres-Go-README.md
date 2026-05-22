# PostgREST Go

Un servidor de APIs REST en Go que se conecta a PostgreSQL y expone automáticamente las tablas como endpoints.


El servidor corre en `https://u-wifi-dev.cbluna-dev.com/postgrest/api/`.


## Endpoints

- `GET /health`: Verifica el estado del servidor (público).
- `POST /auth/login`: Obtiene un token JWT para acceso a endpoints protegidos. Envía un JSON con credenciales (ej: `POST /auth/login` con body `{"username": "admin", "password": "password123"}`). Devuelve `{"access_token": "...", "refresh_token": "..."}`.
- `POST /auth/refresh`: Renueva el access token usando un refresh token. Envía `{"refresh_token": "..."}`.
- `POST /auth/logout`: Revoca el refresh token actual y cierra la sesión.
- `POST /auth/signup`: Crea un nuevo usuario. Solo accesible para el rol `admin`.
- `GET /tables`: Lista todas las tablas y vistas en la base de datos. Requiere autenticación.
- `GET /:table`: Obtiene todos los registros de la tabla o vista especificada (ej: `GET /users`). Requiere autenticación.
  - Soporta filtros simples con query params, por ejemplo: `GET /users?active=true&role=admin`.
  - Soporta seleccionar columnas con `select`, por ejemplo: `GET /users?select=id,name,email`.
  - Soporta funciones agregadas simples como `count(column)`, por ejemplo: `GET /users?select=count(id)`.
  - Soporta paginación y ordenamiento usando `page`, `limit`, `sort_by` y `order`.
  - Ejemplo: `GET /users?status=active&page=2&limit=20&sort_by=created_at&order=desc`
- `POST /:table`: Inserta uno o varios registros en la tabla. Envía un objeto JSON con los campos para insertar un registro, o un arreglo de objetos JSON para insertar múltiples registros. Requiere autenticación.
  - Ejemplo uno: `POST /users` con body `{"name": "John", "email": "john@example.com"}`.
  - Ejemplo múltiple: `POST /users` con body `[{"name": "John", "email": "john@example.com"}, {"name": "Jane", "email": "jane@example.com"}]`.
- `PUT /:table?field=value`: Actualiza el registro identificado por los parámetros de query. Envía un JSON con los campos a actualizar (ej: `PUT /users?id=1` con body `{"name": "Jane"}`). Requiere autenticación.
- `PATCH /:table?field=value`: Actualiza parcialmente un registro identificado por los parámetros de query. Envía un JSON con los campos a modificar. Requiere autenticación.
- `DELETE /:table?field=value`: Elimina el registro identificado por los parámetros de query (ej: `DELETE /users?id=1`). Requiere autenticación.
- `POST /rpc/:function`: Llama a una función de PostgreSQL. Envía un JSON con los parámetros de la función (ej: `POST /rpc/my_function` con body `{"param1": "value1", "param2": 123}`). Requiere autenticación.

**Nota**: Los registros se identifican mediante parámetros de query en los endpoints PUT, PATCH y DELETE. Puedes usar cualquier combinación de campos para identificar un registro único (ej: `?id=1`, `?name=John&email=john@example.com`).

## Autenticación y Autorización

El servidor utiliza autenticación basada en JWE (JSON Web Encryptation) con gestión de usuarios en la base de datos. Los endpoints de escritura (POST, PUT, PATCH, DELETE) y RPC requieren autenticación y rol.
El servidor implementa JWE (JSON Web Encryptation) con aloritmo de cifrado directo (DIR) y encriptacion A254GCM (cifrado simétrico autenticado).
¿Qué significa esto?
No puedes leer el contenido sin la clave simétrica de 256 bits.
A diferencia de un JWT firmado (JWS), donde el payload es visible pero no modificable, aquí todo está cifrado.
El algoritmo dir indica que la clave de cifrado AES se acuerda fuera de banda (no está encapsulada dentro del token).
A256GCM proporciona confidencialidad + autenticidad (cifrado autenticado).



### Obtener un token
```bash
curl -X POST http://localhost:8080/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username": "admin", "password": "password123"}'
```

Respuesta:
```json
{"token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."}
```

### Usar el token en requests protegidos
```bash
curl -X POST http://localhost:8080/users \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..." \
  -d '{"name": "John", "email": "john@example.com"}'
```

### Refresh Tokens

El servidor implementa un sistema de tokens refrescables para mejorar la seguridad:

#### Obtener tokens (Access Token y Refresh Token)
```bash
curl -X POST http://localhost:8080/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username": "admin", "password": "password123"}'
```

Respuesta:
```json
{
  "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "expires_in": 3600
}
```

**Características de los tokens**:
- **Access Token**: Token de corta duración (1 hora) para acceder a endpoints protegidos.
- **Refresh Token**: Token de larga duración (7 días) para obtener nuevos access tokens sin reautenticarse.
- **expires_in**: Tiempo de expiración del access token en segundos.

#### Refrescar el Access Token
Cuando el access token expire, usa el refresh token para obtener uno nuevo sin necesidad de proporcionar credenciales:

```bash
curl -X POST http://localhost:8080/auth/refresh \
  -H "Content-Type: application/json" \
  -d '{"refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."}'
```

Respuesta:
```json
{
  "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "expires_in": 3600
}
```

#### Revocar Refresh Tokens (Logout)
Para desconectar un usuario y revoke su refresh token:

```bash
curl -X POST http://localhost:8080/auth/logout \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..." \
  -d '{"refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."}'
```

Respuesta:
```json
{"message": "Logged out successfully"}
```

#### Almacenamiento de Refresh Tokens
Los refresh tokens se almacenan en la tabla `refresh_tokens` con las siguientes características:
- Token encriptado en la base de datos
- Asociado al usuario y su ID de sesión
- Fecha de expiración configurable
- Posibilidad de revocar tokens individuales


#### Recomendaciones de Seguridad

1. **Almacenamiento de Tokens**: Guarda los refresh tokens en cookies `HttpOnly` o en almacenamiento seguro del cliente (nunca en localStorage).
2. **Rotación de Tokens**: Los refresh tokens pueden ser rotados automáticamente en cada uso para mayor seguridad.
3. **Expiración**: Configura tiempos de expiración adecuados:
   - **Access Token**: 1 hora (corta duración)
   - **Refresh Token**: 7 días (larga duración)
4. **HTTPS**: Siempre usa HTTPS en producción para transmitir tokens.
5. **CORS**: Configura políticas CORS apropiadas para limitar el acceso a orígenes autorizados.

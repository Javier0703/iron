---
trigger: always_on
description: Reglas críticas de sincronización SQLite-PostgreSQL, precisión de timestamps, outbox FK, logout limpio y seguridad JWT/ownership.
---

# 03 — Reglas de Sincronización Offline y Seguridad (`Zero Data Loss & Zero Trust`)

Estas salvaguardas previenen pérdida silenciosa de datos, bucles de sincronización y vulnerabilidades de autorización:

## 1. Precisión Milimétrica de Timestamps (`SQLite <-> PostgreSQL`)
- PostgreSQL almacena microsegundos por defecto (`TIMESTAMPTZ`), mientras que Dart/SQLite manejan milisegundos (`epoch_ms`). Si no se iguala la resolución, un timestamp devuelto o truncado genera falsos conflictos *Last-Write-Wins*.
- **Regla obligatoria**:
  - Todas las columnas temporales sincronizables en PostgreSQL 16 se declaran `TIMESTAMPTZ(3)` y se normalizan con `date_trunc('milliseconds', ...)` en UTC.
  - En Drift (SQLite) y en `/contracts/openapi.yaml`, los timestamps de sincronización se transportan y persisten en **UTC con precisión exacta de milisegundos (`int64 epoch_ms`)**.
  - **Prohibido** usar `DateTime.now()` sin `.toUtc()` o comparar fechas locales en lógica de sincronización.

## 2. Integridad de Claves Foráneas y Soft-Deletes en `sync_outbox`
- Todas las claves primarias sincronizables son **`UUIDv7`** generados en el cliente.
- **Orden topológico en Push**: El `SyncEngine` siempre envía entidades padre antes que sus hijas (ej. `food` -> `recipe` -> `diary_entry`; `exercise` -> `workout_session` -> `workout_set`).
- **Compactación y limpieza en Outbox**:
  - Si una entidad creada offline (`PENDING` insert) es eliminada por el usuario antes de haberse enviado nunca al servidor, o si recibe múltiples ediciones consecutivas, el outbox debe compactar o purgar limpiamente las operaciones dependientes sin dejar referencias FK huérfanas que provoquen errores `409/422` eternos en `/sync/push`.
  - **Prohibido el `DELETE` físico** en tablas de negocio sincronizables: siempre se usa `deleted_at` (*soft-delete*) y toda query de lectura activa filtra `WHERE deleted_at IS NULL`.

## 3. Revocación Completa en Logout y Cambio de Cuenta
- Al cerrar sesión (o ante expiración/revocación irrecuperable del Refresh Token):
  1. Cancelar inmediatamente todo `Timer` activo (cronómetros de descanso/entreno, debounce de búsqueda, reintentos de sync).
  2. Cerrar/invalidar todos los `StreamSubscription` y `Provider` con estado de usuario en Riverpod.
  3. Eliminar credenciales de `flutter_secure_storage` y purgar las tablas de usuario y `sync_outbox` en Drift para impedir filtración de datos entre cuentas distintas en el mismo dispositivo.

## 4. Validación de JWT y Ownership en Cada Endpoint
- **Zero-Trust Cliente**: El backend Go **jamás** confía en un `user_id` enviado en el body, query string o payload de `sync/push`. El `user_id` se extrae exclusivamente de las claims verificadas del JWT en el contexto de autenticación.
- Toda query `sqlc` de lectura, actualización o borrado lógico sobre datos de usuario DEBE incluir `AND user_id = sqlc.arg(user_id)` para blindar contra vulnerabilidades **IDOR (Broken Object Level Authorization)**.

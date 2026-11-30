# ADR-002: Estrategia Offline-First Gratuita con Drift, Outbox Transaccional y UUIDv7

- **Estado**: Aceptado
- **Fecha**: 2026-11-30
- **Decisores**: Principal Software Architect / Tech Lead IRON

## Contexto y Problema

El caso de uso nuclear de IRON exige que el usuario pueda registrar series de entrenamiento en sótanos sin cobertura móvil, editar su plan semanal o anotar comidas en modo avión con respuesta visual instantánea (`< 16 ms`) y cero pérdida de datos. Soluciones comerciales de sincronización automática (PowerSync Cloud, Realm Atlas Device Sync, Firestore Offline) implican costes recurrentes por dispositivo/operación o han sufrido deprecaciones críticas.

## Decisión

Implementamos un motor **Offline-First 100% propio y gratuito** basado en:

1. **Drift (SQLite en Flutter) como Única Fuente de Verdad de UI**: Los widgets de Flutter jamás invocan clientes HTTP; observan `Stream` reactivos de Drift a través de Riverpod.
2. **Identificadores `UUIDv7` generados en cliente**: Cada entidad creada offline recibe inmediatamente su clave primaria definitiva `UUIDv7` (RFC 9562), permitiendo relacionar entidades hijas (ej. `custom_food` -> `diary_entry`, `workout_session` -> `workout_sets`) sin esperar IDs autoincrementales del servidor y manteniendo localidad secuencial en índices B-Tree de PostgreSQL.
3. **Patrón Transaccional `sync_outbox` en SQLite**: Toda escritura local actualiza la tabla de dominio e inserta la mutación serializada en `sync_outbox` dentro de la misma transacción SQLite, registrando dependencias padre-hijo para envío en orden topológico.
4. **Endpoints `/api/v1/sync/push` y `/api/v1/sync/pull` Idempotentes**:
   - `push` deduplica por `operation_id` (`sync_idempotency_log`) y resuelve conflictos mediante *Last-Write-Wins* sobre timestamps UTC con **precisión fija de milisegundos (`TIMESTAMPTZ(3)` <-> `epoch_ms`)**.
   - `pull` pagina incrementalmente usando un cursor monotónico de servidor (`server_seq`) e incluye borrados lógicos mediante `deleted_at` (*soft-deletes*).

## Alternativas Descartadas

- **Cache HTTP oportunista (Dio cache + llamadas directas REST)**: Falla al crear entidades encadenadas sin red y obliga a gestionar estados optimistas ad-hoc en cada pantalla.
- **CRDTs completos por columna**: Complejidad de almacenamiento excesiva en móvil para un dominio donde el 99,9% de los datos pertenecen a un único usuario editando desde un dispositivo activo a la vez.
- **UUIDv4 aleatorios**: Fragmentación severa de páginas en índices B-Tree de PostgreSQL a medida que crecen millones de filas en `workout_sets` y `diary_entries`.

## Consecuencias

- **Positivas**: Coste \$0 en licencias de sincronización; UX instantánea; tolerancia total a cortes intermitentes de red y reintentos seguros.
- **Negativas / Trade-offs**: Prohibido el `DELETE` físico en tablas sincronizables (se debe filtrar `WHERE deleted_at IS NULL` sistemáticamente) y es obligatorio truncar timestamps a milisegundos en ambos extremos para evitar falsos conflictos por microsegundos de PostgreSQL (regulado en `/.agent/rules/03-sync-and-security.md`).

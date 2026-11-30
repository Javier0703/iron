---
name: openapi-contract
description: >-
  Use this skill before creating or modifying any HTTP endpoint, DTO, or sync entity payload
  across Go backend and Flutter mobile to enforce IRON's Contract-First OpenAPI 3.1 workflow.
---

# Skill: `openapi-contract` — Flujo Contract-First (`OpenAPI 3.1`)

Activa esta skill **obligatoriamente antes** de tocar cualquier handler en `/backend` o modelo remoto en `/mobile` cuando una tarea involucre comunicación cliente-servidor o nuevas entidades en `/api/v1/sync/*`.

---

## Paso 1: Diseño del Contrato en `/contracts/openapi.yaml`
1. Lee `/contracts/openapi.yaml` y revisa `ADR-004-contract-first-openapi.md` más `/.agent/rules/03-sync-and-security.md`.
2. Define o actualiza primero los endpoints y `components/schemas` cumpliendo estas invariantes:
   - **Versionado**: Todas las rutas de negocio cuelgan de `/api/v1/...`.
   - **Nomenclatura JSON**: `snake_case` estricto en todas las claves (`base_kcal`, `meal_slot_id`, `updated_at_ms`).
   - **Identificadores**: `type: string`, `format: uuid` documentado como **UUIDv7** generado en cliente cuando la entidad sea sincronizable.
   - **Timestamps sin truncado**: Usa enteros `int64` en milisegundos UTC con sufijo explícito `_ms` (`created_at_ms`, `updated_at_ms`, `deleted_at_ms` nullable) para garantizar simetría exacta entre SQLite y PostgreSQL `TIMESTAMPTZ(3)`.
   - **Seguridad Zero-Trust**: Nunca incluyas `user_id` en bodies de mutación; declara `security: [{ bearerAuth: [] }]` en rutas autenticadas.
   - **Errores Uniformes**: Referencia siempre `$ref: '#/components/schemas/ErrorResponse'` para códigos `400`, `401`, `403`, `404`, `409`, `422`, `429` y `500`.

## Paso 2: Revisión de Compatibilidad Offline-First
Si el cambio afecta a entidades sincronizadas en `/api/v1/sync/push` o `/api/v1/sync/pull`:
1. **Retrocompatibilidad**: Un cliente móvil puede llevar días offline con operaciones en `sync_outbox`. Todo campo nuevo en un esquema existente DEBE ser opcional o tener un valor por defecto seguro en el servidor; **prohibido** renombrar o cambiar el tipo de un campo existente sin versión nueva.
2. Verifica que el esquema incluya `deleted_at_ms` (`int64 | null`) para propagar *tombstones* y `operation_id` (`UUIDv7`) en el lote de `push`.

## Paso 3: Validación Sintáctica del Contrato
Ejecuta validación automática sobre `/contracts/openapi.yaml` (mediante herramienta CLI OpenAPI/YAML instalada en el entorno o validador de esquema en tests de contrato) confirmando:
- Sintaxis YAML válida y sin claves duplicadas.
- Todas las referencias `$ref` resuelven internamente.
- Todos los parámetros de ruta, query, códigos de respuesta y ejemplos son consistentes.

## Paso 4: Implementación Sincronizada Backend -> Mobile
Solo cuando `/contracts/openapi.yaml` esté validado:
1. **Backend Go (`/backend`)**: Actualiza migraciones `goose` y queries `sqlc` -> implementa servicio -> implementa handler `chi` validando exactamente las restricciones (`minLength`, `minimum`, `maximum`, `enum`) declaradas en OpenAPI -> escribe test de integración HTTP comprobando códigos y estructura JSON.
2. **Mobile Flutter (`/mobile`)**: Actualiza tablas/DAOs Drift si aplica -> actualiza DTOs de serialización JSON (`data/remote/` o payloads de `sync_outbox`) asegurando mapeo 1:1 de nombres `snake_case` y conversión UTC `epoch_ms` -> escribe tests unitarios de serialización `toJson / fromJson`.

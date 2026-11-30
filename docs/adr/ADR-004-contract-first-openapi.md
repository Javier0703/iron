# ADR-004: Desarrollo Contract-First mediante Especificación Única OpenAPI 3.1

- **Estado**: Aceptado
- **Fecha**: 2026-11-30
- **Decisores**: Principal Software Architect / Tech Lead IRON

## Contexto y Problema

Al desarrollar en paralelo un backend tipado en Go (`sqlc` + `chi`) y un cliente móvil tipado en Dart/Flutter (`Dio` + `Drift`), y además con asistencia agéntica, el mayor foco de regresiones silenciosas es la deriva de contratos (*schema drift*): nombres de campos JSON ligeramente distintos (`updatedAt` vs `updated_at_ms`), tipos ambiguos para timestamps o `nullability` mal asumida en payloads polimórficos de sincronización.

## Decisión

Establecemos **Contract-First obligatorio** con **`/contracts/openapi.yaml` (OpenAPI 3.1.0)** como única fuente de verdad contractual entre Backend y Mobile:

1. **Orden estricto de modificación**: Ante cualquier nueva feature o cambio de API, **primero** se diseña y valida `/contracts/openapi.yaml` (ver skill `/.agent/skills/openapi-contract/SKILL.md`), **segundo** se implementan handlers/DTOs y tests en Go, y **tercero** se implementan DTOs/mappers en Flutter.
2. **Convenciones de serialización cerradas**:
   - `snake_case` estricto en todas las propiedades JSON.
   - Identificadores tipados con `format: uuid` (UUIDv7).
   - Timestamps de sincronización explícitamente documentados en UTC epoch-ms (`int64`, sufijo `_ms`) o ISO-8601 UTC con milisegundos fijos (`YYYY-MM-DDTHH:mm:ss.SSSZ`), sin ambigüedad de zona horaria.
   - Envoltorio uniforme de errores RFC 9457 / estructurado (`code`, `message`, `details`, `request_id`).
3. **Verificación en Tests**: Los tests de integración HTTP en Go validan que los códigos de estado, cabeceras y cuerpos de respuesta cumplan exactamente lo declarado en `/contracts/openapi.yaml`.

## Alternativas Descartadas

- **Code-First desde structs de Go (anotaciones tipo Swaggo)**: Convierte al cliente móvil en ciudadano de segunda clase, acopla los contratos públicos a refactorizaciones internas de Go y suele quedarse desactualizado si olvida regenerarse.
- **gRPC / Protobuf puro hacia móvil**: Aunque excelente en tipado, complica la inspección directa, proxies HTTP estándar, subida multipart de avatares y webhooks futuros (ej. RevenueCat) frente a REST/JSON limpio con OpenAPI 3.1.

## Consecuencias

- **Positivas**: Cero fricción de integración entre Go y Flutter; paralelismo limpio entre tareas de backend y frontend; documentación interactiva siempre viva y auditable en cada Sprint Gate.
- **Negativas / Trade-offs**: Añade un paso previo disciplinado antes de codificar endpoints, automatizado y guiado mediante `/.agent/skills/openapi-contract/SKILL.md` y `/.agent/workflows/new-feature.md`.

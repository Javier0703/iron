---
trigger: always_on
description: Reglas de arquitectura Go 1.23+, aislamiento modular, uso obligatorio de sqlc/goose, context.Context y validación HTTP.
---

# 01 — Reglas de Backend Go (`Monolito Modular`)

Aplicable a todo código bajo `/backend/`:

## 1. Aislamiento Estricto entre Módulos
- Los módulos residen en `/backend/internal/modules/{auth,users,nutrition,training,social,sync,summary}` (y futuros módulos como `ai_coach` o `endurance`).
- **Prohibición absoluta de acoplamiento interno**:
  - Todo repositorio concreto y todo paquete generado por `sqlc` de un módulo DEBE vivir bajo `/backend/internal/modules/<modulo>/internal/{repo,db}` para que el compilador de Go impida su importación desde fuera.
  - Un módulo **NUNCA** hace queries SQL directas ni `JOIN` de escritura sobre tablas propiedad de otro módulo.
  - La comunicación entre módulos (por ejemplo, `sync` o `summary` consumiendo `nutrition`, `training` o `users`) se realiza **exclusivamente mediante interfaces de servicio** definidas en `modules/<modulo>/ports.go` e inyectadas en `cmd/api/main.go`.

## 2. Acceso a Datos: `sqlc` + `pgx/v5` + `goose`
- **Prohibido usar ORMs** (GORM, Ent, sqlx con reflexión arbitraria) y **prohibido concatenar strings SQL** con `fmt.Sprintf`.
- Toda consulta SQL se escribe en archivos `.sql` anotados y se compila con **`sqlc`** sobre `jackc/pgx/v5`.
- Todo cambio de esquema PostgreSQL 16 requiere una migración secuencial **`goose`** (`-- +goose Up` y `-- +goose Down` reversible) en `/backend/sql/migrations/`.

## 3. Uso Obligatorio de `context.Context` y Timeouts
- Toda función de servicio, puerto, repositorio o cliente externo recibe `ctx context.Context` como **primer parámetro** y lo propaga hasta `pgx` o `http.NewRequestWithContext`.
- **Prohibido** usar `context.Background()` o `context.TODO()` dentro de flujos de petición HTTP.
- Toda llamada saliente hacia APIs gratuitas externas (`OpenFoodFacts API v2`, `wger REST API v2`) debe aplicar un `context.WithTimeout` explícito (`<= 3.5s` en rutas interactivas), `User-Agent` identificativo de IRON y degradación elegante si el servicio externo falla.

## 4. Validación Estricta en Handlers HTTP (`chi/v5`)
- Los handlers HTTP nunca contienen lógica de negocio ni SQL; su única responsabilidad es:
  1. Limitar tamaño del body (`http.MaxBytesReader`).
  2. Decodificar JSON con rechazo de tipos inválidos y validar campos requeridos, formatos `UUIDv7`, longitudes y rangos numéricos antes de invocar al servicio.
  3. Devolver respuestas y errores exactamente conformes a `/contracts/openapi.yaml` sin filtrar jamás trazas internas ni errores crudos de PostgreSQL.

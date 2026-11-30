---
trigger: always_on
description: Estándares globales de ingeniería de producción para el monorepo IRON (commits, tests, errores y limpieza de código).
---

# 00 — Estándares Globales de Ingeniería (`IRON`)

Estas reglas son **obligatorias e innegociables** en todas las intervenciones sobre `/backend`, `/mobile`, `/contracts` y `/docs`:

## 1. Commits Semánticos (Conventional Commits)
- Todo mensaje de commit sigue estrictamente el formato: `<type>(<scope>): <imperative summary>`
  - **Types permitidos**: `feat`, `fix`, `refactor`, `perf`, `test`, `docs`, `build`, `ci`, `chore`.
  - **Scopes permitidos**: `auth`, `users`, `nutrition`, `training`, `social`, `sync`, `summary`, `design-system`, `contracts`, `governance`, `infra`.
- Cada commit debe representar una unidad atómica que compile y pase los tests existentes.

## 2. Cero Código Muerto y Cero `TODO` Silenciosos
- **Prohibido** dejar bloques de código comentado, imports sin usar, variables ignoradas, funciones huérfanas o flags experimentales muertos.
- **Prohibido** dejar comentarios `TODO`, `FIXME`, `HACK` o implementaciones stub silenciosas (`return nil`, `UnimplementedError`) en código de producción entregado.
  - Excepción única: Los puertos explícitos de Fase 2 (`HealthBridgeService`, `RevenueCatWebhookPort`) deben implementar el patrón *Null Object / NoOp* documentado en `/docs/ARCHITECTURE.md` con tests explícitos, nunca fallos silenciosos.

## 3. Manejo Explícito y Determinista de Errores
- **En Go**: Prohibido ignorar errores con `_ = ...`. Todo error se envuelve con contexto semántico (`fmt.Errorf("nutrition.SaveFood: %w", err)`) o se traduce a un error de dominio tipado (`errors.Is` / `errors.As`). Prohibido usar `panic` fuera del arranque fatal en `main.go`.
- **En Dart/Flutter**: Prohibidos los bloques `catch (_) {}` mudos. Las capas de datos y casos de uso transforman excepciones de IO/SQLite/Dio en fallos de dominio explícitos y registrables, mostrando feedback claro al usuario según los estados de error de `/docs/DESIGN_TOKENS.md`.

## 4. Obligatoriedad de Tests Antes de Cerrar Cualquier Tarea
- **Ninguna tarea o subtarea se da por completada** sin escribir y ejecutar con éxito sus tests correspondientes:
  - Lógica de negocio / casos de uso -> **Tests unitarios** deterministas (incluyendo casos borde y valores límite).
  - Repositorios Go (`sqlc`) / Endpoints HTTP / Sync -> **Tests de integración** reales.
  - Pantallas y componentes Flutter -> **Widget tests** verificando renderizado, estados de validación e interacción reactiva.
- Antes de declarar terminada una entrega, ejecutar siempre los analizadores estáticos (`go vet ./...`, `flutter analyze --fatal-infos`) y suites de pruebas pertinentes con `0` fallos.

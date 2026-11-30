---
description: Flujo estándar extremo a extremo (Contract-First + Offline-First + TDD) para implementar cualquier nueva funcionalidad en IRON.
---

# Workflow: `new-feature` — Implementación de Nueva Funcionalidad en IRON

Sigue este flujo ordenado cada vez que se aborde una nueva tarea funcional de un Sprint:

1. **Descubrimiento y Trazabilidad**:
   - Revisa la tarea correspondiente en `/docs/SPRINTS.md`, la arquitectura en `/docs/ARCHITECTURE.md` y las pantallas/estados implicados en `/docs/DESIGN_TOKENS.md`.
   - Si existe prototipo HTML en `/design` (o `/INTERFACES`), léelo sin modificarlo.

2. **Fase 1 — Contrato API (`openapi-contract`)**:
   - Si la funcionalidad requiere nuevos endpoints o cambios en payloads de sincronización, activa la skill `/.agent/skills/openapi-contract/SKILL.md`.
   - Actualiza y valida `/contracts/openapi.yaml` antes de escribir código en Go o Dart.

3. **Fase 2 — Backend Modular en Go (`/backend`)**:
   - Respeta `/.agent/rules/01-go-backend.md` y `/.agent/rules/03-sync-and-security.md`.
   - Crea migración `goose` (con `TIMESTAMPTZ(3)` y `deleted_at` si es sincronizable) y escribe las queries tipadas en `sqlc` incluyendo filtro estricto por `user_id`.
   - Implementa la lógica de dominio en el módulo correspondiente exponiendo contratos limpios en `ports.go` si otro módulo (`sync` o `summary`) debe invocarlo.
   - Implementa el handler HTTP en `chi/v5` con validación de entrada y escribe tests unitarios + integración verificando `go test -race ./...`.

4. **Fase 3 — Dominio y Persistencia Local Offline-First en Flutter (`/mobile`)**:
   - Respeta `/.agent/rules/02-flutter-offline.md`.
   - Añade/actualiza tablas y DAOs en **Drift** + mapeadores hacia `sync_outbox` (UUIDv7 generados en cliente, timestamps UTC `epoch_ms`, orden topológico FK).
   - Codifica los casos de uso puros en `domain/usecases/` y escribe sus tests unitarios.

5. **Fase 4 — Interfaz Visual Fiel al Diseño (`design-to-flutter`)**:
   - Activa la skill `/.agent/skills/design-to-flutter/SKILL.md`.
   - Construye pantallas, modales y bottom sheets consumiendo únicamente streams de Riverpod/Drift y tokens de `IronTheme` (`FontFeature.tabularFigures()` obligatorio en métricas).
   - Escribe y ejecuta Widget Tests cubriendo estados normales, vacíos, offline y errores de validación.

6. **Fase 5 — Verificación y Cierre Limpio**:
   - Verifica `0` código muerto, `0` `TODO` silenciosos (`/.agent/rules/00-engineering-standards.md`), `go vet ./...` y `flutter analyze --fatal-infos` en verde.
   - Prepara commit semántico atómico (`feat(<scope>): ...`).

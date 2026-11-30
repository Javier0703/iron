---
description: Puerta de control de calidad obligatoria (Quality Gate) para auditar, verificar criterios de aceptación y cerrar un Sprint en IRON.
---

# Workflow: `sprint-gate` — Cierre y Auditoría Oficial de Sprint

Ejecuta este procedimiento completo al finalizar todas las tareas de un Sprint de `/docs/SPRINTS.md` y antes de solicitar aprobación al usuario para pasar al siguiente Sprint:

1. **Verificación del Definition of Done (`SPRINTS.md`)**:
   - Revisa punto por punto cada criterio de aceptación (`[ ]`) del Sprint actual en `/docs/SPRINTS.md`.
   - Si algún criterio no tiene evidencia automatizable (test o comando verificable), escríbelo antes de continuar.

2. **Ejecución de la Auditoría Técnica (`sprint-auditor`)**:
   - Activa y ejecuta íntegramente la skill `/.agent/skills/sprint-auditor/SKILL.md`:
     - Integridad de `/design` (cero cambios en prototipos originales).
     - Cumplimiento de fronteras modulares en Go y ausencia de `dio` en la capa `presentation` de Flutter.
     - Ausencia de colores mágicos fuera de `IronTheme` y presencia de cifras tabulares.
     - Revisión de seguridad JWT/Ownership, precisión de timestamps `epoch_ms <-> TIMESTAMPTZ(3)`, manejo de `sync_outbox` y limpieza en logout.
     - Escaneo de `TODO` / `FIXME` / código muerto.

3. **Ejecución de Suites Completas de Validación**:
   - Valida `/contracts/openapi.yaml`.
   - En `/backend`: ejecuta `go vet ./...` y `go test -race -cover ./...`.
   - En `/mobile`: ejecuta `flutter analyze --fatal-infos` y `flutter test --coverage`.

4. **Corrección Iterativa de Hallazgos**:
   - Si cualquier test falla o la auditoría detecta hallazgos Críticos, Altos o Medios, corrígelos inmediatamente y repite el paso 3 hasta lograr `0` errores.

5. **Actualización Documental e Informe al Usuario**:
   - Marca como completados (`[x]`) los criterios del Sprint en `/docs/SPRINTS.md` (y registra un nuevo ADR en `/docs/adr/` si se tomó alguna decisión arquitectónica relevante durante el Sprint).
   - Presenta al usuario el informe ejecutivo del `sprint-auditor` y **solicita confirmación explícita antes de iniciar el siguiente Sprint**.

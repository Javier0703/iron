---
name: sprint-auditor
description: >-
  Use this skill at the end of every sprint or major milestone to execute a rigorous technical
  audit covering memory leaks, offline-first edge cases, security, test coverage, and design fidelity.
---

# Skill: `sprint-auditor` — Auditoría Técnica Exhaustiva de Cierre de Sprint

Activa esta skill antes de declarar completado cualquier Sprint de `/docs/SPRINTS.md`. Ningún Sprint aprueba el *Sprint Gate* si presenta un solo hallazgo **Crítico** o **Alto** sin resolver.

---

## 1. Auditoría de Fugas de Recursos y Ciclo de Vida (Mobile & Backend)
- [ ] **Flutter Streams & Timers**: Verificar que todo `Timer` (cronómetro de descanso, sesión en vivo, debounce), `TextEditingController`, `ScrollController`, `PageController` y `StreamSubscription` manual ejecute `.cancel()` / `.dispose()` en `dispose()` o `ref.onDispose()`.
- [ ] **Logout Limpio**: Confirmar mediante test que cerrar sesión detiene el `SyncWorker`, invalida providers autenticados, limpia `flutter_secure_storage` y vacía las tablas privadas de Drift.
- [ ] **Go Contexts & Connections**: Verificar que todo `http.Response.Body` externo (`wger`, `OpenFoodFacts`) tenga `defer resp.Body.Close()`, que todo `pgx.Tx` tenga `defer tx.Rollback(ctx)` seguro y que no existan goroutines sin mecanismo de parada ligado a `context.Context`.

## 2. Auditoría de Casos Borde Offline-First y Sincronización
- [ ] **Simetría de Timestamps**: Confirmar que PostgreSQL usa `TIMESTAMPTZ(3)` truncado a milisegundos UTC y que SQLite/JSON transportan `epoch_ms` sin pérdida de precisión ni uso accidental de hora local.
- [ ] **Idempotencia y Reintentos**: Verificar test donde `/api/v1/sync/push` recibe dos veces el mismo lote de `operation_id` y no duplica registros ni altera totales.
- [ ] **Orden Topológico y Soft-Deletes**: Verificar qué ocurre si sin red se crea una entidad padre + hija, o se crea y borra antes de sincronizar: `sync_outbox` no debe atascarse con errores de clave foránea (`FK violation`), y las lecturas activas deben filtrar siempre `deleted_at IS NULL`.
- [ ] **Protección en Pull**: Confirmar que `/sync/pull` no sobrescribe en Drift una entidad que aún posee mutaciones locales `PENDING` más recientes en `sync_outbox`.

## 3. Auditoría de Seguridad y Fronteras Arquitectónicas
- [ ] **Aislamiento Modular Go**: Comprobar que ningún paquete en `/backend/internal/modules/<A>` importe paquetes internos de otro módulo ni ejecute SQL sobre tablas ajenas sin pasar por `ports.go`.
- [ ] **Zero-Trust Ownership (Anti-IDOR)**: Revisar el 100% de archivos `.sql` de `sqlc` de datos de usuario confirmando la cláusula `AND user_id = ...` extraída exclusivamente del JWT autenticado.
- [ ] **Pureza de UI Flutter**: Comprobar mediante búsqueda estática que ningún archivo en `presentation/` importe `package:dio/dio.dart` ni clientes HTTP remotos.
- [ ] **Secretos y Logs**: Cero credenciales hardcodeadas; verificar que contraseñas, tokens JWT/Refresh y datos sensibles nunca se impriman en `slog` ni en `debugPrint`.

## 4. Auditoría de Fidelidad Visual y UX (`DESIGN_TOKENS.md`)
- [ ] **Prototipos Intactos**: Ejecutar `git status` / `git diff` sobre `/design` (o `/INTERFACES`) confirmando `0` modificaciones en los archivos originales.
- [ ] **Tokens Estrictos**: Auditar búsqueda de `Color(0x` fuera de `lib/core/theme/` y `lib/core/design_system/`; debe devolver `0` coincidencias en features.
- [ ] **Cifras Tabulares y Textos**: Confirmar uso de `FontFeature.tabularFigures()` en KPIs/contadores, fuente local `Inter` offline y textos/validaciones en español fieles al prototipo.

## 5. Auditoría de Calidad, Linting y Cobertura de Tests
Ejecutar y registrar salida real de:
1. `go vet ./...` y `go test -race -cover ./...` en `/backend`.
2. `flutter analyze --fatal-infos` y `flutter test --coverage` en `/mobile`.
3. Búsqueda global de `TODO|FIXME|HACK|panic\(|UnimplementedError` en `/backend` y `/mobile`.

## Formato del Informe de Auditoría
Emitir un resumen estructurado con:
- **Estado del Gate**: `APROBADO` o `BLOQUEADO`.
- **Métricas reales**: Nº de tests ejecutados (Go + Flutter), cobertura por módulo, warnings estáticos.
- **Matriz de Hallazgos**: Severidad (`Crítica`, `Alta`, `Media`, `Baja`), archivo/línea y corrección aplicada.

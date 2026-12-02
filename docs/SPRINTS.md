# IRON — Plan Maestro de Sprints y Criterios de Aceptación (`SPRINTS.md`)

> **Metodología**: Desarrollo iterativo *Contract-First*, *Offline-First* y guiado por tests. Ningún Sprint puede darse por cerrado sin superar la auditoría completa definida en `/.agent/skills/sprint-auditor/SKILL.md` y el flujo `/.agent/workflows/sprint-gate.md`.
>
> **Nota de trazabilidad (Progreso Real)**: El Sprint 1 cerró Auth, Hub Principal, Motor Sync base, Perfil, Peso, Objetivos y Configuración base. Por ello, este Sprint 2 ejecuta el módulo de Nutrición completo (listado originalmente en el bloque Sprint 3 de la tabla inferior): Parte 2A (Backend Go, OpenFoodFacts y Seed de Alimentos) y Parte 2B (Flutter Offline-First/UI). Los entregables ya cerrados se mantienen intactos.

---

## Resumen Ejecutivo del Roadmap (Fase 1 — MVP Producción)

| Sprint | Objetivo Principal | Módulos Implicados |
| :--- | :--- | :--- |
| **Sprint 0** | Fundación del Monorepo, Diseño Canónico, Contratos Base, Infra Docker y CI | Gobernanza, `/design`, `/contracts`, `/backend` base, `/mobile` base |
| **Sprint 1** | Identidad, Seguridad JWT, Perfil de Usuario, Hub Principal y Cuenta | `auth`, `users`, `IronTheme`, Login/Registro/Biometría, Hub |
| **Sprint 2** | Motor Offline-First (`Drift` + `sync_outbox` + `/sync/push` & `/sync/pull`) y Peso/Configuración | `sync`, `users` (peso, comidas, unidades), Drift SyncEngine |
| **Sprint 3** | Nutrición Completa: Cascada 3 Niveles (DB + OpenFoodFacts + Manual), Diario, Recetas, Agua y Objetivos | `nutrition`, Escáner EAN, Mifflin-St Jeor, Diario y Escala de Macros |
| **Sprint 4** | Entrenamiento Parte 1: Ingesta `wger` + Mapa Muscular SVG Offline, Biblioteca y Planificador Semanal | `training` (catálogo, ejercicios propios, planes), `biblioteca.html`, `plan.html`, `planes.html` |
| **Sprint 5** | Entrenamiento Parte 2: Sesión Activa/Libre en Vivo, Récords (PRs), Perfil Deportivo y Explorar Comunidad | `training` (sesiones, series, PRs, social), `gym/libre`, `gym/perfil`, `gym/explorar` |
| **Sprint 6** | Módulo Resumen Integral (Día/Semana), Hardening Offline, Auditoría de Rendimiento y Release Candidate | `summary`, Puertos Fase 2 (Salud/VIP), E2E Tests, Pulido 60/120fps |

---

## Sprint 0 — Fundación, Reubicación de Diseño, Infraestructura y Sistema de Diseño Flutter

### Tareas Atómicas
- **S0.1 — Reubicación intacta de prototipos y normalización LF**: Mover `/INTERFACES` a `/design` mediante `git mv INTERFACES design` preservando al 100% el contenido original y añadir `.gitattributes` (`eol=lf`).
- **S0.2 — Contrato Completo (`OpenAPI 3.1`)**: Definir `/contracts/openapi.yaml` cubriendo `health`, `auth`, `users`, `sync`, `nutrition`, `training`, `social` y `summary` en unidades SI.
- **S0.3 — Esquema PostgreSQL 16 (`goose` + `sqlc`) y Bootstrap Backend Go 1.23+**: Crear migraciones iniciales en `/backend/sql/migrations/`, `sqlc.yaml`, `/backend/internal/platform` (`config`, `slog`, `pgx/v5`, Request-ID, Recovery, CORS, Rate-Limit), `GET /api/v1/health`, los 7 módulos aislados (`auth, users, nutrition, training, social, sync, summary`), `.golangci.yml` y `Dockerfile` multi-stage.
- **S0.4 — Bootstrap Mobile Flutter, `IronTheme`, Drift y `GoRouter`**: Inicializar `/mobile` (iOS + Android) con `analysis_options.yaml` estricto, `/mobile/lib/core/theme/iron_theme.dart` + fuente `Inter` offline (`tabular-nums`), esquema espejo Drift (SI + `sync_outbox` + `sync_metadata`), `GoRouter` y cliente `Dio` base.
- **S0.5 — Infraestructura Docker, `Makefile` y CI/CD**: Crear `/infra/docker-compose.yml`, `.env.example`, `Makefile` raíz y pipelines `.github/workflows/{ci-backend.yml,ci-mobile.yml}`.

### Criterios de Aceptación (Definition of Done — Sprint 0)
- [x] `git diff` confirma que los 12 HTML y `logo.svg` movidos a `/design` tienen hash SHA idéntico al original (`100% rename`).
- [x] `/contracts/openapi.yaml` pasa validación sintáctica OpenAPI 3.1 y resolución de `$ref` sin errores ni claves duplicadas.
- [x] `sqlc generate`, `go vet ./...`, `golangci-lint run ./...` y `go test ./...` pasan al 100% validando migraciones `goose`, invariantes de sincronización (`UUID`, `TIMESTAMPTZ(3)`, `deleted_at`, `version`) y `/api/v1/health`.
- [x] `dart run build_runner build`, `flutter analyze --fatal-infos` (`0 issues`) y `flutter test` pasan al 100% verificando `IronTheme`, tablas Drift + `sync_outbox` y arranque `GoRouter`.

---

## Sprint 1 — Autenticación, Seguridad, Hub Principal y Gestión de Cuenta

### Tareas Atómicas
- **S1.1 — Contrato OpenAPI Auth & Users**: Definir en `openapi.yaml` `/api/v1/auth/{register,login,refresh,logout,oauth,forgot-password}` y `/api/v1/users/me` (incluyendo validación de disponibilidad de `@handle`).
- **S1.2 — Módulo Go `auth` y `users` Inicial**: Migraciones `goose` para `users`, `auth_identities`, `refresh_tokens`, `user_profiles` y `user_entitlements`; hashing Argon2id; emisión JWT + rotación de refresh tokens con detección de robo de familia; middleware de autenticación e inyección de `user_id` en contexto.
- **S1.3 — Pantallas Flutter de Autenticación (`login_register.html`)**: Clonar con fidelidad píxel a píxel *Iniciar sesión*, *Crear cuenta* (medidor de 4 segmentos + 3 chips de requisitos + coincidencia en vivo), y los 3 Bottom Sheets (*Recuperar contraseña*, *Face ID / Biometría real con `local_auth`*, *Resumen Legal Términos/Privacidad*).
- **S1.4 — Hub Principal y Bottom Sheet de Cuenta (`pantalla_principal.html`)**: Implementar el Hub raíz leyendo reactivamente de Drift y el Bottom Sheet de Cuenta con edición de nombre, verificación de `@handle` y logout limpio.

### Criterios de Aceptación (Definition of Done — Sprint 1)
- [ ] Tests de integración en Go cubren registro, login válido/inválido, rotación de refresh token, revocación en logout, unicidad de email/`@handle` y rechazo `401` en rutas protegidas.
- [ ] Interceptor `Dio` refresca transparentemente un `Access Token` expirado sin cerrar la sesión del usuario y serializa peticiones concurrentes (`QueuedInterceptorsWrapper`).
- [ ] Al pulsar *Cerrar sesión*, se verifican mediante test unitario: revocación remota/local de tokens, cancelación de streams activos y vaciado de datos privados en Drift.
- [ ] Tests de widgets verifican todos los estados de error inline, medidor de contraseña y navegación Auth <-> Hub.

---

## Sprint 2 — Motor de Sincronización Offline-First, Perfil Físico, Peso y Configuración

### Tareas Atómicas
- **S2.1 — Contrato OpenAPI Sync & Perfil Completo**: Especificar `/api/v1/sync/push` y `/api/v1/sync/pull` (polimórficos, paginados por cursor, con `operation_id` UUIDv7 y `updated_at_ms`) junto con esquemas de `weight_entries`, `user_meal_slots` y preferencias de formato.
- **S2.2 — Módulo Go `sync` y Extensión `users`**: Implementar `sync_idempotency_log`, resolución LWW milimétrica en PostgreSQL (`TIMESTAMPTZ(3)`), tombstones (`deleted_at`) y cursor `server_seq` sin pérdida de actualizaciones concurrentes.
- **S2.3 — Motor `SyncEngine` y `sync_outbox` en Flutter (Drift)**: Construir la cola persistente con ordenación topológica de claves foráneas, compactación de mutaciones repetidas sobre la misma entidad, reintentos con *exponential backoff + jitter* y reconciliación segura en pull.
- **S2.4 — Pantallas de Peso, Mi Perfil y Configuración (`nutricion/perfil/perfil.html` y `configuracion.html`)**: Implementar *Mi perfil* (sparkline, IMC, comidas diarias configurables), *Peso* (gráfica SVG `7D/30D/90D/1A` con tooltip, registro `±0,1 kg`, contextos, historial editable y los 3 modales) y *Configuración* (preajustes Métrico/Imperial en vivo, separadores numéricos, recordatorios locales y los 6 sheets de soporte/FAQ/legal).

### Criterios de Aceptación (Definition of Done — Sprint 2)
- [ ] Test de integración Backend verifica: (a) doble envío del mismo `operation_id` es 100% idempotente, (b) una mutación con `updated_at_ms` antiguo no pisa un dato más reciente en servidor, (c) precisión exacta de milisegundos sin truncado entre SQLite y Postgres.
- [ ] Test en Flutter demuestra flujo completo en modo avión: crear 5 registros de peso, editar 1, borrar 1, renombrar comidas y cambiar unidades -> reconectar -> convergencia exacta entre SQLite y PostgreSQL.
- [ ] Cálculos de IMC, deltas de peso y formateadores Métrico/Imperial (`kg/lb`, `cm/ft`, `kcal/kJ`, `ml/fl oz`, `,`/`.`) cubiertos al 100% con tests unitarios parametrizados.

---

## Sprint 3 — Módulo Nutrición Completo (Cascada de Alimentos, Diario, Recetas, Agua y Objetivos)

### Tareas Atómicas
- **S3.1 — Contrato OpenAPI Nutrición**: Definir endpoints de búsqueda de alimentos por texto/código de barras (`/api/v1/nutrition/foods/search`, `/api/v1/nutrition/foods/barcode/{code}`) y añadir `foods`, `recipes`, `recipe_ingredients`, `nutrition_goals`, `diary_entries` y `water_logs` al contrato `/sync/*`.
- **S3.2 — Módulo Go `nutrition` + Integración `OpenFoodFacts API v2`**: Crear tablas e índices `pg_trgm`; implementar búsqueda en 3 niveles con cliente HTTP resiliente hacia OpenFoodFacts (timeout `3.5s`, circuit-breaker ligero, normalización de macros + 9 micronutrientes y persistencia automática *cache-aside* en PostgreSQL).
- **S3.3 — Pantalla Objetivos y Calculadora Calórica (`objetivos.html`)**: Implementar ecuación Mifflin-St Jeor, tipos de dieta, sliders de macros con candado de bloqueo y suma invariante al `100%`, baremo deslizante `-25%..+25%` y objetivo de agua.
- **S3.4 — Diario, Buscador/Escáner EAN, Detalle Escalable, Crear Alimento y Creador de Recetas (`nutricion.html` + vistas de biblioteca en `configuracion.html`)**: Implementar el anillo segmentado de calorías, comidas colapsables, tarjeta de hidratación con medida personalizada, escáner de cámara EAN/UPC, vista de detalle con escalado vivo (`×factor`), creación manual offline con los 9 micronutrientes opcionales y constructor de recetas multi-ingrediente.

### Criterios de Aceptación (Definition of Done — Sprint 3)
- [ ] Escaneo/consulta de un EAN no existente en DB local consulta OpenFoodFacts, lo almacena en PostgreSQL y la segunda consulta responde desde nuestra DB sin tráfico externo (verificado con test usando servidor HTTP mock de OFF).
- [ ] Si OpenFoodFacts devuelve timeout o el móvil está offline, el usuario puede crear el alimento manualmente y añadirlo al Desayuno sin errores ni pérdida de datos.
- [ ] Invariante matemática probada con property/unit tests: al mover cualquier slider de macros con o sin macro bloqueado, `protePct + carbsPct + fatsPct == 100` en todos los casos borde.
- [ ] Escalado de recetas y alimentos cuadra calorías, 3 macros y 9 micronutrientes tanto en `view-food-detail` como en los totales del diario.

---

## Sprint 4 — Módulo Gym Parte 1: Catálogo `wger` Offline, Biblioteca y Planificador

### Tareas Atómicas
- **S4.1 — Contrato OpenAPI Training (Catálogo y Planes)**: Definir esquemas de `exercises`, `training_plans`, `training_plan_days`, `workout_templates` y endpoints de lectura incremental del catálogo base.
- **S4.2 — Job de Ingesta `wger REST API v2` (`cmd/worker`) y Módulo Go `training` (Fase Catálogo)**: Implementar importador idempotente desde `wger` hacia PostgreSQL normalizando equipamiento, músculos primarios/secundarios e idioma, más reglas de negocio de límites gratuitos (`6` ejercicios personales, `4` entrenos guardados) desacopladas tras `EntitlementPort`.
- **S4.3 — Biblioteca Gym y Mapa Anatómico SVG 100% Offline (`gym/biblioteca/biblioteca.html`)**: Implementar las 3 pestañas (*Ejercicios, Planes, Entrenos*), buscador + filtros musculares, creador de ejercicio personal, vista de detalle con `IronAnatomySvgMap` coloreando músculos primarios (`#D2F85E`) y secundarios (`#6A8A30`) sin conexión a internet, y modal informativo `IRON VIP`.
- **S4.4 — Tu Plan y Más Planes (`gym/plan/plan.html` y `gym/plan/planes.html`)**: Implementar carrusel centrado con peek de los días de la semana, catálogo de planes oficiales IRON filtrables, duplicación de planes y editor completo de planes por días (`L..D`), enfoque y duración, con activación inmediata offline.

### Criterios de Aceptación (Definition of Done — Sprint 4)
- [ ] El comando `go run ./cmd/worker sync-wger` ingesta ejercicios de forma idempotente (ejecutarlo dos veces no genera duplicados ni rompe referencias existentes).
- [ ] En modo avión total, el usuario puede buscar ejercicios del catálogo, abrir el mapa anatómico frontal/trasero SVG, crear un plan semanal personalizado, activarlo y ver actualizado el carrusel de *Tu plan*.
- [ ] Los límites del plan gratuito (`6` ejercicios propios y `4` entrenos personalizados) se validan tanto en el caso de uso local de Flutter como en el backend Go al sincronizar.

---

## Sprint 5 — Módulo Gym Parte 2: Sesión de Entreno en Vivo/Libre, PRs, Perfil y Comunidad

### Tareas Atómicas
- **S5.1 — Contrato OpenAPI Sesiones, PRs y Comunidad**: Definir esquemas para `workout_sessions`, `workout_sets`, `personal_records` y endpoints sociales (`/api/v1/training/explore`, perfiles de atletas, follow/unfollow, likes, comentarios y clonar rutina publicada).
- **S5.2 — Motor de Entrenamiento en Vivo y Entreno Libre (`gym/libre` + `plan.html` Vista 2)**: Diseñar e implementar con fidelidad absoluta a `DESIGN_TOKENS.md` la pantalla activa de entrenamiento: temporizador de sesión persistente ante paso a segundo plano, añadir/reordenar ejercicios, registro de series (`kg`, `reps` o `tiempo`), marca de serie completada con disparo automático del cronómetro de descanso configurable, historial de marca previa por ejercicio y cálculo automático de **PRs** (1RM estimado / peso máximo / volumen) al finalizar sesión.
- **S5.3 — Perfil Deportivo Propio y Estadísticas Anuales (`gym/perfil/perfil.html`)**: Implementar cabecera con `@handle` copiable, selector de avatar (galería + 5 presets vectoriales IRON), cuadrícula 3×N de sesiones realizadas, vista de detalle de sesión histórica, lista de *Seguidores/Siguiendo* y pestaña **Estadísticas** con Heatmap anual estilo GitHub (`--hm-0..4`), inspector diario y barras mensuales.
- **S5.4 — Explorar Comunidad (`gym/explorar/buscador.html`)**: Implementar buscador reactivo de atletas por especialidad, carrusel *Sugeridos para ti*, feed `Siguiendo | Descubrir`, detalle de publicación con comentarios y acción *Guardar rutina en mi biblioteca*, y vista de perfil de otro atleta.

### Criterios de Aceptación (Definition of Done — Sprint 5)
- [ ] Una sesión de entrenamiento iniciada sin internet persiste cada serie en Drift en tiempo real; si la app se cierra forzosamente a mitad del entreno, al reabrirla recupera la sesión activa intacta con el cronómetro exacto basado en timestamps monotónicos/UTC.
- [ ] Finalizar una sesión recalcula automáticamente PRs, actualiza el Heatmap anual de actividad, descuenta/completa el día correspondiente en *Tu plan* y encola la sesión en `sync_outbox`.
- [ ] Guardar una rutina desde una publicación de *Explorar* crea una `workout_template` local sincronizable respetando los límites del tier del usuario.

---

## Sprint 6 — Módulo Resumen Integral, Puertos Fase 2, Auditoría Global y Release Candidate

### Tareas Atómicas
- **S6.1 — Módulo `summary` y Pantalla Resumen Día/Semana (`resumen/resumen.html`)**: Implementar el motor de agregación local en Drift (respaldado por proyección en Go `/api/v1/summary`) que combina calorías ingeridas (`nutrition`), TMB basal (`users` + `objetivos`), gasto deportivo real de sesiones completadas (`training`) y pasos diarios, renderizando las vistas **Día** y **Semana** y el Bottom Sheet *Conexión con Salud*.
- **S6.2 — Sincronización Reactiva del Hub Principal**: Conectar los 3 bloques en vivo de `pantalla_principal.html` (*Resumen general*, *Nutrición*, *Gym*) a los streams reales combinados de Drift para que reflejen al instante cualquier comida, peso o serie completada.
- **S6.3 — Cableado Limpio de Puertos de Fase 2 (Sin Acoplamiento)**: Verificar interfaces `HealthBridgeService` (lista para Apple HealthKit / Health Connect) y `EntitlementService` + endpoint reservado de webhook (listo para RevenueCat), garantizando degradación elegante y mensajes claros en la UI actual.
- **S6.4 — Hardening de Producción, Rendimiento y Auditoría Final (`sprint-auditor`)**: Pruebas de estrés con `10.000+` series y `365` días de diario nutricional en Drift (índices SQLite optimizados, `< 16ms` por frame), auditoría completa de seguridad OWASP Mobile/API, limpieza de fugas de memoria/streams y tests de integración punta a punta.

### Criterios de Aceptación (Definition of Done — Sprint 6)
- [ ] El Balance Neto en `Resumen` (`Ingerido − [Basal + Deporte + Pasos]`) coincide exactamente entre el Hub, el Diario de Nutrición, el Historial de Gym y la vista semanal.
- [ ] Cobertura de tests `>= 80%` en casos de uso/servicios de dominio (Go y Dart) y `100%` de caminos críticos de sincronización offline-first probados automáticamente.
- [ ] Cero warnings en `golangci-lint` / `go vet`, cero issues en `flutter analyze --fatal-infos`, cero `TODO` huérfanos en el código y auditoría `sprint-auditor` aprobada sin hallazgos críticos ni altos.

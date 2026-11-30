# IRON — Arquitectura de Software de Producción (`ARCHITECTURE.md`)

## 1. Visión Arquitectónica y Principios Rectores

**IRON** es una plataforma móvil nativa multiplataforma (iOS y Android) de nutrición de precisión, entrenamiento de fuerza y balance energético integral. Su arquitectura responde a cinco principios innegociables:

1. **Local-First / Offline-First Real (Latencia Cero en UI)**: El usuario entrena en gimnasios sin cobertura y registra comidas al instante. La interfaz jamás bloquea esperando la red: **SQLite local (Drift)** es la única fuente de verdad (*Single Source of Truth*) para la capa de presentación.
2. **Coste de Infraestructura y Licencias \$0 en Fase 1**: Sin BaaS propietarios de pago (Firebase/Supabase Pro/Algolia). Sincronización propia sobre HTTP/JSON idempotente, PostgreSQL 16 autoalojable y catálogos alimentados por APIs abiertas gratuitas (**wger REST API v2** y **OpenFoodFacts API v2**) cacheadas en nuestra propia base de datos.
3. **Contract-First (`OpenAPI 3.1`)**: Ningún endpoint en Go ni cliente en Flutter se escribe sin actualizar y validar primero `/contracts/openapi.yaml`.
4. **Fronteras Modulares Estrictas**: Monolito modular en Go preparado para incorporar dominios futuros (`ai_coach`, `endurance`) y puertos desacoplados en cliente/servidor para Fase 2 (**Apple HealthKit**, **Android Health Connect**, **RevenueCat**).
5. **Integridad Temporal y de Identidad**: Identificadores **UUIDv7** ordenables lexicográficamente generados en cliente, marcas temporales UTC truncadas explícitamente a **milisegundos (`TIMESTAMPTZ(3)` / epoch ms)** para evitar divergencias entre SQLite y PostgreSQL, y borrado lógico universal (`deleted_at`).

---

## 2. Topología del Monorepo

```text
/
├── .agent/                         # Gobernanza Antigravity (rules, skills, workflows)
├── .github/workflows/              # Pipelines CI (ci-backend.yml, ci-mobile.yml)
├── .gitattributes                  # Normalización multiplataforma LF (design/** intacto)
├── Makefile                        # Orquestación unificada de desarrollo, migraciones y CI
├── contracts/
│   └── openapi.yaml                # Contrato único OpenAPI 3.1 (fuente de verdad API)
├── design/                         # Prototipos HTML/CSS/JS originales (solo lectura; migrados desde /INTERFACES)
├── docs/
│   ├── ARCHITECTURE.md             # Este documento
│   ├── DESIGN_TOKENS.md            # Sistema de diseño e inventario de pantallas
│   ├── SPRINTS.md                  # Hoja de ruta Sprints 0–6 y Definition of Done
│   └── adr/                        # Architecture Decision Records (ADR-001..004+)
├── infra/
│   └── docker-compose.yml          # PostgreSQL 16 + API Go reproducible local
├── backend/                        # Go 1.23+ Modular Monolith
│   ├── cmd/
│   │   ├── api/main.go             # Servidor HTTP principal
│   │   └── worker/main.go          # CLI/Job de ingesta inicial y refresco wger / tareas diferidas
│   ├── internal/
│   │   ├── platform/               # Infra transversal: config, logger (slog), db pool (pgx/v5), http middleware, jwt, clock
│   │   └── modules/
│   │       ├── auth/               # Registro, login, refresh tokens rotativos, OAuth Apple/Google, password reset
│   │       ├── users/              # Perfil físico (SI), comidas diarias 2..6+, peso e IMC, preferencias/unidades, entitlements
│   │       ├── nutrition/          # Catálogo propio + caché OFF, recetas, diario de ingestas, hidratación, objetivos Mifflin-St Jeor
│   │       ├── training/           # Catálogo wger + ejercicios propios, planes 7d, entrenos personalizados, sesiones/series, PRs, heatmap
│   │       ├── social/             # @handle público, perfiles de atletas, seguidores, feed (workout_posts), likes, comentarios, clonar rutina
│   │       ├── sync/               # Orquestador idempotente /api/v1/sync/push y /api/v1/sync/pull (cursores TIMESTAMPTZ(3))
│   │       └── summary/            # Proyecciones agregadas Día/Semana (Hub, Balance Basal+Deporte+Pasos)
│   ├── sql/
│   │   ├── migrations/             # Migraciones SQL secuenciales gestionadas con goose
│   │   └── queries/                # Consultas anotadas compiladas por sqlc
│   ├── sqlc.yaml                   # Configuración global de generación tipada sqlc
│   └── Dockerfile                  # Imagen multi-stage mínima para capa gratuita
└── mobile/                         # Aplicación Flutter (iOS / Android)
    ├── assets/
    │   ├── fonts/Inter/            # Pesos 400, 500, 600, 700, 800 empaquetados offline
    │   └── svg/                    # Logotipo IRON, anatomía muscular frontal/trasera, avatares preset
    └── lib/
        ├── core/                   # IronTheme (core/theme/iron_theme.dart), Drift DB, SyncEngine, Dio, GoRouter
        └── features/
            ├── auth/               # Login, Registro, Recuperación, Bloqueo biométrico (Face ID / Huella)
            ├── hub/                # Pantalla Principal + Bottom Sheet de Cuenta
            ├── summary/            # Resumen Día/Semana + Puerto abstracto de Salud
            ├── nutrition/          # Diario, Buscador/Escáner, Detalle/Escalado, Crear Alimento, Recetas, Objetivos, Peso/Perfil, Ajustes
            ├── training/           # Tu Plan, Más Planes, Sesión en Vivo/Libre, Biblioteca + Mapa SVG, Estadísticas/Heatmap
            └── social/             # Explorar Comunidad, Feed, Comentarios, Seguidores y Perfil Público de Atleta
```

---

## 3. Vista C4 — Contenedores y Flujo de Datos

```mermaid
flowchart LR
    subgraph Mobile["Cliente Móvil Flutter (iOS / Android)"]
        UI["Widgets UI<br/>(IronTheme / Design Tokens)"]
        RP["Riverpod Notifiers &<br/>StreamProviders"]
        UC["Domain UseCases"]
        REPO["Offline-First Repositories"]
        DRIFT[("Drift SQLite<br/>Tablas Dominio + sync_outbox")]
        SYNC_M["SyncWorker<br/>(Connectivity + Backoff)"]
    end

    subgraph Backend["Backend Go 1.23+ (Monolito Modular)"]
        CHI["Chi Router + JWT/RateLimit Middleware"]
        MOD_AUTH["auth"]
        MOD_USERS["users"]
        MOD_NUTRI["nutrition"]
        MOD_TRAIN["training"]
        MOD_SOC["social"]
        MOD_SYNC["sync"]
        MOD_SUM["summary"]
    end

    subgraph Storage["Persistencia"]
        PG[("PostgreSQL 16<br/>UUIDv7 + TIMESTAMPTZ(3)")]
    end

    subgraph External["APIs Abiertas Gratuitas"]
        OFF["OpenFoodFacts API v2<br/>(Barcode & Text Search)"]
        WGER["wger REST API v2<br/>(Exercises & Muscle SVGs)"]
    end

    UI -->|Observa Streams| RP
    RP -->|Ejecuta| UC
    UC --> REPO
    REPO <-->|Lectura/Escritura Transaccional| DRIFT
    SYNC_M <-->|Drena outbox / Aplica deltas| DRIFT
    SYNC_M <-->|HTTPS Dio: /sync/push & /sync/pull| CHI
    REPO -.->|Búsqueda online opcional L2| CHI

    CHI --> MOD_AUTH & MOD_USERS & MOD_NUTRI & MOD_TRAIN & MOD_SOC & MOD_SYNC & MOD_SUM
    MOD_SOC -->|Read/Clone Ports| MOD_USERS & MOD_TRAIN
    MOD_SYNC -->|Interfaces de Servicio| MOD_USERS & MOD_NUTRI & MOD_TRAIN
    MOD_SUM -->|Interfaces de Lectura| MOD_USERS & MOD_NUTRI & MOD_TRAIN
    MOD_AUTH & MOD_USERS & MOD_NUTRI & MOD_TRAIN & MOD_SOC & MOD_SYNC --> PG
    MOD_NUTRI -->|Fallback Nivel 2 + Cache-Aside| OFF
    MOD_TRAIN -->|Job de Ingesta / Semilla| WGER
```

---

## 4. Arquitectura Frontend: Flutter Feature-First + Clean Architecture

### 4.1 Capas por Feature (`lib/features/<feature>/`)
Cada módulo funcional se divide estrictamente en tres capas internas:
- **`domain/`** (Dart puro, sin dependencias de Flutter ni paquetes de IO):
  - `entities/`: Modelos inmutables (`freezed` o clases `final` con igualdad por valor).
  - `repositories/`: Contratos abstractos (`abstract interface class NutritionRepository`).
  - `usecases/`: Reglas de negocio puras y testeables en milisegundos (ej. `CalculateMifflinStJeorUseCase`, `AutoBalanceMacrosUseCase`, `ScaleFoodNutrientsUseCase`, `DetectPersonalRecordUseCase`).
- **`data/`**:
  - `local/`: DAOs de **Drift** con consultas SQL compiladas y verificadas en tiempo de build.
  - `remote/`: Clientes **Dio** generados/alineados con `openapi.yaml` (usados exclusivamente por `SyncWorker` o búsquedas remotas explícitas con fallback offline).
  - `repositories/`: Implementación concreta que **escribe en Drift + inserta operación en `sync_outbox` dentro de una única transacción SQLite**.
- **`presentation/`**:
  - `providers/`: `StreamNotifier` / `AsyncNotifier` de **Riverpod** suscritos a los `watch*()` de Drift.
  - `screens/` y `widgets/`: Widgets desacoplados que consumen exclusivamente el estado de Riverpod y aplican `DESIGN_TOKENS.md`.

### 4.2 Gestión de Navegación (`GoRouter`)
- Árbol declarativo con `StatefulShellRoute.indexedStack` independiente para:
  - `/auth` (`login`, `register`) con redirección reactiva basada en el estado de sesión segura (`flutter_secure_storage`).
  - `/hub` (pantalla raíz `pantalla_principal.html`).
  - `/summary` (`resumen.html`).
  - `/nutrition` (Shell de 4 ramas: `profile`, `goals`, `diary`, `settings` + rutas hijas a pantalla completa como `food-picker`, `food-detail`, `create-food`, `create-recipe`, `weight-evolution`).
  - `/gym` (Shell de 5 ramas: `plan`, `explore`, `live-workout`, `library`, `profile` + rutas hijas `more-plans`, `plan-editor`, `exercise-detail`, `post-detail`, `athlete-profile`).

---

## 5. Arquitectura Backend: Monolito Modular en Go 1.23+

### 5.1 Stack Tecnológico
- **Lenguaje**: Go `1.23+` (aprovechando iteradores estándar, `log/slog` estructurado y mejoras de enrutado/contexto).
- **Router HTTP**: `go-chi/chi/v5` con middlewares de Request-ID, `slog` estructurado, recuperación de pánicos, CORS estricto, compresión, timeouts de contexto y Rate Limiting por IP/usuario.
- **Acceso a Datos**: `jackc/pgx/v5` (`pgxpool`) + **`sqlc`** (cero reflexión ORM, cero queries dinámicas inseguras, tipado estático 1:1 con SQL).
- **Migraciones**: **`goose`** con migraciones versionadas SQL en `/backend/sql/migrations/`.

### 5.2 Aislamiento de Módulos (`/backend/internal/modules/`)
Cada módulo es autónomo y posee la estructura interna:
```text
modules/<module>/
├── ports.go            # Interfaces públicas exportadas para otros módulos (Service contracts + DTOs de dominio)
├── service.go          # Lógica de negocio (recibe context.Context y repositorios propios)
├── http_handler.go     # Adaptador Chi: decodificación JSON, validación de entrada y mapeo de errores HTTP
└── internal/
    ├── repo/           # Implementación PostgreSQL privada del módulo
    └── db/             # Código autogenerado por sqlc (INACCESIBLE desde otros módulos gracias al paquete internal/)
```
> **Garantía compilada por el lenguaje Go**: Al ubicar `repo` y `db` dentro de `modules/<name>/internal/`, el propio compilador de Go impide físicamente que otro módulo importe consultas o tablas ajenas. Toda colaboración inter-módulo (por ejemplo, `sync` aplicando mutaciones en `nutrition` y `training`, o `summary` leyendo totales del día) ocurre exclusivamente a través de las interfaces definidas en `ports.go` inyectadas en `cmd/api/main.go`.

### 5.3 Escalabilidad hacia Nuevos Dominios (`ai_coach`, `endurance`)
Para añadir en el futuro `internal/modules/ai_coach` (recomendaciones adaptativas de macros/volumen) o `internal/modules/endurance` (running/ciclismo GPS), basta con implementar sus propios paquetes consumiendo los `ReadPorts` de `users`, `nutrition`, `training` y `summary`, registrando sus rutas en Chi y sus manejadores de entidad en el registro polimórfico de `sync`, **sin modificar una sola línea de SQL ni lógica interna de los módulos existentes**.

---

## 6. Modelo de Datos PostgreSQL 16 y Precisión Temporal

### 6.1 Convenciones Universales de Esquema y Unidades SI
Todas las tablas sincronizables cumplen el mismo contrato estructural:
- `id UUID PRIMARY KEY`: **UUIDv7** generado en el cliente móvil al crear el registro (garantiza localidad de índice B-Tree en PostgreSQL y orden cronológico aproximado sin coordinación previa con el servidor).
- `user_id UUID NOT NULL REFERENCES users(id)`: Aislamiento multi-tenant estricto validado en cada query `sqlc` (`WHERE id = $1 AND user_id = $2`).
- `created_at TIMESTAMPTZ(3) NOT NULL` y `updated_at TIMESTAMPTZ(3) NOT NULL`: Timestamp UTC truncado a milisegundos (`date_trunc('milliseconds', ...)`), equivalente exacto al `INTEGER` epoch-ms almacenado en SQLite/Drift.
- `deleted_at TIMESTAMPTZ(3) NULL`: Borrado lógico (*tombstone*) indispensable para propagar eliminaciones a otros dispositivos del usuario durante `/sync/pull`.
- `version INT NOT NULL DEFAULT 1`: Versión monotónica incremental de la entidad para auditoría y control optimista complementario a LWW.
- **Unidades Base Exclusivas en Sistema Internacional (SI)**: Todas las columnas numéricas de peso corporal y cargas (`kg`), estatura (`cm`), porciones de alimentos/nutrientes (`g` o `mg` en minerales) e hidratación (`ml`), así como energía (`kcal`), se persisten y transportan **exclusivamente en SI** tanto en PostgreSQL como en Drift. Las preferencias Métrico/Imperial de `configuracion.html` (`lb`, `ft/in`, `oz`, `fl oz`, `kJ`) actúan **únicamente como formateadores/conversores en la capa de presentación de Flutter**, eliminando errores de redondeo acumulados.

### 6.2 Dominios de Tablas Principales
- **`auth` & `users`**: `users`, `auth_identities` (email/password Argon2id + Apple/Google `sub`), `refresh_tokens` (hash SHA-256, rotación y detección de reuso), `password_reset_tokens`, `user_profiles` (sexo, fecha nacimiento/edad, altura en `cm`, peso objetivo en `kg`, preferencias de unidades/recordatorios), `user_meal_slots` (comidas diarias configurables `2..6+` con nombres editables), `weight_entries` (peso en `kg`, fecha/hora, etiqueta de contexto, nota), `user_entitlements` (plan `free` vs `vip`, cuotas máximas validadas obligatoriamente en servidor: `6` ejercicios propios y `4` entrenos personalizados en `free`).
- **`nutrition`**: `foods` (`source`: `system`, `openfoodfacts`, `community`, `user`; `barcode` indexado; `base_amount_g` / `unit`, 3 macros obligatorios + 9 micronutrientes opcionales: azúcares, fibra, grasas sat/mono/poli/trans, sal, sodio, colesterol), `recipes`, `recipe_ingredients`, `nutrition_goals` (kcal, dieta, % macros, bloqueo de macro, parámetros Mifflin-St Jeor, `water_goal_ml`), `diary_entries` (ingestas por fecha y `meal_slot_id`), `water_logs` (registros en `ml` y paso configurable).
- **`training`**: `exercises` (`source`: `wger`, `user`; `wger_id`, equipamiento, músculo primario, músculos secundarios para mapa SVG frontal/trasero, `tracking_type`, notas), `training_plans` (7 días, sistema + propios), `training_plan_days`, `workout_templates` (entrenos personalizados), `workout_template_exercises`, `workout_sessions` (sesiones activas/libres y completadas, inicio/fin, volumen total en `kg`, kcal), `workout_sets` (serie, `weight_kg`, reps, `duration_sec`, RPE, `is_warmup`, `is_pr`), `personal_records`.
- **`social` (100% desacoplado de `training`)**: Perfil público por `@handle` único *case-insensitive* (`LOWER(handle)`), `athlete_follows`, `workout_posts` (snapshot/referencia de sesión publicada), `post_likes`, `post_comments` y puerto de clonado de rutina publicada hacia la biblioteca privada del usuario (respetando `user_entitlements`).
- **`sync`**: `sync_idempotency_log` (`operation_id UUID PRIMARY KEY`, `user_id`, `processed_at`) y cursores compuestos `(TIMESTAMPTZ(3), UUID)` sobre `(updated_at, id)` para paginación determinista en `/api/v1/sync/pull`.

---

## 7. Estrategia Offline-First 100% Gratuita (Drift + Outbox + Push/Pull)

### 7.1 Tabla Local `sync_outbox` en Drift
Cada mutación del usuario en Flutter ejecuta una transacción local atómica:
1. Actualiza/inserta/marca `deleted_at` en la tabla de dominio de Drift (la UI reacciona en `< 5 ms`).
2. Inserta o compacta un registro en `sync_outbox`:
   - `operation_id` (`TEXT` UUIDv7 único por intento lógico)
   - `entity_type` (`TEXT`: ej. `'weight_entry'`, `'diary_entry'`, `'workout_session'`)
   - `entity_id` (`TEXT` UUIDv7 del registro afectado)
   - `op_type` (`TEXT`: `'UPSERT'` | `'DELETE'`)
   - `payload_json` (`TEXT` serializado con timestamps en epoch-ms UTC)
   - `client_updated_at_ms` (`INTEGER`)
   - ` depends_on_entity_id` (`TEXT NULL` para respetar orden topológico de claves foráneas: ej. un `custom_food` se envía siempre antes que el `diary_entry` que lo referencia)
   - `retry_count` (`INTEGER DEFAULT 0`), `last_error` (`TEXT NULL`), `status` (`'PENDING' | 'IN_FLIGHT' | 'FAILED_PERMANENT'`).

### 7.2 Protocolo de Sincronización (`/api/v1/sync/push` y `/api/v1/sync/pull`)

```mermaid
sequenceDiagram
    participant App as Flutter (Drift + SyncWorker)
    participant API as Go Sync Module
    participant DB as PostgreSQL 16

    Note over App: Usuario registra serie o comida sin conexión
    App->>App: TX Local: Tabla Dominio + sync_outbox (UUIDv7, epoch_ms)
    Note over App: Recupera conectividad (o trigger periódico)
    App->>API: POST /api/v1/sync/push (lote ordenado topológicamente <= 100 ops)
    API->>DB: Verifica operation_id en sync_idempotency_log
    API->>DB: Upsert condicional LWW (WHERE incoming.updated_at >= current.updated_at)
    DB-->>API: Resultados por operation_id (applied | stale_ignored | validation_error)
    API-->>App: 200 OK { acked_ids, server_conflicts_snapshot }
    App->>App: Borra acked_ids de sync_outbox (y reconcilia si stale_ignored)

    App->>API: GET /api/v1/sync/pull?cursor=<last_server_seq>&limit=200
    API->>DB: SELECT deltas WHERE user_id=$1 AND server_seq > $cursor ORDER BY server_seq ASC
    DB-->>API: Lote de entidades + tombstones (deleted_at != NULL) + next_cursor
    API-->>App: 200 OK { changes, next_cursor, has_more }
    App->>App: TX Local: Aplica cambios (respetando entidades aún pendientes en outbox) y guarda cursor
```

### 7.3 Reglas de Resolución de Conflictos
- **Idempotencia total**: Si la respuesta HTTP de `/sync/push` se pierde por corte de red tras el `COMMIT` en PostgreSQL, el reintento con el mismo `operation_id` devuelve `applied` inmediatamente sin duplicar datos.
- **Last-Write-Wins (LWW) a nivel de entidad**: Gana el mayor `updated_at` (con precisión de milisegundo UTC). En caso de empate exacto de milisegundo, desempata determinísticamente el `operation_id` lexicográfico mayor.
- **Protección de Outbox Local durante Pull**: Al aplicar `/sync/pull`, Drift nunca sobrescribe localmente una fila que todavía tenga operaciones `PENDING` más recientes en `sync_outbox`.

---

## 8. Integraciones Externas Gratuitas y Puertos de Fase 2

### 8.1 Catálogo de Ejercicios — `wger REST API v2` (100% Offline-Ready)
- **Ingesta en Servidor (`cmd/worker`)**: Un comando idempotente consulta `https://wger.de/api/v2/` (`exerciseinfo`, `muscle`, `equipment`, traducciones `es`/`en`), normaliza nombres, mapea grupos musculares al modelo anatómico de IRON (*Pecho, Espalda, Pierna/Cuádriceps/Isquios/Glúteo, Hombro, Brazos/Bíceps/Tríceps, Core*) y persiste el catálogo curado en PostgreSQL (`exercises` con `source = 'wger'`).
- **Assets Offline**: Las siluetas anatómicas vectoriales SVG (`IronAnatomySvgMap`) viajan empaquetadas dentro del binario de Flutter (`assets/svg/anatomy/`), eliminando cualquier dependencia de red para visualizar músculos primarios y secundarios. Las miniaturas ilustrativas de wger opcionales se sirven desde caché estática propia con `CachedNetworkImage` persistente en disco.
- **Sincronización al Móvil**: El catálogo base de ejercicios se descarga incrementalmente por `/sync/pull` (o semilla SQLite pre-poblada en el primer arranque), permitiendo buscar y crear rutinas en modo avión desde el minuto uno.

### 8.2 Catálogo de Alimentos — Cascada de 3 Niveles (Estilo *Macros*)
Cuando el usuario busca por texto o escanea un código de barras EAN-8 / EAN-13 / UPC (`mobile_scanner` gratuito en Flutter):

1. **Nivel 1 — Base de Datos Propia y Comunitaria (Local Drift -> PostgreSQL)**:
   - Primero consulta instantáneamente en Drift (`Mis Alimentos` + alimentos cacheados previamente en el dispositivo).
   - Si hay red, consulta `GET /api/v1/nutrition/foods/search?q=...` o `/barcode/{code}` sobre nuestra tabla `foods` en PostgreSQL (índices `GIN pg_trgm` para texto en español y `B-Tree` único para `barcode`).
2. **Nivel 2 — Fallback Transparente a `OpenFoodFacts API v2` con Auto-Caché**:
   - Si el código de barras o término no existe en nuestra PostgreSQL, el módulo `nutrition` de Go invoca `https://world.openfoodfacts.org/api/v2/product/{barcode}.json` (con `User-Agent: IRONApp/1.0` oficial requerido por OFF y timeout estricto de `3.5s`).
   - Normaliza `nutriments` (`energy-kcal_100g`, `proteins_100g`, `carbohydrates_100g`, `fat_100g`, `sugars_100g`, `fiber_100g`, `saturated-fat_100g`, `salt_100g`, `sodium_100g`), guarda automáticamente el producto en nuestra tabla `foods` (`source = 'openfoodfacts'`) y lo retorna al móvil. El segundo usuario que escanee ese mismo producto lo recibirá en `< 15 ms` desde Nivel 1.
3. **Nivel 3 — Creación Manual Offline de Alimentos y Recetas**:
   - Si el producto no existe en OFF o el usuario carece de conexión, la app abre `view-create-food` pre-rellenando el código de barras escaneado, permitiendo guardarlo en Drift al instante y sincronizarlo después vía `sync_outbox`.

### 8.3 Preparación Arquitectónica para Fase 2 (Sin Implementar en Fase 1)
Sin escribir aún SDKs nativos de pago ni permisos de tienda innecesarios en el MVP, la arquitectura deja listos los **Puertos e Interfaces (Hexagonal Ports)**:
- **Salud (`HealthSyncPort` en Flutter + `external_source` en `weight_entries` / `daily_activity`)**:
  - Interfaz `abstract interface class HealthBridgeService` con implementación `NoOpHealthBridgeService` en Fase 1 (conectada a los toggles visuales de `resumen.html` y `configuracion.html`). En Fase 2 se inyectará `HealthKitHealthConnectAdapter` (paquete `health`) sin tocar casos de uso ni UI.
- **Suscripciones (`EntitlementService` en Go y Flutter — RevenueCat Ready)**:
  - Las reglas Freemium detectadas en los prototipos (`FREE_EX_LIMIT = 6` ejercicios propios, `FREE_WORKOUT_LIMIT = 4` entrenos personalizados, modal `IRON VIP`) consultan una tabla/entidad `user_entitlements` (`tier: 'free' | 'vip'`, `valid_until`). En Fase 2, un webhook `POST /api/v1/webhooks/revenuecat` actualizará `user_entitlements` sin refactorizar ni el frontend ni los módulos `training`/`nutrition`.

---

## 9. Seguridad, Observabilidad y Estándares de Producción

- **Autenticación**: Contraseñas hasheadas con **Argon2id**; `Access Token` JWT de corta vida (`15 min`, firmado con EdDSA/HS256) + `Refresh Token` opaco rotativo (`30 días`) almacenado en `Keychain` (iOS) / `EncryptedSharedPreferences` (Android) mediante `flutter_secure_storage`.
- **Cierre de Sesión Seguro**: Al ejecutar logout, Flutter cancela todos los `Timer`, `StreamSubscription` y `SyncWorker`, purga `flutter_secure_storage` y limpia las tablas privadas de Drift (ver `/.agent/rules/03-sync-and-security.md`).
- **Autorización (Zero-Trust Ownership)**: Ningún endpoint acepta `user_id` desde el body como fuente de autoridad; siempre se extrae del contexto autenticado JWT y se pasa obligatoriamente a las queries `sqlc`.
- **Observabilidad**: Logs JSON estructurados (`slog`) con `request_id` propagado y endpoint `GET /api/v1/health` verificando conectividad real mediante ping al pool `pgx/v5`.

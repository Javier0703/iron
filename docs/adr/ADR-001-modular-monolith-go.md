# ADR-001: Backend en Go 1.23+ bajo Arquitectura de Monolito Modular

- **Estado**: Aceptado
- **Fecha**: 2026-11-30
- **Decisores**: Principal Software Architect / Tech Lead IRON

## Contexto y Problema

IRON abarca varios subdominios fuertemente relacionados pero con ritmos de evolución distintos: identidad (`auth`), perfil y antropometría (`users`), diario y catálogo nutricional (`nutrition`), entrenamiento y comunidad (`training`), motor de sincronización offline (`sync`) y analítica cruzada de balance energético (`summary`), además de futuros módulos previstos en el roadmap (`ai_coach`, `endurance`).

Arrancar con microservicios distribuidos introduciría sobrecoste operativo (redes internas, trazabilidad distribuida, transacciones eventuales, múltiples despliegues) incompatible con un equipo ágil y presupuesto de infraestructura optimizado. Por el contrario, un monolito tradicional en capas horizontales (`controllers/`, `models/`, `repositories/`) degenera rápidamente en acoplamiento espagueti donde cualquier query hace `JOIN` indiscriminado contra tablas de otros dominios.

## Decisión

Adoptamos un **Monolito Modular estricto en Go 1.23+** desplegado como un único binario HTTP (`chi/v5`) conectado a **PostgreSQL 16** mediante `pgx/v5` y consultas tipadas compiladas con **`sqlc`**, estructurado bajo `/backend/internal/modules/{auth,users,nutrition,training,sync,summary}`:

1. **Encapsulación forzada por el compilador**: Los repositorios y el código generado por `sqlc` de cada módulo residen dentro de `/backend/internal/modules/<modulo>/internal/{repo,db}`. El compilador de Go prohíbe nativamente que el módulo `A` importe cualquier paquete bajo `modules/B/internal/`.
2. **Comunicación por Interfaces de Servicio (`ports.go`)**: Un módulo solo expone contratos de dominio explícitos en su raíz (`Service` / `ReadPort`). La composición e inyección de dependencias ocurre exclusivamente en `cmd/api/main.go`.
3. **Cero ORM**: Todas las consultas SQL se escriben explícitamente y se compilan con `sqlc`, pasando siempre `context.Context` como primer argumento y gestionando el esquema con migraciones versionadas en `goose`.

## Alternativas Descartadas

- **Microservicios desde el día 1**: Latencia innecesaria en operaciones agregadas como `/sync/push` o `summary` y complejidad DevOps desproporcionada.
- **BaaS (Supabase / Firebase)**: Dependencia de proveedor (*vendor lock-in*), límites estrictos en capas gratuitas al escalar lecturas/escrituras de series de gimnasio y menor control sobre la lógica transaccional de sincronización e ingesta externa.
- **ORM dinámico (GORM)**: Penalización de rendimiento, ocultación de planes de ejecución SQL y riesgo de cargas perezosas o filtros `user_id` omitidos accidentalmente.

## Consecuencias

- **Positivas**: Despliegue trivial en un solo contenedor de ~20 MB de RAM; latencias sub-milisegundo entre módulos en memoria; posibilidad de extraer en el futuro un módulo intensivo (como `ai_coach`) a un servicio independiente reemplazando únicamente el adaptador de su interfaz en `ports.go`.
- **Negativas / Trade-offs**: Requiere disciplina para no hacer `JOIN` SQL cruzando tablas de distintos módulos salvo en vistas de lectura acordadas o mediante orquestación en aplicación; esta regla queda blindada en `/.agent/rules/01-go-backend.md`.

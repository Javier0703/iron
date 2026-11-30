# ADR-005: Módulo `social` Desacoplado, Unidades SI Canónicas y `entitlements` en Servidor

- **Estado**: Aceptado
- **Fecha**: 2026-11-30
- **Decisores**: Principal Software Architect / Tech Lead IRON

## Contexto y Problema

Al cerrar el diseño de esquemas y contratos del Sprint 0 surgieron tres riesgos de diseño:
1. Mezclar funcionalidades comunitarias (`@handle`, perfiles públicos, seguidores, feed `workout_posts`, likes, comentarios, clonado de rutinas) dentro de `training` acoplaría el dominio nuclear de entrenamiento offline a dinámicas de red social.
2. Permitir almacenar valores en unidades mixtas (`lb`, `oz`, `fl oz`, `ft/in`) en PostgreSQL o SQLite provocaría errores de redondeo acumulativos al cambiar preferencias en `configuracion.html` y cálculos inconsistentes de volumen o balance calórico.
3. Validar los límites del plan gratuito (`6` ejercicios propios y `4` entrenos personalizados) únicamente en Flutter permitiría evadirlos mediante peticiones directas a la API o payloads de `/sync/push`.

## Decisión

1. **Aislamiento del módulo `/backend/internal/modules/social`**: Se segrega `social` como séptimo módulo de primer nivel del Monolito Modular. `workout_posts` almacena un snapshot inmutable (`exercises_snapshot JSONB`) de la sesión compartida y el clonado de rutinas se coordina mediante interfaces en `ports.go`, manteniendo `training` 100% libre de dependencias sociales.
2. **Sistema Internacional (SI) Exclusivo en Persistencia y Transporte**: Todas las columnas físicas en PostgreSQL 16, Drift (SQLite) y `/contracts/openapi.yaml` emplean exclusivamente `kg`, `cm`, `g` (`mg` para sodio/colesterol), `ml` y `kcal`. Las preferencias de `user_preferences` (`lb`, `ft_in`, `oz`, `fl_oz`, `kj`) se aplican únicamente en formateadores de la capa de presentación de Flutter.
3. **Validación Server-Side de `user_entitlements`**: Se incorpora la tabla `user_entitlements` (`plan_tier: 'free' | 'vip'`, `max_custom_exercises = 6`, `max_custom_workouts = 4`) y la lógica de dominio en Go (`users.EntitlementQuota`) para que todos los endpoints de creación, clonado y `/sync/push` verifiquen la cuota en el servidor antes de persistir.

## Consecuencias

- **Positivas**: Cero deriva numérica al alternar entre Métrico e Imperial; independencia evolutiva entre `training` y `social`; preparación directa para conectar webhooks de RevenueCat en Fase 2 sobre `user_entitlements`.
- **Negativas / Trade-offs**: La capa de presentación de Flutter debe pasar siempre los inputs imperiales por conversores deterministas hacia SI antes de invocar cualquier `UseCase`.

---
trigger: always_on
description: Reglas de arquitectura Flutter Offline-First con Drift como única fuente de verdad y fidelidad visual estricta a DESIGN_TOKENS.md.
---

# 02 — Reglas de Frontend Flutter (`Offline-First & Design Fidelity`)

Aplicable a todo código bajo `/mobile/` y referencias en `/design/` (actualmente `/INTERFACES/`):

## 1. Drift como Única Fuente de Verdad (*Single Source of Truth*)
- **Prohibición absoluta de llamadas HTTP desde UI**: Ningún `Widget`, `Screen`, `Controller` ni `Notifier` de presentación puede importar `dio` ni invocar fuentes de datos remotas directamente.
- La UI **siempre lee de forma reactiva desde Drift (SQLite local)** mediante `Stream` expuestos por los repositorios y consumidos con `Riverpod` (`StreamProvider` / `StreamNotifier`).
- Toda creación, edición o borrado del usuario escribe primero en Drift y encola atómicamente la mutación en `sync_outbox` dentro de la **misma transacción SQLite**, logrando feedback visual en `< 16 ms` incluso en modo avión.
- Excepción controlada para búsqueda de catálogo Nivel 2 (ej. escaneo de código de barras nuevo): se invoca a través de un `UseCase` + `Repository` que cachea inmediatamente el resultado en Drift antes de emitirlo al stream de UI, ofreciendo fallback instantáneo al creador manual offline si no hay red.

## 2. Inmutabilidad de los Prototipos Originales
- **Prohibido modificar, sobrescribir, formatear o eliminar** cualquiera de los archivos HTML/CSS/JS o `logo.svg` originales de diseño (`/INTERFACES` -> `/design`). Son artefactos históricos de solo lectura.

## 3. Fidelidad Visual Estricta a `/docs/DESIGN_TOKENS.md`
- **Prohibido usar `Color(0xFF...)` mágicos o estilos `TextStyle` inline arbitrarios** fuera de `lib/core/theme/` y `lib/core/design_system/`.
- Todo componente debe consumir exclusivamente los tokens centralizados en `IronColors`, `IronTypography`, `IronRadii`, `IronSpacing`, `IronShadows` e `IronMotion` derivados de `/docs/DESIGN_TOKENS.md`:
  - Fondo general `#F6F7F4` (`canvas`), tarjetas `#FFFFFF` con borde `#ECEEE9`, Hero Cards `#141B17` con sub-bloques `#222B26` y acento primario `#D2F85E` (`accentLime`).
  - Tipografía local `Inter` empaquetada en assets (cero peticiones de fuentes por red en runtime).
  - **Cifras Tabulares Obligatorias**: Todo texto numérico dinámico (kcal, macros, gramos, kg, series, tiempos, porcentajes, fechas) DEBE incluir `const [FontFeature.tabularFigures()]`.
  - Curvas de animación ajustadas a `Cubic(0.22, 1.0, 0.36, 1.0)` y micro-interacción táctil sin parpadeos.

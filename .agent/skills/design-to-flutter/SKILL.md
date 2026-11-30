---
name: design-to-flutter
description: >-
  Use this skill whenever translating an HTML/CSS/JS prototype from /design (or /INTERFACES)
  into production Flutter screens and widgets in /mobile with pixel-accurate visual fidelity,
  reactive Drift/Riverpod state, and widget tests.
---

# Skill: `design-to-flutter` — De Prototipo HTML/CSS a Flutter de Producción

Activa y sigue este procedimiento paso a paso siempre que construyas o modifiques una pantalla, modal, bottom sheet o componente visual de **IRON** en Flutter.

---

## Paso 1: Inspección Completa del Prototipo Fuente (Solo Lectura)
1. Localiza el archivo HTML correspondiente en `/design/` (o `/INTERFACES/` antes de ejecutar el Sprint 0) y consúltalo en `/docs/DESIGN_TOKENS.md` (Sección 6). **Jamás modifiques el HTML original.**
2. Lee el archivo HTML completo dividiendo el análisis en tres bloques:
   - **Estructura DOM**: Identifica todas las vistas ocultas (`is-hidden` / `screen-view` / `artboard-*`), `BottomSheet` (`sheet-*`) y `Modal` (`modal-*`) dentro del mismo documento.
   - **Bloque `<style>` / `tailwind.config`**: Verifica si existen medidas específicas de layout, SVGs vectoriales inline (iconos, anillos, mapas anatómicos, sparklines) o animaciones particulares.
   - **Bloque `<script>`**: Extrae todas las **reglas de negocio, fórmulas matemáticas, validaciones inline, límites gratuitos (`FREE_LIMIT`) y micro-interacciones** programadas en el prototipo JS.

## Paso 2: Mapeo a `IronTheme` y Reutilización de Componentes
1. Reemplaza cualquier valor crudo CSS por su token oficial en `lib/core/design_system/` según `/docs/DESIGN_TOKENS.md`:
   - Superficies (`IronColors.canvas`, `card`, `hero`, `heroSub`), acentos (`accentLime`, `accentOlive`, `tintOlive`, `tintLavender`) y semánticos (`macroProteinBar`, `macroCarbs`, `macroFats`, `waterAccent`, `danger`).
   - Tipografías (`IronTypography.*`) asegurando **`FontFeature.tabularFigures()`** en el 100% de métricas numéricas, fechas y contadores.
   - Curva de animación maestra `const Cubic(0.22, 1.0, 0.36, 1.0)` y feedback táctil (`scale 0.98`).
2. Antes de crear un widget nuevo, verifica si ya existe en `lib/core/design_system/widgets/` (`IronModuleHeader`, `IronSubviewTopbar`, `IronHeroCard`, `IronPrimaryCtaButton`, `IronTextField`, `IronBottomSheet`, `IronFloatingToast`, `IronBottomTabBar`).
3. **Elimina artefactos exclusivos del mockup web**: No renderices el marco exterior `phone-frame` (`border: 6px`), ni el fondo `bg-stage`, ni la barra de estado falsa `9:41` ni el `home-indicator` dibujado a mano; en su lugar, usa `Scaffold` + `SafeArea` nativo respetando los insets reales de iOS y Android.

## Paso 3: Desacoplamiento Offline-First (`Drift -> Riverpod -> UI`)
1. Traslada toda fórmula o validación hallada en el `<script>` del HTML (ej. Mifflin-St Jeor, auto-balanceo 100% de macros, escalado `×factor` de alimentos, IMC, PRs) a clases puras en `features/<feature>/domain/usecases/` con tests unitarios propios.
2. Conecta la lectura de datos exclusivamente a un `StreamProvider` / `StreamNotifier` de Riverpod alimentado por consultas reactivas `watch*()` de **Drift**.
3. Conecta las acciones de guardado/borrado a casos de uso que actualicen Drift + `sync_outbox` atómicamente, mostrando confirmación mediante `IronFloatingToast` tal como hace el prototipo.

## Paso 4: Estados Exhaustivos y Accesibilidad
Verifica que la pantalla maneje explícitamente:
- **Estado vacío** (sin registros aún, manteniendo estética limpia IRON).
- **Estado de validación / error inline** (`#FDF1F1` + `#C93B3B`, mensajes idénticos en español a los del prototipo).
- **Adaptabilidad y Overflow**: Prueba mental y automáticamente con `MediaQuery` de anchos compactos (`360px` a `430px`) y escalado de texto `1.2x` (`Expanded` / `Flexible` / `TextOverflow.ellipsis` donde el CSS tenía `min-width: 0` y `truncate`).
- **Semántica**: Conserva equivalentes `Semantics` para los `aria-label` presentes en el HTML.

## Paso 5: Verificación Obligatoria con Widget Tests
1. Escribe tests en `test/features/<feature>/presentation/` cubriendo:
   - Renderizado fiel de titulares, KPIs tabulares y pestañas a partir de un stream mockeado/in-memory de Drift.
   - Disparo de validaciones de error al enviar formularios incompletos.
   - Interacción completa (abrir modal/sheet, guardar dato, comprobar actualización reactiva en pantalla).
2. Ejecuta `flutter analyze --fatal-infos` y `flutter test` verificando `0` errores antes de cerrar la tarea.

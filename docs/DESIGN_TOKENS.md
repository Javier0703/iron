# IRON — Design System Tokens & Screen Inventory (`DESIGN_TOKENS.md`)

> **Fuente de verdad visual**: Extraído directamente de los 12 prototipos HTML/CSS/JS y `logo.svg` ubicados actualmente en `/INTERFACES` (propuestos para moverse intactos a `/design` en el Sprint 0 como referencia inmutable de solo lectura).
> **Regla de ingeniería**: Ningún widget de Flutter en `/mobile` puede introducir colores hexadecimales arbitrarios, tipografías, radios o sombras fuera de los tokens aquí catalogados (ver `/.agent/rules/02-flutter-offline.md`).

---

## 1. Gobernanza y Armonización de Prototipos

Durante la auditoría del repositorio se detectaron dos implementaciones técnicas complementarias del mismo lenguaje visual **IRON**:

1. **Prototipos con Tailwind CDN (3 archivos)**: `login_register.html`, `pantalla_principal.html` y `resumen/resumen.html` definen sus tokens bajo `tailwind.config.theme.extend.colors.iron`.
2. **Prototipos con CSS Semántico Puro (9 archivos)**: Todos los submódulos de `gym/*` y `nutricion/*` definen propiedades personalizadas en `:root` (`--surface-hero`, `--accent-lime`, etc.) y clases reutilizables.

### Decisiones de Canonización Visual
- **Lima Volt Oficial**: Los 12 HTML utilizan `#D2F85E` (`--accent-lime`) tanto en botones CTA como en el isotipo vectorial inline de la letra **I** (mancuerna pixelada). El archivo aislado `INTERFACES/logo.svg` contiene `#D4F76B`; se establece **`#D2F85E`** como token canónico de producción (`IronColors.accentLime`), conservando `logo.svg` intacto como asset histórico.
- **Borde de Tarjeta**: `#ECEEE9` (`--border-card`, presente en 11 archivos) se canoniza como borde estándar sobre `#E6E9E1` (usado únicamente en inputs de `login_register.html`, que pasa a ser `IronColors.borderInput`).
- **Color de Error / Peligro**: `#C93B3B` (`--danger` en 7 archivos CSS) para acciones destructivas y alertas en módulos internos; `#D64545` (`iron.error` en Auth) se unifica bajo `IronColors.danger` (`#C93B3B`) con variante de validación `IronColors.formError` (`#D64545`) y fondo común `#FDF1F1` (`IronColors.dangerBg`).
- **Etiqueta 4.ª Pestaña de Nutrición**: En `nutricion/perfil/perfil.html` figura como `"Ajustes"`, mientras que en `nutricion.html`, `objetivos.html` y `configuracion.html` figura como `"Configuración"`. Se canoniza **`"Configuración"`**.
- **Barra Inferior de Gym (5 destinos)**: `gym/plan/plan.html` muestra una iteración previa de 4 pestañas (`Plan, Explorar, Libre, Perfil`), mientras que `planes.html`, `biblioteca.html`, `explorar/buscador.html` y `gym/perfil/perfil.html` consolidan la barra definitiva de **5 destinos**: **`Plan` · `Explorar` · `Libre` (botón central destacado) · `Biblioteca` · `Perfil`**.

---

## 2. Paleta de Colores Exacta

### 2.1 Superficies y Fondos (`IronSurfaceColors`)

| Token Semántico | Variable CSS / Tailwind | Valor Exacto | Uso en la Interfaz |
| :--- | :--- | :--- | :--- |
| `stageBackdrop` | `--bg-stage` / `iron.backdrop` | `#EAECE7` | Lienzo exterior de previsualización web (variantes `#ECEEE9`, `#ECEFE9`, `#E9ECE6`). No visible en viewport nativo móvil. |
| `canvas` | `--bg-canvas` / `iron.canvas` | `#F6F7F4` | Fondo principal de todas las pantallas (`Scaffold.backgroundColor`). |
| `card` | `--surface-card` / `iron.card` | `#FFFFFF` | Superficie de tarjetas blancas, inputs enfocados, filas agrupadas. |
| `cardHover` | hover inline | `#FAFBF8` | Estado hover/pressed sutil sobre filas y tarjetas blancas. |
| `hero` | `--surface-hero` / `iron.hero` | `#141B17` | Superficie oscura protagonista (Hero Cards, Toasts, Chips activos, Toggles activos). |
| `heroSub` | `--surface-hero-sub` / `iron.heroSub` | `#222B26` | Sub-tarjetas, píldoras y cajas de métricas anidadas dentro de una Hero Card oscura. |
| `heroElevated` | inline SVG/cards | `#202A24` / `#2B3630` / `#2E3A33` | Variantes de elevación media y bordes internos en tarjetas oscuras y mapas anatómicos. |
| `trackDark` | `--track-dark` | `#323D37` | Pista vacía de barras de progreso y anillos sobre fondo `#141B17`. |
| `brandBlack` | `--pill-brand` / `--brand-black` | `#000000` | Píldora superior de marca `IRON` / `← IRON`. |

### 2.2 Acentos de Marca y Tintes (`IronBrandColors`)

| Token Semántico | Variable CSS / Tailwind | Valor Exacto | Uso en la Interfaz |
| :--- | :--- | :--- | :--- |
| `accentLime` | `--accent-lime` / `iron.lime` | `#D2F85E` | Acento primario Volt-Lime: CTAs principales, letra `I` del logo, barras de progreso principales, texto activo sobre `#141B17`, botón central `Libre`. |
| `accentLimeHover` | `--accent-lime-hover` / `iron.limeHover` | `#C6EE4C` | Estado hover/pressed del botón CTA primario lima. |
| `accentOlive` | `--accent-olive` / `iron.olive` | `#5D7A28` | Acento verde oliva legible sobre fondos claros (badges, porcentajes positivos, links secundarios). |
| `accentMuscleSecondary` | `--accent-muscle-sec` | `#6A8A30` | Relleno SVG para músculos secundarios en el mapa anatómico (`biblioteca.html`). |
| `tintOlive` | `--tint-olive` / `iron.softOlive` | `#EFF2E6` | Fondo suave oliva para cajas de iconos (Nutrición), chips pasivos, botones circulares de cierre y pestaña activa en Bottom TabBar. |
| `tintOliveHover` | `--tint-olive-hover` | `#E3E8D6` | Hover de botones sobre `tintOlive` (variantes `#E4E9D7`, `#E2E7D8`). |
| `tintLavender` | `--tint-lavender` / `iron.softLavender` | `#F2EFF9` | Fondo suave lavanda para iconos del módulo Gym, píldora `@user` y alternancia de planes. |
| `accentLavenderDark` | inline Gym/VIP | `#5C469C` / `#6B4FC4` | Texto e iconografía de acento sobre superficies `tintLavender` (badges VIP/Pro). |

### 2.3 Texto, Bordes y Divisores (`IronContentColors`)

| Token Semántico | Variable CSS / Tailwind | Valor Exacto | Uso en la Interfaz |
| :--- | :--- | :--- | :--- |
| `textPrimary` | `--text-primary` / `iron.text` | `#141B17` | Titulares, cifras principales en tarjetas claras, etiquetas de inputs, home indicator. |
| `textSecondary` | `--text-secondary` / `iron.muted` | `#737A75` | Subtítulos, descripciones, unidades secundarias, pestañas inactivas. |
| `textSubtle` | `iron.subtle` | `#8E9590` | Placeholders de formularios, iconos izquierdos en inputs, notas al pie. |
| `textDarkMuted` | `--text-dark-muted` / `iron.darkMuted` | `#9CA49F` | Texto secundario y kickers sobre Hero Cards oscuras `#141B17` (variantes `#9BA39E`, `#A5ADA8`). |
| `borderCard` | `--border-card` / `--border-subtle` | `#ECEEE9` | Borde de 1px en tarjetas blancas, contenedores de listas y selectores. |
| `borderCardHover` | inline hover | `#DCE1D6` / `#D7DDD0` | Borde enfatizado al interactuar con tarjetas o chips. |
| `borderInput` | `iron.border` (Auth) | `#E6E9E1` | Borde reposo de campos de formulario en Auth; `#CFD5C9` en checkboxes y handle de sheets. |
| `dividerSubtle` | `--divider-subtle` | `#F1F3EE` | Líneas divisorias internas entre filas de comidas, ajustes o métricas (variantes `#F0F2ED`, `#F0F2EC`). |

### 2.4 Dominio: Macronutrientes, Hidratación, Actividad y Estados (`IronDomainColors`)

| Categoría | Token Semántico | Variable CSS | Valor Exacto | Uso Específico |
| :--- | :--- | :--- | :--- | :--- |
| **Macros** | `macroProteinBar` | `--macro-prote-bar` | `#C8EE5B` | Barra de progreso de Proteínas. |
| **Macros** | `macroProteinDot` | `--macro-prote-dot` | `#8FB533` | Punto indicador y thumb de slider de Proteínas (`#92BA32` en Resumen). |
| **Macros** | `macroCarbs` | `--macro-carbs` | `#A78BFA` | Barra, punto y slider de Carbohidratos. |
| **Macros** | `macroFats` | `--macro-fats` | `#E5A067` | Barra, punto y slider de Grasas (también usado como alerta de exceso calórico en el anillo diario). |
| **Balance** | `burnBasal` | `iron.basal` | `#526058` | Segmento de metabolismo basal en barra apilada de gasto energético (`resumen.html`). |
| **Agua** | `waterBg` | `--water-bg` / `--tint-water` | `#EAF1F7` | Fondo de tarjeta y badges de Hidratación. |
| **Agua** | `waterIconBg` | `--water-icon-bg` | `#DCE8F2` | Contenedor del icono de gota de agua. |
| **Agua** | `waterTrackEmpty` | `--water-empty` | `#CBDCE9` | Pista vacía de la barra de progreso de hidratación. |
| **Agua** | `waterAccent` | `--water-accent` / `--water-filled` | `#4A82A3` | Relleno de progreso de agua, textos y botón `+ ml`. |
| **Agua** | `waterAccentHover` | `--water-filled-hover` | `#3F7392` | Estado hover/active del botón primario de agua. |
| **Agua** | `waterDark` | `--water-dark` | `#2D5F7D` | Titulares e importes enfatizados sobre fondo `waterBg`. |
| **Agua** | `waterMuted` | `--water-muted` | `#5A7B91` | Subtítulos y etiquetas secundarias dentro de la tarjeta de agua. |
| **Estados** | `danger` | `--danger` / `iron.error` | `#C93B3B` / `#D64545` | Textos de error, bordes inválidos, eliminar registro/ejercicio. |
| **Estados** | `dangerBg` | `--danger-bg` / `iron.errorBg` | `#FDF1F1` | Fondo suave de banners de error, inputs inválidos y botones destructivos (`btn-danger-soft`). |
| **Estados** | `warningWarm` | `iron.amber` / `--text-warm` | `#D98A2B` / `#B86B2B` | Fortaleza media de contraseña, alertas moderadas y badges cálidos (`--tint-warm`: `#FDF2E9`). |
| **Estados** | `successGreen` | inline valid | `#4F9A3C` | Confirmaciones puntuales de fortaleza alta / check verificado. |
| **Social** | `likeCoral` | `--like-coral` | `#E04F5F` | Corazón activo / like en publicaciones de `gym/explorar/buscador.html` (`--like-bg`: `#FDEEEF`). |
| **Heatmap** | `heatmap0..4` | `--hm-0` .. `--hm-4` | `#222B26`, `#3B5122`, `#678F2A`, `#9FD63E`, `#D2F85E` | Escala de 5 niveles de intensidad en el mapa anual estilo GitHub (`gym/perfil` y `gym/explorar`). |
| **OAuth** | `googleBlue/Green/Yellow/Red` | SVG inline | `#4285F4`, `#34A853`, `#FBBC05`, `#EA4335` | Colores oficiales del logotipo Google en botones de acceso social. |

### 2.5 Tokens Translúcidos y Capas (`RGBA`)

| Token | Valor RGBA Exacto | Uso |
| :--- | :--- | :--- |
| `focusRingLime` | `rgba(210, 248, 94, 0.45)` | Halo de foco de `3px` en todos los inputs y controles interactivos. |
| `focusRingWater` | `rgba(74, 130, 163, 0.18)` | Halo de foco de `3px` en medida personalizada de agua. |
| `scrimModal` | `rgba(20, 27, 23, 0.45)` – `rgba(20, 27, 23, 0.50)` | Fondo oscurecido detrás de Bottom Sheets y Modales (acompañado de `blur(2px..4px)`). |
| `heroBorderSubtle` | `rgba(255, 255, 255, 0.06)` – `rgba(255, 255, 255, 0.10)` | Borde interior sutil en Hero Cards y Toasts oscuros. |
| `heroTrackTranslucent` | `rgba(255, 255, 255, 0.12)` – `rgba(255, 255, 255, 0.15)` | Fondos de barras de progreso sobre superficie `#141B17`. |

---

## 3. Tipografía y Reglas Numéricas (`IronTypography`)

- **Familia Primaria**: `'Inter'` (Google Fonts / empaquetada localmente en `assets/fonts/` en Flutter para garantizar funcionamiento 100% offline).
- **Fallbacks Nativos**: `SF Pro Display`, `-apple-system`, `BlinkMacSystemFont`, `system-ui`, `sans-serif`.
- **Pesos Utilizados**: `400` (Regular — uso puntual en unidades secundarias), `500` (Medium), `600` (SemiBold), `700` (Bold), `800` (ExtraBold).
- **Regla Inquebrantable de Cifras Tabulares**: Toda cifra dinámica (kcal, gramos, peso, porcentajes, series, cronómetros, fechas, horas) aplica `.tabular` / `.tabular-nums` (`font-variant-numeric: tabular-nums` -> `FontFeature.tabularFigures()` en Flutter) para evitar saltos horizontales de layout al actualizar estados.

### Escala Tipográfica Canónica

| Token Flutter | Tamaño (`px`/`sp`) | Peso | `line-height` | `letter-spacing` | Uso Principal |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `displayHeroMetric` | `38` – `42` | `800` | `1.00` – `1.05` | `-1.1px` (`-0.03em`) | Calorías principales del diario, peso protagonista en Hero Card, objetivo calórico editable. |
| `screenTitle` | `26` – `28` | `700` – `800` | `1.12` – `1.15` | `-0.03em` (`-0.6px`) | Título principal de pantalla (`Hola, Elena`, `Tu nutrición`, `Tu plan`, `Tu biblioteca`). |
| `authTitle` | `24` – `26` | `800` | `1.14` – `1.15` | `-0.025em` – `-0.03em` | Titulares de Login/Registro y eslóganes dentro de la Hero Card de bienvenida. |
| `heroCardTitle` | `20` – `22` | `700` – `800` | `1.18` – `1.20` | `-0.02em` (`-0.45px`) | Títulos dentro de Hero Cards (`Resumen general`, nombre de plan o alimento en detalle). |
| `sectionTitle` | `18` | `700` – `800` | `1.20` | `-0.02em` (`-0.3px`) | Encabezados de sección (`Tus módulos`, `Tus comidas`, `Mis planes`, títulos de Modales/Sheets). |
| `cardTitle` | `15` – `16` | `700` – `800` | `1.20` – `1.25` | `-0.015em` | Títulos de tarjetas de comida, ejercicio, entreno, usuario en perfil y KPIs medios. |
| `buttonPrimary` | `14.5` – `15` | `700` | `1.00` | `-0.01em` | Etiqueta de botones CTA primarios (`cta-lime-btn`) y secundarios (`cta-dark-btn`). |
| `bodyInput` | `14` | `500` – `600` | `1.35` – `1.40` | `0` | Texto dentro de inputs, selectores y filas principales de configuración. |
| `bodySecondary` | `12.5` – `13.5` | `500` – `600` | `1.40` – `1.50` | `-0.01em` | Subtítulos de pantalla, descripciones de tarjetas, mensajes de Toast (`12.5px w600`). |
| `labelCompact` | `11.5` – `12` | `600` – `700` | `1.25` – `1.35` | `0` – `-0.2px` | Labels de formulario, chips de filtro/elección, píldoras de fecha y badges de estado. |
| `kickerUppercase` | `10` – `11` | `700` | `1.10` | `+0.06em` a `+0.09em` | Micro-etiquetas en mayúsculas (`VISIÓN DIARIA`, `CALORÍAS DE HOY`, `NUTRICIÓN + GYM`). |
| `tabBarLabel` | `10` – `10.5` | `600` – `700` | `1.10` | `0` | Etiquetas bajo los iconos de la barra de navegación inferior. |

---

## 4. Radios de Borde, Espaciados, Sombras y Animaciones

### 4.1 Radios de Borde (`IronRadii`)

| Token | Valor | Elementos Asociados |
| :--- | :--- | :--- |
| `sheetTop` | `28px` – `30px` (solo sup.) | Paneles deslizables inferiores (`BottomSheet`: `border-radius: 30px 30px 0 0`). |
| `modal` | `26px` | Tarjetas de diálogo modal centrado (`modal-card`, máx. `358px`). |
| `hero` (`--radius-hero`) | `24px` | Todas las Hero Cards oscuras (`#141B17`). |
| `water` (`--radius-water`) | `22px` | Tarjeta especial de Hidratación (`nutricion.html`). |
| `card` (`--radius-card`) | `20px` | Tarjetas blancas principales de módulos, comidas, planes y bloques de formulario. |
| `cardSmall` (`--radius-card-sm`) | `18px` | Cajas de formulario internas (`form-box`) y tarjetas compactas en Peso/Perfil. |
| `cta` | `15px` – `16px` | Botones de acción de ancho completo (`cta-lime-btn`, `cta-dark-btn`). |
| `input` (`--radius-input`) | `13px` – `16px` | Campos de texto (`14px` estándar en Auth/Hub, `13px` en modales, `16px` en Peso). |
| `subCard` | `12px` – `14px` | Mini-tarjetas de métricas dentro de Hero (`14px`), cajas de iconos de 44×44 (`12px`), banners de error (`11px–12px`). |
| `iconBoxSmall` | `9px` – `10px` | Cajas de iconos de 28×28 o 32×32 en listas de ajustes y pestañas segmentadas internas. |
| `checkbox` | `5px` | Casillas de verificación personalizadas (`18×18px`). |
| `pill` (`--radius-pill`) | `999px` | Píldora `IRON`, botones de contexto, chips de filtro, barras de progreso, Toasts, avatares. |

### 4.2 Sistema de Espaciado y Dimensiones Táctiles (`IronSpacing`)

- **Ancho de Referencia del Diseño**: `390px` (proporción iPhone 14/15/16 Pro `390×844 pt`), escalable fluidamente con `SafeArea` y `LayoutBuilder`.
- **Márgenes Horizontales de Pantalla**: `20px` estándar (`padding: 0 20px` / `px-5`); `16px` en la Hero superior de Auth.
- **Padding Interno de Contenedores**:
  - `HeroCard`: `20px` – `22px`
  - `StandardCard`: `16px` – `18px` (`14px` en tarjetas compactas de lista)
  - `BottomSheet`: `12px 20px 20px`
- **Escala de Gaps**: `4px` (micro), `6px` (chips), `8px` (botones/iconos), `10px` (filas compactas), `12px` (formularios), `14px` (tarjetas de lista), `16px`–`24px` (entre secciones).
- **Alturas de Componentes Interactivos**:
  - Botón CTA Primario: `48px` – `50px`
  - Botón Secundario Oscuro: `46px`
  - Botón OAuth / Acción Media: `44px` – `46px`
  - Input de Texto: `44px` – `46px`
  - Píldora de Marca `← IRON` y Píldora de Contexto: `38px` – `40px` (`36px` en subvistas de detalle)
  - Píldora de Pestaña en Bottom TabBar (`tab-pill`): `32px` alto × `54px` ancho (central `Libre`: `40px×40px` o píldora lima resaltada).

### 4.3 Sombras y Elevación (`IronShadows`)

| Token | Definición CSS | Aplicación |
| :--- | :--- | :--- |
| `cardSubtle` (`--shadow-card`) | `0 2px 10px rgba(20, 27, 23, 0.03)` | Elevación base casi imperceptible de todas las tarjetas blancas sobre `#F6F7F4`. |
| `cardHover` | `0 10px 24px -10px rgba(20, 27, 23, 0.12)` | Interacción activa/hover en tarjetas de módulo. |
| `inputSubtle` | `0 1px 2px rgba(20, 27, 23, 0.03)` | Sombra mínima de inputs sobre superficie clara. |
| `toastFloating` | `0 12px 30px rgba(20, 27, 23, 0.28)` | Píldora flotante de notificación Toast. |
| `bottomSheet` | `0 -12px 40px -8px rgba(20, 27, 23, 0.18)` a `0 -16px 48px rgba(20, 27, 23, 0.28)` | Elevación superior de Bottom Sheets. |
| `centerModal` (`--shadow-modal`) | `0 22px 48px rgba(20, 27, 23, 0.30)` / `0 24px 60px -12px rgba(20, 27, 23, 0.34)` | Diálogos modales centrados. |

### 4.4 Curvas y Micro-interacciones (`IronMotion`)

- **Curva Maestra IRON**: `cubic-bezier(0.22, 1, 0.36, 1)` (`const Cubic(0.22, 1.0, 0.36, 1.0)` en Flutter).
- **Duraciones**:
  - Tap feedback (`scale(0.98)` en botones / `scale(0.985)` en tarjetas / `scale(0.96)` en píldoras): `120ms` – `150ms`.
  - Transición de chips, tabs y bordes de foco: `150ms` – `180ms`.
  - Apertura de acordeones inline (`user-drawer`, `optional-drawer`, `water-custom-drawer`, `meal-reminder-drawer`): `260ms` con curva maestra.
  - Entrada de Bottom Sheets y Modales: `240ms` – `300ms` con curva maestra.
  - Visibilidad de Toast flotante: entrada `220ms`, auto-cierre a los `2400ms`.

---

## 5. Catálogo de Componentes Reutilizables Detectados

1. **`IronBrandLogo`**: Isotipo vectorial SVG (`viewBox="0 0 116 30"`) donde la **I** es una mancuerna geométrica vertical en `#D2F85E` y **RON** son caracteres condensados inclinados achaflanados en `#FFFFFF`, encapsulado en píldora negra `#000000`.
2. **`IronModuleHeader` (`.module-header`)**: Barra superior de 2 elementos: a la izquierda `.brand-back-pill` (`←` + `IronBrandLogo` sobre `#000000`, `h: 38-40px`) para volver al Hub Principal; a la derecha `.module-context-pill` (`Resumen`, `Nutrición` o `Gym`) o badge de estado (`IRON VIP`).
3. **`IronSubviewTopbar` (`.subview-topbar`)**: Cabecera para pantallas secundarias/profundas con botón circular `.subview-back-btn` (`←`), bloque central de título + subtítulo tabular y acción derecha opcional (`+`, `Editar`, `@handle`).
4. **`IronHeroCard` (`.hero-card`)**: Contenedor `#141B17` (`radius: 24px`, `border: 1px solid rgba(255,255,255,0.06)`) con `kicker` superior, métrica gigante tabular, píldora de estado, barras/anillo y grid de sub-métricas en `#222B26`.
5. **`IronSegmentedCalorieRing`**: Anillo circular SVG segmentado (`94×94px`, radio `39px`) que colorea el avance en `#D2F85E` y cambia a `#E5A067` si se supera el objetivo calórico.
6. **`IronMacroProgressRow` / `IronSplitBar`**: Barras horizontales y píldoras con código cromático fijo: Proteínas (`#C8EE5B` / punto `#8FB533`), Carbohidratos (`#A78BFA`), Grasas (`#E5A067`).
7. **`IronWaterCard` (`.water-card`)**: Tarjeta temática `#EAF1F7` (`radius: 22px`) con barra continua, botones ergonómicos `− paso` / `+ paso`, fila de chips de medida (`100, 200, 250, 330, 500 ml, Otra`) y cajón desplegable para cantidad personalizada (`10–2000 ml`).
8. **`IronBottomTabBar` (`.bottom-tabbar`)**:
   - **Modo Nutrición (`tabbar-grid` 4 cols)**: `Perfil`, `Objetivos`, `Nutrición`, `Configuración`.
   - **Modo Gym (`tabbar-grid-5` 5 cols)**: `Plan`, `Explorar`, `Libre` (`.is-quick-new` central resaltado en lima/oscuro), `Biblioteca`, `Perfil`.
9. **`IronSegmentedControl` (`.seg-tab-btn` / `.picker-tabs`)**: Selector de 2 a 4 opciones sobre contenedor `#EFF2E6` o `#FFFFFF`, con pestaña activa en `#141B17` y texto `#D2F85E`.
10. **`IronFilterChipRow` & `IronChoiceChip`**: Tiras horizontales desplazables de filtrado y grupos de selección única/múltiple en formularios (`.is-active` -> fondo `#141B17`, texto `#D2F85E`).
11. **`IronTextField` (`.field-input`)**: Input con icono izquierdo opcional, botón limpiar `×`, toggle mostrar/ocultar contraseña, validación en vivo (badge check oliva) y estado de error inline (`#FDF1F1` + texto `#C93B3B`/`#D64545`).
12. **`IronPrimaryCtaButton` (`.cta-lime-btn`)** y **`IronSecondaryDarkButton` (`.cta-dark-btn`)**: Botones de ancho completo con feedback táctil `scale(0.98)` y soporte de spinner de carga.
13. **`IronBottomSheet` & `IronCenterModal`**: Superficies emergentes con tirador superior `#CFD5C9` (`40×4px`), botón cerrar circular `#EFF2E6` y scrim difuminado.
14. **`IronFloatingToast` (`.toast-fixed` / `.toast-pill`)**: Notificación flotante no intrusiva (`#141B17`, punto `#D2F85E`, texto `#D2F85E`, borde blanco `10%`).
15. **`IronAnatomySvgMap`**: Silueta anatómica vectorial anterior/posterior que ilumina dinámicamente músculos primarios (`#D2F85E`) y secundarios (`#6A8A30`) sobre base `#222B26`.
16. **`IronActivityHeatmap`**: Cuadrícula anual/trimestral estilo GitHub (7 filas × N semanas) con 5 niveles de color (`--hm-0` a `--hm-4`) e inspector interactivo al tocar cualquier día.
17. **`IronEvolutionLineChart` & `IronSparkline`**: Gráfica vectorial de evolución de peso con línea opcional de objetivo, rangos temporales (`7D, 30D, 90D, 1A`), tooltip táctil y resumen `Mínimo / Media / Máximo`.

---

## 6. Inventario Completo de Pantallas, Estados y Funcionalidades Implícitas

Se han auditado **12 archivos HTML** que contienen en total **29 vistas/pantallas a pantalla completa**, **18 Bottom Sheets / Modales interactivos** y un directorio vacío (`/INTERFACES/gym/libre`) cuyo propósito queda confirmado por la barra de navegación y el placeholder de sesión activa.

### Mapa Global de Navegación

```mermaid
flowchart TD
    Auth["login_register.html<br/>Login · Registro · Face ID · Recuperar · Legal"] --> Hub["pantalla_principal.html<br/>Hub Principal + Sheet Cuenta"]
    Hub --> Resumen["resumen/resumen.html<br/>Balance Día/Semana + Sheet Salud"]
    Hub --> Nutricion["Módulo Nutrición (4 Tabs)"]
    Hub --> Gym["Módulo Gym (5 Tabs)"]

    subgraph Nutricion["Módulo Nutrición"]
        N_Diary["nutricion.html<br/>1. Diario + Buscador + Detalle + Crear Alimento"]
        N_Goals["objetivos.html<br/>2. Objetivos + Sheet Calculadora Mifflin-St Jeor"]
        N_Profile["nutricion/perfil/perfil.html<br/>3. Mi Perfil ↔ Evolución de Peso + 3 Modales"]
        N_Settings["configuracion.html<br/>4. Configuración + Mis Alimentos + Mis Recetas + Creador Receta + 6 Sheets"]
    end

    subgraph Gym["Módulo Gym"]
        G_Plan["plan.html & planes.html<br/>1. Tu Plan + Más Planes + Detalle Plan + Editor Plan"]
        G_Explore["explorar/buscador.html<br/>2. Explorar + Detalle Post/Comentarios + Perfil Atleta"]
        G_Free["gym/libre/ (vacío) + plan.html Vista 2<br/>3. Sesión de Entreno en Vivo / Libre"]
        G_Lib["biblioteca.html<br/>4. Biblioteca (Ejercicios/Planes/Entrenos) + Crear/Detalle Ejercicio SVG + VIP"]
        G_Profile["gym/perfil/perfil.html<br/>5. Perfil Atleta Propio + Detalle Entreno + Seguidores/Siguiendo + 2 Modales"]
    end
```

### Detalle Exhaustivo por Archivo Prototipo

#### 1. `INTERFACES/login_register.html` — Autenticación y Onboarding de Cuenta
- **Pantallas incluidas (2)**:
  1. `screen-login` (*Iniciar sesión*): Hero oscura de marca, formulario email + contraseña, checkbox *Recordarme*, acceso rápido OAuth (*Apple*, *Google*) y biometría (*Face ID*).
  2. `screen-register` (*Crear cuenta*): Hero oscura motivacional, nombre, email con badge de validación en vivo, contraseña con medidor de fortaleza de 4 segmentos + 3 chips de requisitos (`8+ caracteres`, `1 mayúscula`, `1 número`), confirmación con badge de coincidencia en tiempo real, aceptación legal y OAuth (*Apple*, *Google*).
- **Bottom Sheets (3)**:
  - `forgot-sheet`: Recuperación de contraseña con transición de estado *Formulario* -> *Enlace enviado*.
  - `faceid-sheet`: Simulación biométrica con animación `scanRing` -> check verificado -> redirección.
  - `legal-sheet`: Visor con pestañas segmentadas *Términos* / *Privacidad* y botón *Entendido y aceptar* que marca automáticamente el checkbox de registro.
- **Estados y funcionalidades implícitas**: Validación regex de email, limpieza rápida de input (`×`), toggle de visibilidad de contraseña, estado cargando con spinner en CTA, banner de éxito in-screen, autenticación JWT + OAuth2 + bloqueo biométrico local (`local_auth` en Flutter).

#### 2. `INTERFACES/pantalla_principal.html` — Hub Raíz Multi-Módulo
- **Pantallas incluidas (1 + 1 Sheet)**:
  1. *Hub Principal*: Cabecera con logo `IRON` y botón `Cuenta`, saludo dinámico (`Hola, Elena`) + fecha actual, Hero Card oscura **Resumen general** (KPIs rápidos de Calorías, Entreno semanal `4/5 días`, Peso y delta `-1,6 kg`), y tarjetas ricas de acceso a **Nutrición** (calorías, barra, puntos de macros, badge de agua) y **Gym** (sesión de hoy, estado *Pendiente*, barra segmentada de sesiones semanales, duración `~55 min`).
- **Bottom Sheets (1)**:
  - `account-sheet` (*Gestión de cuenta*): Avatar con iniciales dinámicas, edición de nombre *En directo*, acceso a correo, contraseña/seguridad, cajón acordeón inline para editar `@user` con comprobación en tiempo real de disponibilidad (`TAKEN_USERS`, sanitización alfanumérica) y cierre de sesión.
- **Funcionalidades implícitas**: Endpoint/consulta agregada local para poblar los resúmenes del día de los 3 módulos instantáneamente en modo offline, unicidad de `@handle` en backend.

#### 3. `INTERFACES/resumen/resumen.html` — Balance Energético Integral y Salud
- **Pantallas / Modos incluidos (2 vistas en 1 pantalla + 1 Sheet)**:
  1. `day-view` (*Resumen · Día*): Selector de fecha `< Hoy >`, Hero oscura de **Balance Calórico** (*Déficit / Superávit / Equilibrio*) comparando **Ingerido** vs **Gasto total** desglosado en barra apilada (**Basal + Deporte + Pasos**), tarjeta de Macros + Hidratación, lista expandible de **Actividad física** (sesiones de fuerza/cardio con desglose al pulsar) y tarjeta de **Pasos** (barra de 10 segmentos, km, kcal, tiempo activo).
  2. `week-view` (*Resumen · Semana*): Balance neto medio semanal, gráfica interactiva de barras dobles por día (`L..D`) con selector táctil de día, media semanal de macros, sesiones completadas de la semana y media de pasos.
- **Bottom Sheets (1)**:
  - `health-sheet` (*Conexión con Salud*): Interruptor maestro de sincronización con Apple Health / Health Connect, indicadores de pulso en vivo (`health-dot-ping`), timestamp de última sincronización y permisos por métrica (pasos, calorías activas, entrenos, peso).
- **Funcionalidades implícitas**: Motor de cálculo de balance energético diario/semanal cruzando diario nutricional + entrenos registrados + TMB (Mifflin-St Jeor) + actividad de pasos; preparado arquitectónicamente para conectores HealthKit / Health Connect en Fase 2.

#### 4. `INTERFACES/nutricion/nutricion/nutricion.html` — Diario Nutricional, Buscador y Catálogo
- **Pantallas completas incluidas (4)**:
  1. `view-diary` (*Tu nutrición*): Selector de día, Hero oscura con anillo segmentado de calorías + calorías restantes + 3 columnas de macros, sección **Tus comidas** con tarjetas colapsables por ingesta (totales por comida, botón `+` rápido, listado de ítems registrados) y **Tarjeta de Hidratación** completa.
  2. `view-food-picker` (*Añadir a [Comida]*): Buscador instantáneo por texto/marca y 3 pestañas: **Mis Alimentos** (usados/creados por el usuario), **Mis Recetas** y **Biblioteca** (catálogo global/comunitario), más botón `+` para crear alimento.
  3. `view-food-detail` (*Detalle del producto y selector de cantidad*): Sirve tanto para **añadir** un alimento/receta como para **editar o eliminar** un ítem ya registrado en una comida. Muestra chip de marca, base nutricional (`100 g` / `1 ración`), ingredientes (si es receta), banner de kcal escaladas en vivo, barra de reparto calórico de macros, stepper numérico de cantidad + chips de porciones predefinidas (`30g, 60g, 100g...`) y tabla completa de información nutricional escalada.
  4. `view-create-food` (*Nuevo alimento*): Formulario completo con nombre, marca, cantidad base, selector de unidad (`g, ml, ud, ración, cda, cdta`), los 3 macros obligatorios con autocalculadora editable de kcal (`4·P + 4·C + 9·G`), y acordeón opcional **Detalle nutricional** con 9 campos extra: *Azúcares, Fibra, Grasas saturadas, Monoinsaturadas, Poliinsaturadas, Trans, Sal, Sodio y Colesterol*.
- **Funcionalidades implícitas**: Escalado proporcional exacto de macros y micronutrientes por factor `cantidad / baseAmount`; necesario añadir botón de escáner de código de barras junto al buscador en `view-food-picker` para activar la cascada de 3 niveles (DB propia -> OpenFoodFacts API v2 -> creación manual).

#### 5. `INTERFACES/nutricion/objetivos/objetivos.html` — Objetivos Calóricos, Dietas y Macros
- **Pantallas incluidas (1 + 1 Sheet complejo)**:
  1. *Objetivos*: Hero oscura con ajuste directo `±50 kcal`, referencia de mantenimiento sincronizada y barra tricolor de macros (`g` y `%`); cuadrícula de **Tipo de dieta** (*Equilibrada, Alta en proteína, Cetogénica, Baja en carbos, Personalizada*); **Distribución de macros** interactiva con sliders, gramos totales, `g/kg` de peso corporal y botón candado para **bloquear un macro** mientras los otros dos se auto-equilibran siempre al `100%`; tarjeta de **Objetivo de agua** (`±250 ml`); detección de cambios sin guardar (`markUnsaved`).
- **Bottom Sheets (1)**:
  - `calc-sheet` (*Calculadora calórica*): Basada en la ecuación **Mifflin-St Jeor** (`10·peso + 6.25·altura − 5·edad + s`, donde `s = +5` hombre / `-161` mujer), cajón de simulación de datos físicos, selector de `1 a 7 días/semana` de ejercicio (factores de actividad), baremo deslizante continuo de `-25%` (déficit) a `+25%` (superávit) con estimación de ritmo semanal en `kg/sem`, chips rápidos (*Definición, Mantenimiento, Volumen*) y ajuste fino `±25 kcal`.

#### 6. `INTERFACES/nutricion/perfil/perfil.html` — Perfil Físico, Comidas Diarias y Evolución de Peso
- **Pantallas completas / Artboards incluidos (2 sincronizados + 3 Modales)**:
  1. `artboard-perfil` (*Mi perfil*): Hero oscura con peso actual, mini-sparkline vectorial en lima volt y acceso a *Ver evolución ->*, bloque **Datos personales** (*Edad, Sexo, Altura* e **IMC** calculado con categoría semántica), y configurador **Mis comidas diarias** (`−` / `+` número de comidas de 2 a 6+, renombrado individual de cada comida).
  2. `artboard-peso` (*Peso*): Hero oscura con último peso, delta respecto al inicio del periodo, barra de progreso hacia peso objetivo y píldora de IMC; tarjeta **Tu evolución** con selector `7D | 30D | 90D | 1A`, toggle de línea punteada de objetivo, gráfica SVG interactiva con tooltip de diferencia y tira `Mínimo / Media / Máximo`; formulario **Registrar peso** (`±0,1 kg`, fecha, hora, chips de contexto como *En ayunas*, *Post-entreno*, botón sincronizar Salud); e historial **Últimos registros** editable.
- **Modales centrados (3)**:
  - `modal-goal`: Editar peso objetivo y estatura.
  - `modal-entry`: Editar peso/hora/contexto o eliminar un registro histórico de peso.
  - `modal-profile`: Editar edad, sexo, altura o el nombre de una comida diaria.

#### 7. `INTERFACES/nutricion/configuracion/configuracion.html` — Ajustes, Unidades, Recetas y Soporte
- **Pantallas completas incluidas (4)**:
  1. `view-settings` (*Configuración*): Hero oscura con **Vista previa en directo** de formatos y preajustes rápidos *Métrico* / *Imperial*; sección **Mi biblioteca** (*Mis alimentos*, *Mis recetas* con contadores); **Unidades y formato** (peso `kg/lb`, altura `cm/ft`, alimento `g/oz`, energía `kcal/kJ`, agua `ml/fl oz`, formato hora `24h/12h`, inicio de semana `Lunes/Domingo`, separador decimal `,` / `.`); **Recordatorios y sincronización** (recordatorio de comidas con selector de hora desplegable, aviso de hidratación, sync Salud); **Soporte e información**.
  2. `view-foods` (*Mis alimentos*): Gestión y búsqueda del catálogo propio del usuario.
  3. `view-recipes` (*Mis recetas*): Listado buscable de recetas compuestas con macros por ración.
  4. `view-create-recipe` (*Nueva receta*): Constructor interactivo de recetas con panel superior de macros acumulados en vivo, nombre de receta, lista de ingredientes añadidos con cantidades editables y selector desde *Mis alimentos*.
- **Bottom Sheets (6)**:
  - `sheet-add-food` (creación rápida de alimento), `sheet-contact` (contacto soporte), `sheet-bug` (informar problema), `sheet-idea` (sugerir mejora), `sheet-faq` (acordeón de preguntas frecuentes), `sheet-legal` (política de privacidad y términos).

#### 8. `INTERFACES/gym/plan/plan.html` — Inicio Gym ("Tu Plan") y Entrenos Personalizados
- **Pantallas incluidas (2 + 1 Modal)**:
  1. `screen-home` (*Tu plan*): Cabecera Gym + enlace `Más planes ->`, carrusel horizontal centrado con peek (`plan-slider`) mostrando las sesiones semanales del plan activo (día de hoy destacado, músculos implicados, duración, nº de ejercicios, estado descanso/entreno), y sección **Entrenos personalizados** con contador de límite gratuito (`3 / 4 gratis`), botón `Nuevo`, botones rápidos de play y banner de desbloqueo Pro/VIP al alcanzar el tope.
  2. `screen-workout-detail` (*Vista de entreno*): Hero dinámica de la sesión seleccionada + bloque explícito `"Pantalla de entreno en construcción"` donde el texto de diseño especifica: *"lista de ejercicios, series, pesos, cronómetro de descanso y registro en vivo"*.
- **Modales (1)**: `modal-create-workout` (*Nuevo entreno personalizado* con nombre y enfoque).

#### 9. `INTERFACES/gym/plan/planes.html` — Catálogo de Planes y Planificador Semanal
- **Pantallas completas incluidas (3)**:
  1. `screen-plans` (*Planes*): Hero oscura del **Plan actual** (tira semanal `L..D`, días/sem, duración media, acciones *Editar* / *Ver*), CTA crear nuevo plan, sección **Mis planes** (creados o duplicados por el usuario) y catálogo **Planes de IRON** con filtros horizontales (`Todos, 3 días, 4 días, 5+ días, Hipertrofia, Fuerza`).
  2. `screen-detail` (*Detalle de un plan*): Hero oscura del plan, resumen semanal de 7 días con enfoque y duración de cada día (o descanso), y acciones *Activar este plan*, *Editar* o *Duplicar a Mis planes*.
  3. `screen-editor` (*Crear / Editar plan*): Formulario multipaso en tarjetas con nombre, chips de objetivo (*Hipertrofia, Fuerza, Definición, General*), nivel (*Principiante, Intermedio, Avanzado*), toggles interactivos de días `L M X J V S D`, selector de enfoque y duración (`45, 55, 65 min`) por cada día activo, y switch *Activar inmediatamente*.

#### 10. `INTERFACES/gym/biblioteca/biblioteca.html` — Biblioteca de Ejercicios, Mapa Muscular y Planes
- **Pantallas completas incluidas (4 + 3 Modales)**:
  1. `view-library` (*Tu biblioteca*): Cabecera con badge interactivo `Gratis` / `IRON VIP`, Hero de resumen de biblioteca y control segmentado de 3 pestañas:
     - *Ejercicios*: Buscador + chips de músculo (`Todos, Pecho, Espalda, Pierna, Hombro, Brazos, Core`), contador (`X / 6 gratis`), lista con iconos vectoriales de equipamiento y slot VIP.
     - *Planes*: Gestión rápida de planes propios y activación.
     - *Entrenos*: Plantillas de sesiones guardadas (`X / 4 gratis`).
  2. `view-exercise-form` (*Crear / Editar ejercicio personal*): Nombre, chips de equipamiento (*Mancuernas, Barra, Máquina, Polea, Peso corporal, Kettlebell*), músculo primario, selección múltiple de músculos secundarios, tipo de registro (*Peso y reps, Solo reps, Tiempo*) y notas técnicas.
  3. `view-exercise-detail` (*Detalle del ejercicio*): Hero con metadatos, **Mapa Anatómico SVG dual (Frontal + Posterior)** coloreando músculos primarios en `#D2F85E` y secundarios en `#6A8A30`, notas de ejecución y acciones de editar/eliminar.
  4. `view-plan-detail` (*Detalle de plan propio*): Vista completa de distribución semanal y activación.
- **Modales (3)**: `modal-vip` (presentación de ventajas IRON VIP / sin límites, preparada para RevenueCat en Fase 2), `modal-new-plan` y `modal-new-workout`.

#### 11. `INTERFACES/gym/explorar/buscador.html` — Comunidad, Feed de Entrenos y Buscador de Atletas
- **Pantallas completas incluidas (3)**:
  1. `screen-explore` (*Explorar*): Contador de siguiendo, buscador reactivo que alterna entre **Modo Búsqueda** (filtros por especialidad `Todos, Hipertrofia, Fuerza, Híbrido` + lista de atletas con botón *Seguir / Siguiendo*) y **Modo Reposo** (carrusel arrastrable *Sugeridos para ti* + Feed con pestañas `Siguiendo` | `Descubrir`, tarjetas de sesiones publicadas con highlights de **PR**, volumen total, duración, like coral `#E04F5F`, comentarios y botón *Guardar rutina*).
  2. `screen-post-detail` (*Detalle de publicación*): Autor clicable, Hero de la sesión, desglose completo de ejercicios y series realizadas, botón ancho *Guardar rutina en mi biblioteca* y sección interactiva de **Comentarios** (listado + input para publicar comentario).
  3. `screen-athlete-profile` (*Perfil de otro atleta*): Handle copiable, botón *Seguir*, bio, especialidad y 2 pestañas: cuadrícula 3×N de entrenos públicos y pestaña **Estadísticas** con Heatmap 7×14 + KPIs.

#### 12. `INTERFACES/gym/perfil/perfil.html` — Perfil Deportivo Propio, Historial y Estadísticas
- **Pantallas completas incluidas (3 + 2 Modales)**:
  1. `screen-profile` (*Perfil Gym*): Píldora `@handle` copiable, botones *Editar* y *Compartir*, cabecera estilo Instagram con avatar editable + contadores interactivos (*Entrenos, Seguidores, Siguiendo*), nombre, bio, badge del plan activo y selector de 2 zonas:
     - *Zona 1 (Mancuerna)*: Cuadrícula visual de 3 columnas con portadas oscuras de entrenos completados, badges de PR y fecha.
     - *Zona 2 (Estadísticas)*: Hero oscura **Constancia de entreno** con **Heatmap anual estilo GitHub** (scroll horizontal por meses), tarjeta inspectora del día tocado (título, duración, volumen en kg), 3 KPIs de resumen y gráfico de barras **Sesiones por mes**.
  2. `screen-workout-detail` (*Detalle del entreno realizado*): Resumen completo de una sesión histórica (duración, volumen total, PRs batidos y lista de ejercicios con todas sus series `kg × reps`).
  3. `screen-social` (*Seguidores / Siguiendo*): Vista de lista con pestañas intercambiables y gestión de seguimiento.
- **Modales (2)**: `modal-avatar` (subida de imagen desde galería/cámara + 5 avatares preset vectoriales de IRON) y `modal-edit-profile` (nombre completo, `@handle` validado y biografía).

#### 13. `INTERFACES/gym/libre/` (Directorio vacío) + Sesión Activa de Entrenamiento
- **Hallazgo de Descubrimiento**: El directorio `INTERFACES/gym/libre` está vacío y `gym/plan/plan.html` incluye el marcador explícito *"Pantalla de entreno en construcción: lista de ejercicios, series, pesos, cronómetro de descanso y registro en vivo"*.
- **Directriz de Arquitectura Visual**: Esta pantalla (accesible tanto desde el botón central `Libre` del Bottom TabBar de Gym como al iniciar un día de `Tu plan` o un `Entreno guardado`) se construirá en Flutter siguiendo estrictamente los tokens de `DESIGN_TOKENS.md` (`#141B17` para el cronómetro flotante de descanso y cabecera en vivo, `#FFFFFF` con bordes `#ECEEE9` para tablas de series `Serie | Anterior | kg | Reps | ✓`, y `#D2F85E` para completar serie / finalizar entreno y detectar PRs automáticamente).

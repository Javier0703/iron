# ADR-003: Catálogos Externos Gratuitos (`wger` y `OpenFoodFacts`) con Auto-Caché Propio

- **Estado**: Aceptado
- **Fecha**: 2026-11-30
- **Decisores**: Principal Software Architect / Tech Lead IRON

## Contexto y Problema

Una aplicación competitiva de nutrición y entrenamiento necesita desde el primer día:
1. Un catálogo amplio de ejercicios con equipamiento, grupos musculares primarios/secundarios y mapas anatómicos visuales que funcione incluso sin internet en el gimnasio.
2. Un buscador de alimentos por texto y código de barras (EAN/UPC) con macronutrientes y micronutrientes detallados, sin pagar licencias prohibitivas por consulta (FatSecret Premier, Nutritionix, Edamam).

Llamar directamente desde la app móvil a APIs públicas de terceros rompería el funcionamiento offline, expondría a la app a caídas/límites de tasa externos y degradaría la latencia de búsqueda.

## Decisión

Adoptamos una arquitectura de **soberanía progresiva de catálogos a coste \$0** desacoplando las fuentes externas detrás de nuestro backend PostgreSQL 16 y el almacenamiento local Drift:

1. **Ejercicios (`wger REST API v2` -> PostgreSQL -> Drift + SVGs locales)**:
   - Un worker en Go (`cmd/worker`) ingesta y normaliza periódicamente el catálogo abierto de **wger REST API v2** en nuestra tabla `exercises`.
   - Los mapas anatómicos musculares (`IronAnatomySvgMap` frontal y posterior) se renderizan mediante SVGs vectoriales empaquetados localmente en Flutter coloreando dinámicamente los grupos musculares primarios (`#D2F85E`) y secundarios (`#6A8A30`), logrando **uso 100% offline** sin depender de servidores externos en tiempo de entrenamiento.
2. **Alimentos en Cascada de 3 Niveles (Modelo estilo *Macros*)**:
   - **Nivel 1**: Búsqueda inmediata en base de datos propia/comunitaria (primero Drift local para *Mis alimentos/Recetas/Caché reciente*, luego PostgreSQL con `pg_trgm` / índice EAN).
   - **Nivel 2**: Si un código de barras o búsqueda online no arroja coincidencia exacta en PostgreSQL, el backend Go consulta **OpenFoodFacts API v2** (identificándose con `User-Agent` oficial y timeout corto de `3.5s`), sanea y normaliza los valores por `100g/100ml` y **persiste automáticamente el alimento en nuestra PostgreSQL** (*cache-aside* permanente).
   - **Nivel 3**: Creación manual inmediata de alimentos (con 3 macros + 9 micronutrientes opcionales) y recetas por parte del usuario en modo 100% offline.

## Alternativas Descartadas

- **Consumo directo de OpenFoodFacts / wger desde Flutter**: Viola la arquitectura limpia del backend, impide enriquecer nuestro propio catálogo compartido, multiplica latencias y acopla el cliente a cambios de esquema de terceros.
- **APIs comerciales de nutrición de pago por request**: Inviables financieramente para una capa gratuita generosa.

## Consecuencias

- **Positivas**: Cada escaneo de código de barras de un usuario enriquece gratuitamente nuestra propia base de datos PostgreSQL para toda la comunidad; latencia `< 15 ms` en productos habituales y autonomía total offline para entrenar y registrar alimentos propios.
- **Negativas / Trade-offs**: Los datos crudos de OpenFoodFacts pueden contener campos incompletos o inconsistentes, por lo que el adaptador Go debe validar rangos nutricionales razonables (`0 <= macro <= 100g` por `100g`, coherencia energética) antes de cachear en PostgreSQL.

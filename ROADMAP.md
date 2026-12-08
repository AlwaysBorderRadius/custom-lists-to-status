# 🗺️ Roadmap custom-list-mapper

Nada de lo presente aquí es seguro de que se realice, son solo ideas.

> 🇬🇧 This is like a scratchpad. Use a translator to understand it.

## Mapeo / colección

- Presets de mapeo (guardar/cargar combinaciones por perfil: p. ej. "doblajes", "clásicos").
- Reglas auto por nombre (regex custom list → status) como alternativa al mapeo manual.
- Soporte para listas `PAUSED`/`DROPPED` con Heurística de progreso (Seanime las trata distinto en Home).
- Investigar `onGetMangaCollection` equivalente si Seanime lo expone (reutilizar merge).

## UI de ajustes

- Búsqueda/filtro de custom lists cuando hay muchas.
- Deshacer/rehacer en el editor de mapeo (ojo: no chocar con atajos de Seanime).
- i18n completa de notificaciones (hoy ES/EN parcial en UI).
- Indicador de "inyectados: N" visible en la UI, no solo en logs `$debug`.

## Rendimiento / estabilidad

- Tripwire ligero: contador de entries sin `media` por hook (solo debug), revertible aislado.
- Benchmark con colección grande inyectada (medir `served/injected` en los 4 hooks).
- Revisar si `invalidateClientQuery` sigue siendo necesario tras fix aguas arriba de Seanime (> v3.10.2).

## Distribución

- Publicar primer release fundacional `v1.8.8` o `v1.9.0` con tag + draft (fijar base del LOG).
- Valorar pinnear `payloadURI` a `releases/download/vN` en vez de `main` (inmutable vs rolling).
- Alta en marketplace comunitario como repo dedicado (salir del Main.json genérico si crece).

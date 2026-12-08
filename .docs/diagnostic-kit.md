# Kit de diagnóstico (colección + concurrencia)

## 1. Estado aguas arriba: `nil pointer` con `Media` nil (confirmado, sin fix)

- Issue: `5rahim/seanime#1011` (abierto, 28-nov-2026). Reproduce en
  `3.10.3` / `3.10.4` / `3.10.5-Saisei`, tras semanas sin abrir la app y sin
  cambios del usuario. Un re-sync completo lo hace desaparecer semanas y luego
  vuelve (origen: entries con `Media` nil generadas internamente en rebuild /
  startup race, no por acción del usuario ni por extensiones).
- Son **3 crash sites distintos**, todos con entries con `Media` nil:
  1. `GET /api/v1/anilist/collection/raw` → 500 en el serializador `go-json`
     (`core/echo.go:106` vía `handlers/anilist.go:64`). Ocurre **antes de que
     corra ningún hook**: el plugin no puede intervenir ahí.
  2. `GET /api/v1/library/collection` → 500 en `hydrateCollectionLists`
     (`library/anime/collection.go:187` vía `collection.go:131`,
     `anime_collection.go:168`). Este es el que vacía Home.
  3. `GET /api/v1/library/anime-entry/:id` → 500 en
     `GetListEntryFromAnimeId` (`api/anilist/collection_helper.go:31` vía
     `library/anime/entry.go:120`, `anime_entries.go:66/121`). Sin hook JS
     para ese endpoint.
- Síntoma visible: spam de "unknown error" / "fatal error" al cambiar de tab,
  Denshi dice "background server not responding" aunque el backend Go sigue
  vivo (`/api/v1/status` 200), Home sin animes (Local library sí funciona),
  recuperación sola en segundos (200 tras 500).
- Exoneración del plugin (verificada en el issue): stacks 100% Go sin frames
  de extensión; el plugin nunca emite nil-media (skip en los 4 hooks,
  semanas de logs con cero drops emitidos).
- PR con fix: `5rahim/seanime#1013` (abierto, sin review, sin merge).
  Propone skips de nil lists/entries/sin-media en lookup + hydratación
  (con fallback a fetch por ID), filtrar incompletas de una copia del raw y
  publicar ambas vistas con un update atómico de caché. Estado: **pendiente
  de revisión, tests Go y verificación en runtime** (el propio autor marca
  pendiente la conexión con el panic del encoder JSON).
- Workaround vigente: re-sync completo de la colección. Solo esconde el
  síntoma semanas.

## 2. Qué puede y qué no puede hacer el plugin

- Puede (defensa local, ya en `v1.8.7–v1.8.8`):
  - **Detached copy siempre**: ruta normal sirve `servCol.lists = served`
    (6 virtuales nuevas); ruta raw clona cada status list con
    `entries.slice()` + espejo `Entries`, inyecta en el clon, sirve copia.
    Nunca mutar `lists`/`entries` de entrada.
  - **Skip + warn** de entries sin `media` (originales y mapeadas).
  - **Race guard once**: si se ve una entry sin `media`, pedir un solo refetch
    vía `$app.invalidateClientQuery([...])` con flag `clmInvalidated` en
    `$store`. Silencioso si la entrada viene completa.
- No puede:
  - Arreglar el crash 1 (raw pre-hook) ni el crash 3 (anime-entry sin hook).
  - Impedir que Seanime genere el nil-`Media` interno.
- Criterio de cierre: re-evaluar / retirar el race guard solo cuando el fix
  aguas arriba se mergee y se confirme en release notes de Seanime. Hasta
  entonces el guard se queda aunque no cure.

## 3. Firmas (buscar en logs de Seanime / `$debug`)

- `invalid memory address or nil pointer dereference` + `collection_helper.go:31`,
  `collection.go:187`, `entry.go:120`, o `go-json ... ptrToBool ... echo.go:106`.
- `[clm] RACE-DETECTED hook=<hook> invalidated ANIME-COLLECTION-get-library-collection (once)`.
- `[custom-list-mapper] skipped ... entry without media` (original o mapeada).
- `[custom-list-mapper] served N status list(s), injected M entries` /
  `raw: injected M entries (custom lists kept: K)`.
- Logs de referencia del issue: `seanime-2026-11-27_18-51-50.log` (crashes 1+2),
  `seanime-2026-11-27_18-40-09.log`, `seanime-2026-11-27_18-37-21.log` (crash 3).

## 4. Cómo re-armar el kit (si vuelve algo similar)

Commits en `dev`, en orden de aplicación con `git cherry-pick`:

- `a2620b8`: race guard ligero con `invalidateClientQuery` once.
- `99416b5`: limpieza v1.8.8 (fuera código muerto, skips a debug).
- No aplicar el PR #1013 como parche local; vigilar upstream.
- Para cazarlo: habilitar `$debug`, reproducir con Home + My Lists cargando a
  la vez + colección grande inyectada tras periodo idle / rebuild, filtrar por
  `clm` y `custom-list-mapper`. No usar throttle global: solo defensa local.

## 5. Estado final: lo que queda en el código (impacto 0 en uso normal)

- Detached copy en las 4 rutas (normal + cached + raw + cached-raw).
- `claimed[mid]` por servido (originales primero, inyectados después, sin
  duplicados entre statuses).
- `get(o,a,b)` dual-case en todos los accesos a colección.
- Race guard once con `clmInvalidated` (un refetch por sesión como máximo).
- Skips defensivos con `warn` (visibles solo con debug alto).
- `mapping` desde `$store` (vivo) con fallback a `$storage` (persistido);
  `STATUS_ORDER` fijo de 6.

## 6. Retirado (diagnóstico cumplido)

- `readCustoms`, fetch BASE sin usar, snapshot de storage en cada hook.
- Diag temporal verboso de arranque (quedó el guard ligero + logs `served /
  injected`).
- Cualquier suelo global o throttle de hooks: no tocar ritmo de Seanime, solo
  defensa local (copia + skip + once).

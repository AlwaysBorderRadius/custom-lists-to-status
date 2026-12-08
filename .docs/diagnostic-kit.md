# Kit de diagnóstico (colección + concurrencia)

## 1. Incidente: `nil pointer` bajo concurrencia (conocido, aguas arriba)

- Síntoma: con Seanime hasta **v3.10.2**, al construir la colección de la
  librería bajo peticiones concurrentes con colecciones inyectadas grandes, la
  extensión falla de forma intermitente dentro del serve flow. La app no
  crashea: Seanime recupera el error, spamea notificaciones de error (y a
  veces Home queda vacía hasta la siguiente carga). La extensión sigue
  funcionando después.
- Firmas (buscar en logs de Seanime / `$debug`):
  - `nil pointer dereference` con `collection_helper.go:31` y `collection.go:187`.
  - `[clm] RACE-DETECTED hook=<hook> invalidated ANIME-COLLECTION-get-library-collection (once)`.
  - `[custom-list-mapper] skipped ... entry without media` (original o mapeada).
  - `[custom-list-mapper] served N status list(s), injected M entries` /
    `raw: injected M entries (custom lists kept: K)`.
- Causa raíz (hipótesis de trabajo): Seanime entrega a veces una colección a
  medio poblar (entries sin `media`) al arrancar, y el serve concurrente de la
  extensión mutaba la instancia cacheada compartida → panic aguas arriba.
- Contención definitiva (v1.8.7–v1.8.8):
  - **Detached copy siempre**: ruta normal sirve `servCol.lists = served`
    (6 virtuales nuevas); ruta raw clona cada status list con
    `entries.slice()` + espejo `Entries`, inyecta en el clon, sirve copia.
    Nunca mutar `lists`/`entries` de entrada.
  - **Skip + warn** de entries sin `media` (originales y mapeadas).
  - **Race guard once**: si se ve una entry sin `media`, pedir un solo refetch
    vía `$app.invalidateClientQuery([...])` con flag `clmInvalidated` en
    `$store`. Silencioso si la entrada viene completa.
  - Limpieza v1.8.8: fuera `readCustoms`, fetch BASE sin usar, snapshot de
    storage; logs de skip a debug.

## 2. Cómo re-armar el kit de diagnóstico completo (si vuelve algo similar)

Commits en `dev`, en orden de aplicación con `git cherry-pick` (rangos
orientativos, ajustar hashes al repo real tras el primer release con tags):

- `a2620b8`: race guard ligero con `invalidateClientQuery` once.
- `99416b5`: limpieza v1.8.8 (fuera código muerto, skips a debug).
- Futuro: si se añade tripwire (`served/injected` por hook + contador de
  entries sin `media`), commitearlo aislado para poder revertirlo sin tocar
  el merge.

Para cazarlo de nuevo: habilitar `$debug`, reproducir con Home + My Lists
cargando a la vez + colección grande inyectada, y filtrar por `clm` y
`custom-list-mapper`.

## 3. Estado final: lo que queda en el código (impacto 0 en uso normal)

- Detached copy en las 4 rutas (normal + cached + raw + cached-raw).
- `claimed[mid]` por servido (originales primero, inyectados después, sin
  duplicados entre statuses).
- `get(o,a,b)` dual-case en todos los accesos a colección.
- Race guard once con `clmInvalidated` (un refetch por sesión como máximo).
- Skips defensivos con `warn` (visibles solo con debug alto).
- `mapping` desde `$store` (vivo) con fallback a `$storage` (persistido);
  `STATUS_ORDER` fijo de 6.

## 4. Retirado (diagnóstico cumplido)

- `readCustoms`, fetch BASE sin usar, snapshot de storage en cada hook.
- Diag temporal verboso de arranque (quedó el guard ligero + logs `served /
  injected`).
- Cualquier suelo global o throttle de hooks: no tocar ritmo de Seanime, solo
  defensa local (copia + skip + once).

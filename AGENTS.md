# AGENTS.md — custom-list-mapper

Plugin de Seanime que mapea las **custom lists de AniList** a **listas de estado
virtuales** (CURRENT / REPEATING / PLANNING / PAUSED / COMPLETED / DROPPED),
para que Seanime detecte los animes marcados como `Hide from status lists`
en AniList.

## Stack

- **Seanime extension (JavaScript, single-file)**. Payload: `code.js` (~80 KB,
  `function init()` + 4 hooks + UI webview). Sin build: el fichero se sirve tal
  cual vía `payloadURI` (raw GitHub).
- **Manifest**: `custom-list-mapper.json` (`language: javascript`,
  `type: plugin`, scopes `anilist` + `storage`, sin unsafe flags → auto-updates
  activos).
- **UI**: Tray (`ctx.newTray`) + webview fullscreen (`ctx.newWebview`,
  `slot: screen`) para el mapeo por estado. Idiomas `es`/`en` vía
  `$storage.get("lang")`.
- **Distribución**: manifest raw `main` + marketplace comunitario
  (`Bas1874/Seanime-Marketplace`) + copia manual con `isDevelopment: true`.
  Sin binarios: el "artefacto" es el par inmutable `code.js + json` fijado por
  tag (ver Releases).
- Sin runtime local de Seanime: la verificación es `node --check code.js` +
  parse del json + revisión estática del diff + prueba en Seanime real.

## Ficheros clave

- `code.js` — payload. 4 hooks (`onGetAnimeCollection`,
  `onGetCachedAnimeCollection`, `onGetRawAnimeCollection`,
  `onGetCachedRawAnimeCollection`) + UI (`$ui.register`).
- `custom-list-mapper.json` — manifest de release (`isDevelopment: false`,
  `payloadURI`/`manifestURI`/`icon` a raw `main`).
- `README.es.md` — ES, fuente de verdad (se edita aquí).
- `README.md` — EN, portada + espejo vía `/translate` (no editar directo hasta
  `/translate`).
- `.tools/Validate-Plugin.ps1` — auditoría + staging a `.dist/vN/` (gitignored).
- `.docs/workflow.md` — ciclo plan → build → review + git + releases.
- `.docs/diagnostic-kit.md` — postmortem del race `nil pointer` + qué queda.

## Restricción dura (no negociable)

- Seanime compila **cada callback de hook en un runtime aislado**: la lógica de
  merge debe ser **fully self-contained** (no accede a outer vars).
  Consecuencia: la misma lógica vive **duplicada 4 veces** (2 rutas normal +
  2 rutas raw). Es intencional, no "DRY violado". Todo fix se aplica en las 4
  copias. Si algún día Seanime permite helpers compartidos, migrar y actualizar
  este fichero + `.docs/`.

## Convenciones

- Helpers canónicos duplicados por hook: `get(o,a,b)` dual-case
  (`mediaListCollection`/`MediaListCollection`, `entries`/`Entries`,
  `status`/`Status`...), `normList()`, `midOf()`, `copyObj()` shallow.
- **Detached copy race-safe**: nunca mutar la colección cacheada. Ruta normal:
  `servCol.lists = served` (6 listas virtuales). Ruta raw: copiar cada status
  list con `entries.slice()` + `Entries` espejo, inyectar, servir copia.
  Las copias llevan `entries` y `Entries` a la vez.
- **Dedup**: `claimed[mid]` global por servido. Originales primero, inyectados
  después. `copy.status = target` en inyectados.
- **Race guard (startup)**: si algún hook recibe entries sin `media`, saltar el
  merge de ese hook y pedir **un solo** refetch con
  `$app.invalidateClientQuery(["ANIME-COLLECTION-get-library-collection"])`,
  guardia `clmInvalidated` en `$store` (once por sesión). Silencioso si la
  entrada viene completa.
- **Raw vs normal**: la ruta normal construye las 6 virtuales desde cero; la
  ruta raw **inyecta en los status existentes y conserva las customs**
  (la página My Lists consume raw). No unificar comportamientos sin diseño
  explícito.
- **Store vs storage**: `$store.get/set("mapping")` = memoria viva (la leen los
  hooks); `$storage.get/set("mapping")` = persistido (lo lee/escribe la UI).
  La UI hace prime de `$store` al arrancar. `extraLists`/`lang` solo en
  `$storage`.
- **Logs**: prefijo `[custom-list-mapper]`, vía `$debug.info/warn/error`.
  Sin `$debug` no hay logs. No loguear colecciones enteras.
- `STATUS_ORDER` fijo: `CURRENT, REPEATING, PLANNING, PAUSED, COMPLETED, DROPPED`.
  Nombres localizados solo en UI servida, nunca como clave de mapeo.
- **Versión en un solo valor**: `custom-list-mapper.json: version` ==
  `code.js: loaded vX.Y.Z` == tag `vX.Y.Z` (lockstep). Se audita en el paso 0
  de `/release` (ver `.tools/Validate-Plugin.ps1`), no a ojo.
- **Manifest**: `manifestURI`/`payloadURI`/`icon` apuntan a raw `main` de
  `AlwaysBorderRadius/custom-lists-to-status`. `website` al repo. `readme: ""`
  se deja vacío (el marketplace usa el README del repo). Scopes solo
  `anilist` + `storage`: añadir otro scope desactiva auto-updates → requiere
  diseño + aviso en README.
- **README.md = EN (portada), README.es.md = ES (fuente)**, con nav cruzada.
  Se edita ES; EN es espejo vía `/translate` al final.
- Los `.conf` no existen aquí (a diferencia de mpv desuka): la config vive en
  `$storage` (`mapping`, `extraLists`, `lang`).

## Workflow (resumen; detalle en `.docs/workflow.md`)

Ciclo por tarea: **plan → build → review**. Tras cada build: verificación +
`/review` (subagente `reviewer`, read-only). Ramas: `main` estable,
`dev` trabajo diario. Tras build verificado: commit + push a `dev`
automático. A `main` solo por merge explícito `[vN] merge dev` + tag anotado
`vN` en lockstep (versión y tag siempre juntos).

## Releases (resumen; detalle en comando `/release`)

- Versión: `custom-list-mapper.json: version`; tag `v{misma}`.
  `code.js: loaded v{misma}` debe coincidir. Sin tags previos hoy: el primer
  release fundacional fija la base.
- Artefacto: `custom-list-mapper-vN.zip` (contiene `code.js` + `json` +
  `README.md` + `README.es.md` + `icon.png`) + copias sueltas en `.dist/vN/`
  (gitignored). La instalación sigue vía manifest raw; el zip es backup
  inmutable + prueba de `.../releases/download/vN/...`.
- Orden: `/changelog-preview` (dev, sin efectos) → README ES (fuente) →
  `/translate` (EN, al final) → merge `[vN]` + tag lockstep → `/release`
  (solo draft, jamás publish) → pulir draft en web → publish manual. Cuerpos
  editados a mano se preservan (solo se refresca `## Instalación` /
  `## Installation`).
- Beta privada: `-BetaLocal` empaqueta desde `dev` para reparto manual, sin
  tag/draft/merge.

## Versionado (qué sube a git)

- Se trackea: `code.js`, `custom-list-mapper.json`, `icon.png`, `README.md`,
  `README.es.md`, `AGENTS.md`, `.docs/`, `.opencode/`, `.tools/`,
  `ROADMAP.md`.
- Nunca: `.dist/` (staging + zips + bodies), `*.log`, backups locales,
  `extensions/` de Seanime ni dumps de colección.

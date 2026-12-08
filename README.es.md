<div align="center">

[🇬🇧 English](README.md) | 🇪🇸 Español

# 🇪🇸 Custom Lists to Status (ES)

</div>

Un plugin de Seanime que mapea tus **listas personalizadas de AniList** a **listas de estado virtuales** (CURRENT / REPEATING / PLANNING / PAUSED / COMPLETED / DROPPED), para que Seanime pueda detectar los animes que tienes marcados como **'Hide from status lists'** en AniList — animes que solo aparecen organizados en tus listas personalizadas.

## Funcionalidades

- Expone todos los animes de tus listas personalizadas dentro de las listas de estado estándar (Home, My Lists, librería local).
- Las entradas mapeadas se comportan como entradas normales: progreso, nota, repeticiones y fechas se conservan.
- Mapeo configurable por estado (qué listas personalizadas alimentan qué lista de estado), con interfaz de ajustes accesible desde el icono de la extensión en la bandeja.
- Interfaz en inglés (`en`) y español (`es`).

## Instalación

### Desde el marketplace
Añade el repositorio del marketplace comunitario en Seanime (**Extensions → Marketplace → Change repository**):

```text
https://raw.githubusercontent.com/Bas1874/Seanime-Marketplace/refs/heads/main/Marketplace/Main.json
```

O instala directamente por URL (**Extensions → Add extensions**): pega la URL del manifest.

```text
https://raw.githubusercontent.com/AlwaysBorderRadius/custom-lists-to-status/main/custom-list-mapper.json
```

### Manual (desarrollo)
Copia la carpeta del plugin dentro de `$SEANIME_DATA_DIR/extensions/` y recarga las extensiones, manteniendo `isDevelopment: true` en el manifest.

## Uso

1. En AniList, crea tus listas personalizadas (p. ej. "Viendo con doblaje", "Para más tarde", "Clásicos").
2. Abre la interfaz de ajustes del plugin haciendo clic en su icono en **Tray Plugins** y asigna cada lista personalizada a uno de los seis estados.
3. El plugin inyecta las entradas mapeadas en la lista de estado objetivo siempre que Seanime construye la colección.
4. Las entradas se deduplican: si un anime ya existe en una lista de estado, no se añade dos veces.

## Permisos

- `anilist` — lee tu colección de AniList (raw + normalizada) para fusionar las entradas de listas personalizadas.
- `storage` — guarda la configuración del mapeo.

No se usan unsafe flags, por lo que las auto-actualizaciones siguen activas.

## Problema conocido

Con Seanime **3.10.3 / 3.10.4 / 3.10.5-Saisei** (reportado en [seanime#1011](https://github.com/5rahim/seanime/issues/1011)), la colección puede fallar de forma intermitente con un error `nil pointer dereference` por entries con `Media` nil generadas internamente por Seanime (rebuild tras periodos idle). Hay 3 puntos de fallo y dos están fuera del alcance del plugin: el raw falla antes de que corra ningún hook y el endpoint de anime-entry no tiene hook. El plugin nunca emite entries sin `media` (skip en los 4 hooks). No es un crash de la aplicación: Seanime recupera el error y solo se spamean notificaciones (y a veces Home queda vacía hasta la siguiente carga). Workaround: re-sync completo (aguanta semanas). Fix propuesto en [seanime#1013](https://github.com/5rahim/seanime/pull/1013) (abierto, sin merge). Detalle técnico en `.docs/diagnostic-kit.md`.

## Desarrollo

- `code.js` — payload del plugin (JavaScript), v1.8.8.
- `custom-list-mapper.json` — manifest de release (`isDevelopment: false`, payload servido desde este repo).

## 🗺️ Roadmap

Planes futuros: [ROADMAP.md](ROADMAP.md).

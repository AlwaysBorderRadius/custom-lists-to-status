<div align="center">

[🇬🇧 English](README.md) | 🇪🇸 Español

[![Release](https://img.shields.io/github/v/release/AlwaysBorderRadius/custom-lists-to-status?style=for-the-badge)](https://github.com/AlwaysBorderRadius/custom-lists-to-status/releases) [![Stars](https://img.shields.io/github/stars/AlwaysBorderRadius/custom-lists-to-status?style=for-the-badge)](https://github.com/AlwaysBorderRadius/custom-lists-to-status/stargazers)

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

Con Seanime hasta **v3.10.2**, al construir la colección de la librería bajo peticiones concurrentes con colecciones inyectadas grandes, la extensión puede fallar de forma intermitente con un error `nil pointer dereference` (bug de Seanime, ver `collection_helper.go:31` y `collection.go:187`). No es un crash de la aplicación: Seanime recupera el error y solo se spamean notificaciones (y a veces Home queda vacía hasta la siguiente carga). La extensión sigue funcionando después.

## Desarrollo

- `code.js` — payload del plugin (JavaScript), v1.8.8.
- `custom-list-mapper.json` — manifest de release (`isDevelopment: false`, payload servido desde este repo).

## 🗺️ Roadmap

Ideas futuras: [ROADMAP.md](ROADMAP.md).

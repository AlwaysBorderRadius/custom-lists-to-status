<div align="center">

🇬🇧 English | [🇪🇸 Español](README.es.md)

[![Release](https://img.shields.io/github/v/release/AlwaysBorderRadius/custom-lists-to-status?style=for-the-badge)](https://github.com/AlwaysBorderRadius/custom-lists-to-status/releases) [![Stars](https://img.shields.io/github/stars/AlwaysBorderRadius/custom-lists-to-status?style=for-the-badge)](https://github.com/AlwaysBorderRadius/custom-lists-to-status/stargazers)

# 🇬🇧 Custom Lists to Status (EN)

</div>

A Seanime plugin that maps your **AniList custom lists** into **virtual status lists** (CURRENT / REPEATING / PLANNING / PAUSED / COMPLETED / DROPPED), so that Seanime can detect the anime you've marked as **'Hide from status lists'** in AniList — anime that only appear organized in your custom lists.

## Features

- Exposes all your custom list anime inside the standard AniList status lists (Home, My Lists, local library).
- Mapped entries behave like normal status entries: progress, score, repeat and dates are preserved.
- Configurable mapping per status (which custom lists feed which status list), with a settings UI available from the plugin's icon in the tray.
- English (`en`) and Spanish (`es`) interface.

## Installation

### From the marketplace
Add the community marketplace repository in Seanime (**Extensions → Marketplace → Change repository**):

```text
https://raw.githubusercontent.com/Bas1874/Seanime-Marketplace/refs/heads/main/Marketplace/Main.json
```

Or install directly by URL (**Extensions → Add extensions**): paste the raw manifest URL

```text
https://raw.githubusercontent.com/AlwaysBorderRadius/custom-lists-to-status/main/custom-list-mapper.json
```

### Manual (development)
Copy the plugin folder into `$SEANIME_DATA_DIR/extensions/` and reload extensions, keeping `isDevelopment: true` in the manifest.

## Usage

1. In AniList, create your custom lists (e.g. "Watching with dubs", "For later", "Classics").
2. Open the plugin settings UI by clicking its icon in **Tray Plugins** and assign each custom list to one of the six statuses.
3. The plugin injects the mapped entries into the target status list whenever Seanime builds the collection.
4. Entries are deduplicated: if an anime is already present in a status list, it is not added twice.

## Permissions

- `anilist` — reads your AniList collection (raw + normalized) to merge custom list entries.
- `storage` — persists the mapping configuration.

No unsafe flags are used, so auto-updates stay enabled.

## Known issue

With Seanime up to **v3.10.2**, building the library collection under concurrent requests with large injected collections can intermittently fail inside the extension's serve flow (`nil pointer dereference` — upstream Seanime bug, see `collection_helper.go:31`, `collection.go:187`). The app does not crash: the error is recovered by Seanime, so you just get spammy error notifications (and possibly an empty Home until the next load). The extension keeps working afterwards.

## Development

- `code.js` — plugin payload (JavaScript), v1.8.8.
- `custom-list-mapper.json` — release manifest (`isDevelopment: false`, payload served from this repo).

## 🗺️ Roadmap

Future ideas: [ROADMAP.md](ROADMAP.md).

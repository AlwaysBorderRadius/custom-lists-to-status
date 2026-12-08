<div align="center">

🇬🇧 English | [🇪🇸 Español](README.es.md)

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

With Seanime **3.10.3 / 3.10.4 / 3.10.5-Saisei** (reported in [seanime#1011](https://github.com/5rahim/seanime/issues/1011)), the collection can intermittently fail with a `nil pointer dereference` caused by entries with nil `Media` generated internally by Seanime (rebuild after idle periods). There are 3 crash sites and two are out of the plugin's reach: the raw collection fails before any hook runs and the anime-entry endpoint has no hook. The plugin never emits entries without `media` (skip in all 4 hooks). It is not an app crash: Seanime recovers the error, so you just get spammy error notifications (and possibly an empty Home until the next load). Workaround: full re-sync (lasts weeks). Fix proposed in [seanime#1013](https://github.com/5rahim/seanime/pull/1013) (open, unmerged). Technical detail in `.docs/diagnostic-kit.md`.

## Development

- `code.js` — plugin payload (JavaScript), v1.8.8.
- `custom-list-mapper.json` — release manifest (`isDevelopment: false`, payload served from this repo).

## 🗺️ Roadmap

Future ideas: [ROADMAP.md](ROADMAP.md).

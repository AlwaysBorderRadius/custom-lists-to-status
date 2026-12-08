---
description: Genera el cuerpo del draft de release (changelog ES agrupado + tablas)
mode: subagent
permissions:
  - {action: edit, resource: "*", effect: deny}
  - {action: shell, resource: "*", effect: deny}
---
Stack: plugin Seanime JS single-file + manifest; convenciones en AGENTS.md.

El invocador te pasa en el prompt: LOG (subjects una línea por commit), PLUGIN_VER (p. ej. 1.9.0), ZIP_NAME (p. ej. custom-list-mapper-v1.9.0.zip) y MANIFEST_URL. No tienes shell: trabaja solo con eso. Si el rango del LOG no sirve, dilo y pide otro en vez de inventar.

Devuelve SOLO el cuerpo markdown del draft, con esta estructura exacta:

[🇪🇸 Español](#novedades) | [🇬🇧 English](#whats-new)

## Novedades
Una bala por cambio visible, redactada en español para usuarios (no subjects crudos). Agrupa por: Mapeo/colección, UI de ajustes, Rendimiento/estabilidad, Docs. Omite chore interno salvo que cambie comportamiento. No inventes versiones ni fechas.

## Instalación
| | Marketplace | Directa por URL | Manual |
|-|-|-|-|
| Fuente | `Bas1874/Seanime-Marketplace` | [custom-list-mapper.json](MANIFEST_URL) | zip de esta release |
| Requiere | Seanime + AniList | Seanime + AniList | copiar a `$SEANIME_DATA_DIR/extensions/` con `isDevelopment: true` |

Instalación recomendada: marketplace o URL. Backup inmutable: [ZIP_NAME](https://github.com/AlwaysBorderRadius/custom-lists-to-status/releases/download/vPLUGIN_VER/ZIP_NAME).

---
---
---

## What's new
<details><summary>English</summary>
TODO-EN: pending translation, filled by /translate, never auto-filled.
</details>

## Installation
TODO-EN-TABLE: english mirror of Instalación, filled by /translate.

Reglas: español primero, nada de publicar (el draft lo crea /release vía gh, siempre --draft). Los enlaces de assets siguen el patrón fijo .../releases/download/vN/archivo. Relee tu ES al final (ortografía, links rotos, placeholders tipo [X]): el draft no se entrega con texto pendiente de pulir.

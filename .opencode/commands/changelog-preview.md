---
description: Vista previa del changelog ES para la proxima release (sin crear nada en GitHub)
agent: releaser
---
Genera SOLO el cuerpo del draft en modo preview (sin crear nada en GitHub).

Base del rango: el tag del último release PUBLICADO (hoy: `v1.8.8`, tag fundacional; el draft aún pendiente). Tras publicar vN, actualiza esta línea con la nueva base. Si el LOG de abajo no cubre el rango pedido, pide el log correcto en vez de inventar.

Datos:
!`git tag --list --sort=version:refname`
!`git log --no-color v1.8.8..HEAD --oneline`

PLUGIN_VER = valor actual de `version` en custom-list-mapper.json.

El agente principal guarda tu salida en .dist/vPLUGIN_VER-notes.md para usarla de chuleta del README. No ejecutes nada, no toques GitHub.

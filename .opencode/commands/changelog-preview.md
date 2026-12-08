---
description: Vista previa del changelog ES para la proxima release (sin empaquetar ni subir)
agent: releaser
---
Genera SOLO el cuerpo del draft en modo preview (sin crear nada en GitHub).

Base del rango: el tag del último release PUBLICADO. Hoy aún no hay tags (repo sin releases): el primer release fundacional usará todo `main` o el rango que indique el usuario en el mensaje. Tras publicar vN, actualiza la línea 13 con la nueva base. Si el LOG de abajo no cubre el rango pedido, pide el log correcto en vez de inventar.

Datos (tras publicar vN, actualizar la base):
!`git tag --list --sort=version:refname`
!`git log --no-color --oneline -30`

PLUGIN_VER = valor actual de `version` en custom-list-mapper.json. ZIP_NAME = custom-list-mapper-vPLUGIN_VER.zip. MANIFEST_URL = valor de `manifestURI` en el json.

El agente principal guarda tu salida en .dist/vPLUGIN_VER-notes.md para usarla de chuleta del README. No ejecutes nada, no toques GitHub.

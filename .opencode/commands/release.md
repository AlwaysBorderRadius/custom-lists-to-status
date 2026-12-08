---
description: Congela main+tag, valida, empaqueta zip y crea/actualiza el draft (siempre draft)
---
Flujo /release (el agente principal lo ejecuta paso a paso, nada es automático):

0. Auditoría de versiones (fail-fast, aborta si algo difiere):
   ejecutar `powershell -ExecutionPolicy Bypass -File .tools/Validate-Plugin.ps1 -Version N`
   (valida `json version == code.js loaded vN`, `manifestURI/payloadURI/icon`,
   `isDevelopment: false`, scopes `anilist+storage`, cross-links README.md <->
   README.es.md, `node --check code.js` si hay node). Además exige
   `README.es.md` ya editado (fuente ES); el README.md en inglés es espejo vía
   /translate: no auditar ni copiar del EN hasta que exista.
1. Precondiciones: rama `dev` limpia de lo que se va a publicar,
   `current_version` del manifest igual al tag previsto. Si el ES del draft se
   pulió en la web, esa es la versión buena.
2. Merge `dev` -> `main` con mensaje `[vN] merge dev: <resumen>` + tag anotado
   `vN` en lockstep (workflow en .docs/workflow.md). Solo cuando el usuario lo
   ordene. Post-merge obligatorio (el commit de merge dejaría a `dev` 1 behind
   por diseño): `checkout dev` -> `merge main` (fast-forward, sin commits
   nuevos) -> push `dev`. Resultado: `dev` == `main` y el tag queda contenido
   en ambas. Excepción docs-only (solo con orden explícita): si solo hay que
   publicar docs (`*.md`, sin código ni versión), merge `dev` -> `main` con
   mensaje `docs sync: <resumen> (sin version ni release)`, SIN tag, + sync de
   vuelta a `dev`. Esos commits se filtran del LOG del próximo draft.
3. Ejecutar `.tools/Validate-Plugin.ps1 -Version N` en modo normal (exige main
   limpio + tag en HEAD). Artefactos quedan en `.dist/vN/` (gitignored):
   copias de `code.js`, `custom-list-mapper.json`, `README.md`,
   `README.es.md`, `icon.png` + `custom-list-mapper-vN.zip`.
4. Cuerpo del draft: delega en el subagente `releaser` pasándole en el prompt
   el LOG (`git log --no-color <ultimo-publicado>..vN --oneline`), PLUGIN_VER,
   ZIP_NAME y MANIFEST_URL. Guarda su salida en `.dist/vN-body.md`. Relee el ES
   antes de seguir (ortografía, links, placeholders): no pases al paso 5 con
   texto pendiente de pulir.
5. `gh release create vN --draft --title "vN" -F .dist/vN-body.md .dist/vN/*.zip`
   (el zip es backup inmutable; la instalación sigue vía manifest raw).
   Si existe draft del MISMO tag: respalda su cuerpo en `.dist/` y actualiza in
   place (`gh release edit` + re-subida del zip homónimo); si el cuerpo fue
   editado a mano en la web, solo regenera el esqueleto fijo (nav de idiomas,
   separadores `---`, bloques `## Instalación` / `## Installation`, TODOs EN) y
   conserva las secciones ES editadas; nunca regeneres todo sin orden explícita.
   Draft de OTRO tag: no tocar. Tag ya publicado: abortar. Jamás publicar (el
   publish es clic manual del usuario).
6. Deja la URL del draft para revisión. Verificación + `/review` antes del push
   a `main`.

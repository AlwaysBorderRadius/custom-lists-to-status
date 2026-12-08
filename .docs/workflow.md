# Workflow plan → build → review

1. **Plan**: solo diseño, sin tocar código.
2. **Build**: implementación en una rama/sesión por tarea coherente.
3. **Review**: verificación obligatoria + `/review` (delega en el subagente
   `reviewer`: sesión hija, contexto fresco, read-only; reporta por severidad
   con archivo y línea).

## Git

- `main` = solo estable. `dev` = trabajo diario (puede romper).
- Tras cada build verificado (verificación OK + review sin críticos):
  `commit + push` a `dev` automáticamente, sin pedir permiso.
- A `main` SOLO por merge cuando el usuario lo diga explícito. Nunca commit
  directo a `main`.
- Merge a `main` con versión en el mensaje: `[vN] merge dev: <resumen>`
  + cuerpo con los subjects de `git log --no-merges main..dev`.
- Tag anotado sobre ese mismo commit (`git tag -a vN` + push junto con
  `main`). Versión y tag suben siempre juntos: cada merge a `main` es
  candidato a release; la release pública se declara aparte, sin renumerar.
- Rollback: en `dev`, `reset --hard` al commit bueno; en `main`, `revert`
  del merge (`reset` al tag con `--force` solo en emergencia).
- Excepción docs-only (solo con orden explícita): si solo hay que publicar
  docs (`*.md`, sin código ni versión), merge `dev` -> `main` con mensaje
  `docs sync: <resumen> (sin version ni release)`, SIN tag, + sync de vuelta
  a `dev`. Esos commits se filtran del LOG del próximo draft.

## Verificación (antes de cada commit a `dev`)

1. `.tools/Validate-Plugin.ps1` en modo auditoría (sin `-Version` pide la del
   manifest; falla si `json version != code.js loaded v`).
2. `node --check code.js` si hay node (el script lo intenta solo).
3. `/review` sin críticos.
4. Smoke en Seanime real cuando el cambio toca hooks o UI (ver
   `.docs/diagnostic-kit.md` para el caso concurrente).

## Releases lite: solo changelog (draft-first, publish manual)

- Preview en `dev` (`/changelog-preview`, sin efectos) → README ES con el
  preview de chuleta → `/translate` al final → merge `[vN]` + tag lockstep
  → `/release` crea/actualiza el draft solo con notas (`--draft` siempre; mismo
  tag = update in place; tag publicado = abortar). Sin artefactos: nada de
  zips ni staging en `.dist/` (solo `*-notes.md` y `*-body.md`). Sin sección
  de instalación en el changelog (vive solo en los READMEs). Cuerpos editados
  a mano en la web se preservan: solo se refresca `## Novedades` /
  `## What's new`, regenerar todo exige orden explícita.
- Publish manual en la web.
- Base actual del LOG: `v1.8.8` (tag fundacional; funciona como v1.0 pública:
  sin changelog retrospectivo, el primer changelog con contenido será el de la
  próxima `vN` con cambios visibles).

## Docs y skills

- Al cambiar estructura/stack/workflow: actualizar `AGENTS.md` y `.docs/`.
- Patrón repetido 3 veces → extraer a skill/comando.
- Al cambiar hooks/storage/UI: actualizar `AGENTS.md` (convenciones) +
  `README.es.md` (fuente) y regenerar EN vía `/translate`.

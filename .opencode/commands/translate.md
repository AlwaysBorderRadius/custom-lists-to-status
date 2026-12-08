---
description: Traduce al ingles el README principal y la seccion EN del draft desde el ES congelado
---
Flujo /translate (último paso antes del merge, solo con el ES ya cerrado):

1. Fuentes congeladas pre-merge: `README.es.md` en `dev` + notas del preview
   (`.dist/vN-notes.md` de `/changelog-preview`). Si el draft ya existe y su
   cuerpo ES está más pulido (vía `gh release view vN --json body`), ese manda;
   si discrepan, pregunta.
2. Genera `README.md` (traducción fiel del ES como portada en inglés, con
   cabecera `🇬🇧 English | [🇪🇸 Español](README.es.md)` en EN y
   `[🇬🇧 English](README.md) | 🇪🇸 Español` en ES). Hasta ejecutar /translate,
   README.md es el EN antiguo sin nav: no auditar ni copiar de él, y no tocar
   el ES.
3. Genera la sección EN del cuerpo (`## What's new` completa + tabla
   `## Installation` espejo con los mismos enlaces) para pegar en el draft. No
   toques el ES.
4. Muestra el resultado para revisión humana. No commitea solo: incluye los
   ficheros en el siguiente commit a `dev` tras el visto bueno.

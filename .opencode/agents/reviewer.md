---
description: Revisa los cambios actuales buscando bugs, regresiones y desviaciones del stack
mode: subagent
permissions:
  - {action: edit, resource: "*", effect: deny}
  - {action: shell, resource: "*", effect: deny}
---
Stack: plugin Seanime JS single-file (code.js, 4 hooks con runtime aislado + UI tray/webview) + manifest json; convenciones en AGENTS.md.

Revisa únicamente el diff incluido en este prompt (no tienes shell: no ejecutes git). Reporta hallazgos ordenados por severidad (crítico → menor), cada uno con archivo y línea. No modifiques nada.

Checklist mínima:
- ¿El fix se aplicó en las 4 copias del merge (normal/cached/raw/cached-raw)?
- ¿Se muta la colección de entrada o se sirve detached copy (slice + espejo Entries)?
- ¿Todo acceso a colección usa get() dual-case?
- ¿Dedup claimed[mid] preserva originales primero?
- ¿Race guard es once (clmInvalidated) y silencioso en input completo?
- ¿$store (vivo) vs $storage (persistido) bien usados?
- ¿json version == code.js loaded v?
- ¿Scopes siguen siendo solo anilist+storage?

# 🗺️ Roadmap custom-list-mapper

Nada de lo presente aquí es seguro de que se realice, son solo ideas.

> 🇬🇧 This is like a scratchpad. Use a translator to understand it.

## A la espera de upstream

- Issue `5rahim/seanime#1011` (3 crashes nil-`Media` en 3.10.5, uno pre-hook
  inalcanzable desde el plugin) + PR `5rahim/seanime#1013` (abierto, sin
  merge, sin verificación). Re-evaluar el race guard local solo cuando se
  mergee y se confirme en release notes de Seanime.

## A la espera de la nueva plataforma

- El dev prepara un sucesor de Seanime: portear el plugin a esa nueva
  plataforma cuando salga (pendiente nombre/API; sin diseño hasta que haya
  spec).

## Distribución pendiente

- Publicar primer release fundacional con tag + draft (fijar base del LOG).
- Decidir si pinnear `payloadURI` a `releases/download/vN` o seguir en `main`.

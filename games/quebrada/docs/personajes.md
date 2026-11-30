# Personajes (sprites del reparto)

Cada personaje tiene su hoja `sprites/npc_<id>.png/.json` (20 fotogramas de 24x38: idle y walk en 4 direcciones, como `dummy`),
generada por `tools/tilegen/chars_cast.mjs` (`node tools/tilegen/chars_cast.mjs`; `PREVIEW_DIR=dir` escribe `cast_x4.png`; `CHECK=1` detecta deriva y esta en `CUTGEN` del Makefile).

- `npc_pj` = el jugador (todas las escenas). Reparto: mama, papa, abuela_paula, abuelo_pepe, abuela_ana, maria, lito, enrique, vecino, lencho, tina, tio, simio.
- Cambiar el aspecto: editar su entrada en `CAST` y regenerar. Usar arte propio: reemplazar `sprites/npc_<id>.png` con la misma rejilla y etiquetas.
- `npc_placeholder.SHEETS` lista los ids con hoja; los demas usan el gris `dummy`. Las escenas registran todas las hojas.
- Dentro de las casas, los interactables con propiedad `npc` (con hoja) crean su sprite en `interaction.lua` en lugar de la figura de color.

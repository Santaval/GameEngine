# Hallazgos (huevos de pascua)

14 objetos escondidos por zona1. Se recogen con **E**, quedan en la pestaña **Hallazgos** de la libreta
(encontrados con su arte y descripción; el resto como «???» con una pista vaga) y al juntar todos se
consigue el logro «Explorador de la quebrada».

- Arte y posiciones: `tools/tilegen/hallazgos.mjs` → `sprites/hallazgos.png` (tira de 16x16) y
  `scripts/hallazgos_data.lua` (posiciones). Las posiciones salen de `maps/zona1.tmx` con semilla fija:
  tiles alcanzables desde el spawn, lejos de puertas/spawns y a ≥25 tiles entre sí. Para mover uno,
  cambia su caja de búsqueda en `EGGS` y regenera (`make tiles`, o `node tools/tilegen/hallazgos.mjs`).
- Textos (título, línea al recogerlo, descripción, pista): `DEFS` en `scripts/hallazgos.lua`.
- Estado: flag `hallazgo.<id>` en world_state (se guarda con la partida).
- Mundo: `hallazgos.tick(dt, map)` desde `on_tick` de `zona1_scene.lua`; crea los sprites una vez por escena
  y registra un interactuable «Recoger»; un destello breve cada ~3 s ayuda a verlos.
- Libreta: `libreta_logic.hallazgo_rows` y la pestaña 3 de `libreta_ui.lua`.
- Para añadir uno: dibujo en `DRAW` + entrada en `EGGS` (mismo orden) + entrada en `DEFS`.

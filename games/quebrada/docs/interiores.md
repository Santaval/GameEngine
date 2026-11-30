# Interiores: zoom y luces de noche

## Zoom del mundo
El juego va a 1280x720 y los cuartos miden 256x176 px (mama: 192x144), asi que se ven como una caja pequena. El motor tiene ahora
`set_camera_zoom(z)` (docs en `engine/docs/lua-api.md`): la camara ve `1280x720 / z` y SDL lo escala z veces. Solo escala el mundo:
el HUD, los dialogos, el texto y `get_screen_size()` siguen en 1280x720; `get_view_size()` da lo que ve la camara.

- `town_controller` aplica `cfg.zoom` al cargar la escena (el motor lo reinicia a 1 al descargarla): casa de mama `zoom = 6` (vista 240x150), Paula / Ana / abastecedor `zoom = 5` (vista 288x180); valores para el tamaño lógico 1440x900 de la demo (con 1280x720 eran 5 y 4). El exterior no define zoom.
- `walker.lua` usa `get_view_size` para centrar la camara; los cuartos mas chicos que la vista quedan centrados.
- Hace falta reconstruir el motor (`make build`); sin el, `set_camera_zoom` no existe y los interiores se ven pequenos como antes.

## Luces de noche
`interior_map.mjs` agrega un grupo de objetos `lights` (clase `light`, `only = dusk,night`) a cada interior; `time_of_day.init` las crea, se funden al cambiar la hora y de dia estan apagadas.
- Paula y Ana: lampara de la mesa, fogon, luz de luna por la ventana y velas de la repisa. Mama: lampara, ventana y cama. Abastecedor: bombillo del mostrador, nevera y bodega.
- Para ajustar: editar las listas `LIGHTS_*` y regenerar (`node tools/tilegen/gen.mjs`).

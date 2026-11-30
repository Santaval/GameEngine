# Mapa del mundo (tecla M)

Pantalla de mapa de la zona 1 para saber adonde ir con cada mision y poder explorar el mundo abierto.

- **Abrir/cerrar:** `M` (accion `mapa`, tecla 109, solo en `scenes/main.lua`; el controlador la activa con `world_map = true` en `zona1_scene.lua`). Bloquea al jugador como la libreta.
- **Uso:** Arriba/Abajo eligen una mision de la lista; `E` acerca (x3) o aleja la vista centrada en su destino. Cuadro verde parpadeante = el jugador.
- **Marcadores:** numerados, dorado = principal, blanco = secundaria (chequelo, Lito, camisa blanca), verde = opcional (Abuela Ana). Las misiones sin lugar conocido salen en la lista como "(sin marcador)".

## Piezas
| Archivo | Rol |
|---|---|
| `tools/tilegen/map_zona1.mjs` | Renderiza la zona 1 y la reduce 8x -> `sprites/map_zona1.png` (1160x374). Volver a correrlo tras `make tiles`. |
| `scripts/worldmap_logic.lua` | Logica pura: `entries(ctx)` (destino segun el estado de cada mision), `view`, `project`, `step`. |
| `scripts/worldmap.lua` | Entrada y dibujo (`draw_image` hud con la tira `cut_ui`). |
| `scripts/town_controller.lua` | Abre/cierra, bloquea input e interacciones (`ui_open()`). |

## Anadir el destino de una mision nueva
En `worldmap_logic.entries` agregar un bloque `if acc("<id>") then door(...)` (puerta o spawn del TMX por nombre) o `npc(...)` (posicion de `day_npcs`). Sin lugar: `add(id, kind, titulo, pista)`.

-- Controlador del interior de la casa de Abuela Ana (scenes/house_ana.lua), copia de house_abastecedor_scene.lua.
-- La puerta de salida vuelve al mapa del que se entro (@return).
-- Requiere chequelo_day para que quede registrado dialogue.on_end.abuela_ana (la historia del chequelo se cuenta aqui).
local chequelo_day = require("chequelo_day") -- registra dialogue.on_end.abuela_ana

update = require("town_controller").make_update({
  map = "maps/house_ana.tmx",
  tile_map = true,
  zoom = 5, -- 256x176 -> vista de 288x180 (1440x900): el cuarto llena la pantalla
  world_debug = false,
  scenes = {
    ["maps/zona1.tmx"] = "scenes/main.lua",
    ["maps/house_ana.tmx"] = "scenes/house_ana.lua",
  },
})

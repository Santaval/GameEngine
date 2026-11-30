-- Flechas en el mundo sobre el destino de cada mision activa (puerta o persona), con el mismo calculo
-- que el mapa (worldmap_logic.entries). Dorada = principal, blanca = secundaria, verde = opcional.
-- Las misiones de la noche (chequelo / volver_casa) ya tienen su guia en home_hint.lua: se omiten.
-- tick(dt, idx) lo llama el controlador de zona1 (cfg.on_tick).
local tod = require("time_of_day")
local dialogue = require("dialogue")
local story = require("story")
local worldmap = require("worldmap")

local M = {}
local COLORS = { main = { 255, 220, 80 }, side = { 240, 240, 255 }, optional = { 140, 240, 140 } }
local SKIP = { volver_casa = true }
local clock, refresh, list = 0, 0, {}

-- Flecha hacia abajo de 3 filas, con borde oscuro
local function arrow(x, y, c)
  for i = 0, 2 do
    local w = 9 - i * 3
    draw_rect_world(x - (w + 2) / 2, y + i * 3 - 1, w + 2, 4, 20, 20, 30, 220, true)
  end
  for i = 0, 2 do
    local w = 9 - i * 3
    draw_rect_world(x - w / 2, y + i * 3, w, 3, c[1], c[2], c[3], 255, true)
  end
end

function M.tick(dt, idx)
  clock = clock + dt
  refresh = refresh - dt
  if refresh <= 0 then
    refresh = 0.5
    list = worldmap.current_entries(idx)
  end
  if dialogue.is_open() or story.is_open() or worldmap.is_open() or tod.is_busy() then return end
  if libreta_state and libreta_state.open then return end
  local night = tod.get() == "night"
  for _, e in ipairs(list) do
    if e.x and not SKIP[e.id] and not (night and e.id == "chequelo") then
      local bob = math.floor(math.sin(clock * 5) * 3 + 0.5)
      arrow(math.floor(e.x), math.floor(e.y) - 40 + bob, COLORS[e.kind] or COLORS.main)
    end
  end
end

return M

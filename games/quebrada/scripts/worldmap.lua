-- Mapa del mundo (tecla M): vista de la zona 1 con un marcador numerado por cada mision activa y la lista
-- de abajo diciendo adonde ir. Arriba/abajo eligen, E acerca/aleja la vista sobre el destino elegido.
-- Imagen: sprites/map_zona1.png (node tools/tilegen/map_zona1.mjs). Logica en worldmap_logic.lua.
-- Todo se dibuja con draw_image en la capa hud (las imagenes hud tapan a draw_rect), con la tira de colores cut_ui.
local ws = require("world_state")
local missions = require("missions")
local tod = require("time_of_day")
local logic = require("worldmap_logic")

local M = {}
local FONT = "default"
local open_, sel, zoomed, clock = false, 1, false, 0
local was = {}
local idx_ = nil   -- indice del mapa (puertas, spawns) que pasa el controlador

-- Colores de la tira cut_ui
local C_BLACK, C_GOLD, C_BG, C_CREAM, C_SHADE, C_WHITE, C_GREEN, C_GRAY = 0, 1, 2, 3, 4, 5, 6, 7

local function px(c, x, y, w, h, a)
  draw_image("cut_ui", x, y, w, h, a or 255, "hud", { src = { x = c, y = 0, w = 1, h = 1 } })
end

local function text(x, y, s, r, g, b)
  draw_text(x + 1, y + 1, s, FONT, 0, 0, 0, 255)
  draw_text(x, y, s, FONT, r, g, b, 255)
end

local function held(a, b) return is_action_activated(a) or (b ~= nil and is_action_activated(b)) or false end
local function edge(k, down)
  local p = down and not was[k]
  was[k] = down
  return p
end

function M.is_open() return open_ end

-- Contexto para worldmap_logic.entries
local function context()
  local ok_d, dn = pcall(require, "day_npcs")
  local npcs = {}
  if ok_d then
    npcs.lito, npcs.papa, npcs.enrique = dn.LITO, dn.PAPA, dn.ENRIQUE
  end
  return {
    state = missions.state, has = ws.has, phase = tod.get(), npc = npcs,
    at = function(name)
      local idx = idx_ or { doors = {}, spawns = {} }
      for _, d in ipairs(idx.doors or {}) do
        if d.name == name then return d.rect.x + d.rect.w / 2, d.rect.y + d.rect.h / 2 end
      end
      local s = (idx.spawns or {})[name]
      if s then return s.x, s.y end
    end,
    can_ana = function()
      local ok, cd = pcall(require, "chequelo_day")
      return ok and cd.can_start() or false
    end,
  }
end

local entries = {}

-- Entradas actuales para el HUD del mundo (mission_markers.lua)
function M.current_entries(idx)
  idx_ = idx or idx_
  return logic.entries(context())
end

function M.open(idx)
  idx_ = idx or idx_
  ws.set("worldmap.opened", true) -- el tutorial (tutorial.lua) ya sabe que lo abrio
  entries = logic.entries(context())
  if sel < 1 or sel > #entries then sel = (#entries > 0) and 1 or 0 end
  zoomed = false
  open_ = true
  was = {}
  edge("u", held("walk_up", "walk_up_alt"))
  edge("d", held("walk_down", "walk_down_alt"))
  edge("ok", held("interact", "interact_alt"))
end

function M.close() open_ = false end
function M.reset() open_ = false; entries = {}; sel = 1 end

function M.update(dt)
  if not open_ then return end
  clock = clock + dt
  if edge("u", held("walk_up", "walk_up_alt")) then sel = logic.step(sel, -1, #entries) end
  if edge("d", held("walk_down", "walk_down_alt")) then sel = logic.step(sel, 1, #entries) end
  if edge("ok", held("interact", "interact_alt")) then zoomed = not zoomed end
end

local KIND_COLOR = { main = { 255, 220, 80 }, side = { 150, 220, 255 }, optional = { 150, 240, 150 } }
local KIND_PX = { main = C_GOLD, side = C_WHITE, optional = C_GREEN }

function M.draw()
  if not open_ then return end
  local sw, sh = get_screen_size()
  local lh = get_line_height(FONT)
  if not lh or lh <= 0 then lh = 12 end
  px(C_BLACK, 0, 0, sw, sh, 235)

  text(24, 10, "Mapa", 255, 220, 80)
  text(24 + 60, 10, (tod.get() == "night") and "(de noche)" or "", 150, 150, 160)

  -- visor
  local vx, vy, vw, vh = 60, 36, logic.MAP_W, logic.MAP_H
  if vw > sw - 120 then vw = sw - 120 end
  local pwx, pwy
  if player_entity then
    local a, b = get_position(player_entity)
    pwx, pwy = a + 12, b + 32
  end
  local cur = entries[sel]
  local cx, cy
  if cur and cur.x then cx, cy = cur.x / logic.SCALE, cur.y / logic.SCALE
  elseif pwx then cx, cy = pwx / logic.SCALE, pwy / logic.SCALE end
  local view = logic.view(zoomed and logic.ZOOM_IN or 1, cx, cy, vw, vh)
  px(C_SHADE, vx - 3, vy - 3, view.w * view.k + 6, view.h * view.k + 6, 255)
  draw_image("map_zona1", vx, vy, view.w * view.k, view.h * view.k, 255, "hud",
    { src = { x = math.floor(view.x), y = math.floor(view.y), w = math.floor(view.w), h = math.floor(view.h) } })

  -- jugador (cuadro blanco que parpadea)
  if pwx then
    local x, y = logic.project(pwx, pwy, view, vx, vy)
    if x and math.floor(clock * 3) % 2 == 0 then
      px(C_BLACK, x - 4, y - 4, 8, 8, 255)
      px(C_GREEN, x - 3, y - 3, 6, 6, 255)
    end
  end

  -- marcadores numerados (el elegido es mas grande y late)
  for i, e in ipairs(entries) do
    if e.x then
      local x, y = logic.project(e.x, e.y, view, vx, vy)
      if x then
        local s = (i == sel) and (14 + math.floor(math.abs(math.sin(clock * 4)) * 4)) or 12
        px(C_BLACK, x - s / 2 - 1, y - s / 2 - 1, s + 2, s + 2, 255)
        px(KIND_PX[e.kind] or C_GOLD, x - s / 2, y - s / 2, s, s, 255)
        local n = tostring(i)
        draw_text(x - 3, y - 5, n, FONT, 0, 0, 0, 255)
      end
    end
  end

  -- lista
  local ly = vy + view.h * view.k + 18
  if #entries == 0 then
    text(vx, ly, "No tenés nada pendiente. Explorá el pueblo cuando quieras.", 235, 225, 200)
  else
    for i, e in ipairs(entries) do
      local col = KIND_COLOR[e.kind] or KIND_COLOR.main
      local pre = (i == sel) and "> " or "  "
      local dim = (i == sel) and 1 or 0.75
      text(vx, ly, pre .. i .. "  " .. e.title, col[1] * dim, col[2] * dim, col[3] * dim)
      local where = e.hint .. (e.x and "" or "  (sin marcador)")
      text(vx + 28, ly + lh, where, 200 * dim, 200 * dim, 205 * dim)
      ly = ly + lh * 2 + 4
    end
  end

  text(vx, sh - lh - 8, "Arriba/Abajo: elegir    E: acercar / alejar    M: cerrar    Cuadro verde: vos", 150, 150, 160)
end

return M

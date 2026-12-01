-- Logica pura del mapa del mundo (worldmap.lua): destinos de las misiones y proyeccion mundo -> pantalla.
-- No usa el motor: recibe un `ctx` con state(id), has(flag), phase ("day"/"night"), at(name) -> x, y de un
-- objeto del mapa (puerta o spawn) y npc[name] = {x, y} (esquina del muneco de 24x38). Docs: docs/worldmap.md
local M = {}

M.SCALE = 8          -- 1 px de la imagen del mapa = 8 px de mundo (tools/tilegen/map_zona1.mjs)
M.MAP_W, M.MAP_H = 1160, 374
M.ZOOM_IN = 3        -- aumento de la vista acercada

-- Pie del muneco a partir de su esquina (como home_hint.FEET / day_npcs)
local function feet(p) return p.x + 12, p.y + 34 end

-- Entradas del mapa. Cada una: { id, kind = "main"|"side"|"optional", title, hint, x, y } (x, y pueden faltar)
function M.entries(ctx)
  local out = {}
  local function add(id, kind, title, hint, x, y)
    out[#out + 1] = { id = id, kind = kind, title = title, hint = hint, x = x, y = y }
  end
  local function door(id, kind, title, hint, name)
    local x, y = ctx.at(name)
    add(id, kind, title, hint, x, y)
  end
  local function npc(id, kind, title, hint, who)
    local p = ctx.npc[who]
    if p then local x, y = feet(p); add(id, kind, title, hint, x, y) else add(id, kind, title, hint) end
  end
  local acc = function(id) return ctx.state(id) == "accepted" end

  if acc("papas") then
    if ctx.has("papas.compradas") then
      door("papas", "main", "Llevarle las papas a mamá", "Su casa, al fondo de la calle (puerta)", "door_mama")
    else
      door("papas", "main", "Comprar papas", "Doña María, en el abastecedor El Jardín", "door_abastecedor")
    end
  end
  if acc("papa") then
    npc("papa", "main", "Avisarle a papá que ya casi está la comida", "En el patio de la casa de mamá", "papa")
  end
  if acc("escalera") then
    if ctx.has("escalera.conseguida") then
      npc("escalera", "main", "Llevarle la escalera a papá", "En el patio de la casa de mamá", "papa")
    else
      npc("escalera", "main", "Pedirle la escalera a Tío Enrique", "Su casa, al sur de la calle principal", "enrique")
    end
  end
  if acc("pagar_maria") then
    door("pagar_maria", "main", "Pagarle a Doña María", "El abastecedor El Jardín", "door_abastecedor")
  end
  if acc("volver_casa") then
    door("volver_casa", "main", "Volver a casa", "Por la calle principal, hasta la casa de mamá", "door_mama")
  end
  local ch = ctx.state("chequelo")
  if ch == "night_active" then
    door("chequelo", "main", "Volver a casa siguiendo la luz", "La casa de mamá", "door_mama")
  elseif ch == "accepted" then
    local x, y = ctx.at("default")
    add("chequelo", "side", "Ir a la iglesia (el chequelo)", "La iglesia, en el centro de la calle principal", x, y)
  end
  if acc("lito") then
    npc("lito", "side", "Preguntarle a Lito por qué nos dicen \"come mono\"", "Su casa, al sur de la calle principal", "lito")
  end
  -- Duelos con leyendas (duelos_data.lua): libres = opcionales (verde); camisa_blanca la desbloquea Tio Enrique (secundaria)
  local duelos = require("duelos_data")
  for _, d in ipairs(duelos.DEFS) do
    if acc(d.mission) and not ctx.has("duelo." .. d.id .. ".vencido") then
      add(d.mission, d.free and "optional" or "side", d.title, d.map.hint, d.map.x, d.map.y)
    end
  end
  -- Hallazgo del machete (hallazgos.lua): libre, opcional (verde) hasta recogerlo
  if acc("machete_perdido") and not ctx.has("hallazgo.machete") then
    for _, h in ipairs(require("hallazgos_data")) do
      if h.id == "machete" then
        add("machete_perdido", "optional", "Encontrar el machete perdido (opcional)",
          "Alguien se olvidó la herramienta del monte, al norte", h.x, h.y)
      end
    end
  end
  -- Historia opcional de Abuela Ana (chequelo_day.can_start): solo de dia y mientras no se haya contado
  if ctx.can_ana and ctx.can_ana() and (ch == "none" or ch == "failed") then
    door("ana", "optional", "Escuchar a Abuela Ana (opcional)", "Su casa, al este de la de Abuela Paula", "door_ana")
  end
  return out
end

-- Ventana del mapa que se ve: zoom 1 = todo; zoom>1 centrada en (cx, cy) (px de mapa), sin salirse.
-- vw, vh = tamano en pantalla del visor. Devuelve { x, y, w, h (px de mapa), k (pantalla por px de mapa) }
function M.view(zoom, cx, cy, vw, vh)
  local k = (zoom <= 1) and math.min(vw / M.MAP_W, vh / M.MAP_H) or math.min(vw / M.MAP_W, vh / M.MAP_H) * zoom
  local w, h = math.min(M.MAP_W, vw / k), math.min(M.MAP_H, vh / k)
  local x = math.max(0, math.min(M.MAP_W - w, (cx or M.MAP_W / 2) - w / 2))
  local y = math.max(0, math.min(M.MAP_H - h, (cy or M.MAP_H / 2) - h / 2))
  return { x = x, y = y, w = w, h = h, k = k }
end

-- Mundo (px) -> pantalla dentro del visor en (ox, oy); nil si queda fuera de la vista
function M.project(wx, wy, view, ox, oy)
  local mx, my = wx / M.SCALE, wy / M.SCALE
  if mx < view.x or my < view.y or mx > view.x + view.w or my > view.y + view.h then return nil end
  return ox + (mx - view.x) * view.k, oy + (my - view.y) * view.k
end

-- Siguiente indice en una lista circular (d = +1 / -1); 0 si esta vacia
function M.step(sel, d, n)
  if n <= 0 then return 0 end
  return ((sel - 1 + d) % n) + 1
end

return M

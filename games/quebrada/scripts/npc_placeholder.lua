-- NPC placeholders (issue #56): entidades con el personaje grey de sprites/dummy.png (24x38)
-- y una etiqueta con el nombre encima de la cabeza. El motor no tiene tinte de sprite, asi que
-- cada NPC se distingue por el color de su etiqueta (add_text sigue a la entidad).
-- Los sprites van registrados en la escena (assetId "dummy"); el spawn solo crea la entidad.
local M = {}

M.SPRITE_ID = "dummy"
M.SPRITE_W = 24
M.SPRITE_H = 38
M.FONT = "default"
-- Hojas propias (tools/tilegen/chars_cast.mjs): sprites/npc_<id>.png; sin hoja se usa el gris "dummy"
M.SHEETS = { mama = true, papa = true, abuela_paula = true, abuelo_pepe = true, abuela_ana = true, maria = true,
  lito = true, enrique = true, vecino = true, lencho = true, henry = true, tina = true, tio = true, simio = true,
  enfermera = true, sombra = true, tulevieja = true, camisa = true, llorona = true }
function M.sheet_for(id) return M.SHEETS[id] and ("npc_" .. id) or M.SPRITE_ID end
M.DIRS = { down = true, up = true, left = true, right = true }

-- Roster de la zona 1: id -> nombre visible y color de la etiqueta (r, g, b).
M.ROSTER = {
  mama = { name = "Mamá", color = { 255, 214, 120 } },
  papa = { name = "Papá", color = { 150, 200, 255 } },
  tio = { name = "Tío", color = { 190, 255, 160 } },
  lencho = { name = "Ño Lencho", color = { 255, 150, 150 } },
  enrique = { name = "Tío Enrique", color = { 190, 220, 255 } },
  simio = { name = "¿...?", color = { 255, 140, 120 } },
  enfermera = { name = "¿...?", color = { 230, 240, 255 } },
  sombra = { name = "¿...?", color = { 200, 160, 255 } },
  tulevieja = { name = "¿...?", color = { 200, 255, 160 } },
  camisa = { name = "¿...?", color = { 255, 255, 235 } },
  llorona = { name = "¿...?", color = { 170, 215, 255 } },
  lito = { name = "Lito", color = { 255, 190, 120 } },
  vecino = { name = "Vecino", color = { 200, 200, 140 } },
  henry = { name = "Tío Henry", color = { 160, 230, 200 } },
  tina = { name = "Ña Tina", color = { 255, 255, 255 } },
}

-- Posicion de la etiqueta respecto a la esquina superior izquierda del sprite: centrada
-- en X y justo encima de la cabeza. Funcion pura (sin motor) para poder reutilizarla.
function M.label_offset(text_w, text_h, sprite_w)
  return math.floor((sprite_w - text_w) / 2), -(text_h + 2)
end

-- def = { id, x, y, dir?, name? }. id busca el nombre y el color en ROSTER.
-- Devuelve la entidad creada (existe en el siguiente frame, como cualquier create_entity).
function M.spawn(def)
  local info = M.ROSTER[def.id] or {}
  local name = def.name or info.name or tostring(def.id)
  local color = info.color or { 255, 255, 255 }
  local dir = M.DIRS[def.dir] and def.dir or "down"

  local e = create_entity()
  add_transform(e, def.x, def.y, 1, 1, 0)
  local sheet = M.sheet_for(def.id)
  add_sprite(e, sheet, M.SPRITE_W, M.SPRITE_H, 0, 0)
  add_animation_atlas(e, sheet, "idle_" .. dir)

  local tw, th = measure_text(name, M.FONT)
  local ox, oy = M.label_offset(tw, th, M.SPRITE_W)
  add_text(e, name, M.FONT, color[1], color[2], color[3], 255, ox, oy)
  return e
end

-- NPC de interior (sin etiqueta): el pie queda en (cx, by). Devuelve nil si el personaje no tiene hoja
M.figures = {} -- id -> entidad (se reinicia al recargar la escena)
function M.spawn_figure(id, cx, by, dir)
  if not M.SHEETS[id] then return nil end
  -- el registro de interactables puede repetirse: un solo sprite por personaje y escena
  if M.figures[id] then return M.figures[id] end
  local e = create_entity()
  add_transform(e, cx - 12, by - 34, 1, 1, 0)
  add_sprite(e, M.sheet_for(id), M.SPRITE_W, M.SPRITE_H, 0, 0)
  add_animation_atlas(e, M.sheet_for(id), "idle_" .. (M.DIRS[dir] and dir or "down"))
  M.figures[id] = e
  return e
end

return M

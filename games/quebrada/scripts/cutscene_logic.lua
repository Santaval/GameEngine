-- cutscene_logic: logica pura (sin motor) de la cinematica animada de las leyendas.
-- El reloj es la posicion del audio (t en segundos); todo es funcion pura de t, asi la pausa sincroniza sola.
-- No usa table.*, os.* ni io.* (el Lua del motor no los tiene): listas con t[#t+1]=v, orden con insercion estable.
-- Convenciones: x,y de un actor = pies (centro-abajo) en pixeles del fondo; draw_list devuelve coordenadas
-- en pixeles del viewport (ya restada la camara) sin escalar; quien dibuja aplica layout (ox,oy,scale).
local M = {}

local floor = math.floor

--- frame_index(tag, t_local) -> frame base 0. t_local en segundos desde el inicio del clip.
--- tag = { from=, to=, ms=, dir="forward"|"pingpong"|"oneshot" }.
function M.frame_index(tag, t_local)
  if not tag then return 0 end
  local from = tag.from or 0
  local to = tag.to or from
  local n = to - from + 1
  if n <= 1 then return from end
  local ms = tag.ms or 100
  if ms <= 0 then ms = 100 end
  if not t_local or t_local < 0 then t_local = 0 end
  local step = floor(t_local * 1000 / ms)
  local dir = tag.dir or "forward"
  if dir == "oneshot" then
    if step > n - 1 then step = n - 1 end
    return from + step
  elseif dir == "pingpong" then
    local period = 2 * n - 2
    local k = step % period
    if k >= n then k = period - k end
    return from + k
  end
  return from + step % n
end

--- ease(kind, u) -> u en [0,1] transformado. kind: "linear"|"in"|"out"|"inout"|"step". u se acota.
function M.ease(kind, u)
  if u < 0 then u = 0 elseif u > 1 then u = 1 end
  if kind == "inout" then return u * u * (3 - 2 * u) end
  if kind == "in" then return u * u end
  if kind == "out" then return 1 - (1 - u) * (1 - u) end
  if kind == "step" then return u >= 1 and 1 or 0 end
  return u
end

local function sample_field(keys, t, f)
  local prev, nxt
  for i = 1, #keys do
    local k = keys[i]
    if k[f] ~= nil then
      if k.t <= t then prev = k
      else nxt = k; break end
    end
  end
  if not prev then return nxt and nxt[f] or nil end
  if not nxt then return prev[f] end
  local span = nxt.t - prev.t
  if span <= 0 then return nxt[f] end
  local u = M.ease(nxt.ease or "linear", (t - prev.t) / span)
  return prev[f] + (nxt[f] - prev[f]) * u
end

--- sample_keys(keys, t, fields) -> { [campo]=valor }. keys ordenadas por t de { t=, x=, y=, a=, ease= }.
--- Por campo: interpolacion por partes entre las claves que lo tienen (ease de la clave destino),
--- acotada antes de la primera y despues de la ultima. Sin claves para el campo -> nil.
function M.sample_keys(keys, t, fields)
  local out = {}
  if not keys or not fields then return out end
  for i = 1, #fields do
    local f = fields[i]
    out[f] = sample_field(keys, t, f)
  end
  return out
end

--- active_clip(clips, t) -> clip, t - clip.t0 | nil (si t < primer t0). Un clip empieza exactamente en t0.
function M.active_clip(clips, t)
  if not clips then return nil end
  local found
  for i = 1, #clips do
    if clips[i].t0 <= t then found = clips[i] else break end
  end
  if not found then return nil end
  return found, t - found.t0
end

local XYA = { "x", "y", "a" }

--- actor_state(actor, t, atlas) -> { visible, x, y, sheet, tag, frame, alpha }
--- atlas (opcional) = atlas de la hoja del actor, para resolver `frame`; sin el, frame = 0.
--- visible = alpha > 0 y hay clip activo.
function M.actor_state(actor, t, atlas)
  local s = M.sample_keys(actor.keys, t, XYA)
  local clip, tl = M.active_clip(actor.clips, t)
  local alpha = s.a
  if alpha == nil then alpha = 1 end
  local frame = 0
  if clip and atlas and atlas.tags then frame = M.frame_index(atlas.tags[clip.tag], tl) end
  return {
    visible = clip ~= nil and alpha > 0,
    x = s.x or 0, y = s.y or 0,
    sheet = actor.sheet,
    tag = clip and clip.tag or nil,
    frame = frame,
    alpha = alpha,
  }
end

--- camera_at(def, t) -> cam_y acotado para que el viewport quede dentro del escenario.
function M.camera_at(def, t)
  local s = M.sample_keys(def.camera, t, { "y" })
  local y = s.y or 0
  local maxy = (def.stage and def.view) and (def.stage.h - def.view.h) or 0
  if maxy < 0 then maxy = 0 end
  if y > maxy then y = maxy end
  if y < 0 then y = 0 end
  return y
end

--- subtitle_at(subs, t) -> texto | nil. Activo si t0 <= t < t1.
function M.subtitle_at(subs, t)
  if not subs then return nil end
  for i = 1, #subs do
    local s = subs[i]
    if t >= s.t0 and t < s.t1 then return s.text end
  end
  return nil
end

--- cues_between(cues, t0, t1) -> lista de cues con t en (t0, t1]. Solo si 0 < t1-t0 < 1 (los saltos se ignoran).
function M.cues_between(cues, t0, t1)
  local out = {}
  if not cues then return out end
  local d = t1 - t0
  if not (d > 0 and d < 1) then return out end
  for i = 1, #cues do
    local c = cues[i]
    if c.t > t0 and c.t <= t1 then out[#out + 1] = c end
  end
  return out
end

--- layout(sw, sh, vw, vh) -> { scale, ox, oy, top, bottom }. Banda superior 40, inferior >= 80;
--- escala entera mayor que cabe (320x150 en 1280x720 -> x4, oy=40, bottom=80).
function M.layout(sw, sh, vw, vh)
  local top, min_bottom = 40, 80
  local scale = floor(sw / vw)
  local sy = floor((sh - top - min_bottom) / vh)
  if sy < scale then scale = sy end
  if scale < 1 then scale = 1 end
  return {
    scale = scale,
    ox = floor((sw - vw * scale) / 2),
    oy = top,
    top = top,
    bottom = sh - top - vh * scale,
  }
end

local function cmd(sheet, atlas, frame, dx, dy, a)
  local w, h = atlas.w, atlas.h
  return { sheet = sheet, sx = frame * w, sy = 0, sw = w, sh = h, dx = dx, dy = dy, dw = w, dh = h, a = a }
end

local function layer_cmd(out, layer, cam)
  if layer and layer.sheet then
    out[#out + 1] = { sheet = layer.sheet, sx = 0, sy = 0, sw = layer.w, sh = layer.h,
                      dx = 0, dy = -cam, dw = layer.w, dh = layer.h, a = 1 }
  end
end

-- actores como lista de { id, actor }, ordenada por id (insercion) para que pairs() no altere el orden
local function actor_list(actors)
  local list = {}
  if not actors then return list end
  if #actors > 0 then
    for i = 1, #actors do list[#list + 1] = { id = tostring(actors[i].id or i), actor = actors[i] } end
    return list
  end
  for id, a in pairs(actors) do
    local e = { id = tostring(id), actor = a }
    local j = #list + 1
    list[j] = e
    while j > 1 and list[j - 1].id > e.id do list[j] = list[j - 1]; j = j - 1; list[j] = e end
  end
  return list
end

--- draw_list(def, atlases, t) -> lista ordenada (atras -> adelante) de
--- { sheet, sx, sy, sw, sh, dx, dy, dw, dh, a }: bg, agua, actores por y de pies (estable), fg.
function M.draw_list(def, atlases, t)
  local out = {}
  local cam = M.camera_at(def, t)
  layer_cmd(out, def.bg, cam)

  local ag = def.agua
  if ag and ag.sheet then
    local at = atlases[ag.sheet]
    if at then
      local clip = at.tags and at.tags[ag.tag]
      out[#out + 1] = cmd(ag.sheet, at, M.frame_index(clip, t), ag.x - 0, ag.y - cam, 1)
    end
  end

  local vis = {}
  local list = actor_list(def.actors)
  for i = 1, #list do
    local actor = list[i].actor
    local at = atlases[actor.sheet]
    if at then
      local st = M.actor_state(actor, t, at)
      if st.visible then
        local c = cmd(st.sheet, at, st.frame, floor(st.x - at.w / 2), floor(st.y - at.h) - cam, st.alpha)
        local e = { y = st.y, c = c }
        local j = #vis + 1
        vis[j] = e
        while j > 1 and vis[j - 1].y > e.y do vis[j] = vis[j - 1]; j = j - 1; vis[j] = e end
      end
    end
  end
  for i = 1, #vis do out[#out + 1] = vis[i].c end

  layer_cmd(out, def.fg, cam)
  return out
end

return M

-- cutscene: pegamento con el motor de la cinematica animada de las leyendas (docs/cutscenes.md).
-- La logica pura vive en cutscene_logic.lua; aqui solo se dibuja y se disparan sfx.
-- M.frame(def, s, lg) devuelve true si dibujo; false/nil -> story.lua usa el overlay clasico.
local logic = require("cutscene_logic")
local slogic = require("story_logic")
local dlogic = require("dialogue_logic")

local M = {}
M.FONT = "default"
M.subs = true       -- subtitulos on/off (tecla story_subs)
M.classic = false   -- lo gestiona story.lua (tecla story_view)

-- Hojas de la cinematica: bg, fg, agua, cada actor y cut_ui (cada def carga solo las suyas).
local function sheets_of(def)
  local list, seen = {}, {}
  local function add(n) if n and not seen[n] then seen[n] = true; list[#list + 1] = n end end
  add(def.bg and def.bg.sheet)
  add(def.fg and def.fg.sheet)
  add(def.agua and def.agua.sheet)
  -- el Lua del motor no tiene table.*: el orden no importa para cargar atlas
  for _, a in pairs(def.actors or {}) do add(a.sheet) end
  add("cut_ui")
  return list
end

-- Paleta de cut_ui: indices del documento
local PX_GOLD, PX_BG, PX_CREAM, PX_BLACK, PX_SHADE, PX_WHITE, PX_GREEN, PX_GRAY = 1, 2, 3, 0, 4, 5, 6, 7

-- draw_image espera alfa 0-255; aqui trabajamos en 0-1
local function alpha255(a)
  a = a or 1
  if a < 0 then a = 0 elseif a > 1 then a = 1 end
  return math.floor(a * 255 + 0.5)
end

local function ui(i, x, y, w, h, a)
  draw_image("cut_ui", x, y, w, h, alpha255(a), "hud", { src = { x = i, y = 0, w = 1, h = 1 } })
end

-- Carga perezosa de atlas_<hoja> (una vez) y los deja en def.atlas
local function load_atlases(def)
  if def.atlas_loaded then return end
  def.atlas = def.atlas or {}
  for _, sh in ipairs(sheets_of(def)) do
    if def.atlas[sh] == nil then
      local ok, a = pcall(require, "atlas_" .. sh)
      if ok and type(a) == "table" then def.atlas[sh] = a
      else print("[cutscene] atlas no disponible: " .. sh .. " " .. tostring(a)) end
    end
  end
  def.atlas_loaded = true
end

local function fade_alpha(def, t)
  local a = 0
  for _, f in ipairs(def.fade or {}) do
    if t >= f.t0 and t <= f.t1 then
      local u = (f.t1 > f.t0) and (t - f.t0) / (f.t1 - f.t0) or 1
      a = (f.from or 0) + ((f.to or 0) - (f.from or 0)) * u
    elseif t > f.t1 then
      a = f.to or 0
    end
  end
  if a < 0 then a = 0 elseif a > 1 then a = 1 end
  return a
end

local function measure(t) local w = measure_text(t, M.FONT); return w end

local function shadow_text(x, y, text, r, g, b)
  draw_text(x + 1, y + 1, text, M.FONT, 0, 0, 0, 255)
  draw_text(x, y, text, M.FONT, r, g, b, 255)
end

local function centered(cx, y, text, r, g, b)
  shadow_text(cx - math.floor(measure(text) / 2), y, text, r, g, b)
end

local function play_cues(def, s)
  local t = s.pos or 0
  local prev = s.anim_prev or t
  if t < prev then prev = t end
  local cues = logic.cues_between(def.sfx or {}, prev, t)
  for _, c in ipairs(cues or {}) do
    if c.name then pcall(play_sound, c.name, { volume = c.vol }) end
  end
  s.anim_prev = t
end

local function frame(def, s, lg)
  load_atlases(def)
  local t = s.pos or 0
  local sw, sh = get_screen_size()
  local lay = logic.layout(sw, sh, def.view.w, def.view.h)
  local list = logic.draw_list(def, def.atlas, t)
  if not list or #list == 0 then return false end
  local k = lay.scale
  -- viewport en pantalla
  lay.vx, lay.vy = lay.ox, lay.oy
  lay.vw, lay.vh = def.view.w * k, def.view.h * k

  local recording = record_time and record_time() ~= nil
  -- Grabacion: fondo negro completo (a los lados del viewport no hay mundo que tapar)
  if recording then ui(PX_BLACK, 0, 0, sw, sh, 1) end

  -- las imagenes pueden desbordar el viewport; las bandas negras (abajo) lo tapan
  for _, c in ipairs(list) do
    draw_image(c.sheet, lay.ox + c.dx * k, lay.oy + c.dy * k, c.dw * k, c.dh * k, alpha255(c.a), "hud",
      { src = { x = c.sx, y = c.sy, w = c.sw, h = c.sh } })
  end

  -- fundido a negro sobre el viewport
  local fa = fade_alpha(def, t)
  if fa > 0 then ui(PX_BLACK, lay.vx, lay.vy, lay.vw, lay.vh, fa) end

  -- bandas (letterbox)
  ui(PX_BLACK, 0, 0, sw, lay.vy, 1)
  ui(PX_BLACK, 0, lay.vy + lay.vh, sw, sh - (lay.vy + lay.vh), 1)

  local lh = get_line_height(M.FONT)
  if not lh or lh <= 0 then lh = 12 end

  -- banda superior: narrador + titulo
  shadow_text(8, 6, lg.teller_name or lg.teller or "", 255, 220, 80)
  shadow_text(8, 6 + lh, lg.title or lg.id, 255, 255, 255)

  -- tarjeta de titulo
  for _, c in ipairs(def.cards or {}) do
    if t >= c.t0 and t < c.t1 then
      local u = math.min(t - c.t0, c.t1 - t, 1)
      ui(PX_SHADE, lay.vx, lay.vy + lay.vh - 40, lay.vw, 28, math.max(0, math.min(1, u)))
      centered(sw / 2, lay.vy + lay.vh - 40 + 8, c.text, 235, 225, 200)
      break
    end
  end

  -- banda inferior
  local by = lay.vy + lay.vh
  if M.subs then
    local txt = logic.subtitle_at(def.subs or {}, t)
    if txt then
      local lines = dlogic.wrap(txt, sw - 64, measure)
      local n = math.min(#lines, 2)
      for i = 1, n do centered(sw / 2, by + 6 + (i - 1) * lh, lines[i], 235, 225, 200) end
    end
  end

  -- En el video no van la barra, el estado ni las teclas: solo la imagen y los subtitulos
  if recording then return true end

  local bx, bw, bh = 32, sw - 64, 6
  local bar_y = sh - 3 * lh - 6
  ui(PX_BG, bx, bar_y, bw, bh, 1)
  local fill = slogic.bar_fill(bw, s.frac or 0)
  if fill > 0 then ui(PX_GOLD, bx, bar_y, fill, bh, 1) end
  ui(PX_GREEN, bx + math.floor(bw * slogic.heard_at(lg)), bar_y - 2, 1, bh + 4, 1)

  local label = slogic.fmt_time(s.pos or 0) .. " / " .. slogic.fmt_time(s.dur or 0) .. "  " .. slogic.percent(s.frac or 0) .. "%"
  shadow_text(bx, bar_y + bh + 2, label, 255, 255, 255)
  local status = (s.state == "paused") and "En pausa" or "Escuchando"
  if s.heard then status = status .. " - escuchada" end
  shadow_text(bx + bw - measure(status), bar_y + bh + 2, status, 255, 220, 80)
  local hint = "Retroceso / Q: detener"
  if pause_sound then hint = "Espacio: pausa   " .. hint end
  hint = hint .. "   V: clasico   C: subtitulos"
  shadow_text(bx, bar_y + bh + 2 + lh, hint, 150, 150, 160)

  play_cues(def, s)
  return true
end

function M.frame(def, s, lg)
  local ok, res = pcall(frame, def, s, lg)
  if not ok then
    print("[cutscene] fallo: " .. tostring(res))
    return false
  end
  return res and true or false
end

return M

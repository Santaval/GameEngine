-- Mini tutorial del juego: consejos cortos que aparecen en el momento justo (sin pausar ni bloquear) y una pantalla de
-- ayuda con todos los controles (F1). Solo se activa en una partida nueva (flag tutorial.on, lo pone reset_game.perform);
-- cada consejo se marca como visto (tutorial.<id>) y no vuelve. Se muestra solo con la pantalla despejada.
-- Docs: games/quebrada/docs/tutorial.md
local ws = require("world_state")

tutorial_state = tutorial_state or { help = false }
local ts = tutorial_state

local M = {}

local clock, shown_for, cur = 0, 0, nil
local gap = 0                       -- pausa entre un consejo y el siguiente
local moved, last_x, last_y = 0, nil, nil
local was_interact = false
local was_help_ok = false

-- ---- consejos ----
-- when(ctx): puede salir; done(ctx): el jugador ya hizo lo que se pedia; after: id que debe estar visto antes;
-- max: segundos maximos en pantalla (pasado ese tiempo se da por visto). Texto: [Tecla] se dibuja como tecla.
local TIPS = {
  { id = "mover", max = 22,
    lines = { "Muévete con [W] [A] [S] [D] o las flechas.", "Mantén [Shift] para correr." },
    done = function() return moved >= 80 end },
  { id = "interactuar", after = "mover", max = 18,
    lines = { "Cuando aparezca una [!] sobre algo o alguien,", "pulsa [E] (o [Enter]) para hablar o examinar." },
    done = function(_, pressed) return pressed end },
  { id = "libreta", max = 30,
    when = function() return ws.has("mission.papas.accepted") or ws.has("mission.papas.done") end,
    lines = { "Abre tu LIBRETA con [Tab] o [L].", "Guarda tus misiones, historias, hallazgos y leyendas, como un diario." },
    done = function() return ws.has("libreta.open") end },
  { id = "mapa", after = "libreta", max = 30,
    when = function(ctx) return ctx.map == "maps/zona1.tmx" end,
    lines = { "Pulsa [M] para ver el MAPA del pueblo.", "Marca a dónde ir; en la calle, flechas sobre el destino te guían." },
    done = function() return ws.has("worldmap.opened") or false end },
  { id = "colores", after = "mapa", max = 12,
    when = function(ctx) return ctx.map == "maps/zona1.tmx" end,
    lines = { "Flecha dorada: misión principal. Blanca: secundaria. Verde: opcional.", "Explora: hay objetos escondidos y leyendas por todo el pueblo." } },
  { id = "herramientas", max = 12,
    when = function() return require("tools").count() > 0 end,
    lines = { "Tienes una herramienta. Elige con [1]-[4] y úsala con [X] o clic.", "El foco ilumina de noche; el machete solo sirve en una pelea." } },
  { id = "hallazgo", max = 10,
    when = function() return require("hallazgos").count() >= 1 end,
    lines = { "¡Un hallazgo! Se pegó en el álbum de tu libreta (pestaña Hallazgos).", "Cada objeto trae una nota de diario." } },
  { id = "ayuda", after = "colores", max = 10,
    when = function(ctx) return ctx.map == "maps/zona1.tmx" end,
    lines = { "[F1] muestra todos los controles. [F12] reinicia la partida.", "¡Suerte, y no andes solo de noche!" } },
}

local function seen(id) return ws.has("tutorial." .. id) end
local function mark(id) ws.set("tutorial." .. id, true) end

-- ---- logica por frame ----
function M.tick(dt, ctx)
  clock = clock + dt
  -- desplazamiento acumulado del jugador (ignora teletransportes)
  if player_entity and get_position then
    local x, y = get_position(player_entity)
    if x and last_x then
      local d = math.abs(x - last_x) + math.abs(y - last_y)
      if d < 60 then moved = moved + d end
    end
    last_x, last_y = x, y
  end
  local down = is_action_activated("interact") or is_action_activated("interact_alt")
  local pressed = down and not was_interact
  was_interact = down
  if not ws.has("tutorial.on") then cur = nil; return end
  M.visible = not ctx.hidden and not ts.help
  if ctx.hidden then
    -- aunque la pantalla este ocupada se vigila si ya hizo lo pedido (abrio la libreta / el mapa)
    if cur then
      local t = TIPS[cur]
      if t.done and t.done(ctx, pressed) then mark(t.id); cur, gap = nil, 1.5 end
    end
    return
  end
  gap = gap - dt
  if cur then
    local t = TIPS[cur]
    shown_for = shown_for + dt
    if (t.done and t.done(ctx, pressed) and shown_for > 1.2) or shown_for > t.max then mark(t.id); cur, gap = nil, 1.5 end
    return
  end
  if gap > 0 then return end
  for i, t in ipairs(TIPS) do
    if not seen(t.id) and (not t.after or seen(t.after)) and (not t.when or t.when(ctx)) then
      -- si ya hizo lo que pide el consejo (p. ej. abrio la libreta), se salta
      if t.id == "libreta" and ws.has("libreta.open") then mark(t.id)
      else cur, shown_for = i, 0; return end
    end
  end
end

-- ---- dibujo ----
local function measure(t) return (measure_text(t, "default")) end

-- Divide "pulsa [E] ahora" en segmentos { text, key }
local function segments(line)
  local out, pos = {}, 1
  while true do
    local a, b, k = line:find("%[(.-)%]", pos)
    if not a then break end
    if a > pos then out[#out + 1] = { text = line:sub(pos, a - 1) } end
    out[#out + 1] = { text = k, key = true }
    pos = b + 1
  end
  if pos <= #line then out[#out + 1] = { text = line:sub(pos) } end
  return out
end

local function line_width(segs)
  local w = 0
  for _, s in ipairs(segs) do w = w + measure(s.text) + (s.key and 10 or 0) end
  return w
end

local function draw_line(x, y, segs, a)
  for _, s in ipairs(segs) do
    local tw = measure(s.text)
    if s.key then
      local kh = (get_line_height("default") or 12) + 3
      draw_rect(x, y - 2, tw + 8, kh, 60, 45, 32, a, true)
      draw_rect(x, y - 2, tw + 8, kh, 240, 215, 150, a, false)
      draw_rect(x + 1, y + kh - 3, tw + 6, 1, 20, 12, 8, a, true) -- sombra de la tecla
      draw_text(x + 4, y, s.text, "default", 255, 235, 170, a)
      x = x + tw + 10
    else
      draw_text(x, y, s.text, "default", 245, 238, 220, a)
      x = x + tw
    end
  end
end

local function draw_tip()
  if not cur or not M.visible then return end
  local t = TIPS[cur]
  local sw, sh = get_screen_size()
  local a = math.floor(255 * math.min(1, shown_for / 0.4))
  local rows, w = {}, 0
  for i, l in ipairs(t.lines) do rows[i] = segments(l); w = math.max(w, line_width(rows[i])) end
  local lh = (get_line_height("default") or 12) + 6
  local bw, bh = w + 36, #rows * lh + 24
  local bx, by = math.floor((sw - bw) / 2), sh - bh - 46
  draw_rect(bx + 2, by + 3, bw, bh, 0, 0, 0, math.floor(a * 0.4), true)
  draw_rect(bx, by, bw, bh, 28, 20, 16, math.floor(a * 0.93), true)
  draw_rect(bx, by, bw, bh, 214, 170, 90, a, false)
  draw_rect(bx + 3, by + 3, bw - 6, bh - 6, 120, 90, 50, math.floor(a * 0.8), false)
  draw_text(bx + 10, by - 11, "Consejo", "default", 255, 210, 110, a)
  for i, segs in ipairs(rows) do
    local lw = line_width(segs)
    draw_line(bx + math.floor((bw - lw) / 2), by + 11 + (i - 1) * lh, segs, a)
  end
end

-- ---- pantalla de ayuda (F1) ----
local HELP = {
  { "Moverse", "[W] [A] [S] [D] / flechas   ·   correr: [Shift]" },
  { "Interactuar / hablar", "[E] o [Enter] cuando veas la [!]" },
  { "Libreta (diario)", "[Tab] o [L]: misiones, historias, hallazgos, leyendas" },
  { "En la libreta", "[A] [D] cambian de pestaña  ·  [W] [S] eligen  ·  [E] escuchar" },
  { "Mapa del mundo", "[M]: destinos de las misiones (verde = opcional)" },
  { "Herramientas", "[1]-[4] elegir  ·  [X] o clic: usar (el machete, en las peleas)" },
  { "Volver al pueblo", "[0] en las casas de prueba  ·  [N] cambia día / noche (pruebas)" },
  { "Reiniciar la partida", "[F12] (pide confirmación)" },
  { "Esta ayuda", "[F1] o [Esc] para cerrar" },
}

function M.help_open() return ts.help end
function M.open_help() ts.help = true end
function M.close_help() ts.help = false end

function M.draw_help()
  if not ts.help then return end
  local sw, sh = get_screen_size()
  draw_rect(0, 0, sw, sh, 0, 0, 0, 170, true)
  local lh = (get_line_height("default") or 12) + 14
  local w, h = math.min(sw - 80, 900), #HELP * lh + 56
  local x, y = math.floor((sw - w) / 2), math.floor((sh - h) / 2)
  draw_rect(x + 4, y + 4, w, h, 0, 0, 0, 100, true)
  draw_rect(x, y, w, h, 238, 228, 200, 255, true)
  draw_rect(x, y, w, h, 80, 55, 36, 255, false)
  draw_rect(x + 3, y + 3, w - 6, h - 6, 150, 120, 85, 255, false)
  draw_rect(x + 22, y + 6, 1, h - 12, 215, 140, 125, 255, true) -- margen rojo
  draw_text(x + 36, y + 14, "Cómo se juega", "default", 160, 55, 40, 255)
  draw_text(x + 37, y + 14, "Cómo se juega", "default", 160, 55, 40, 255)
  for i, row in ipairs(HELP) do
    local yy = y + 38 + (i - 1) * lh
    draw_rect(x + 30, yy + lh - 8, w - 56, 1, 205, 200, 178, 255, true)
    draw_text(x + 36, yy + 3, row[1], "default", 50, 35, 25, 255)
    local segs = segments(row[2])
    local xx = x + 36 + 260
    for _, s in ipairs(segs) do
      local tw = measure(s.text)
      if s.key then
        draw_rect(xx, yy + 1, tw + 8, lh - 10, 90, 65, 45, 255, true)
        draw_rect(xx, yy + 1, tw + 8, lh - 10, 50, 35, 25, 255, false)
        draw_text(xx + 4, yy + 3, s.text, "default", 255, 240, 200, 255)
        xx = xx + tw + 10
      else
        draw_text(xx, yy + 3, s.text, "default", 40, 70, 150, 255)
        xx = xx + tw
      end
    end
  end
end

function M.draw()
  draw_tip()
  M.draw_help()
end

function M.reset_session() cur, shown_for, gap, moved, last_x, last_y = nil, 0, 0, 0, nil, nil end

return M

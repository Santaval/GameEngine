-- Sandbox de Itori: un corredor de bosque visto desde arriba. Se colocan nodos y
-- fuentes de sonido con el mouse; cada segundo cada nodo "escucha", clasifica,
-- aplica las reglas de disparo y, si toca, manda una alerta.
--
-- Teclas: 1 nodo, 2 motosierra, 3 disparo, 4 vehiculo, 5 mono congo, 6 trueno.
-- Clic izquierdo coloca, clic derecho quita lo mas cercano.
-- C: confirmacion entre dos nodos on/off. Espacio: pausa. R: reiniciar.
-- El oyente (lo que se escucha por los parlantes) es el cursor.
--
-- La clasificacion es SIMULADA (detector_stub.lua) hasta conectar el modelo real.

local acoustics = require("acoustics")
local detector = require("detector_stub")
local triggers = require("trigger_logic")

local MAP_W, MAP_H = 960, 800
local PANEL_X = 975
local WINDOW_S = 1.0

-- Vegetacion densa (px). Lo que no esta aqui es claro, trocha o potrero.
local ZONES = {
  { x = 0, y = 0, w = 380, h = 330 },
  { x = 520, y = 0, w = 440, h = 300 },
  { x = 0, y = 470, w = 330, h = 330 },
  { x = 560, y = 460, w = 400, h = 340 },
  { x = 380, y = 120, w = 140, h = 120 },
}
-- Trocha de entrada (solo dibujo)
local TRAIL = { { x = 430, y = 0, w = 40, h = 800 }, { x = 0, y = 380, w = 960, h = 40 } }

math.randomseed(random_seed())

local tool = "nodo"
local nodes, sources, alerts = {}, {}, {}
local next_node_id = 1
local sim_t = 0
local window_acc = 0
local paused = false
local confirm_mode = true
local windows_total = 0
local false_alerts = 0
local true_alerts = 0
local listener = nil
local prev_keys = {}

local function pressed(name)
  local down = is_action_activated(name)
  local was = prev_keys[name]
  prev_keys[name] = down
  return down and not was
end

local function add_node(x, y)
  local n = { id = next_node_id, x = x, y = y, state = triggers.new_node_state(),
    last_label = "fondo", last_conf = 0, flash = 0 }
  -- Huella: donde una motosierra se detecta casi siempre (SNR >= SNR_FULL)
  n.footprint = acoustics.footprint(n, acoustics.SOURCES.motosierra.lw, detector.SNR_FULL, ZONES)
  nodes[#nodes + 1] = n
  next_node_id = next_node_id + 1
end

local function add_source(kind, x, y)
  local def = acoustics.SOURCES[kind]
  local handle = play_sound_at(kind, x, y, { loop = def.loop, min_dist = 30, max_dist = 900,
    rolloff = "inverse", bus = "sfx" })
  sources[#sources + 1] = { kind = kind, x = x, y = y, handle = handle,
    ttl = def.duration, age = 0 }
end

local function remove_nearest(x, y)
  local best, best_d, best_list = nil, 25 * 25, nil
  for _, list in ipairs({ nodes, sources }) do
    for i, o in ipairs(list) do
      local d = (o.x - x) ^ 2 + (o.y - y) ^ 2
      if d < best_d then best, best_d, best_list = i, d, list end
    end
  end
  if not best then return end
  local o = best_list[best]
  if o.handle and o.handle ~= 0 then stop_sound(o.handle, 200) end
  local kept = {}
  for i, v in ipairs(best_list) do if i ~= best then kept[#kept + 1] = v end end
  if best_list == nodes then nodes = kept else sources = kept end
end

local function reset()
  for _, s in ipairs(sources) do if s.handle ~= 0 then stop_sound(s.handle) end end
  nodes, sources, alerts = {}, {}, {}
  next_node_id = 1
  sim_t, window_acc, windows_total, false_alerts, true_alerts = 0, 0, 0, 0, 0
  -- Tres nodos de partida sobre la trocha de entrada
  add_node(450, 120)
  add_node(450, 560)
  add_node(250, 400)
end

local function clock(t)
  local s = math.floor(t)
  return string.format("%02d:%02d:%02d", s // 3600, (s // 60) % 60, s % 60)
end

-- Una ventana de 1 s en todos los nodos
local function tick_window()
  windows_total = windows_total + #nodes
  for _, n in ipairs(nodes) do
    local heard = acoustics.heard_at(n, sources, ZONES)
    local label, conf = detector.classify(heard)
    n.last_label, n.last_conf = label, conf
    local cls = triggers.step(n.state, label, conf, sim_t)
    if cls then
      local truth = false
      for _, h in ipairs(heard) do if h.class == cls then truth = true end end
      if truth then true_alerts = true_alerts + 1 else false_alerts = false_alerts + 1 end
      local a = { node_id = n.id, x_m = n.x / acoustics.PX_PER_M, y_m = n.y / acoustics.PX_PER_M,
        class = cls, conf = conf, t = sim_t, truth = truth, confirmed = false }
      alerts[#alerts + 1] = a
      triggers.confirm(alerts, a)
      n.flash = 1.5
      -- Linea que un puente externo puede leer y mandar al backend (webhook/push)
      print(string.format('ITORI_ALERT {"nodo":%d,"tipo":"%s","confianza":%.2f,"t":%.0f,"simulado":true}',
        n.id, cls, conf, sim_t))
    end
  end
end

-- ---------- dibujo ----------

local function ring(cx, cy, r, c, a)
  local steps = 64
  for i = 0, steps - 1 do
    local ang = i / steps * 2 * math.pi
    draw_rect_world(cx + math.cos(ang) * r - 1, cy + math.sin(ang) * r - 1, 2, 2, c[1], c[2], c[3], a)
  end
end

local function draw_map()
  draw_rect_world(0, 0, MAP_W, MAP_H, 92, 120, 64)
  for _, z in ipairs(ZONES) do draw_rect_world(z.x, z.y, z.w, z.h, 28, 72, 40) end
  for _, t in ipairs(TRAIL) do draw_rect_world(t.x, t.y, t.w, t.h, 150, 130, 90) end
  draw_text_world(6, MAP_H - 20, "ACG (simulado) - 1 px = 1 m - verde oscuro = bosque denso - puntos azules: alcance motosierra", "small", 220, 230, 210)
  -- Escala: 50 m
  draw_rect_world(MAP_W - 120, MAP_H - 16, 100 * acoustics.PX_PER_M, 3, 255, 255, 255)
  draw_text_world(MAP_W - 120, MAP_H - 34, "100 m", "small", 255, 255, 255)
end

local function draw_nodes()
  for _, n in ipairs(nodes) do
    for _, p in ipairs(n.footprint) do
      draw_rect_world(p.x - 2, p.y - 2, 4, 4, 120, 200, 255, 150)
    end
    local c = { 70, 160, 255 }
    if n.flash > 0 then c = { 255, 60, 60 } end
    draw_rect_world(n.x - 8, n.y - 8, 16, 16, c[1], c[2], c[3], 255)
    draw_rect_world(n.x - 8, n.y - 8, 16, 16, 255, 255, 255, 255, false)
    draw_text_world(n.x + 11, n.y - 10, "N" .. n.id, "default", 255, 255, 255)
    local lbl = n.last_label == "fondo" and "" or string.format("%s %.2f", n.last_label, n.last_conf)
    draw_text_world(n.x + 11, n.y + 6, lbl, "small", 255, 230, 160)
  end
end

local function draw_sources()
  for _, s in ipairs(sources) do
    local def = acoustics.SOURCES[s.kind]
    local pulse = 6 + 4 * math.abs(math.sin(sim_t * 4))
    ring(s.x, s.y, pulse + 6, def.color, 160)
    draw_rect_world(s.x - 6, s.y - 6, 12, 12, def.color[1], def.color[2], def.color[3], 255)
    draw_text_world(s.x + 10, s.y - 8, def.label, "small", def.color[1], def.color[2], def.color[3])
  end
end

local CLASS_NAME = { motosierra = "MOTOSIERRA", disparo = "DISPARO", vehiculo = "VEHICULO" }

local function draw_panel()
  local sw, sh = get_screen_size()
  draw_rect(PANEL_X - 15, 0, sw - PANEL_X + 15, sh, 16, 20, 24, 255)
  local y = 14
  draw_text(PANEL_X, y, "ITORI - sandbox", "title", 140, 220, 160); y = y + 34
  draw_text(PANEL_X, y, "Clasificacion SIMULADA (sin modelo)", "small", 255, 190, 90); y = y + 18
  draw_text(PANEL_X, y, "Reloj " .. clock(sim_t) .. (paused and "  [PAUSA]" or ""), "default"); y = y + 28

  local tools = { { "1", "nodo", "Nodo", { 70, 160, 255 } } }
  for i, k in ipairs(acoustics.SOURCE_ORDER) do
    local d = acoustics.SOURCES[k]
    tools[#tools + 1] = { tostring(i + 1), k, d.label, d.color }
  end
  for _, t in ipairs(tools) do
    local sel = tool == t[2]
    if sel then draw_rect(PANEL_X - 6, y - 2, 270, 20, 50, 70, 60, 255) end
    draw_text(PANEL_X, y, "[" .. t[1] .. "] " .. t[3], "default", t[4][1], t[4][2], t[4][3])
    y = y + 21
  end
  y = y + 6
  draw_text(PANEL_X, y, "Clic izq: colocar   Clic der: quitar", "small", 180, 180, 180); y = y + 16
  draw_text(PANEL_X, y, "[C] confirmacion 2 nodos: " .. (confirm_mode and "ON" or "OFF"), "small", 180, 180, 180); y = y + 16
  draw_text(PANEL_X, y, "[Espacio] pausa   [R] reiniciar", "small", 180, 180, 180); y = y + 16
  draw_text(PANEL_X, y, "Se escucha desde el cursor", "small", 180, 180, 180); y = y + 26

  draw_text(PANEL_X, y, "Metricas", "default", 140, 220, 160); y = y + 22
  local days = math.max(sim_t, 1) / 86400
  local fa_rate = #nodes > 0 and false_alerts / (#nodes * days) or 0
  draw_text(PANEL_X, y, string.format("Ventanas: %d", windows_total), "small"); y = y + 16
  draw_text(PANEL_X, y, string.format("Alertas verdaderas: %d", true_alerts), "small"); y = y + 16
  draw_text(PANEL_X, y, string.format("Falsas alertas: %d", false_alerts), "small"); y = y + 16
  draw_text(PANEL_X, y, string.format("Falsas / nodo / dia: %.1f", fa_rate), "small"); y = y + 26

  draw_text(PANEL_X, y, "Alertas a guardaparques", "default", 140, 220, 160); y = y + 22
  local shown = 0
  for i = #alerts, 1, -1 do
    local a = alerts[i]
    local status
    if confirm_mode then status = a.confirmed and "confirmada" or "1 nodo" else status = "enviada" end
    local c = a.truth and { 255, 255, 255 } or { 255, 120, 120 }
    if confirm_mode and not a.confirmed then c = { 150, 150, 150 } end
    draw_text(PANEL_X, y, string.format("%s N%d %s %.2f", clock(a.t), a.node_id, CLASS_NAME[a.class], a.conf),
      "small", c[1], c[2], c[3])
    y = y + 15
    draw_text(PANEL_X + 12, y, status .. (a.truth and "" or "  (FALSA)"), "small", c[1], c[2], c[3])
    y = y + 19
    shown = shown + 1
    if shown >= 9 then break end
  end
end

-- ---------- bucle ----------

reset()
play_sound("bosque", { loop = true, bus = "ambience", volume = 0.5 })

listener = create_entity()
add_transform(listener, MAP_W / 2, MAP_H / 2, 1, 1, 0)
set_listener(listener)

function update()
  local dt = get_delta_time()

  for i, name in ipairs({ "tool_1", "tool_2", "tool_3", "tool_4", "tool_5", "tool_6" }) do
    if pressed(name) then tool = (i == 1) and "nodo" or acoustics.SOURCE_ORDER[i - 1] end
  end
  if pressed("toggle_confirm") then confirm_mode = not confirm_mode end
  if pressed("pause") then paused = not paused end
  if pressed("reset") then reset() end

  local mx, my = get_mouse_world_position()
  local in_map = mx >= 0 and mx < MAP_W and my >= 0 and my < MAP_H
  if in_map then set_position(listener, mx, my) end
  if pressed("place") and in_map then
    if tool == "nodo" then add_node(mx, my) else add_source(tool, mx, my) end
  end
  if pressed("remove") and in_map then remove_nearest(mx, my) end

  if not paused then
    sim_t = sim_t + dt
    window_acc = window_acc + dt
    while window_acc >= WINDOW_S do
      window_acc = window_acc - WINDOW_S
      tick_window()
    end
    -- Las fuentes de un solo golpe desaparecen al terminar
    local kept = {}
    for _, s in ipairs(sources) do
      s.age = s.age + dt
      if not s.ttl or s.age < s.ttl then kept[#kept + 1] = s end
    end
    sources = kept
    for _, n in ipairs(nodes) do n.flash = math.max(0, n.flash - dt) end
  end

  draw_map()
  draw_nodes()
  draw_sources()
  if in_map then
    draw_rect_world(mx - 2, my - 2, 4, 4, 255, 255, 255, 200)
  end
  draw_panel()
end

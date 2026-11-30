-- Pantalla de la libreta (issue #80). Docs: games/quebrada/docs/libreta.md
-- Abre con Tab / L (lo conecta town_controller). Tres pestanas: Historias, Misiones, Hallazgos.
-- Toda la logica de datos esta en libreta_logic.lua; aqui solo hay entrada y dibujo.
-- No pausa el ambiente: el controlador solo bloquea al jugador y las interacciones.
local ws = require("world_state")
local libreta = require("libreta")
local logic = require("libreta_logic")
local story = require("story")
local missions = require("missions")
local dlogic = require("dialogue_logic")
local mlogic = require("missions_logic")
local llogic = require("leads_logic")
local leads = require("leads")

local FONT = "default"

-- GLOBAL: sobrevive a load_scene
libreta_state = libreta_state or { open = false, tab = 1, sel = { 0, 0, 0, 0 } }
local st = libreta_state

local M = {}
M.GRID_COLS = { [3] = 5, [4] = 4 }
local was = {}
local clock = 0

local function held(a, b)
  return is_action_activated(a) or (b ~= nil and is_action_activated(b)) or false
end

local function edge(k, down)
  local p = down and not was[k]
  was[k] = down
  return p
end

function M.is_open() return st.open end

-- ---- datos de las pestanas ----
local function titles()
  local t = {}
  for _, s in ipairs(story.list()) do t[s.id] = s.title end
  return t
end

-- "Aun no se fue": la regla elegida de la leyenda tiene un marcador sin visitar
local function lead_pending(l)
  local lg = story.legends[l.source or l.id]
  local idx = ws.get(llogic.key_rule(l.source or l.id))
  if not lg or type(idx) ~= "number" then return false end
  local rule = llogic.rules(lg.next)[idx]
  for _, k in ipairs((rule and rule.unlocks) or {}) do
    if llogic.marker_visible(k, ws.has) then return true end
  end
  return false
end

local function build()
  local legends = story.legends
  local clues, lds = libreta.clues(), libreta.leads()
  local rows = {}
  rows[1] = logic.story_entries(story.list(), legends, ws.has, ws.get, clues, lds)
  rows[3], rows.found3 = logic.hallazgo_cells(require("hallazgos").defs_for_libreta(), ws.has) -- album: celdas fijas
  rows[4], rows.found4 = logic.leyenda_cells(require("leyendas").defs_for_libreta(), ws.has)
  local mt = {}
  local ending_of = {}
  for id, d in pairs(missions.defs) do mt[id] = d.title end
  for _, lg in pairs(legends) do
    if lg.mission_offer then ending_of[lg.mission_offer] = logic.ending_text(lg, ws.get) end
  end
  local sec = logic.mission_sections(missions.ids(), missions.state,
    function(id)
      local o = ws.get("mission." .. id .. ".outcome")
      return o ~= nil and tostring(o) or ending_of[id]
    end, mt, lds, lead_pending, ws.has)
  rows[2] = logic.mission_rows(sec)
  for _, r in ipairs(logic.logro_rows(require("logros"), ws.has)) do rows[2][#rows[2] + 1] = r end -- logros (Castigados...)
  return rows
end

local function mark_seen(entry)
  if entry and entry.kind and entry.id and logic.is_new(entry.kind, entry.id, ws.has) then
    ws.set(logic.seen_key(entry.kind, entry.id), true)
  end
end

local function new_count(rows, tab)
  local n = 0
  for _, e in ipairs(rows[tab]) do
    if e.kind and e.id and logic.is_new(e.kind, e.id, ws.has) then n = n + 1 end
  end
  return n
end

-- ---- abrir / cerrar ----
function M.open()
  if st.open then return end
  st.open = true
  ws.set("libreta.open", true)
  local rows = build()
  was = {}
  edge("l", held("walk_left", "walk_left_alt"))
  edge("r", held("walk_right", "walk_right_alt"))
  edge("u", held("walk_up", "walk_up_alt"))
  edge("d", held("walk_down", "walk_down_alt"))
  edge("ok", held("interact", "interact_alt"))
  for t = 1, #logic.TABS do
    st.sel[t] = st.sel[t] or 0
    if st.sel[t] < 1 or st.sel[t] > #rows[t] or (rows[t][st.sel[t]] or {}).header then
      st.sel[t] = logic.first_selectable(rows[t])
    end
  end
  -- Aviso suave si hay algo nuevo
  local total = 0
  for t = 1, #logic.TABS do total = total + new_count(rows, t) end
  if total > 0 and play_sound then
    libreta.notify()
  end
end

function M.close()
  st.open = false
  if ws.has("libreta.open") then ws.set("libreta.open", false) end
end

function M.toggle()
  if st.open then M.close() else M.open() end
end

-- Al cargar una escena: la libreta no sigue abierta
function M.reset()
  st.open = false
  if ws.has("libreta.open") then ws.set("libreta.open", false) end
end

-- ---- entrada ----
-- Devuelve "replay", id cuando el jugador pide volver a oir una historia: el controlador
-- cierra la libreta, desbloquea al jugador y llama a story.play(id, { replay = true })
function M.update(dt)
  if not st.open then return nil end
  clock = clock + dt
  local rows = build()
  local tab = st.tab
  local l = edge("l", held("walk_left", "walk_left_alt"))
  local r = edge("r", held("walk_right", "walk_right_alt"))
  local u = edge("u", held("walk_up", "walk_up_alt"))
  local d = edge("d", held("walk_down", "walk_down_alt"))
  local ok = edge("ok", held("interact", "interact_alt"))

  if tab == 3 or tab == 4 then
    -- albumes (hallazgos, leyendas): cuadricula; izquierda en la primera columna / derecha en la ultima cambian de pestana
    local s3, n3, C = st.sel[tab], #rows[tab], M.GRID_COLS[tab]
    if l then if (s3 - 1) % C == 0 then st.tab = logic.prev_tab(st.tab) else st.sel[tab] = s3 - 1 end end
    if r then if s3 % C == 0 or s3 >= n3 then st.tab = logic.next_tab(st.tab) else st.sel[tab] = s3 + 1 end end
    s3 = st.sel[tab]
    if u and s3 - C >= 1 then st.sel[tab] = s3 - C end
    if d and s3 + C <= n3 then st.sel[tab] = s3 + C elseif d and s3 < n3 and math.floor((s3 - 1) / C) < math.floor((n3 - 1) / C) then st.sel[tab] = n3 end
    u, d = false, false
  else
    if l then st.tab = logic.prev_tab(st.tab) end
    if r then st.tab = logic.next_tab(st.tab) end
  end
  if st.tab ~= tab then
    tab = st.tab
    local list = rows[tab]
    if st.sel[tab] < 1 or st.sel[tab] > #list or (list[st.sel[tab]] or {}).header then
      st.sel[tab] = logic.first_selectable(list)
    end
  end

  local list = rows[tab]
  if u then st.sel[tab] = logic.step_selection(list, st.sel[tab], -1) end
  if d then st.sel[tab] = logic.step_selection(list, st.sel[tab], 1) end
  local cur = list[st.sel[tab]]
  mark_seen(cur)

  if ok and tab == 1 and cur and cur.can_replay then
    return "replay", cur.id
  end
  return nil
end

-- ---- dibujo (un diario: dos paginas, renglones, tinta azul, polaroids pegadas con cinta) ----
local function measure(t) return (measure_text(t, FONT)) end

local function clip(text, max_w)
  if measure(text) <= max_w then return text end
  while #text > 1 and measure(text .. "...") > max_w do
    -- recorta por caracteres UTF-8 completos
    local cut = #text - 1
    while cut > 1 and (text:byte(cut + 1) or 0) >= 0x80 and (text:byte(cut + 1) or 0) < 0xC0 do cut = cut - 1 end
    text = text:sub(1, cut)
  end
  return text .. "..."
end

-- Icono de grabadora hecho con rects (microfono de grabadora de mano)
local function recorder_icon(x, y)
  draw_rect(x + 2, y, 5, 8, 60, 55, 60, 255, true)       -- cuerpo
  draw_rect(x + 3, y + 1, 3, 3, 200, 60, 60, 255, true)  -- boton rojo
  draw_rect(x + 3, y + 5, 3, 2, 150, 150, 160, 255, true) -- rejilla
  draw_rect(x + 4, y + 8, 1, 2, 60, 55, 60, 255, true)   -- mango
end

local function sparkle(x, y, w, h, seed)
  for _, p in ipairs(logic.sparkle(clock, 4, w, h, seed)) do
    draw_rect(x + p.x, y + p.y, 1, 1, 255, 235, 150, math.floor(255 * p.a), true)
  end
end

-- Colores de tinta
local INK, BROWN, BLUE, RED, GREEN, GREY = { 50, 35, 25 }, { 110, 85, 60 }, { 40, 70, 150 }, { 160, 55, 40 }, { 40, 110, 60 }, { 135, 118, 95 }
local TAB_COLORS = { { 214, 128, 96 }, { 120, 170, 130 }, { 226, 186, 84 }, { 156, 124, 196 } }

local function ink(x, y, text, c, a) draw_text(x, y, text, FONT, c[1], c[2], c[3], a or 255) end
local function bold(x, y, text, c) ink(x, y, text, c); ink(x + 1, y, text, c) end

-- Borde discontinuo (hueco de una pegatina que falta)
local function dashed(x, y, w, h, r, g, b, a)
  for i = 0, w - 1, 4 do
    draw_rect(x + i, y, math.min(2, w - i), 1, r, g, b, a, true)
    draw_rect(x + i, y + h - 1, math.min(2, w - i), 1, r, g, b, a, true)
  end
  for j = 0, h - 1, 4 do
    draw_rect(x, y + j, 1, math.min(2, h - j), r, g, b, a, true)
    draw_rect(x + w - 1, y + j, 1, math.min(2, h - j), r, g, b, a, true)
  end
end

-- Cinta adhesiva semitransparente en la esquina superior de una polaroid
local function tape(x, y, w, tilt)
  draw_rect(x, y, w, 5, 238, 222, 150, 190, true)
  draw_rect(x + (tilt and 1 or 0), y, 1, 5, 215, 195, 120, 200, true)
  draw_rect(x + w - 1, y, 1, 5, 215, 195, 120, 200, true)
end

-- Arte de cada album: tira de cuadros fs x fs (hallazgos 16, leyendas 64) y su tira de siluetas
local ALBUM = {
  [3] = { asset = "hallazgos", sil = "hallazgos_sil", fs = 16, noun = "pegatinas", number = "Hallazgo nº %02d" },
  [4] = { asset = "leyendas", sil = "leyendas_sil", fs = 64, noun = "leyendas", number = "Leyenda nº %02d" },
}

local function icon(asset, frame, x, y, size, a, fs)
  fs = fs or 16
  draw_image(asset, x, y, size, size, a or 255, "hud", { src = { x = frame * fs, y = 0, w = fs, h = fs } })
end

-- Signo de interrogacion grande (pixel art 5x7, escalado): lo que aun no se ha encontrado
local Q = { "01110", "10001", "00001", "00110", "00100", "00000", "00100" }
local function big_q(cx, cy, k, a)
  local x0, y0 = cx - math.floor(5 * k / 2), cy - math.floor(7 * k / 2)
  for j = 1, 7 do for i = 1, 5 do
    if Q[j]:sub(i, i) == "1" then
      draw_rect(x0 + (i - 1) * k + 1, y0 + (j - 1) * k + 1, k, k, 90, 70, 45, a or 255, true) -- sombra
      draw_rect(x0 + (i - 1) * k, y0 + (j - 1) * k, k, k, 252, 246, 228, a or 255, true)
    end
  end end
end

-- Polaroid: sombra, carton blanco, hueco para el dibujo y cinta. found = false -> silueta de lo que falta
local function polaroid(x, y, size, frame, found, seed, A)
  local pad = 4
  local w, h = size + pad * 2, size + pad * 2 + 8
  draw_rect(x + 2, y + 2, w, h, 60, 45, 30, 90, true)
  draw_rect(x, y, w, h, found and 252 or 232, found and 250 or 224, found and 242 or 204, 255, true)
  draw_rect(x, y, w, h, 150, 125, 90, 255, false)
  draw_rect(x + pad - 1, y + pad - 1, size + 2, size + 2, found and 226 or 205, found and 214 or 196, found and 186 or 170, 255, true)
  if found then
    icon(A.asset, frame, x + pad, y + pad, size, 255, A.fs)
  else
    icon(A.sil, frame, x + pad, y + pad, size, 235, A.fs)
    big_q(x + pad + math.floor(size / 2), y + pad + math.floor(size / 2), math.max(1, math.floor(size / 16)), 255)
  end
  tape(x + math.floor(w / 2) - 8, y - 3, 16, seed % 2 == 0)
  return w, h
end

function M.draw()
  if not st.open then return end
  local sw, sh = get_screen_size()
  local lh = get_line_height(FONT)
  if not lh or lh <= 0 then lh = 12 end
  local rows = build()
  local tab = st.tab
  local tc = TAB_COLORS[tab] or TAB_COLORS[1]

  -- Libro abierto: tapa de cuero, dos paginas, lomo al centro
  local bx, by, bw, bh = 8, 4, sw - 16, sh - 8
  local px, py, pw, ph = bx + 8, by + 8, bw - 16, bh - 16
  local mid = px + math.floor(pw / 2)
  draw_rect(0, 0, sw, sh, 0, 0, 0, 150, true)
  draw_rect(bx + 3, by + 3, bw, bh, 0, 0, 0, 90, true)                   -- sombra del libro
  draw_rect(bx, by, bw, bh, 96, 58, 36, 255, true)                         -- tapa
  draw_rect(bx, by, bw, bh, 52, 30, 18, 255, false)
  draw_rect(bx + 3, by + 3, bw - 6, bh - 6, 120, 76, 48, 255, false)       -- realce
  for i = 0, bw - 8, 6 do draw_rect(bx + 4 + i, by + 5, 3, 1, 160, 120, 80, 200, true); draw_rect(bx + 4 + i, by + bh - 6, 3, 1, 160, 120, 80, 200, true) end -- costura
  draw_rect(px, py, mid - px, ph, 238, 228, 200, 255, true)                -- pagina izquierda
  draw_rect(mid, py, px + pw - mid, ph, 244, 235, 210, 255, true)          -- pagina derecha
  draw_rect(px, py + ph - 3, pw, 3, 214, 202, 172, 255, true)              -- grosor de las hojas
  draw_rect(px, py, pw, ph, 80, 55, 36, 255, false)
  for i = 1, 5 do draw_rect(mid - i * 3, py, 3, ph, 90, 60, 35, math.floor(34 - i * 5), true); draw_rect(mid + (i - 1) * 3, py, 3, ph, 90, 60, 35, math.floor(34 - i * 5), true) end -- sombra del lomo
  draw_rect(mid - 1, py, 2, ph, 150, 120, 85, 255, true)
  -- renglones de ambas paginas y margen rojo
  local rule0 = py + lh + 14
  for y = rule0, py + ph - 6, lh do
    draw_rect(px + 8, y + lh - 2, mid - px - 18, 1, 205, 200, 178, 255, true)
    draw_rect(mid + 10, y + lh - 2, px + pw - mid - 18, 1, 205, 200, 178, 255, true)
  end
  draw_rect(px + 20, py + 2, 1, ph - 4, 215, 140, 125, 255, true)
  -- cinta de marcador (listón rojo) colgando del lomo
  draw_rect(mid + 8, py - 3, 7, 24, 190, 50, 45, 255, true)
  draw_rect(mid + 8, py + 17, 3, 4, 238, 228, 200, 255, true); draw_rect(mid + 12, py + 17, 3, 4, 238, 228, 200, 255, true)
  -- esquina doblada abajo a la derecha
  for i = 0, 9 do draw_rect(px + pw - 10 + i, py + ph - 1 - (9 - i), 10 - i, 1, 205, 190, 150, 255, true) end

  -- Pestañas: marcadores de colores sobre el borde superior
  local tx = px + 26
  for i, name in ipairs(logic.TABS) do
    local label = logic.TAB_NAMES[name]
    local w = measure(label) + 14
    local sel = (i == tab)
    local c = TAB_COLORS[i]
    local th = lh + (sel and 7 or 3)
    local ty = py + 1 - (sel and 0 or 0)
    draw_rect(tx, ty, w, th, sel and c[1] or math.floor(c[1] * 0.8), sel and c[2] or math.floor(c[2] * 0.8), sel and c[3] or math.floor(c[3] * 0.8), 255, true)
    draw_rect(tx, ty, w, th, 70, 45, 30, 255, false)
    if sel then draw_rect(tx + 1, ty + th - 1, w - 2, 2, 244, 235, 210, 255, true) end
    draw_text(tx + 7, ty + 3, label, FONT, 55, 35, 25, 255)
    if i ~= tab and new_count(rows, i) > 0 then
      draw_rect(tx + w - 5, ty - 2, 5, 5, 225, 60, 45, 255, true)
      sparkle(tx, ty - 2, w, th, 100 + i)
    end
    tx = tx + w + 3
  end
  ink(px + pw - 186, py + 5, "A/D pestañas   W/S elegir   Tab/L cerrar", GREY)

  local top = rule0
  local lx, lw = px + 28, mid - px - 38
  local dx, dw = mid + 14, px + pw - mid - 24
  local list = rows[tab]
  local cur = list[st.sel[tab]]

  if tab == 3 or tab == 4 then
    -- ===== ALBUM (pagina izquierda): pegatinas de hallazgos o de leyendas =====
    local A = ALBUM[tab]
    local C = M.GRID_COLS[tab]
    local nrows = math.ceil(#list / C)
    local avail_w = mid - px - 28
    local avail_h = ph - lh - 12 - 26 -- menos las pestañas y la barra de progreso
    local cell = math.max(20, math.min(math.floor(avail_w / C), math.floor(avail_h / nrows)))
    local isz = math.max(A.fs, math.floor((cell - 4) / A.fs) * A.fs) -- dibujo a escala entera (nitido)
    local pad = math.floor((cell - isz) / 2)
    local gx, gy = px + 14 + math.floor((avail_w - C * cell) / 2), py + lh + 12
    for i, e in ipairs(list) do
      local col, row = (i - 1) % C, math.floor((i - 1) / C)
      local x, y = gx + col * cell, gy + row * cell
      local selected = (i == st.sel[tab])
      if e.found then
        draw_rect(x + 3, y + 3, cell - 2, cell - 2, 60, 45, 30, 70, true)   -- sombra
        draw_rect(x + 1, y + 1, cell - 3, cell - 3, 252, 250, 242, 255, true)
        draw_rect(x + 1, y + 1, cell - 3, cell - 3, 170, 145, 105, 255, false)
        icon(A.asset, e.frame, x + pad, y + pad, isz, 255, A.fs)
        tape(x + math.floor(cell / 2) - 7, y - 2, 14, i % 2 == 0)
      else
        draw_rect(x + 1, y + 1, cell - 3, cell - 3, 226, 216, 190, 255, true)
        dashed(x + 1, y + 1, cell - 3, cell - 3, 150, 130, 100, 255)
        icon(A.sil, e.frame, x + pad, y + pad, isz, 170, A.fs)
        big_q(x + math.floor(cell / 2), y + math.floor(cell / 2), math.max(1, math.floor(isz / 16 * 0.75)), 235)
      end
      if e.beaten then -- sello dorado: leyenda enfrentada
        draw_rect(x + 3, y + cell - 14, 11, 11, 232, 186, 60, 255, true)
        draw_rect(x + 3, y + cell - 14, 11, 11, 130, 90, 20, 255, false)
        draw_text(x + 6, y + cell - 12, "V", FONT, 90, 55, 10, 255)
      end
      if e.new then
        draw_rect(x + cell - 9, y - 2, 7, 7, 225, 60, 45, 255, true)
        sparkle(x, y, cell, cell, i)
      end
      if selected then
        local pulse = 160 + math.floor(95 * math.sin(clock * 6))
        for k = 0, 1 do draw_rect(x - 1 + k, y - 1 + k, cell + 1 - k * 2, cell + 1 - k * 2, 240, 190, 40, pulse, false) end
      end
    end
    -- progreso: cuantas pegatinas faltan
    local found, total = rows["found" .. tab] or 0, #list
    local by2 = gy + nrows * cell + 6
    local barw = C * cell - 2
    draw_rect(gx, by2, barw, 8, 214, 200, 168, 255, true)
    draw_rect(gx, by2, math.floor(barw * found / math.max(1, total)), 8, found >= total and 232 or 205, found >= total and 190 or 125, 70, 255, true)
    draw_rect(gx, by2, barw, 8, 100, 75, 50, 255, false)
    local ptxt = found .. " de " .. total .. " " .. A.noun .. (found >= total and " — ¡álbum completo!" or (" — faltan " .. (total - found)))
    if tab == 4 then
      local beaten = 0
      for _, e in ipairs(list) do if e.beaten then beaten = beaten + 1 end end
      ptxt = ptxt .. "  |  enfrentadas: " .. beaten
    end
    draw_text(gx, by2 + 11, ptxt, FONT, found >= total and 40 or 130, found >= total and 110 or 60, found >= total and 60 or 40, 255)
  else
    -- ===== LISTA (pagina izquierda) =====
    local visible = math.floor((py + ph - 8 - top) / lh)
    local first = mlogic.window_start(st.sel[tab], #list, visible)
    if #list == 0 then ink(lx, top + 2, "Nada por aquí todavía.", GREY) end
    for i = first, math.min(#list, first + visible - 1) do
      local e = list[i]
      local ty = top + (i - first) * lh
      if e.blank then
        draw_rect(lx, ty + lh - 2, lw - 10, 1, 190, 175, 145, 255, true)
      elseif e.header then
        bold(lx - 6, ty, e.text, RED)
        draw_rect(lx - 6, ty + lh - 3, measure(e.text) + 1, 1, 190, 90, 70, 255, true)
      else
        if i == st.sel[tab] then
          draw_rect(lx - 4, ty + 1, lw + 2, lh - 1, 255, 232, 110, 150, true) -- resaltador
          ink(lx - 12, ty, ">", RED)
        end
        local label = e.title or e.text or ""
        if e.kind == "lead" then label = "-> " .. label end
        local tw = lw - 6 - (e.recorder and 12 or 0) - (e.new and 30 or 0)
        ink(lx, ty, clip(label, tw), INK)
        local rx = lx + lw - 6
        if e.new then
          rx = rx - 28
          ink(rx, ty, "Nuevo", { 200, 60, 40 })
          sparkle(rx - 2, ty - 1, 34, lh, i)
        end
        if e.recorder then recorder_icon(lx + lw - 14, ty + 1) end
      end
    end
  end

  -- ===== DETALLE (pagina derecha) =====
  local cy = top
  local function para(text, c)
    for _, ln in ipairs(dlogic.wrap(text, dw, measure)) do
      if cy + lh > py + ph - 8 then return end
      ink(dx, cy, ln, c)
      cy = cy + lh
    end
  end
  if cur and cur.kind == "story" then
    bold(dx, cy, clip(cur.title, dw - 14), INK); cy = cy + lh
    if cur.teller then para("Contó: " .. cur.teller, BROWN) end
    if cur.recorder then recorder_icon(dx + dw - 12, top + 1) end
    cy = cy + 4
    para(logic.status_text(cur.status), GREEN)
    if cur.ending then para("Final: " .. cur.ending, RED) end
    cy = cy + 4
    para(cur.summary, { 70, 55, 40 })
    if cur.lived then cy = cy + 4; para(cur.lived, BROWN) end -- lo que paso despues (issue #82)
    cy = cy + 6
    if cur.can_replay then
      para("[E] Escuchar de nuevo la grabación completa", BLUE)
    elseif cur.recorder then
      para("Aún no se ha escuchado.", GREY)
    else
      para("Sin grabación.", GREY)
    end
  elseif cur and cur.kind == "clue" then
    para(cur.text, INK)
  elseif cur and cur.kind == "mission" then
    para(cur.text, INK)
    cy = cy + 4
    para(logic.outcome_text(cur.state, cur.outcome, nil), GREEN)
  elseif cur and cur.kind == "logro" then
    para(cur.text, INK)
    cy = cy + 4
    para("Logro conseguido", GREEN)
    cy = cy + 4
    para(cur.desc or "", { 70, 55, 40 })
  elseif cur and (cur.kind == "leyenda" or cur.kind == "leyenda_hidden") then
    local found, A = cur.found, ALBUM[4]
    ink(dx, cy, found and "Querido diario:" or "Una página sin pegar...", found and BLUE or GREY)
    cy = cy + lh + 4
    local size = math.max(64, math.floor(dw * 0.32 / 64) * 64)
    local w = polaroid(dx + 2, cy + 3, size, cur.frame, found, cur.slot, A)
    local tx2, tw2 = dx + w + 10, dw - w - 12
    ink(tx2, cy + 3, string.format(A.number, cur.slot), GREY)
    local ty2 = cy + 3 + lh + 2
    for _, ln in ipairs(dlogic.wrap(found and cur.text or "???", tw2, measure)) do bold(tx2, ty2, ln, found and INK or GREY); ty2 = ty2 + lh end
    if found then
      for _, ln in ipairs(dlogic.wrap(cur.where or "", tw2, measure)) do ink(tx2, ty2 + 2, ln, BROWN); ty2 = ty2 + lh end
      ty2 = ty2 + 6
      if cur.beaten then
        -- sello rojo de "vencida"
        draw_rect(tx2, ty2, 72, lh + 6, 255, 240, 235, 255, true); draw_rect(tx2, ty2, 72, lh + 6, 190, 50, 40, 255, false); draw_rect(tx2 + 2, ty2 + 2, 68, lh + 2, 190, 50, 40, 255, false)
        bold(tx2 + 8, ty2 + 4, "¡VENCIDA!", RED)
      elseif cur.fight then
        ink(tx2, ty2, "Aún no le hice frente", GREY)
      else
        ink(tx2, ty2, "Contada, sin pelea", GREEN)
      end
    else
      ink(tx2, ty2 + 2, "Sin descubrir", RED)
    end
    cy = cy + size + 8 + 8 + 14
    if found then
      para(cur.desc or "", { 70, 55, 40 })
      cy = cy + 4
      if cur.lore then para("— " .. cur.lore, BLUE) end
    else
      para("Todavía no sé quién es. Hay un hueco en el álbum esperando.", { 70, 55, 40 })
      cy = cy + 4
      para("Pista: " .. (cur.desc or ""), BLUE)
    end
  elseif cur and (cur.kind == "hallazgo" or cur.kind == "hallazgo_hidden") then
    local found = cur.found
    ink(dx, cy, found and "Querido diario:" or "Una página sin pegar...", found and BLUE or GREY)
    cy = cy + lh + 4
    local size = math.max(48, math.min(96, math.floor(dw * 0.3 / 16) * 16)) -- polaroid a escala entera segun el ancho de la pagina
    local w = polaroid(dx + 2, cy + 3, size, cur.frame, found, cur.slot, ALBUM[3])
    -- a la derecha de la polaroid: numero y titulo
    local tx2, tw2 = dx + w + 10, dw - w - 12
    ink(tx2, cy + 3, string.format(ALBUM[3].number, cur.slot), GREY)
    local ty2 = cy + 3 + lh + 2
    local title = found and cur.text or "???"
    for _, ln in ipairs(dlogic.wrap(title, tw2, measure)) do bold(tx2, ty2, ln, found and INK or GREY); ty2 = ty2 + lh end
    if not found then
      ink(tx2, ty2 + 2, "Sin descubrir", RED)
    end
    cy = cy + size + 8 + 8 + 14
    if found then
      para(cur.desc or "", { 70, 55, 40 })
      cy = cy + 4
      if cur.lore then para("— " .. cur.lore, BLUE) end
    else
      para("Todavía no lo encontré. Hay un hueco en el álbum esperando.", { 70, 55, 40 })
      cy = cy + 4
      para("Pista: " .. (cur.desc or ""), BLUE)
    end
  elseif cur and cur.kind == "lead" then
    para(cur.text, INK)
    if cur.person then para("Ir donde: " .. cur.person, BROWN) end
  elseif cur and cur.blank then
    para("Una página en blanco.", GREY)
  end
end

return M

-- Prueba de la logica pura de la cinematica (sin motor).
-- Se corre desde la raiz del repo:
--   lua games/quebrada/tests/cutscene_logic.lua

package.path = "./games/quebrada/scripts/?.lua;" .. package.path

-- el Lua del motor no tiene table.*: si el modulo lo usa, esta prueba falla
table = nil

local failures = 0
local function check(cond, msg)
  if not cond then failures = failures + 1; print("FAIL: " .. msg) end
end
local function eq(a, b, msg) check(a == b, msg .. " (esperado " .. tostring(b) .. ", obtenido " .. tostring(a) .. ")") end
local function near(a, b, msg) check(a ~= nil and math.abs(a - b) < 1e-9, msg .. " (esperado " .. tostring(b) .. ", obtenido " .. tostring(a) .. ")") end

local L = require("cutscene_logic")

-- frame_index: forward cicla
do
  local tag = { from = 2, to = 5, ms = 100, dir = "forward" }
  local got = {}
  for i = 0, 8 do got[#got + 1] = L.frame_index(tag, i * 0.1 + 0.01) end
  local want = { 2, 3, 4, 5, 2, 3, 4, 5, 2 }
  for i = 1, #want do eq(got[i], want[i], "forward paso " .. i) end
end
-- pingpong: 0 1 2 1 0 1 2 1
do
  local tag = { from = 0, to = 2, ms = 100, dir = "pingpong" }
  local want = { 0, 1, 2, 1, 0, 1, 2, 1 }
  for i = 1, #want do eq(L.frame_index(tag, (i - 1) * 0.1 + 0.01), want[i], "pingpong paso " .. i) end
  local t2 = { from = 6, to = 7, ms = 100, dir = "pingpong" }
  eq(L.frame_index(t2, 0.05), 6, "pingpong 2 frames a")
  eq(L.frame_index(t2, 0.15), 7, "pingpong 2 frames b")
  eq(L.frame_index(t2, 0.25), 6, "pingpong 2 frames c")
end
-- oneshot se queda en el ultimo
do
  local tag = { from = 16, to = 21, ms = 150, dir = "oneshot" }
  eq(L.frame_index(tag, 0), 16, "oneshot inicio")
  eq(L.frame_index(tag, 0.16), 17, "oneshot paso 1")
  eq(L.frame_index(tag, 5), 21, "oneshot mantiene ultimo")
  eq(L.frame_index(tag, 1000), 21, "oneshot mantiene ultimo (largo)")
  eq(L.frame_index(nil, 1), 0, "tag nil")
  eq(L.frame_index({ from = 9, to = 9, ms = 100, dir = "forward" }, 3), 9, "un solo frame")
end

-- ease
do
  for _, k in ipairs({ "linear", "in", "out", "inout" }) do
    near(L.ease(k, 0), 0, k .. " u=0")
    near(L.ease(k, 1), 1, k .. " u=1")
    near(L.ease(k, -3), 0, k .. " acota bajo")
    near(L.ease(k, 7), 1, k .. " acota alto")
  end
  near(L.ease("linear", 0.25), 0.25, "linear medio")
  near(L.ease("inout", 0.5), 0.5, "inout mitad")
  near(L.ease("inout", 0.25), 0.15625, "inout smoothstep")
  eq(L.ease("step", 0.9), 0, "step antes")
  eq(L.ease("step", 1), 1, "step fin")
end

-- sample_keys
do
  local keys = {
    { t = 10, x = 100, y = 50, a = 0 },
    { t = 20, x = 200, a = 1, ease = "linear" },
    { t = 30, y = 150, ease = "inout" },
  }
  local f = { "x", "y", "a" }
  local s = L.sample_keys(keys, 0, f)
  eq(s.x, 100, "clamp antes x"); eq(s.a, 0, "clamp antes a")
  s = L.sample_keys(keys, 15, f)
  near(s.x, 150, "interpola x"); near(s.a, 0.5, "interpola a")
  near(s.y, 50 + 100 * L.ease("inout", 0.25), "y usa ease de la clave destino hacia t=30")
  s = L.sample_keys(keys, 99, f)
  eq(s.x, 200, "clamp despues x"); eq(s.y, 150, "clamp despues y"); eq(s.a, 1, "clamp despues a")
  s = L.sample_keys(keys, 20, f)
  eq(s.x, 200, "exacto en clave")
  eq(L.sample_keys({}, 5, f).x, nil, "sin claves -> nil")
  eq(L.sample_keys(nil, 5, f).x, nil, "keys nil")
end

-- active_clip
do
  local clips = { { t0 = 5, tag = "a" }, { t0 = 10, tag = "b" } }
  eq(L.active_clip(clips, 4.99), nil, "antes del primero")
  local c, tl = L.active_clip(clips, 5)
  eq(c.tag, "a", "borde exacto t0 primero"); near(tl, 0, "t local 0")
  c, tl = L.active_clip(clips, 10)
  eq(c.tag, "b", "borde exacto t0 segundo"); near(tl, 0, "t local 0 segundo")
  c, tl = L.active_clip(clips, 9.5)
  eq(c.tag, "a", "justo antes del cambio"); near(tl, 4.5, "t local")
  c, tl = L.active_clip(clips, 99)
  eq(c.tag, "b", "ultimo persiste")
end

-- actor_state
do
  local atlas = { w = 16, h = 24, n = 4, tags = { walk = { from = 0, to = 3, ms = 100, dir = "forward" } } }
  local actor = { sheet = "s", keys = { { t = 0, x = 10, y = 20, a = 1 } }, clips = { { t0 = 1, tag = "walk" } } }
  local st = L.actor_state(actor, 0.5, atlas)
  eq(st.visible, false, "sin clip no visible")
  st = L.actor_state(actor, 1.25, atlas)
  eq(st.visible, true, "visible"); eq(st.tag, "walk", "tag"); eq(st.frame, 2, "frame"); eq(st.sheet, "s", "sheet")
  eq(st.x, 10, "x"); eq(st.alpha, 1, "alpha")
  actor.keys = { { t = 0, x = 1, y = 1, a = 0 } }
  eq(L.actor_state(actor, 2, atlas).visible, false, "alpha 0 invisible")
end

-- camera_at
do
  local def = { stage = { w = 320, h = 240 }, view = { w = 320, h = 150 },
    camera = { { t = 0, y = -20 }, { t = 10, y = 500, ease = "linear" } } }
  eq(L.camera_at(def, 0), 0, "camara acotada abajo")
  eq(L.camera_at(def, 10), 90, "camara acotada arriba (240-150)")
  near(L.camera_at(def, 0.3), 0, "camara interpolada bajo clamp")
  eq(L.camera_at({ stage = def.stage, view = def.view, camera = {} }, 3), 0, "sin claves")
end

-- subtitle_at
do
  local subs = { { t0 = 1, t1 = 2, text = "a" }, { t0 = 3, t1 = 4, text = "b" } }
  eq(L.subtitle_at(subs, 0.5), nil, "antes")
  eq(L.subtitle_at(subs, 1), "a", "t0 inclusivo")
  eq(L.subtitle_at(subs, 2), nil, "t1 exclusivo / hueco")
  eq(L.subtitle_at(subs, 2.5), nil, "hueco")
  eq(L.subtitle_at(subs, 3.5), "b", "segundo")
  eq(L.subtitle_at(subs, 9), nil, "despues")
end

-- cues_between
do
  local cues = { { t = 1, name = "a" }, { t = 1.5, name = "b" }, { t = 30, name = "c" } }
  local r = L.cues_between(cues, 0.9, 1.0)
  eq(#r, 1, "t1 inclusivo"); eq(r[1].name, "a", "cue a")
  eq(#L.cues_between(cues, 1.0, 1.1), 0, "t0 exclusivo")
  eq(#L.cues_between(cues, 0.9, 1.6), 2, "dos cues")
  eq(#L.cues_between(cues, 0, 40), 0, "salto ignorado")
  eq(#L.cues_between(cues, 29.5, 31), 0, "delta >= 1 ignorado")
  eq(#L.cues_between(cues, 1.6, 1.0), 0, "retroceso ignorado")
  eq(#L.cues_between(cues, 1.0, 1.0), 0, "delta 0")
end

-- layout
do
  local l = L.layout(1280, 720, 320, 150)
  eq(l.scale, 4, "escala 4"); eq(l.ox, 0, "ox"); eq(l.oy, 40, "oy"); eq(l.top, 40, "top"); eq(l.bottom, 80, "bottom")
  l = L.layout(640, 360, 320, 150)
  eq(l.scale, 1, "escala 1 en pantalla pequena")
  l = L.layout(1920, 1080, 320, 150)
  check(l.bottom >= 80 and l.scale * 320 <= 1920, "1080p respeta bandas")
end

-- draw_list: orden bg, agua, actores por y (estable), fg
do
  local atlases = {
    bg = { w = 320, h = 240, n = 1, tags = {} }, fg = { w = 320, h = 240, n = 1, tags = {} },
    ag = { w = 96, h = 32, n = 4, tags = { sh = { from = 0, to = 3, ms = 100, dir = "pingpong" } } },
    p = { w = 16, h = 16, n = 2, tags = { i = { from = 0, to = 1, ms = 100, dir = "forward" } } },
  }
  local function ac(x, y) return { sheet = "p", keys = { { t = 0, x = x, y = y, a = 1 } }, clips = { { t0 = 0, tag = "i" } } } end
  local def = {
    stage = { w = 320, h = 240 }, view = { w = 320, h = 150 },
    bg = { sheet = "bg", w = 320, h = 240 }, fg = { sheet = "fg", w = 320, h = 240 },
    agua = { sheet = "ag", x = 10, y = 20, tag = "sh" },
    camera = { { t = 0, y = 10 } },
    actors = { a = ac(1, 100), b = ac(2, 50), c = ac(3, 100), d = ac(4, 100) },
  }
  local dl = L.draw_list(def, atlases, 0.15)
  eq(#dl, 7, "7 comandos")
  eq(dl[1].sheet, "bg", "bg primero"); eq(dl[1].dy, -10, "bg con camara")
  eq(dl[2].sheet, "ag", "agua segunda"); eq(dl[2].sx, 96, "agua frame 1 (sx=frame*w)"); eq(dl[2].dy, 10, "agua dy")
  eq(dl[3].dx, 2 - 8, "primero b (y=50)")
  eq(dl[4].dx, 1 - 8, "empate estable a")
  eq(dl[5].dx, 3 - 8, "empate estable c")
  eq(dl[6].dx, 4 - 8, "empate estable d")
  eq(dl[3].dy, 50 - 16 - 10, "dy pies abajo menos camara")
  eq(dl[3].sx, 16, "actor sx frame 1"); eq(dl[3].sw, 16, "sw")
  eq(dl[7].sheet, "fg", "fg ultimo")
end

if failures > 0 then
  print(failures .. " FALLOS")
  os.exit(1)
end
print("cutscene_logic: OK")

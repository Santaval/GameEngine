-- Prueba de los datos de los duelos con leyendas (duelos_data.lua) y de su uso con simio_logic.
-- Se corre desde la raiz del repo:  lua games/quebrada/tests/duelos_logic.lua
-- Sin motor: solo duelos_data y simio_logic.

package.path = "./games/quebrada/scripts/?.lua;" .. package.path

local failures = 0
local function check(cond, msg)
  if not cond then failures = failures + 1; print("FAIL: " .. msg) end
end

local D = require("duelos_data")
local L = require("simio_logic")

check(#D.DEFS == 5, "deben ser 5 duelos")
local ids = {}
for _, d in ipairs(D.DEFS) do
  check(not ids[d.id], "id repetido " .. d.id)
  ids[d.id] = true
  check(D.def(d.id) == d, "def(" .. d.id .. ")")
  check(d.mission and d.title and d.sprite and d.intro and d.win and d.map, d.id .. ": faltan campos")
  check(d.trigger and #d.trigger.rects > 0 and d.trigger.dwell > 0, d.id .. ": disparador")
  local px, py = 1000, 1000
  local cfg = D.fight_cfg(L.CONFIG, d, px, py)
  check(cfg.ARENA and cfg.LEASH and cfg.appear_dy == d.appear_dy, d.id .. ": arena / leash / appear_dy")
  check(cfg.simio_hp == (d.cfg.simio_hp or L.CONFIG.simio_hp), d.id .. ": vida")
  local sx, sy = D.spawn_at(d, px, py)
  check(D.in_rect(sx, sy, cfg.LEASH), d.id .. ": el punto de aparicion cae dentro del leash")
  -- simulacion: aparece, y llega a "chase" sin quedarse en appear para siempre
  local st = L.new(cfg, sx, sy)
  local appeared = false
  for _ = 1, 600 do
    local evs = L.step(st, cfg, 0.05, { px = px, py = py, facing = "down" })
    for _, e in ipairs(evs) do if e == "appeared" then appeared = true end end
    if appeared then break end
  end
  check(appeared, d.id .. ": debe terminar la fase appear")
end
check(D.def("camisa").free == false, "camisa_blanca no es libre")
check(D.def("enfermera").free and D.def("sombra").free and D.def("tulevieja").free and D.def("llorona").free, "enfermera, sombra, Tulevieja y Llorona son libres")
check(D.in_trigger(D.def("enfermera"), 4800, 2780) and not D.in_trigger(D.def("enfermera"), 100, 100), "in_trigger")
-- el appear de siempre (simio) no cambia
local st = L.new(L.CONFIG, 7712, 2044)
local evs = L.step(st, L.CONFIG, 0.1, { px = 7600, py = 1816, facing = "down" })
check(st.sy < 2044, "el simio sigue subiendo")

if failures > 0 then
  print(failures .. " fallos")
  os.exit(1)
end
print("duelos_logic OK")

-- Prueba de la logica del sandbox de Itori (acustica, detector sustituto, reglas).
-- Se corre desde la raiz del repo:
--   lua5.4 games/itori/tests/sandbox_logic.lua
-- Sin motor: solo modulos puros.

package.path = "./games/itori/scripts/?.lua;" .. package.path

local failures = 0
local function check(cond, msg)
  if not cond then
    failures = failures + 1
    print("FAIL: " .. msg)
  end
end
local function near(a, b, tol, msg)
  check(math.abs(a - b) <= tol, msg .. " (esperado " .. b .. ", obtenido " .. a .. ")")
end

local ac = require("acoustics")
local det = require("detector_stub")
local tr = require("trigger_logic")

-- Acustica: -6 dB por duplicar la distancia; vegetacion suma perdida
near(ac.received_db(110, 1, 0), 110, 1e-9, "a 1 m se oye lw")
near(ac.received_db(110, 10, 0) - ac.received_db(110, 20, 0), 6.02, 0.01, "-6 dB por doblar distancia")
near(ac.received_db(110, 0.2, 0), 110, 1e-9, "por debajo de 1 m no sube")
near(ac.received_db(110, 100, 0) - ac.received_db(110, 100, 50), 50 * ac.VEG_DB_PER_M, 1e-9, "perdida por vegetacion")

local zones = { { x = 100, y = -10, w = 100, h = 20 } }
near(ac.vegetation_m(0, 0, 300, 0, zones, 300), 100 / ac.PX_PER_M, 1.0, "metros de vegetacion en el segmento")
near(ac.vegetation_m(0, 50, 300, 50, zones), 0, 1e-9, "segmento fuera de la zona")

local node = { x = 0, y = 0 }
local srcs = {
  { kind = "vehiculo", x = 40, y = 0 },
  { kind = "motosierra", x = 40, y = 0 },
  { kind = "motosierra", x = 1e6, y = 0 },
}
local heard = ac.heard_at(node, srcs, {})
check(#heard == 2, "la fuente lejana no se oye")
check(heard[1].kind == "motosierra", "ordenado por SNR")

-- Huella: el bosque denso acorta el alcance en esa direccion
local fp = ac.footprint({ x = 0, y = 0 }, 110, 15, { { x = 0, y = -50, w = 5000, h = 100 } }, 4)
local east = fp[1].x       -- angulo 0: a traves del bosque
local west = -fp[3].x      -- angulo pi: campo abierto
near(west, ac.range_m(110, 15) * ac.PX_PER_M, 2, "sin vegetacion la huella coincide con range_m")
check(east < west * 0.8, "el bosque acorta la huella")

-- Detector sustituto: rng fijo
local function fixed(v) return function() return v end end
local lbl = det.classify({ { kind = "motosierra", class = "motosierra", snr = 30 } }, fixed(0.5))
check(lbl == "motosierra", "SNR alta detecta")
lbl = det.classify({ { kind = "motosierra", class = "motosierra", snr = 2 } }, fixed(0.0))
check(lbl == "fondo", "SNR bajo el minimo no detecta")
lbl = det.classify({ { kind = "congo", class = "confusor", snr = 20 } }, fixed(0.99))
check(lbl == "fondo", "confusor casi nunca alerta")
lbl = det.classify({ { kind = "congo", class = "confusor", snr = 20 } }, fixed(0.01))
check(lbl == "motosierra", "confusor a veces se confunde")
check(det.classify({}, fixed(0.5)) == "fondo", "nada que oir")

-- Reglas: motosierra necesita 5 ventanas seguidas
local s = tr.new_node_state()
local fired
for i = 1, 4 do fired = tr.step(s, "motosierra", 0.9, i) end
check(fired == nil, "4 ventanas no alertan")
fired = tr.step(s, "motosierra", 0.9, 5)
check(fired == "motosierra", "5 ventanas alertan")
for i = 6, 12 do fired = tr.step(s, "motosierra", 0.9, i) end
check(fired == nil, "cooldown evita repetir")

s = tr.new_node_state()
for i = 1, 4 do tr.step(s, "motosierra", 0.9, i) end
tr.step(s, "fondo", 0.9, 5)
check(tr.step(s, "motosierra", 0.9, 6) == nil, "una ventana de fondo corta la racha")

s = tr.new_node_state()
check(tr.step(s, "disparo", 0.7, 1) == nil, "disparo con confianza baja no alerta")
check(tr.step(s, "disparo", 0.85, 2) == "disparo", "disparo fuerte alerta en 1 ventana")

-- Confirmacion entre dos nodos
local alerts = {}
local a1 = { node_id = 1, x_m = 0, y_m = 0, class = "motosierra", t = 100 }
alerts[#alerts + 1] = a1
check(not tr.confirm(alerts, a1), "un solo nodo no confirma")
local a2 = { node_id = 2, x_m = 100, y_m = 0, class = "motosierra", t = 105 }
alerts[#alerts + 1] = a2
check(tr.confirm(alerts, a2) and a1.confirmed, "dos nodos cercanos confirman")
local a3 = { node_id = 3, x_m = 2000, y_m = 0, class = "motosierra", t = 106 }
alerts[#alerts + 1] = a3
check(not tr.confirm(alerts, a3), "nodo lejano no confirma")
local a4 = { node_id = 3, x_m = 50, y_m = 0, class = "vehiculo", t = 106 }
alerts[#alerts + 1] = a4
check(not tr.confirm(alerts, a4), "otra clase no confirma")

if failures > 0 then
  print(failures .. " fallos")
  os.exit(1)
end
print("itori sandbox_logic: ok")

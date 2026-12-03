-- Acustica del sandbox de Itori: nivel recibido en cada nodo segun la distancia
-- y la vegetacion entre la fuente y el nodo. Logica pura, sin llamadas al motor
-- (se prueba con lua5.4 games/itori/tests/acoustics_logic.lua).
--
-- Todos los niveles son ESTIMACIONES para el prototipo: hay que reemplazarlos con
-- lo que se mida en el pre-piloto (sonometro a 1 m, ver la conceptualizacion v2).

local M = {}

-- Escala del mapa: pixeles por metro
M.PX_PER_M = 1

-- Atenuacion extra por metro de vegetacion densa (dB/m, estimacion)
M.VEG_DB_PER_M = 0.08

-- Ruido de fondo del bosque en dB (estimacion; dia seco, sin viento)
M.NOISE_FLOOR_DB = 40

-- Fuentes que se pueden colocar. lw = nivel a 1 m en dB (estimacion).
-- class es lo que el detector deberia decir; "confusor" nunca deberia alertar.
-- duration (s) solo en las fuentes de un solo golpe; las demas suenan hasta quitarlas.
M.SOURCES = {
  motosierra = { label = "Motosierra", lw = 110, class = "motosierra", loop = true,
    color = { 255, 140, 40 } },
  disparo = { label = "Disparo", lw = 130, class = "disparo", loop = false, duration = 1.5,
    color = { 255, 60, 60 } },
  vehiculo = { label = "Vehiculo", lw = 90, class = "vehiculo", loop = true,
    color = { 230, 210, 80 } },
  congo = { label = "Mono congo", lw = 105, class = "confusor", loop = true,
    color = { 180, 120, 255 } },
  trueno = { label = "Trueno", lw = 120, class = "confusor", loop = false, duration = 4,
    color = { 150, 190, 255 } },
}

-- Orden de las herramientas (teclas 2..6; la 1 es el nodo)
M.SOURCE_ORDER = { "motosierra", "disparo", "vehiculo", "congo", "trueno" }

local function log10(x) return math.log(x) / math.log(10) end

-- Metros de vegetacion densa en el segmento (x1,y1)-(x2,y2), en px del mapa.
-- zones = lista de { x, y, w, h } en px. Se muestrea el segmento.
function M.vegetation_m(x1, y1, x2, y2, zones, samples)
  samples = samples or 48
  local dx, dy = x2 - x1, y2 - y1
  local len_px = math.sqrt(dx * dx + dy * dy)
  if len_px <= 0 or not zones or #zones == 0 then return 0 end
  local inside = 0
  for i = 0, samples - 1 do
    local t = (i + 0.5) / samples
    local px, py = x1 + dx * t, y1 + dy * t
    for _, z in ipairs(zones) do
      if px >= z.x and px <= z.x + z.w and py >= z.y and py <= z.y + z.h then
        inside = inside + 1
        break
      end
    end
  end
  return (inside / samples) * len_px / M.PX_PER_M
end

-- Nivel recibido (dB) a d_m metros con veg_m metros de vegetacion en medio.
-- Divergencia esferica (20*log10(d)) + perdida extra por vegetacion.
function M.received_db(lw, d_m, veg_m)
  local d = math.max(d_m, 1)
  return lw - 20 * log10(d) - M.VEG_DB_PER_M * (veg_m or 0)
end

-- Lo que oye un nodo: lista de { kind, class, snr, dist_m } para cada fuente
-- activa con SNR > 0, de la mas fuerte a la mas debil.
function M.heard_at(node, sources, zones)
  local heard = {}
  for _, s in ipairs(sources) do
    local def = M.SOURCES[s.kind]
    if def then
      local dx, dy = s.x - node.x, s.y - node.y
      local d_m = math.sqrt(dx * dx + dy * dy) / M.PX_PER_M
      local veg = M.vegetation_m(s.x, s.y, node.x, node.y, zones)
      local snr = M.received_db(def.lw, d_m, veg) - M.NOISE_FLOOR_DB
      if snr > 0 then
        heard[#heard + 1] = { kind = s.kind, class = def.class, snr = snr, dist_m = d_m }
      end
    end
  end
  -- Orden por SNR descendente (insercion: sin table.sort en el motor)
  for i = 2, #heard do
    local v = heard[i]
    local j = i - 1
    while j >= 1 and heard[j].snr < v.snr do
      heard[j + 1] = heard[j]
      j = j - 1
    end
    heard[j + 1] = v
  end
  return heard
end

-- Distancia (m) a la que una fuente queda con snr_db sobre el ruido, sin vegetacion.
-- Sirve para dibujar el alcance aproximado de un nodo.
function M.range_m(lw, snr_db)
  return 10 ^ ((lw - M.NOISE_FLOOR_DB - snr_db) / 20)
end

-- Huella de deteccion de un nodo: para cada direccion, hasta donde una fuente de
-- nivel lw queda con al menos snr_db sobre el ruido, contando la vegetacion del
-- rayo. Devuelve puntos { x, y } en px. Las zonas no cambian: se calcula una vez.
function M.footprint(node, lw, snr_db, zones, steps, max_m)
  steps = steps or 72
  max_m = max_m or 2000
  local pts = {}
  for i = 0, steps - 1 do
    local ang = i / steps * 2 * math.pi
    local cx, cy = math.cos(ang), math.sin(ang)
    local lo, hi = 0, max_m
    for _ = 1, 14 do
      local mid = (lo + hi) / 2
      local px = mid * M.PX_PER_M
      local veg = M.vegetation_m(node.x, node.y, node.x + cx * px, node.y + cy * px, zones, 32)
      if M.received_db(lw, mid, veg) - M.NOISE_FLOOR_DB >= snr_db then lo = mid else hi = mid end
    end
    pts[#pts + 1] = { x = node.x + cx * lo * M.PX_PER_M, y = node.y + cy * lo * M.PX_PER_M }
  end
  return pts
end

return M

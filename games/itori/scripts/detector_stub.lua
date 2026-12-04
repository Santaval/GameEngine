-- SUSTITUTO del modelo de IA. No escucha audio: usa lo que el simulador sabe
-- (que fuentes llegan al nodo y con que SNR) y produce una etiqueta con ruido.
-- Sirve para probar todo lo que viene despues (reglas de disparo, confirmacion
-- entre nodos, alertas, metricas) mientras el modelo real no esta conectado.
--
-- El modelo real (YAMNet o la CNN del ESP32) va a recibir ventanas de 1 s de
-- audio mezclado por nodo y devolver lo mismo: { label, confidence }.
-- Cualquier resultado que salga de este archivo es SIMULADO.
--
-- Etiquetas: "motosierra", "disparo", "vehiculo", "fondo".

local M = {}

-- SNR (dB) con la que la deteccion empieza (P=0) y se vuelve segura (P=1). Estimacion.
M.SNR_MIN = 3
M.SNR_FULL = 15

-- Probabilidad por ventana de que un confusor se confunda con una clase real,
-- cuando se oye con SNR > CONFUSE_SNR. Estimaciones a medir con audio real.
M.CONFUSE_SNR = 6
M.CONFUSIONS = {
  congo = { label = "motosierra", p = 0.06 },
  trueno = { label = "disparo", p = 0.20 },
}

local function clamp(x, a, b)
  if x < a then return a end
  if x > b then return b end
  return x
end

-- heard: salida de acoustics.heard_at (ordenada por SNR). rng: funcion 0..1.
-- Devuelve label, confidence.
function M.classify(heard, rng)
  rng = rng or math.random
  for _, h in ipairs(heard) do
    if h.class ~= "confusor" then
      local p = clamp((h.snr - M.SNR_MIN) / (M.SNR_FULL - M.SNR_MIN), 0, 1)
      if p > 0 and rng() < p then
        return h.class, 0.5 + 0.5 * p
      end
    else
      local c = M.CONFUSIONS[h.kind]
      if c and h.snr > M.CONFUSE_SNR and rng() < c.p then
        return c.label, 0.55 + 0.25 * rng()
      end
    end
  end
  return "fondo", 0.9
end

return M

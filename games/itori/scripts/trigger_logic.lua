-- Reglas de disparo del nodo y confirmacion entre nodos. Logica pura: es la
-- misma que tiene que correr en el ESP32, asi que no depende del motor.
--
-- Por nodo, una ventana de 1 s a la vez:
--   motosierra: >= 5 ventanas seguidas con confianza >= 0.6 (persistencia)
--   vehiculo:   >= 3 ventanas seguidas con confianza >= 0.6
--   disparo:    1 ventana con confianza >= 0.8 (impulso fuerte)
-- Despues de alertar, la misma clase queda en silencio COOLDOWN_S en ese nodo.

local M = {}

M.RULES = {
  motosierra = { windows = 5, min_conf = 0.6 },
  vehiculo = { windows = 3, min_conf = 0.6 },
  disparo = { windows = 1, min_conf = 0.8 },
}
M.COOLDOWN_S = 30

-- Confirmacion entre dos nodos: misma clase, otro nodo a <= CONFIRM_M metros,
-- con <= CONFIRM_WINDOW_S segundos de diferencia.
M.CONFIRM_M = 300
M.CONFIRM_WINDOW_S = 10

function M.new_node_state()
  return { streak = {}, last_alert = {} }
end

-- Procesa una ventana. Devuelve la clase si hay que alertar, o nil.
function M.step(state, label, conf, t)
  for cls, rule in pairs(M.RULES) do
    if cls == label and conf >= rule.min_conf then
      state.streak[cls] = (state.streak[cls] or 0) + 1
    else
      state.streak[cls] = 0
    end
  end

  local rule = M.RULES[label]
  if not rule then return nil end
  if (state.streak[label] or 0) < rule.windows then return nil end

  local last = state.last_alert[label]
  if last and t - last < M.COOLDOWN_S then return nil end

  state.last_alert[label] = t
  state.streak[label] = 0
  return label
end

-- alerts: lista de { node_id, x_m, y_m, class, t, confirmed }.
-- Marca como confirmada la alerta nueva (y su pareja) si otro nodo cercano
-- alerto la misma clase hace poco. Devuelve true si quedo confirmada.
function M.confirm(alerts, new)
  for _, a in ipairs(alerts) do
    if a ~= new and a.node_id ~= new.node_id and a.class == new.class
        and math.abs(new.t - a.t) <= M.CONFIRM_WINDOW_S then
      local dx, dy = a.x_m - new.x_m, a.y_m - new.y_m
      if math.sqrt(dx * dx + dy * dy) <= M.CONFIRM_M then
        a.confirmed = true
        new.confirmed = true
      end
    end
  end
  return new.confirmed == true
end

return M

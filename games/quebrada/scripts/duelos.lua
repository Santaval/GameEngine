-- Duelos con leyendas (enfermera del Ebais, sombra de la escuela, Tulevieja, hombre de camisa blanca): decide cuando
-- empieza cada pelea y cierra la mision al vencer. La pelea en si es duelo.lua (mecanicas del simio).
--   * Misiones libres (free): nacen aceptadas la primera vez que se carga el pueblo; salen en el mapa en verde.
--   * camisa_blanca no es libre: solo hay duelo si Tio Enrique ya la desbloqueo (mision aceptada).
--   * El duelo empieza al quedarse `dwell` segundos dentro de su zona; si el jugador huye de la pelea, se rearma
--     al salir y volver a entrar. Nunca durante la noche del chequelo ni de la vuelta a casa (volver_casa).
-- tick(dt) lo llama zona1_scene.lua. Docs: games/quebrada/docs/duelos.md
local ws = require("world_state")
local missions = require("missions")
local tod = require("time_of_day")
local fade = require("fade")
local dialogue = require("dialogue")
local data = require("duelos_data")
local duelo = require("duelo")

local M = {}

local inited = false
local dwell = {}       -- id -> segundos dentro de la zona
local armed = {}       -- id -> false tras huir/perder hasta salir de la zona
local warned = {}

function M.is_done(id) return ws.has("duelo." .. id .. ".vencido") end

function M.count()
  local n = 0
  for _, d in ipairs(data.DEFS) do if M.is_done(d.id) then n = n + 1 end end
  return n
end

-- Puede haber duelo `d` ahora (mision, noche de otra mision, otra pelea)
function M.available(d)
  if M.is_done(d.id) then return false end
  if d.free then
    local s = missions.state(d.mission)
    if s == "done" or s == "failed" then return false end
  elseif missions.state(d.mission) ~= "accepted" then
    return false
  end
  if missions.state("chequelo") == "night_active" or missions.state("volver_casa") == "accepted" then return false end
  if ws.has("mona.battle") and not duelo.is_fighting() then return false end -- pelea del simio
  return true
end

-- Se ve en el mapa: libres sin vencer, y camisa_blanca con la mision aceptada
function M.on_map(d) return M.available(d) end

local function won(id)
  local d = data.def(id)
  if d then missions.jump(d.mission, "done", "vencido") end
  if M.count() >= #data.DEFS then
    pcall(function() require("mandados").logro("cazaleyendas") end)
    local say = require("interaction").say
    if say then say("Ya no te asusta ninguna leyenda del pueblo.") end
  end
  pcall(function() require("libreta").notify() end)
  pcall(function() require("save").autosave() end)
end

local function clear()
  local ok, story = pcall(require, "story")
  local story_open = ok and story.is_open() or false
  return not (dialogue.is_open() or story_open or tod.is_busy() or fade.is_active() or ws.has("libreta.open"))
end

function M.tick(dt)
  if not inited then
    inited = true
    duelo.on_won(won)
    for _, d in ipairs(data.DEFS) do
      if d.free and missions.state(d.mission) == "none" then
        missions.offer(d.mission)
        missions.accept(d.mission)
      end
    end
  end
  duelo.tick(dt)
  if not player_entity or duelo.is_fighting() then return end
  if not clear() then return end
  local ex, ey = get_position(player_entity)
  local fx, fy = ex + 12, ey + 32
  for _, d in ipairs(data.DEFS) do
    local inside = M.available(d) and data.in_trigger(d, fx, fy)
    if not inside then
      dwell[d.id], warned[d.id] = 0, false
      armed[d.id] = true
    elseif armed[d.id] ~= false then
      local t = (dwell[d.id] or 0) + dt
      dwell[d.id] = t
      if d.trigger.warn and not warned[d.id] and t > 0.2 then
        warned[d.id] = true
        duelo.say(d.trigger.warn, 3)
        if d.id == "tulevieja" then duelo.sfx("tulevieja_llanto", 0.8) end
      end
      if t >= d.trigger.dwell then
        dwell[d.id], warned[d.id], armed[d.id] = 0, false, false
        duelo.start(d.id, false, fx, fy)
        return
      end
    end
  end
  -- Tras huir (reset) se rearma al salir de la zona: duelo.reset deja la pelea apagada, `armed` sigue en false
end

return M

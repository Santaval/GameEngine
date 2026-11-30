-- Inicio de la partida y noche del chequelo (issue #82, rehecho): el jugador nace en la casa de mama, de dia.
--   1. mama lo saluda y le pide las papas al abastecedor (on_start de la casa): el mandado `papas` es lo primero.
--   2. el chequelo es OPCIONAL: Abuela Ana (maps/house_ana.tmx, dialogues.lua abuela_ana) cuenta la historia y,
--      si el jugador quiere ir esta noche, after_ana (dialogue.on_end.abuela_ana) le da el foco, acepta la mision
--      y funde a la iglesia, donde la llegada a walk_start empieza la noche.
--   3. al rendirse (give_up) o terminar la noche, mama lo recibe en casa y amanece.
-- Pegamento entre dialogos, historia, guardado y fundido; la logica de la mision esta en mission_defs.lua.
-- Los requires de los dialogos van dentro de las funciones (dialogues.lua pide este modulo).
-- Docs: games/quebrada/docs/missions.md
local ws = require("world_state")
local missions = require("missions")
local save = require("save")
local libreta = require("libreta")
local dialogue = require("dialogue")
local fade = require("fade")
local tod = require("time_of_day")

local M = {}

local ana_go = false -- el jugador dijo "si, voy esta noche" a Abuela Ana
local stage = nil        -- nil | "morning" | "dawn_simio" | "dawn_chequelo"
local clock = 0

-- La historia entra en la libreta aunque el jugador nunca la haya escuchado
function M.record_story()
  if not ws.has("story.chequelo.started") then
    ws.set("story.chequelo.started", true)
    libreta.notify() -- historia nueva en la libreta (issue #80)
  end
end

-- Mision aceptada (desde ofrecida, sin ofrecer o fallida), guardado y fundido a la puerta de la iglesia
local function go_to_church()
  local st = missions.state("chequelo")
  if st == "none" then missions.offer("chequelo"); st = "offered" end
  if st == "offered" then
    missions.accept("chequelo")
  elseif st == "failed" then
    ws.set("chequelo.ending", nil)
    missions.jump("chequelo", "accepted") -- reintento tras rendirse: fail solo sale de accepted/night_active
    ws.set("chequelo.accepted", true)
  end
  ws.set("mama.avisada", true)
  ws.set("chequelo.contada", true)
  M.record_story()
  if player_walker then player_walker.input = function() return 0, 0, false end end
  fade.start_out(function()
    ws.set_ctx({ arrival = { map = "maps/zona1.tmx", spawn = "default" } })
    save.autosave({ map = "maps/zona1.tmx", scene = "scenes/main.lua" })
    load_scene("scenes/main.lua")
  end)
end

-- Se puede empezar el chequelo: de dia, sin mision en curso ni mandados nocturnos, sin fundido
function M.can_start()
  if tod.get() ~= "day" then return false end
  local s = missions.state("chequelo")
  if s ~= "none" and s ~= "offered" and s ~= "failed" then return false end
  if missions.state("pagar_maria") == "accepted" or missions.state("volver_casa") == "accepted" then return false end
  if ws.has("regreso.pendiente") or ws.has("volver.pendiente") then return false end
  if fade.is_active() then return false end
  return true
end

-- Eleccion "Si, voy" del dialogo abuela_ana: se actua al terminar la conversacion (after_ana)
function M.ana_wants() ana_go = true end

-- Fin de la conversacion con Abuela Ana (dialogue.on_end.abuela_ana)
function M.after_ana()
  if not ana_go then return end
  ana_go = false
  if not M.can_start() then return end
  local tools = require("tools")
  if not tools.has("foco") then tools.give("foco") end
  M.record_story()
  go_to_church()
end

-- Rendirse tras ser encontrado: mision fallida y a casa, donde mama lo recibe
function M.give_up()
  ws.set("regreso.pendiente", true)
  missions.fail("chequelo")
  M.go_home()
end

-- Mama pide las papas: ofrecida y aceptada, con guardado
function M.offer_papas()
  missions.offer("papas")
  missions.accept("papas")
  save.autosave()
end

-- Regreso de la noche: fundido a la casa de mama, donde ella lo recibe (on_start -> regreso)
function M.go_home()
  if player_walker then player_walker.input = function() return 0, 0, false end end
  fade.start_out(function()
    ws.set_ctx({
      arrival = { map = "maps/house_mama.tmx", spawn = "inside_door", facing = "up" },
      return_map = "maps/zona1.tmx", return_spawn = "exit_mama", return_facing = "down",
    })
    save.autosave({ map = "maps/house_mama.tmx", scene = "scenes/house_demo.lua" })
    load_scene("scenes/house_demo.lua")
  end)
end

-- Tras la charla de la noche: fundido, "a la manana siguiente" (dia nuevo) y mama pide las papas
-- clear_flag: el flag de "pendiente" que se limpia; next_stage: "morning" (papas) | "dawn_simio" (cierra volver_casa)
local function morning(clear_flag, next_stage)
  fade.start_out(function()
    ws.set(clear_flag or "regreso.pendiente", nil)
    tod.set("day", { title = "A la mañana siguiente..." })
    stage = next_stage or "morning"
    fade.start_in()
  end)
end

-- on_start de la casa: recibimientos tras la noche o el simio; al empezar la partida, mama pide las papas
function M.on_start()
  -- Llego a casa tras vencer al simio (walkback.lua): mama lo recibe y amanece (otro flag: no reusar regreso.pendiente)
  if ws.has("volver.pendiente") then
    local function dawn() morning("volver.pendiente", "dawn_simio") end
    if not dialogue.start(dialogue.scripts.mama_simio, { on_end = dawn }) then dawn() end
    return
  end
  if ws.has("regreso.pendiente") then
    local function next_day()
      morning("regreso.pendiente", missions.state("papas") == "none" and "morning" or "dawn_chequelo")
    end
    if not dialogue.start(dialogue.scripts.mama_regreso, { on_end = next_day }) then next_day() end
    return
  end
  if tod.get() ~= "day" then return end
  if missions.state("papas") ~= "none" then return end
  local c = missions.state("chequelo")
  if c == "accepted" or c == "night_active" then return end
  if not dialogue.start(dialogue.scripts.mama_papas, { on_end = M.offer_papas }) then M.offer_papas() end
end

-- La puerta de salida ya no se detiene (el chequelo es opcional); se conserva para el cableado de house_scene
function M.on_door() return false end

-- Flags de la caminata de la noche (los mismos que limpia chequelo_triggers.walk_start)
local WALK_FLAGS = {
  "chequelo.on_road", "chequelo.off_road", "chequelo.light_appears", "chequelo.detour",
  "chequelo.detour_cafetal", "chequelo.detour_door", "chequelo.arrived", "chequelo.silbidos",
}

-- Reintentar la noche: fundido, mision de nuevo en `accepted`, de dia, y aparece en la puerta de la
-- iglesia; entrar en walk_start vuelve a empezar la noche
function M.restart_night()
  if player_walker then player_walker.input = function() return 0, 0, false end end
  fade.start_out(function()
    for _, f in ipairs(WALK_FLAGS) do ws.set(f, nil) end
    ws.set("chequelo.ending", nil)
    missions.jump("chequelo", "accepted")
    tod.set("day", { instant = true, advance_day = false })
    ws.set_ctx({ arrival = { map = "maps/zona1.tmx", spawn = "default" } })
    save.autosave({ map = "maps/zona1.tmx", scene = "scenes/main.lua" })
    load_scene("scenes/main.lua")
  end)
end

-- El chequelo te encontro (3 silbidos): reintentar desde la iglesia o rendirse (mision fallida)
function M.on_caught()
  local opts = { on_end = nil }
  if not dialogue.start(dialogue.scripts.chequelo_fallo, opts) then M.restart_night() end
end

-- Cada frame (cfg.on_tick): cierres de la manana siguiente
function M.tick(dt)
  clock = clock + dt
  if stage == "dawn_simio" or stage == "dawn_chequelo" then
    if not tod.is_busy() and not fade.is_active() and not dialogue.is_open() then
      local which = stage
      stage = nil
      ws.set(which == "dawn_simio" and "volver.cerrado" or "chequelo.cerrado", true)
      save.autosave()
    end
    return
  end
  if stage == "morning" then
    if not tod.is_busy() and not fade.is_active() and not dialogue.is_open() then
      stage = nil
      if not dialogue.start(dialogue.scripts.mama_papas, { on_end = M.offer_papas }) then M.offer_papas() end
    end
  end
end

-- Abuela Ana: al terminar la conversacion, si dijo que va esta noche, empieza el chequelo
dialogue.on_end.abuela_ana = M.after_ana

return M

-- Reinicio completo de la partida desde el juego (F12, con confirmacion). Tambien es la "partida nueva" de
-- new_game.lua (tecla 8 al arrancar). Borra TODO el progreso (flags, misiones, hallazgos, duelos, hora, foco,
-- herramientas, libreta) y la deja guardada ya: empieza en la casa de mama, como una partida nueva.
-- Estado del dialogo de confirmacion: global `reset_state` (interaction.is_blocked lo lee; no se guarda).
local ws = require("world_state")
local save = require("save")

reset_state = reset_state or { open = false }

local M = {}

-- Borra el estado y carga la casa de mama (partida nueva)
function M.perform()
  reset_state.open = false
  ws.restore({})
  ws.set_ctx({})
  time_state = time_state or { phase = "day" }
  time_state.phase, time_state.card = "day", nil
  foco_state = nil            -- foco.lua lo recrea con la bateria llena
  tools_state = { selected = nil }
  story_state = { sess = nil }
  libreta_state = { open = false, tab = 1, sel = { 0, 0, 0, 0 } }
  pcall(function() require("ambience").set_time("day") end)
  ws.set("game.started", true)
  ws.set("tutorial.on", true) -- partida nueva: mini tutorial (tutorial.lua)
  pcall(function() require("tutorial").reset_session() end)
  tutorial_state = { help = false }
  ws.set_ctx({
    arrival = { map = "maps/house_mama.tmx", spawn = "inside_door", facing = "up" },
    return_map = "maps/zona1.tmx", return_spawn = "exit_mama", return_facing = "down",
  })
  save.autosave({ map = "maps/house_mama.tmx", scene = "scenes/house_demo.lua" })
  load_scene("scenes/house_demo.lua")
end

-- ---- dialogo de confirmacion ----
local was_confirm = false

function M.is_open() return reset_state.open end
function M.open()
  reset_state.open = true
  was_confirm = true -- la E / Enter que ya estaba pulsada no confirma
end
function M.close() reset_state.open = false end

-- Cada frame con el dialogo abierto. Devuelve "confirm" | "cancel" | nil
function M.update()
  if not reset_state.open then return nil end
  local down = is_action_activated("interact") or is_action_activated("interact_alt")
  local pressed = down and not was_confirm
  was_confirm = down
  if pressed then return "confirm" end
  if is_action_activated("reset_cancel") then return "cancel" end
  return nil
end

function M.draw()
  if not reset_state.open then return end
  local sw, sh = get_screen_size()
  draw_rect(0, 0, sw, sh, 0, 0, 0, 170, true)
  local lh = get_line_height("default") + 4
  local w, h = 380, lh * 3 + 24
  local x, y = math.floor((sw - w) / 2), math.floor((sh - h) / 2)
  draw_rect(x, y, w, h, 20, 12, 12, 245, true)
  draw_rect(x, y, w, h, 230, 70, 60, 255, false)
  local function centered(t, yy, r, g, b) draw_text(math.floor((sw - measure_text(t, "default")) / 2), yy, t, "default", r, g, b, 255) end
  centered("¿Reiniciar TODA la partida?", y + 9, 255, 120, 100)
  centered("Se borra todo el progreso.", y + 9 + lh, 230, 220, 200)
  centered("E / Enter: reiniciar     Esc / F12: cancelar", y + 9 + lh * 2, 255, 220, 120)
end

return M

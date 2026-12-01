-- Controlador de la escena de grabacion (scenes/record.lua): arranca la leyenda pedida con
-- `--record <id>` y la deja correr con el reloj de frames del motor hasta el final del audio.
local story = require("story")

local started = false

-- Ruta (relativa a la raiz del repo) del mp3 de la leyenda, tal como lo declara la escena
local function audio_path(lg)
  for _, snd in ipairs(scene.sounds or {}) do
    if snd.assetId == lg.sound then return "games/quebrada/" .. snd.filePath end
  end
  return ""
end

update = function()
  if not started then
    started = true
    local id = record_legend()
    local lg = story.legends[id]
    if not lg then
      print("[record] leyenda desconocida: " .. tostring(id))
      quit_game()
      return
    end
    if not lg.animation then
      print("[record] la leyenda " .. id .. " no tiene cinematica animada")
      quit_game()
      return
    end
    if not story.play(id, { replay = true }) then
      print("[record] no se pudo iniciar la leyenda " .. id)
      quit_game()
      return
    end
    story_state.sess.rec_audio = audio_path(lg)
  end
  story.update(1 / 30)
end

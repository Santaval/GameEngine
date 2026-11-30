-- Album de leyendas de la libreta (pestana "Leyendas"): una pegatina por leyenda del pueblo, en el orden del arte
-- (sprites/leyendas.png, tools/tilegen/leyendas.mjs). Cada una tiene dos niveles:
--   conocida   se oyo su historia o se vio a la figura (silueta -> retrato)
--   enfrentada se le hizo frente (duelo / noche del chequelo): sello "¡Vencida!"
-- Docs: games/quebrada/docs/libreta.md
local ws = require("world_state")

local M = {}

local function any(...)
  for _, f in ipairs({ ... }) do if ws.has(f) then return true end end
  return false
end

-- fight = false: no hay pelea (el sello no aplica). `seen` / `beaten` leen flags de world_state.
M.DEFS = {
  { id = "chequelo", title = "El chequelo", where = "Se va la luz en la quebrada",
    summary = "Cuando se va la luz, un alma en pena anda por el monte silbando, con una lucecita, buscando a quien la siga.",
    lore = "Abuela Ana me lo contó con los ojos bien abiertos: si oyes el silbido, te quedas quieto como una piedra y apagas el foco. Esa noche entendí por qué en el pueblo nadie silba después de las ocho.",
    hint = "Una historia que se cuenta con la luz apagada. Alguien muy mayor la sabe.",
    seen = function() return any("story.chequelo.heard", "story.chequelo.started", "mission.chequelo.accepted", "mission.chequelo.night_active", "mission.chequelo.done", "mission.chequelo.failed") end,
    beaten = function() return ws.has("mission.chequelo.done") end, fight = true },
  { id = "mono", title = "El simio de los Caliles", where = "La entrada de los Caliles, de noche",
    summary = "Una figura alta que camina en cuatro patas y de pie, en la entrada de los Caliles, una noche de Semana Santa.",
    lore = "Papá lo cuenta como algo de 2012 y nunca lo termina igual. Yo lo vi. Camina como si el suelo le debiera algo, y me persiguió hasta que el machete habló por mí.",
    hint = "Una historia de papá, sobre una noche en los Caliles.",
    seen = function() return any("story.mono.heard", "story.mono.started", "volver.simio_visto", "volver.simio_vencido") end,
    beaten = function() return ws.has("volver.simio_vencido") end, fight = true },
  { id = "camisa_blanca", title = "El hombre de camisa blanca", where = "Finca San Luis, al otro lado de la quebrada",
    summary = "Un hombre de camisa y sombrero le puso el gamarrón a la yegua en la finca San Luis, y nadie supo por dónde llegó.",
    lore = "Tío Enrique todavía no entiende cómo apareció. Yo crucé el puentecito detrás de la casa de Abuela Paula y fui a buscarlo. Hay preguntas que es mejor dejar en el potrero.",
    hint = "Tío Enrique tiene algo que contar de la finca San Luis.",
    seen = function() return any("story.camisa_blanca.heard", "story.camisa_blanca.started", "leyenda.camisa.visto", "duelo.camisa.vencido") end,
    beaten = function() return ws.has("duelo.camisa.vencido") end, fight = true },
  { id = "enfermera", title = "La enfermera del Ebais", where = "El Ebais, al sur del parque",
    summary = "Una enfermera de blanco que atiende de noche a quien nadie ve, y baja la rampa sin hacer ruido.",
    lore = "Bajó la rampa con su cofia y la cruz roja en el pecho. No me ofreció pastillas. Desde entonces, la sala de espera me parece mucho más larga.",
    hint = "Alguien atiende en el Ebais cuando ya no hay nadie.",
    seen = function() return any("leyenda.enfermera.visto", "duelo.enfermera.vencido") end,
    beaten = function() return ws.has("duelo.enfermera.vencido") end, fight = true },
  { id = "sombra", title = "La sombra de la escuela", where = "El patio de la escuela",
    summary = "Un alumno que se quedó después del último timbre: se despega de la pared del corredor cuando el patio queda vacío.",
    lore = "Me prometí no volver solo a la escuela, y ya lo estoy rompiendo. Los ojos rojos no parpadean. Lo que más me asustó fue que no hacía ruido al caminar.",
    hint = "El patio de la escuela esconde algo cuando todos se van.",
    seen = function() return any("leyenda.sombra.visto", "duelo.sombra.vencido") end,
    beaten = function() return ws.has("duelo.sombra.vencido") end, fight = true },
  { id = "tulevieja", title = "La Tulevieja", where = "Dentro del monte de hule y níspero",
    summary = "Se descuelga de las ramas llorando como un bebé para llevarse al que se mete solo al monte.",
    lore = "Mamá siempre dice «no se me meta al monte». Ahora sé que no era un regaño sino un consejo. Todavía oigo el llanto cuando cierro los ojos.",
    hint = "Llora entre los árboles, lejos del camino.",
    seen = function() return any("leyenda.tulevieja.visto", "duelo.tulevieja.vencido") end,
    beaten = function() return ws.has("duelo.tulevieja.vencido") end, fight = true },
  { id = "llorona", title = "La Llorona", where = "La orilla de la quebrada",
    summary = "Una mujer de blanco que llora junto al agua buscando a sus hijos, y se lleva a quien se le queda mirando.",
    lore = "Escuché «¡ay, mis hijos!» y me quedé quieto, y eso fue lo peor que pude hacer. Tenía el pelo hasta los pies y no dejaba huellas en la orilla. Ahora cruzo el río por el puente y sin voltear.",
    hint = "Un llanto sale del agua, detrás de la casa de Abuela Ana.",
    seen = function() return any("leyenda.llorona.visto", "duelo.llorona.vencido") end,
    beaten = function() return ws.has("duelo.llorona.vencido") end, fight = true },
  { id = "come_monos", title = "Los come-monos", where = "Quebrada Grande",
    summary = "Por qué a la gente de Quebrada Grande nos dicen «come-monos».",
    lore = "Lito me lo contó entre risas y no sé cuánto es cierto. Pero cuando alguien de otro pueblo nos lo grita, yo respondo con orgullo. Tenemos nuestras razones y nuestras historias.",
    hint = "Lito sabe por qué nos dicen así.",
    seen = function() return any("story.come_monos.heard", "story.come_monos.started", "mission.lito.done") end,
    beaten = function() return false end, fight = false },
}

M.TOTAL = #M.DEFS

function M.count()
  local n = 0
  for _, d in ipairs(M.DEFS) do if d.seen() then n = n + 1 end end
  return n
end

-- Marca la leyenda como vista (los duelos la llaman al empezar). Idempotente
function M.mark_seen(id)
  if ws.has("leyenda." .. id .. ".visto") then return end
  ws.set("leyenda." .. id .. ".visto", true)
  pcall(function() require("libreta").notify() end)
end

-- Defs con su estado para la libreta (ver libreta_logic.leyenda_cells)
function M.defs_for_libreta()
  local out = {}
  for i, d in ipairs(M.DEFS) do
    out[i] = { id = d.id, title = d.title, where = d.where, summary = d.summary, lore = d.lore, hint = d.hint, frame = i - 1,
      seen = d.seen(), beaten = d.beaten(), fight = d.fight }
  end
  return out
end

return M

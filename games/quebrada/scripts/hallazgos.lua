-- Hallazgos (huevos de pascua): objetos escondidos por zona1 que se recogen con E y quedan en la
-- pestana "Hallazgos" de la libreta. Posiciones en hallazgos_data.lua (generado por
-- tools/tilegen/hallazgos.mjs), arte en sprites/hallazgos.png (tira de 16x16). Docs: docs/hallazgos.md
local ws = require("world_state")
local data = require("hallazgos_data")

local M = {}

-- Orden = orden de la tira de arte. `found`: linea al recogerlo; `desc`: texto de la libreta;
-- `hint`: pista vaga mientras no se ha encontrado.
M.DEFS = {
  { id = "bota", title = "Una bota de hule",
    found = "Una bota de hule amarilla, llena de barro seco. La otra debe estar por ahí.",
    desc = "Una bota de hule, de las que se usan para el invierno. Alguien se la quitó en el barro y nunca volvió por ella.",
    hint = "Algo que se perdió en el barro, cerca del río." },
  { id = "mono", title = "Un mono de peluche",
    found = "Un mono de peluche. Nadie lo reclama... ya no le dicen come mono a nadie por esto.",
    desc = "Un mono de peluche con una oreja medio descosida. Aquí en la quebrada, un mono así vale más que cualquier cuento.",
    hint = "Alguien lo botó en el monte, lejos del pueblo." },
  { id = "moneda", title = "Moneda de 5 colones",
    found = "Una moneda de 5 colones, de las doradas de antes. Ya casi no se ven.",
    desc = "Una moneda de 5 colones de las viejas, de las que alcanzaban para un confite y todavía sobraba.",
    hint = "Brilla en la tierra, hacia el sur." },
  { id = "carta", title = "Una carta sin sobre",
    found = "Una carta doblada, con un sello de cera. La letra se borró casi toda.",
    desc = "Una carta doblada y sellada con cera roja. Se borró casi todo, solo se lee: «...y no le diga a nadie dónde la dejé».",
    hint = "Papel entre el zacate, por donde pasa la gente." },
  { id = "pelota", title = "Pelota desinflada",
    found = "Una pelota de fútbol, floja y raspada. Hubo buenos picaditos con esta.",
    desc = "Una pelota de fútbol, más floja que un domingo. Se nota que alguien la quiso mucho en la cancha.",
    hint = "Los patios de la escuela guardan cosas." },
  { id = "radio", title = "Radio de pilas",
    found = "Un radio de pilas, sin pilas. Todavía dice «Radio Guanacaste» en la perilla.",
    desc = "Un radio de pilas, sin pilas. En la perilla dice «Radio Guanacaste». Las noches de apagón eran suyas.",
    hint = "Se oye... bueno, no se oye. Hacia el este." },
  { id = "sombrero", title = "Sombrero de paja",
    found = "Un sombrero de paja. Tiene la forma de una cabeza que trabajó mucho.",
    desc = "Un sombrero de paja con cinta roja. Tiene la forma de una cabeza que trabajó mucho al sol.",
    hint = "El viento se lo llevó a alguien, hacia el monte alto." },
  { id = "olla", title = "Olla de hierro",
    found = "Una olla de hierro vieja. Con esto se hacía un gallo pinto para veinte personas.",
    desc = "Una olla de hierro negra y abollada. Con esa se hacía el gallo pinto para veinte personas, sin ningún apuro.",
    hint = "Alguien dejó la cocina entre los árboles." },
  { id = "farol", title = "Farol de kerosén",
    found = "Un farol de kerosén. Todavía tiene un poquito de luz guardada.",
    desc = "Un farol de kerosén. Todavía huele a noche de apagón. Dicen que con esto se espantaban los chequelos... o se los atraía.",
    hint = "Una luz que quedó prendida al final del camino." },
  { id = "huevo", title = "Un huevo escondido",
    found = "Un huevo de gallina, tibio todavía. ¡Alguna gallina anda libre!",
    desc = "Un huevo de gallina en un nido de paja. Alguna gallina anda suelta y tiene sus secretos.",
    hint = "Una gallina tiene su secreto en el suroeste." },
  { id = "foto", title = "Foto de la quebrada",
    found = "Una foto enmarcada: el pueblo hace muchos años. Se reconoce la iglesia.",
    desc = "Una foto enmarcada del pueblo hace muchos años. Se reconoce la iglesia, y el cielo se ve más grande.",
    hint = "Un recuerdo olvidado en el campo del sur." },
  { id = "guitarra", title = "Guitarra sin cuerdas",
    found = "Una guitarra sin cuerdas. Dicen que se toca sola cuando se va la luz... pero no hoy.",
    desc = "Una guitarra a la que le faltan todas las cuerdas. Dicen que se toca sola cuando se va la luz, pero eso es solo un cuento.",
    hint = "Una canción que se quedó sin cuerdas, lejos al sureste." },
  { id = "cometa", title = "Cometa enredada",
    found = "Una cometa roja y amarilla. Se le cortó el hilo y quedó aquí esperando.",
    desc = "Una cometa roja y amarilla con la cola enredada. Se le cortó el hilo y se quedó esperando que alguien la levante otra vez.",
    hint = "Cayó del cielo en el potrero del norte." },
  { id = "piedra", title = "Piedra pintada",
    found = "Una piedra pintada con un corazón rosado. Alguien quiso dejar un mensaje.",
    desc = "Una piedra pintada con un corazón rosado y tres puntitos amarillos. Alguien quiso dejar un mensaje para quien la encontrara.",
    hint = "Un mensaje de cariño, por el rincón del suroeste." },
  -- Guanacaste
  { id = "espuelas", title = "Espuelas de sabanero",
    found = "Unas espuelas de sabanero, con las rodajitas todavía dando vuelta. Alguien se bajó del caballo con prisa.",
    desc = "Un par de espuelas de sabanero con correa de cuero. Todavía suenan. En Guanacaste, el que no las usa no se llama sabanero.",
    hint = "Algo de sabanero se cayó cerca de la calle, hacia el este." },
  { id = "marimba", title = "Marimba pequeña",
    found = "Una marimba chiquita, de teclas de madera. Todavía suena si le pega con un dedo.",
    desc = "Una marimba de mesa, de teclas de madera. No hay fiesta guanacasteca sin marimba y bailes de punto guanacasteco hasta la madrugada.",
    hint = "Alguien dejó la música al sur de la iglesia." },
  { id = "jicaro", title = "Jícaro",
    found = "Un jícaro, de los que se usan de taza. Seguro que alguien tomó pozol en él.",
    desc = "Un jícaro, la taza de siempre del campo. Servía para el pozol, el tiste y el agua fresca de la quebrada.",
    hint = "Se usa de taza. Búscalo hacia el norte, lejos del pueblo." },
  { id = "comal", title = "Comal con tortillas",
    found = "Un comal con tortillas de maíz todavía tibias. Mejor no preguntar de quién son.",
    desc = "Un comal de hierro con tortillas de maíz recién hechas. Con una tortilla asada y un poco de natilla, la mañana ya empezó bien.",
    hint = "Huele a maíz asado al fondo del este." },
  { id = "lazo", title = "Lazo de sabanero",
    found = "Un lazo enrollado de sabanero. Con eso se agarraba un toro... o se amarraba un caballo.",
    desc = "Un lazo de cuero y cabuya bien enrollado. En las sabanas guanacastecas, el lazo es la mano más larga que tiene un sabanero.",
    hint = "Tirado en el potrero, hacia el norte." },
  { id = "oreja", title = "Vaina de guanacaste",
    found = "Una vaina de guanacaste, de las que parecen una oreja. Qué árbol más grande es ese.",
    desc = "La vaina del árbol de guanacaste, tan enroscada que parece una oreja. De ese árbol viene el nombre de toda la provincia.",
    hint = "Cae de un árbol enorme, al norte." },
  { id = "machete", title = "Machete",
    found = "Un machete con el filo gastado de tanta limpia. Todavía huele a monte.",
    desc = "Un machete con el filo gastado de tanto limpiar potrero. En el campo, sin machete no se sale de la casa.",
    hint = "Alguien se olvidó la herramienta del monte, al norte." },
  { id = "cacho", title = "Cacho de toro",
    found = "Un cacho de toro, hueco, de los que se usan de cuerno. Se oye ese bramido hasta la quebrada.",
    desc = "Un cacho de toro, hueco, que los sabaneros soplan para llamar al ganado de lejos. Se oye hasta la quebrada.",
    hint = "Algo de ganado quedó al suroeste." },
  { id = "metate", title = "Metate",
    found = "Un metate con su piedra de moler. Mi abuela decía que el maíz molido a mano sabe mejor.",
    desc = "Un metate de piedra con su mano de moler. Servía para el maíz de la tortilla y el chocolate. Dicen que lo molido a mano sabe mejor.",
    hint = "Pesa mucho. Está al sur, entre las piedras." },
  { id = "guaria", title = "Guaria morada",
    found = "Una guaria morada, la flor de todos. En Guanacaste crece donde le da la gana.",
    desc = "La guaria morada, la flor nacional. En Guanacaste crece en las ramas de los árboles y en los patios, sin que nadie la siembre.",
    hint = "Una flor morada, entre los árboles del noreste." },
}

-- Lore: nota de diario (voz del jugador) que aparece al descubrir cada objeto, en la hoja del hallazgo en la libreta.
M.LORE = {
  bota = "Mamá juraba que la había lavado y puesto a secar en el corredor. Papá dice que una bota sola no sirve de nada... yo creo que la otra la tiene el río, y que algún día me la devuelve.",
  mono = "Lito me contó que por esto nos dicen «come mono»: un día un chiquito lloró tanto por uno igual que el pueblo entero lo recordó. Nadie sabe de quién era. Lo voy a guardar por si aparece el dueño.",
  moneda = "Con una de estas Doña María me daba dos confites y un pan, y todavía me decía «no se lo gaste todo junto». La guardé en el bolsillo de la camisa, donde no se pierde.",
  carta = "Casi no se lee, pero la letra es de alguien con prisa. «...y no le diga a nadie dónde la dejé». Me pregunto qué dejó, y a quién se la dejó. Hay secretos que el zacate guarda mejor que la gente.",
  pelota = "Los domingos, después de misa, la cancha era nuestra. Esta pelota debe tener mil picaditos encima. Está floja, sí, pero todavía rebota un poquito. Igual que nosotros.",
  radio = "En los apagones, papá lo prendía con las últimas pilas y toda la cuadra se quedaba oyendo Radio Guanacaste en la oscuridad. Nadie hablaba. Creo que ahí aprendí lo que es una noche tranquila.",
  sombrero = "Abuelo Pepe dice que un sombrero así se hereda como un apellido. Este tiene la forma de una cabeza que madrugó muchas veces. Me lo probé y me quedó enorme. Todavía.",
  olla = "Abuela Paula cocinaba el gallo pinto en una igual cuando había velorio o fiesta. Decía que la olla sabe quién cocina y que por eso hay que tratarla bien. Ésta debió tratarla bien alguien.",
  farol = "Abuela Ana dice que el farol se prendía para que el alma en pena supiera que alguien la esperaba, no para espantarla. Todavía no me decido si creerle. Por las dudas, lo cuido.",
  huevo = "Papá siempre dice que la gallina que se escapa es la más lista. Éste estaba tibio, así que ella no anda lejos. No le voy a decir a mamá dónde está el nido; que haga su vida.",
  foto = "Se ve la iglesia, pero el cielo es más grande y no hay ni un poste de luz. Alguien parado a la orilla de la quebrada la tomó con cariño. Me gustaría preguntarle qué estaba mirando.",
  guitarra = "Dicen que cuando se va la luz esta guitarra se toca sola, aunque no tenga cuerdas. Yo me quedé un rato oyendo. Escuché la quebrada, un grillo y mi propio corazón. Quizá es esa la canción.",
  cometa = "Tío Enrique siempre decía que una cometa se hace con papel, caña y paciencia, y que lo más difícil es la paciencia. A ésta se le cortó el hilo. La voy a arreglar y la voy a levantar otra vez.",
  piedra = "Un corazón rosado y tres puntos amarillos. Alguien se tomó el trabajo de pintarla y dejarla donde la fueran a encontrar. Me hizo sentir que no estoy tan solo explorando esta quebrada.",
  espuelas = "Todavía suenan: chin, chin, chin. Un sabanero las perdió con prisa y yo me las imagino galopando por la sabana sin ellas. En Guanacaste, quien no las trae puestas, no se atreve a presumir.",
  marimba = "Cuando hay turno en el pueblo, la marimba es la primera en llegar y la última en irse. Yo le pegué con un dedo y sonó. Alguien por ahí extrañará bailar un punto guanacasteco.",
  jicaro = "Ya casi nadie toma agua de un jícaro, pero así sabe distinto: a tierra buena y a quebrada limpia. Mi abuela lo llenaba de pozol y decía que con eso uno aguanta cualquier chaparrón.",
  comal = "Las tortillas estaban tibias y no había nadie. Me dio hambre y miedo a la vez. Dejé una piedrita encima, para que quien vuelva sepa que alguien pasó, y que no me las comí... mucho.",
  lazo = "Un lazo bien enrollado es la mano más larga de un sabanero. Este está tan bien torcido que no puede ser de nadie del pueblo; seguramente vino de las fincas grandes, de más allá del río.",
  oreja = "Mi profe dijo que el guanacaste da nombre a toda la provincia, y que su vaina parece una oreja porque el árbol escucha todo. Yo le conté un secreto por si acaso. Ya veremos si lo cuenta.",
  machete = "Sin machete no se sale al monte. Este tiene el filo gastado de tanto limpiar potrero, lo que quiere decir que su dueño era honrado y trabajador. Lo limpié y lo dejé en su sitio.",
  cacho = "Un cacho hueco: los sabaneros lo soplan y el ganado entiende de lejos. Soplé una vez y creí oír, muy lejos, una vaca contestando. No sé si fue ella o fue el cuento que yo me inventé.",
  metate = "Abuela Paula decía que el maíz molido a mano tiene alma, y que por eso la tortilla de metate se come con respeto. Pesa como una piedra de verdad; no sé cómo llegó hasta aquí.",
  guaria = "La guaria morada, la flor de todos. Nadie la siembra; ella sola decide dónde vivir. Me la llevé en la mano un rato y después la volví a dejar, porque una flor así solo es bonita en su rama.",
}

M.TOTAL = #M.DEFS
M.TOAST_ALL = "¡Encontraste todos los hallazgos de la quebrada!"

local function def_of(id)
  for i, d in ipairs(M.DEFS) do if d.id == id then return d, i - 1 end end
  return nil, 0
end

function M.is_found(id) return ws.has("hallazgo." .. id) end

function M.count()
  local n = 0
  for _, d in ipairs(M.DEFS) do if M.is_found(d.id) then n = n + 1 end end
  return n
end

-- Defs con su estado para la libreta (ver libreta_logic.hallazgo_rows)
function M.defs_for_libreta()
  local out = {}
  for i, d in ipairs(M.DEFS) do
    out[i] = { id = d.id, title = d.title, desc = d.desc, hint = d.hint, lore = M.LORE[d.id], found_line = d.found, frame = i - 1 }
  end
  return out
end

-- ---- mundo ----
local last_map = nil
local ents, regs = {}, {}
local clock = 0

local function collect(d, p)
  if M.is_found(d.id) then return end
  ws.set("hallazgo." .. d.id, true)
  local e = ents[d.id]
  if e then destroy_entity(e); ents[d.id] = nil end
  local inter = require("interaction")
  if regs[d.id] then inter.unregister(regs[d.id]); regs[d.id] = nil end
  if d.id == "machete" then
    pcall(function()
      local ms = require("missions")
      if ms.state("machete_perdido") == "accepted" then ms.jump("machete_perdido", "done", "encontrado") end
    end)
  end
  local n = M.count()
  local text = d.found
  if n >= M.TOTAL then
    text = text .. "  " .. M.TOAST_ALL
    pcall(function() require("mandados").logro("explorador") end)
  end
  if inter.say then inter.say(text) end
  pcall(function() require("libreta").notify() end)
  -- Guardar ya: el hallazgo (flag hallazgo.<id>) y la posicion quedan en disco, no solo en memoria
  require("save").autosave()
end

local function spawn_all()
  local inter = require("interaction")
  for _, p in ipairs(data) do
    local d = def_of(p.id)
    if d and not M.is_found(p.id) then
      local e = create_entity()
      add_transform(e, p.x - 8, p.y - 14, 1, 1, 0) -- el pie del icono queda en (x, y+2)
      add_sprite(e, "hallazgos", 16, 16, p.frame * 16, 0)
      ents[p.id] = e
      regs[p.id] = inter.register({
        rect = { x = p.x - 8, y = p.y - 8, w = 16, h = 16 },
        radius = 20, label = "Recoger", name = "hallazgo_" .. p.id,
        on_interact = function() collect(d, p) end,
        enabled = function() return not M.is_found(p.id) end,
      })
    end
  end
end

-- Cada frame desde on_tick de zona1: crea los objetos una vez por escena y les da un brillo suave
function M.tick(dt, map)
  if map ~= last_map then
    last_map, ents, regs = map, {}, {}
    spawn_all()
    -- Mision libre del machete: nace aceptada la primera vez que se carga el pueblo (si aun no lo tienes)
    pcall(function()
      local ms = require("missions")
      if ms.state("machete_perdido") == "none" and not M.is_found("machete") then
        ms.offer("machete_perdido")
        ms.accept("machete_perdido")
      end
    end)
  end
  clock = clock + dt
  for i, p in ipairs(data) do
    if ents[p.id] then
      -- destello breve cada ~3 s, desfasado por objeto
      local ph = (clock * 0.33 + i * 0.37) % 1
      if ph < 0.12 then
        local k = math.floor(ph / 0.04)
        draw_rect_world(p.x + 3 - k, p.y - 14 + k, 1, 1, 255, 244, 170, 255, true)
        draw_rect_world(p.x + 2 - k, p.y - 14 + k, 1, 1, 255, 244, 170, 140, true)
      end
    end
  end
end

return M

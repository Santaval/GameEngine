-- Datos de la cinematica "El simio de los Caliles" (audio: sounds/stories/mono.mp3, 2:12).
-- Mismo formato que cut_camisa_blanca.lua. Tiempos en segundos; x,y = pies del actor en el escenario 320x240.

local function emote(tag, x, y, t0, t1)
  return {
    sheet = "cut_props",
    keys = {
      { t = 0, x = x, y = y, a = 0 },
      { t = t0 - 0.01, a = 0, ease = "linear" },
      { t = t0, a = 1, ease = "linear" },
      { t = t1, a = 1, ease = "linear" },
      { t = t1 + 0.01, a = 0, ease = "linear" },
    },
    clips = { { t0 = t0, tag = tag } },
  }
end

return {
  id = "cut_mono",
  duration = 132,

  stage = { w = 320, h = 240 },
  view = { w = 320, h = 150 },

  bg = { sheet = "cut_mono_bg", w = 320, h = 240 },
  fg = { sheet = "cut_mono_fg", w = 320, h = 240 },

  fade = {
    { t0 = 0, t1 = 1.5, from = 1, to = 0 },
    { t0 = 131, t1 = 132, from = 0, to = 1 },
  },

  -- Camara vertical: parque arriba, paneo a la bajadita (36-48 s).
  camera = {
    { t = 0, y = 0 },
    { t = 36, y = 0, ease = "linear" },
    { t = 48, y = 90, ease = "inout" },
    { t = 132, y = 90, ease = "linear" },
  },

  actors = {
    papa = {
      sheet = "cut_papa",
      keys = {
        { t = 0, x = -10, y = 70, a = 0 },
        { t = 19.49, x = -10, y = 70, a = 0, ease = "linear" },
        { t = 19.5, x = -10, y = 70, a = 1, ease = "linear" },
        { t = 25, x = 60, y = 70, a = 1, ease = "linear" },
        { t = 30, x = 80, y = 72, a = 1, ease = "linear" },
        { t = 38, x = 104, y = 76, a = 1, ease = "linear" },
        { t = 41, x = 120, y = 78, a = 1, ease = "linear" },
        { t = 47, x = 120, y = 178, a = 1, ease = "linear" },
        { t = 53, x = 120, y = 190, a = 1, ease = "linear" },
        { t = 58, x = 190, y = 190, a = 1, ease = "linear" },
        { t = 111, x = 190, y = 190, a = 1, ease = "linear" },
        { t = 115, x = 250, y = 190, a = 1, ease = "linear" },
        { t = 132, x = 250, y = 190, a = 1, ease = "linear" },
      },
      clips = {
        { t0 = 0, tag = "idle_r" },
        { t0 = 19.5, tag = "walk_r" },
        { t0 = 38, tag = "walk_r" },
        { t0 = 41, tag = "walk_down" },
        { t0 = 47, tag = "walk_r" },
        { t0 = 58, tag = "idle_r" },
        { t0 = 91.5, tag = "scared" },
        { t0 = 111, tag = "walk_r" },
        { t0 = 115.6, tag = "look_back" },
      },
    },
    -- Rafaga de viento que acompana a Papa (30-38 s)
    brisa = {
      sheet = "cut_mono_brisa",
      keys = {
        { t = 0, x = 60, y = 72, a = 0 },
        { t = 29.99, a = 0, ease = "linear" },
        { t = 30, x = 66, y = 72, a = 0, ease = "linear" },
        { t = 32, x = 76, y = 72, a = 0.9, ease = "linear" },
        { t = 35, x = 92, y = 74, a = 0.9, ease = "linear" },
        { t = 38, x = 110, y = 78, a = 0, ease = "linear" },
      },
      clips = { { t0 = 0, tag = "swirl" } },
    },
    -- Simio: aparece lejos a la derecha y cruza hacia la izquierda, desaparece.
    simio = {
      sheet = "cut_simio",
      keys = {
        { t = 0, x = 330, y = 190, a = 0 },
        { t = 57.19, a = 0, ease = "linear" },
        { t = 57.2, x = 330, y = 190, a = 0, ease = "linear" },
        { t = 59, x = 316, y = 190, a = 1, ease = "linear" },
        { t = 76.4, x = 255, y = 190, a = 1, ease = "linear" },
        { t = 82.7, x = 245, y = 190, a = 1, ease = "linear" },
        { t = 97, x = 232, y = 190, a = 1, ease = "linear" },
        { t = 105, x = 205, y = 190, a = 1, ease = "linear" },
        { t = 109, x = 175, y = 190, a = 1, ease = "linear" },
        { t = 115.6, x = 130, y = 190, a = 1, ease = "linear" },
        { t = 119, x = 60, y = 190, a = 1, ease = "linear" },
        { t = 121, x = 40, y = 190, a = 0, ease = "linear" },
        { t = 132, x = 40, y = 190, a = 0, ease = "linear" },
      },
      clips = {
        { t0 = 0, tag = "walk_up_l" },
        { t0 = 76.4, tag = "walk_quad_l" },
        { t0 = 82.7, tag = "walk_up_l" },
        { t0 = 86, tag = "walk_quad_l" },
        { t0 = 88, tag = "walk_up_l" },
        { t0 = 90, tag = "walk_quad_l" },
        { t0 = 92, tag = "walk_up_l" },
        { t0 = 115.6, tag = "walk_up_l" },
      },
    },
    emote_excl_papa = emote("excl", 190, 172, 55, 58),
    emote_excl_simio = emote("excl", 226, 172, 101.7, 104.5),
    emote_quest = emote("quest", 250, 172, 125, 130),
  },

  cards = {
    { t0 = 11, t1 = 16, text = "Semana Santa, abril de 2012" },
    { t0 = 16, t1 = 19.5, text = "11:30 p.m." },
    { t0 = 50, t1 = 55, text = "La entrada de los Caliles" },
  },

  -- Subtitulos: los 36 cues de docs/transcripciones/mono.srt, en segundos.
  subs = {
    { t0 = 0.18, t1 = 3.96, text = "En aquella época en que me sucedió lo que les voy a relatar," },
    { t0 = 7.94, t1 = 9.78, text = "corría el año 2012," },
    { t0 = 11.1, t1 = 15.1, text = "en el mes de abril, precisamente en una Semana Santa." },
    { t0 = 16.03, t1 = 18.85, text = "Alrededor de las 11:30 p.m." },
    { t0 = 20.35, t1 = 23.11, text = "llegué al centro de Quebrada Grande, en el parque." },
    { t0 = 24.04, t1 = 24.46, text = "Cuando" },
    { t0 = 25.72, t1 = 27.74, text = "emprendí el camino a mi casa," },
    { t0 = 30.56, t1 = 31.54, text = "se vino una brisa," },
    { t0 = 33.56, t1 = 34.74, text = "una brisa algo," },
    { t0 = 36.1, t1 = 38.26, text = "lo llamo yo, tenebrosa." },
    { t0 = 39.19, t1 = 41.55, text = "Cuando ya estoy alrededor de" },
    { t0 = 42.83, t1 = 45.89, text = "unos 600 m para llegar a mi casa," },
    { t0 = 46.97, t1 = 47.77, text = "hay una bajadita," },
    { t0 = 50.19, t1 = 52.43, text = "la cual le llaman la entrada de los caliles." },
    { t0 = 53.36, t1 = 54.02, text = "Al frente" },
    { t0 = 55.36, t1 = 55.94, text = "diviso" },
    { t0 = 57.24, t1 = 57.94, text = "una figura," },
    { t0 = 58.87, t1 = 60.21, text = "Yo veo una figura alta" },
    { t0 = 62.21, t1 = 64.73, text = "caminando, casi a toparse conmigo." },
    { t0 = 69.41, t1 = 73.23, text = "Pero lo más extraño es que por momento" },
    { t0 = 76.41, t1 = 80.73, text = "él no caminaba erguido, sino caminaba en cuatro patas." },
    { t0 = 82.71, t1 = 86.31, text = "Y otro momento caminaba erguido." },
    { t0 = 87.24, t1 = 89.1, text = "Cuando ya nos íbamos a acercar," },
    { t0 = 91.46, t1 = 93.26, text = "cuál fue mi sorpresa y mi susto" },
    { t0 = 94.5, t1 = 95.12, text = "al ver a" },
    { t0 = 97.7, t1 = 101.74, text = "un simio. ¡Un simio! En esa época," },
    { t0 = 102.9, t1 = 104.56, text = "porque no era un mono, era un simio." },
    { t0 = 105.49, t1 = 106.11, text = "Pasamos" },
    { t0 = 108.77, t1 = 109.81, text = "casi rozándonos." },
    { t0 = 111.73, t1 = 112.45, text = "No dije nada," },
    { t0 = 113.47, t1 = 114.71, text = "él tampoco dijo nada." },
    { t0 = 115.64, t1 = 117.48, text = "Con ese temor volví a ver hacia atrás," },
    { t0 = 119.82, t1 = 123.12, text = "cuando ya estaba algo cerca y no lo volví a ver." },
    { t0 = 124.05, t1 = 125.07, text = "Y hasta el día de hoy" },
    { t0 = 126.51, t1 = 127.37, text = "me pregunto" },
    { t0 = 130.15, t1 = 132.09, text = "qué sucedió, qué fue eso." },
  },

  sfx = {},
}

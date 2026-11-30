-- Datos de la cinematica "El hombre de camisa blanca" (audio: sounds/stories/camisa-blanca.mp3, 1:58).
-- Todos los tiempos en segundos del audio. Coordenadas en pixeles del fondo (320x240); x,y = pies del actor.
-- Formas: keys = { {t=, x=, y=, a=, ease="linear"|"in"|"out"|"inout"|"step"}, ... }  (ordenado por t; a = alpha 0..1)
--         clips = { {t0=, tag="walk_r"}, ... }  (ordenado por t0; tag existe en scripts/cutscenes/atlas_<sheet>.lua)
-- Los "saltos" (aparecer/ocultar) se hacen con dos claves separadas 0.01 s.

-- Emote flotante (cut_props) con alpha 0 salvo en [t0, t1]; sigue una posicion fija.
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
  id = "cut_camisa_blanca",
  duration = 118,

  stage = { w = 320, h = 240 },
  view = { w = 320, h = 150 },

  bg = { sheet = "cut_camisa_bg", w = 320, h = 240 },
  fg = { sheet = "cut_camisa_fg", w = 320, h = 240 },

  -- Agua animada del ojo de agua (junto a la yegua).
  agua = { sheet = "cut_agua", x = 92, y = 112, tag = "shimmer" },

  fade = {
    { t0 = 0, t1 = 1.5, from = 1, to = 0 },
    { t0 = 117, t1 = 118, from = 0, to = 1 },
  },

  -- Camara (solo vertical): y = cam_y (viewport de 150 sobre 240).
  camera = {
    { t = 0, y = 0 },
    { t = 15, y = 40, ease = "inout" },
    { t = 21.5, y = 40, ease = "linear" },
    { t = 22.5, y = 60, ease = "inout" },
    { t = 36.6, y = 60, ease = "linear" },
    { t = 38.5, y = 90, ease = "inout" },
    { t = 48.2, y = 90, ease = "linear" },
    { t = 51.5, y = 0, ease = "inout" },
    { t = 63.6, y = 0, ease = "linear" },
    { t = 67.8, y = 30, ease = "inout" },
    { t = 76.5, y = 30, ease = "linear" },
    { t = 77.5, y = 60, ease = "inout" },
    { t = 86.8, y = 60, ease = "linear" },
    { t = 92.5, y = 40, ease = "inout" },
    { t = 102, y = 40, ease = "linear" },
    { t = 108, y = 0, ease = "inout" },
    { t = 118, y = 0, ease = "linear" },
  },

  actors = {
    -- Yegua colorada (196,126): bebe, descansa, se alerta, halter, se acuesta y duerme.
    yegua = {
      sheet = "cut_yegua",
      keys = { { t = 0, x = 196, y = 126, a = 1 } },
      clips = {
        { t0 = 0, tag = "drink" },
        { t0 = 25.7, tag = "stand" },
        { t0 = 34.7, tag = "drink" },
        { t0 = 63.6, tag = "head_up" },
        { t0 = 70.2, tag = "stand_halter" },
        { t0 = 84.6, tag = "stand" },
        { t0 = 88, tag = "lie_down" },
        { t0 = 88.75, tag = "sleep" },
      },
    },
    -- Potranca (226,132)
    potranca = {
      sheet = "cut_potranca",
      keys = { { t = 0, x = 226, y = 132, a = 1 } },
      clips = {
        { t0 = 0, tag = "stand" },
        { t0 = 18, tag = "nuzzle" },
        { t0 = 25.7, tag = "stand" },
        { t0 = 40, tag = "nuzzle" },
        { t0 = 50, tag = "stand" },
        { t0 = 88.5, tag = "lie_down" },
        { t0 = 89.1, tag = "sleep" },
      },
    },
    -- Ternera (104,170): pasta; amarrada desde 84.5
    ternera = {
      sheet = "cut_ternera",
      keys = { { t = 0, x = 104, y = 170, a = 1 } },
      clips = {
        { t0 = 0, tag = "graze" },
        { t0 = 10, tag = "idle" },
        { t0 = 14, tag = "graze" },
        { t0 = 30, tag = "idle" },
        { t0 = 34, tag = "graze" },
        { t0 = 46, tag = "moo" },
        { t0 = 47, tag = "graze" },
        { t0 = 62, tag = "idle" },
        { t0 = 70, tag = "graze" },
        { t0 = 84.5, tag = "tied" },
      },
    },
    -- Poste donde se amarra la ternera
    poste = {
      sheet = "cut_props",
      keys = {
        { t = 0, x = 118, y = 172, a = 0 },
        { t = 84.49, a = 0, ease = "linear" },
        { t = 84.5, a = 1, ease = "linear" },
      },
      clips = { { t0 = 0, tag = "poste" } },
    },
    -- Hombre de camisa blanca: aparece lejos (250,72), camina a la yegua (160,118), halter, se desvanece.
    hombre = {
      sheet = "cut_hombre",
      keys = {
        { t = 0, x = 250, y = 72, a = 0 },
        { t = 53.4, a = 0, ease = "linear" },
        { t = 55, a = 1, ease = "linear" },
        { t = 63.6, x = 250, y = 72, a = 1, ease = "linear" },
        { t = 67.8, x = 160, y = 118, a = 1, ease = "inout" },
        { t = 84.6, x = 160, y = 118, a = 1, ease = "linear" },
        { t = 86.4, a = 0, ease = "linear" },
      },
      clips = {
        { t0 = 0, tag = "idle_carry_l" },
        { t0 = 63.6, tag = "walk_carry_l" },
        { t0 = 67.8, tag = "idle_carry_r" },
        { t0 = 68.1, tag = "halter" },
        { t0 = 72, tag = "idle_r" },
        { t0 = 84.6, tag = "vanish" },
      },
    },
    -- Narrador (Enrique joven)
    enrique = {
      sheet = "cut_enrique",
      keys = {
        { t = 0, x = 60, y = 176, a = 1 },
        { t = 36.6, x = 60, y = 176, a = 1, ease = "linear" },
        { t = 36.61, x = -12, y = 204, a = 1, ease = "linear" },
        { t = 38.5, x = -12, y = 204, a = 1, ease = "linear" },
        { t = 44.5, x = 92, y = 204, a = 1, ease = "linear" },
        { t = 82.5, x = 92, y = 204, a = 1, ease = "linear" },
        { t = 84.3, x = 90, y = 178, a = 1, ease = "inout" },
        { t = 88.5, x = 90, y = 178, a = 1, ease = "linear" },
        { t = 95, x = 176, y = 150, a = 1, ease = "linear" },
      },
      clips = {
        { t0 = 0, tag = "idle_r" },
        { t0 = 38.5, tag = "walk_r" },
        { t0 = 44.5, tag = "idle_r" },
        { t0 = 48.2, tag = "look_up" },
        { t0 = 53, tag = "idle_r" },
        { t0 = 75.4, tag = "surprised" },
        { t0 = 77, tag = "idle_r" },
        { t0 = 82.5, tag = "walk_up" },
        { t0 = 84.3, tag = "idle_r" },
        { t0 = 84.5, tag = "tie" },
        { t0 = 86.3, tag = "idle_r" },
        { t0 = 88.5, tag = "walk_r" },
        { t0 = 95, tag = "idle_r" },
        { t0 = 95.5, tag = "look_up" },
        { t0 = 98, tag = "idle_l" },
        { t0 = 100, tag = "idle_r" },
      },
    },
    -- Emotes
    emote_excl = emote("excl", 92, 180, 48.2, 50.7),
    emote_quest = emote("quest", 92, 180, 75.4, 82.5),
    emote_zzz = emote("zzz", 196, 98, 96, 102),
  },

  cards = {
    { t0 = 12.9, t1 = 17.0, text = "Finca San Luis - Quebrada Grande de Liberia" },
  },

  -- Subtitulos: los 21 cues de docs/transcripciones/camisa-blanca.srt, en segundos.
  subs = {
    { t0 = 0.9, t1 = 4.04, text = "Bueno, esta es una historia que les voy a narrar, que me sucedió" },
    { t0 = 5.76, t1 = 11.74, text = "hace por lo menos unos cinco o seis años, aquí en el pueblo de Quebrada Grande de Liberia," },
    { t0 = 12.88, t1 = 14.02, text = "en finca San Luis." },
    { t0 = 15.52, t1 = 17.86, text = "Estando yo en un ojo de agua," },
    { t0 = 19.72, t1 = 24.1, text = "estaba una-- andaba viendo una ternera y había una," },
    { t0 = 25.74, t1 = 34.66, text = "una yegua que era de mi papá, una yegua colorada, que estaba con la cría y ya bastante grande. Estaban en el, en el ojo de agua descansando." },
    { t0 = 36.62, t1 = 37.18, text = "Cuando" },
    { t0 = 38.5, t1 = 45.72, text = "estaba una ternera que yo tenía que sacar de ahí del, del ojo de agua, y yo venía sobre un cerco hacia el costado sur de la finca." },
    { t0 = 48.22, t1 = 52.34, text = "Cuando volví a ver de-- hacia arriba, hacia los potreros," },
    { t0 = 53.36, t1 = 55.62, text = "vi un señor con un gamarrón," },
    { t0 = 57.98, t1 = 62.12, text = "vestido de blanco, la camiseta-- camisa blanca, manga larga," },
    { t0 = 63.6, t1 = 66.72, text = "bien chaneado, con sombrero, y llevaba un gamarrón" },
    { t0 = 68.12, t1 = 69.38, text = "y se lo puso a la yegua." },
    { t0 = 70.62, t1 = 73.48, text = "Yo vi donde él, él puso el gamarrón a la yegua." },
    { t0 = 75.46, t1 = 77.82, text = "Y ahí yo me quedé asombrado porque no supe por dónde llegó," },
    { t0 = 79.34, t1 = 83.4, text = "por dónde había llegado, quién que había llegado. No, no, a mí me, me extrañó." },
    { t0 = 84.5, t1 = 86.82, text = "Entonces, dejé la ternera amarrada y me fui a ver." },
    { t0 = 88.6, t1 = 102.34, text = "Y, este, y cuál va siendo mi sorpresa, yo volví a ver en qué había llegado y no, no había nada. Llegué ahí a, al ojo de agua y la yegua estaba lo más tranquila, durmiendo junto con la, con la potranca." },
    { t0 = 103.96, t1 = 106.72, text = "O sea, son cosas que uno no se explica de dónde sale," },
    { t0 = 108.18, t1 = 112.8, text = "sale eso, ¿verdad? Porque, y la verdad que a mí me extrañó, porque, ¿quién iba a llegar a esa hora ahí?" },
    { t0 = 114.34, t1 = 117.96, text = "Y más bien vestido, con camisa blanca y manga larga." },
  },

  -- Efectos de sonido opcionales: { {t=, name=, vol=} } (ids cut_*; ninguno requerido).
  sfx = {},

  options = { gamarron_stays = false, echo_glimpse = false },
}

-- Datos de la cinematica comica "Los come-monos" (audio: sounds/stories/come-mono.mp3, 80.5 s).
-- Mismo formato que cut_mono.lua. Tiempos en segundos; x,y = pies del actor en el escenario 320x240.
-- Sin table.*, os.* ni io.* (el Lua del motor no los tiene).

local DUR = 80.5

-- Pista de actor: puntos {t, x, y, a}; lo que se omite (nil) hereda del punto anterior.
-- Si el ultimo punto no llega al final, se repite en DUR.
local function track(pts)
  local ks = {}
  local x, y, a = 0, 0, 1
  local last = nil
  for i = 1, #pts do
    local p = pts[i]
    if p[2] ~= nil then x = p[2] end
    if p[3] ~= nil then y = p[3] end
    if p[4] ~= nil then a = p[4] end
    ks[#ks + 1] = { t = p[1], x = x, y = y, a = a, ease = "linear" }
    last = p[1]
  end
  if last < DUR then
    ks[#ks + 1] = { t = DUR, x = x, y = y, a = a, ease = "linear" }
  end
  return ks
end

-- Emote/prop que aparece de t0 a t1 en (x,y), de la hoja dada.
local function pop(sheet, tag, x, y, t0, t1)
  return {
    sheet = sheet,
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

local function emote(tag, x, y, t0, t1) return pop("cut_props", tag, x, y, t0, t1) end
local function cm(tag, x, y, t0, t1) return pop("cut_cm_props", tag, x, y, t0, t1) end

-- Animal del desfile: entra por la derecha en t0 y cruza el sendero hacia la izquierda.
local function parade(sheet, tag, t0)
  return {
    sheet = sheet,
    keys = track({
      { 0, 336, 158, 0 },
      { t0 - 0.01, 336, 158, 0 },
      { t0, 336, 158, 1 },
      { t0 + 9.15, -30, 158, 1 },
      { t0 + 9.16, -30, 158, 0 },
    }),
    clips = { { t0 = 0, tag = tag } },
  }
end

return {
  id = "cut_come_monos",
  duration = DUR,

  stage = { w = 320, h = 240 },
  view = { w = 320, h = 150 },

  bg = { sheet = "cut_cm_bg", w = 320, h = 240 },
  fg = { sheet = "cut_cm_fg", w = 320, h = 240 },

  fade = {
    { t0 = 0, t1 = 1.2, from = 1, to = 0 },
    { t0 = 79.3, t1 = 80.5, from = 0, to = 1 },
  },

  -- Camara: la accion vive en y 100-190; la camara se mece suave entre 20 y 50.
  camera = {
    { t = 0, y = 40 },
    { t = 20, y = 30, ease = "inout" },
    { t = 40, y = 45, ease = "inout" },
    { t = 60, y = 28, ease = "inout" },
    { t = 80.5, y = 38, ease = "inout" },
  },

  actors = {
    -- Tres monos mirando desde los arbustos; huyen en panico a las 45.5 s.
    mono1 = {
      sheet = "cut_cm_mono",
      keys = track({
        { 0, 60, 150, 1 },
        { 45.5, 60, 150, 1 },
        { 47.0, -24, 150, 1 },
        { 47.01, -24, 150, 0 },
      }),
      clips = {
        { t0 = 0, tag = "idle" },
        { t0 = 3.4, tag = "peek" },
        { t0 = 11, tag = "idle" },
        { t0 = 17.5, tag = "peek" },
        { t0 = 20, tag = "idle" },
        { t0 = 45.5, tag = "run_l" },
      },
    },
    mono2 = {
      sheet = "cut_cm_mono",
      keys = track({
        { 0, 125, 146, 1 },
        { 45.5, 125, 146, 1 },
        { 48.8, 340, 142, 1 },
        { 48.81, 340, 142, 0 },
      }),
      clips = {
        { t0 = 0, tag = "idle" },
        { t0 = 5, tag = "peek" },
        { t0 = 12, tag = "idle" },
        { t0 = 17.6, tag = "peek" },
        { t0 = 20, tag = "idle" },
        { t0 = 45.5, tag = "run_r" },
      },
    },
    -- Este corre en el mismo lugar antes de arrancar.
    mono3 = {
      sheet = "cut_cm_mono",
      keys = track({
        { 0, 245, 150, 1 },
        { 46.8, 245, 150, 1 },
        { 48.4, 340, 146, 1 },
        { 48.41, 340, 146, 0 },
      }),
      clips = {
        { t0 = 0, tag = "idle" },
        { t0 = 8, tag = "peek" },
        { t0 = 14, tag = "idle" },
        { t0 = 17.8, tag = "peek" },
        { t0 = 20, tag = "idle" },
        { t0 = 45.5, tag = "run_r" },
      },
    },
    -- Mono del desfile: camina a la izquierda con los animales.
    mono_desfile = {
      sheet = "cut_cm_mono",
      keys = track({
        { 0, 336, 158, 0 },
        { 28.99, 336, 158, 0 },
        { 29.0, 336, 158, 1 },
        { 38.15, -30, 158, 1 },
        { 38.16, -30, 158, 0 },
      }),
      clips = { { t0 = 0, tag = "walk_l" } },
    },
    cuzuco = parade("cut_cm_fauna", "cuzuco", 30.0),
    pizote = parade("cut_cm_fauna", "pizote", 31.0),
    jabali = parade("cut_cm_fauna", "jabali", 32.2),
    venado = parade("cut_cm_fauna", "venado", 33.1),
    -- Mono disfrazado (peluca de hojas y bigote falso) que se cuela entre los animales.
    mono_disfraz = {
      sheet = "cut_cm_mono",
      keys = track({
        { 0, 336, 158, 0 },
        { 34.19, 336, 158, 0 },
        { 34.2, 336, 158, 1 },
        { 37.25, 214, 158, 1 },
        { 45.5, 214, 158, 1 },
        { 48.5, 340, 158, 1 },
        { 48.51, 340, 158, 0 },
      }),
      clips = {
        { t0 = 0, tag = "walk_l" },
        { t0 = 37.25, tag = "disguise" },
        { t0 = 45.5, tag = "run_r" },
      },
    },

    -- Parceleros: llegan desde la izquierda con su hatillo y acampan.
    parcelero1 = {
      sheet = "cut_parcelero",
      keys = track({
        { 0, -20, 162, 0 },
        { 2.99, -20, 162, 0 },
        { 3, -20, 162, 1 },
        { 11, 172, 162, 1 },
        { 55.2, 172, 162, 1 },
        { 60.5, -20, 162, 1 },
        { 60.51, -20, 162, 0 },
      }),
      clips = {
        { t0 = 0, tag = "idle_r" },
        { t0 = 3, tag = "walk_bundle_r" },
        { t0 = 11, tag = "idle_r" },
        { t0 = 17.5, tag = "point" },
        { t0 = 19.5, tag = "idle_r" },
        { t0 = 37, tag = "hungry" },
        { t0 = 40, tag = "shrug" },
        { t0 = 41.5, tag = "hungry" },
        { t0 = 47.8, tag = "stir" },
        { t0 = 52.3, tag = "idle_r" },
        { t0 = 54, tag = "wave" },
        { t0 = 55.2, tag = "walk_l" },
      },
    },
    parcelero2 = {
      sheet = "cut_parcelero",
      keys = track({
        { 0, -20, 162, 0 },
        { 4.19, -20, 162, 0 },
        { 4.2, -20, 162, 1 },
        { 12.4, 206, 162, 1 },
        { 57, 206, 162, 1 },
        { 63, 340, 162, 1 },
        { 63.01, 340, 162, 0 },
      }),
      clips = {
        { t0 = 0, tag = "idle_r" },
        { t0 = 4.2, tag = "walk_bundle_r" },
        { t0 = 12.4, tag = "idle_l" },
        { t0 = 17.6, tag = "point" },
        { t0 = 19.5, tag = "idle_l" },
        { t0 = 41.5, tag = "hungry" },
        { t0 = 47.8, tag = "stir" },
        { t0 = 52.3, tag = "idle_l" },
        { t0 = 55.8, tag = "wave" },
        { t0 = 57, tag = "walk_bundle_r" },
      },
    },
    parcelero3 = {
      sheet = "cut_parcelero",
      keys = track({
        { 0, -20, 158, 0 },
        { 5.49, -20, 158, 0 },
        { 5.5, -20, 158, 1 },
        { 12.8, 150, 158, 1 },
        { 59, 150, 158, 1 },
        { 66, 340, 170, 1 },
        { 66.01, 340, 170, 0 },
      }),
      clips = {
        { t0 = 0, tag = "idle_r" },
        { t0 = 5.5, tag = "walk_bundle_r" },
        { t0 = 12.8, tag = "idle_r" },
        { t0 = 17.7, tag = "point" },
        { t0 = 19.5, tag = "idle_r" },
        { t0 = 41.5, tag = "hungry" },
        { t0 = 47.8, tag = "idle_r" },
        { t0 = 57.8, tag = "wave" },
        { t0 = 59, tag = "walk_bundle_r" },
      },
    },
    parcelero4 = {
      sheet = "cut_parcelero",
      keys = track({
        { 0, -20, 160, 0 },
        { 11.69, -20, 160, 0 },
        { 11.7, -20, 160, 1 },
        { 17.8, 224, 160, 1 },
        { 61, 224, 160, 1 },
        { 67, -20, 160, 1 },
        { 67.01, -20, 160, 0 },
      }),
      clips = {
        { t0 = 0, tag = "idle_r" },
        { t0 = 11.7, tag = "walk_bundle_r" },
        { t0 = 17.8, tag = "wave" },
        { t0 = 19.5, tag = "idle_l" },
        { t0 = 41.5, tag = "hungry" },
        { t0 = 47.8, tag = "idle_l" },
        { t0 = 59.8, tag = "wave" },
        { t0 = 61, tag = "walk_l" },
      },
    },

    -- Campamento: olla con fuego (aparece con polvo en 13 s).
    olla = cm("olla", 190, 160, 13, DUR),
    polvo_olla = cm("polvo", 190, 160, 13, 13.8),
    jaja_camp = cm("jaja", 190, 128, 22, 24.6),

    -- Gag del disfraz: el parcelero lo mira con hambre y duda; el mono suda.
    quest_disfraz = emote("quest", 172, 134, 38.2, 40),
    sudor_disfraz = cm("sudor", 218, 142, 38.6, 41),

    -- Excl de los monos al ver llegar a los parceleros.
    excl_mono2 = emote("excl", 125, 128, 6, 7.8),

    -- Hambre: grr sobre los parceleros.
    grr1 = cm("grr", 172, 134, 41.8, 45.6),
    grr2 = cm("grr", 206, 134, 41.8, 45.6),
    grr3 = cm("grr", 150, 130, 41.9, 45.6),
    grr4 = cm("grr", 224, 132, 42, 45.6),

    -- Polvo de la estampida.
    polvo_m1 = cm("polvo", 60, 150, 45.5, 46.3),
    polvo_m2 = cm("polvo", 125, 146, 45.5, 46.3),
    polvo_m3 = cm("polvo", 245, 150, 45.5, 46.3),
    polvo_m5 = cm("polvo", 214, 158, 45.5, 46.3),

    -- Monos asustados espiando desde los arbustos lejanos, sudando.
    espia1 = {
      sheet = "cut_cm_mono",
      keys = track({
        { 0, 24, 152, 0 },
        { 48.49, 24, 152, 0 },
        { 48.5, 24, 152, 1 },
        { 55.4, 24, 152, 1 },
        { 55.41, 24, 152, 0 },
      }),
      clips = { { t0 = 0, tag = "peek" } },
    },
    espia2 = {
      sheet = "cut_cm_mono",
      keys = track({
        { 0, 298, 150, 0 },
        { 50.49, 298, 150, 0 },
        { 50.5, 298, 150, 1 },
        { 55.4, 298, 150, 1 },
        { 55.41, 298, 150, 0 },
      }),
      clips = { { t0 = 0, tag = "peek" } },
    },
    sudor_espia1 = cm("sudor", 28, 140, 49, 55.4),
    sudor_espia2 = cm("sudor", 302, 138, 51, 55.4),

    -- Los parceleros recogen sus hatillos antes de irse.
    hatillo1 = cm("hatillo", 158, 164, 52.4, 54),
    hatillo2 = cm("hatillo", 220, 164, 53, 55.6),
    polvo_hat1 = cm("polvo", 158, 164, 54, 54.8),
    polvo_hat2 = cm("polvo", 220, 164, 55.6, 56.4),

    -- Final: el cartel "COME MONOS" y un mono con lentes.
    cartel = cm("cartel", 275, 165, 73.5, DUR),
    polvo_cartel = cm("polvo", 275, 165, 73.5, 74.3),
    mono_final = {
      sheet = "cut_cm_mono",
      keys = track({
        { 0, 340, 164, 0 },
        { 74.79, 340, 164, 0 },
        { 74.8, 340, 164, 1 },
        { 76, 292, 164, 1 },
      }),
      clips = {
        { t0 = 0, tag = "walk_l" },
        { t0 = 76, tag = "chill" },
      },
    },
    jaja_final = cm("jaja", 292, 138, 77.5, 80.4),
  },

  cards = {
    { t0 = 11.7, t1 = 15.9, text = "Parceleros de Las Lilas" },
    { t0 = 29.6, t1 = 30.5, text = "Mono" },
    { t0 = 30.6, t1 = 31.6, text = "Cuzuco" },
    { t0 = 31.7, t1 = 32.6, text = "Pizote" },
    { t0 = 32.7, t1 = 33.6, text = "Jabalí" },
    { t0 = 33.7, t1 = 34.4, text = "Venados" },
    { t0 = 56.8, t1 = 58.8, text = "San Lima" },
    { t0 = 59, t1 = 61.2, text = "Buenos Aires" },
    { t0 = 61.4, t1 = 63.2, text = "Colonia Las Lilas" },
    { t0 = 75.3, t1 = 79, text = "Los come-monos" },
  },

  -- Subtitulos: los 16 cues de docs/transcripciones/come-mono.srt, en segundos.
  subs = {
    { t0 = 0.0, t1 = 10.34, text = "Y en aquellos años, yo creo que yo estaba aguililla y llegaron una gente del lado de San Ramón, de todos esos lados. Eeeh," },
    { t0 = 11.66, t1 = 15.86, text = "cuando llegaron los parceleros y todas esas carajadas de Las Lilas" },
    { t0 = 17.46, t1 = 19.28, text = "y llegaron una gente de afuera." },
    { t0 = 20.64, t1 = 27.86, text = "Y ahí, en ese entonces, y ahí lo que más abundaba en el pueblo eran monos, ¿verdad?" },
    { t0 = 27.9, t1 = 29.52, text = "Había de todo, ¿eh?" },
    { t0 = 29.56, t1 = 34.15, text = "Mono, cuzuco, pizote, jabalí, venados y cuanta fauna," },
    { t0 = 34.19, t1 = 39.83, text = "porque recuerde que eso era una montaña grotesca, salvaje, viaje." },
    { t0 = 39.87, t1 = 47.79, text = "Pero y ahí lo que más abundaba y era más fácil para ellos agarrar, pues ahí eran los monos." },
    { t0 = 47.83, t1 = 52.34, text = "Y entonces sí, es cierto que comían monos esa gente." },
    { t0 = 52.38, t1 = 55.13, text = "Pero toda esa gente desapareció." },
    { t0 = 55.17, t1 = 63.18, text = "Unos se fueron para San Lima, otros se fueron para Buenos Aires, otros la colonia Las Lilas." },
    { t0 = 63.22, t1 = 68.16, text = "Y no quedó ahí, solo nosotros, todos los demás se fueron." },
    { t0 = 68.2, t1 = 73.41, text = "Y se fueron y ya, eh, nos heredaron a nosotros el, el, el..." },
    { t0 = 73.45, t1 = 75.15, text = "Nos heredaron, eeeh," },
    { t0 = 75.19, t1 = 77.86, text = "eso de los come monos, ¿verdad?" },
    { t0 = 77.9, t1 = 80.4, text = "Pero era cierto en esa época." },
  },

  sfx = {},
}

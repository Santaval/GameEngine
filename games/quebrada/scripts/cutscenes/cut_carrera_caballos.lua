-- Datos de la cinematica "La carrera de caballos" (audio: sounds/stories/carrera-caballos.mp3, 91.2 s).
-- Mismo formato que cut_come_monos.lua. Tiempos en segundos; x,y = pies del actor en el escenario 320x240.
-- Escenario (tools/tilegen/cut_caballos_stage.mjs): camino y128-146, puente x196-252, foco en (193,100),
-- cantina x28-104, casita x118-146, claro de los guilas x150-186 y102-114, poza en (228,82), rio bajo el puente x200-248 (y148-240).
-- Sin table.*, os.* ni io.* (el Lua del motor no los tiene).

local DUR = 91.2
local ROAD = 140 -- pies de los caballos en el camino

-- Pista de actor: puntos {t, x, y, a, ease}; lo que se omite (nil) hereda del punto anterior.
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
    ks[#ks + 1] = { t = p[1], x = x, y = y, a = a, ease = p[5] or "linear" }
    last = p[1]
  end
  if last < DUR then
    ks[#ks + 1] = { t = DUR, x = x, y = y, a = a, ease = "linear" }
  end
  return ks
end

-- Prop que aparece de t0 a t1 en (x,y), de la hoja dada (alfa opcional).
local function pop(sheet, tag, x, y, t0, t1, alpha)
  local a = alpha or 1
  return {
    sheet = sheet,
    keys = {
      { t = 0, x = x, y = y, a = 0 },
      { t = t0 - 0.01, a = 0, ease = "linear" },
      { t = t0, a = a, ease = "linear" },
      { t = t1, a = a, ease = "linear" },
      { t = t1 + 0.01, a = 0, ease = "linear" },
    },
    clips = { { t0 = t0, tag = tag } },
  }
end

local function emote(tag, x, y, t0, t1) return pop("cut_props", tag, x, y, t0, t1) end
local function cc(tag, x, y, t0, t1, alpha) return pop("cut_cc_props", tag, x, y, t0, t1, alpha) end

-- Visible solo en las ventanas dadas ({t0,t1}...), quieto en (x,y).
local function windows(x, y, wins)
  local pts = { { 0, x, y, 0 } }
  for i = 1, #wins do
    local w = wins[i]
    pts[#pts + 1] = { w[1] - 0.01, nil, nil, 0 }
    pts[#pts + 1] = { w[1], nil, nil, 1 }
    pts[#pts + 1] = { w[2], nil, nil, 1 }
    pts[#pts + 1] = { w[2] + 0.01, nil, nil, 0 }
  end
  return track(pts)
end

local actors = {
  -- ===== Jinetes (de tarde se bajan a tomar en la cantina y corren piques hasta la parcela de Don Moy)
  freddy = {
    sheet = "cut_cc_jinete",
    keys = track({
      { 0, -24, ROAD, 1 },
      { 1.5, -24, ROAD, 1 },
      { 4.0, 60, ROAD, 1 },
      { 7.89, 60, ROAD, 1 },
      { 7.9, 60, ROAD, 0 },          -- se baja (polvo)
      { 14.99, 60, ROAD, 0 },
      { 15.0, 60, ROAD, 1 },         -- monta otra vez
      { 15.6, 60, ROAD, 1 },
      { 18.6, 336, ROAD, 1 },        -- pique hacia las parcelas: gana Freddy
      { 22.4, 336, ROAD, 1 },
      { 25.4, 60, ROAD, 1 },         -- vuelven a Dos Rios
      { 27.49, 60, ROAD, 1 },
      { 27.5, 60, ROAD, 0 },         -- de noche: otra vez a tomar guaro
      { 31.49, 60, ROAD, 0 },
      { 31.5, 60, ROAD, 1 },
      { 32.0, 60, ROAD, 1 },
      { 35.4, 206, ROAD, 1, "out" }, -- llega al puente: el foco lo encandila
      { 38.9, 206, ROAD, 1 },
      { 39.0, 212, ROAD, 1 },
      { 40.6, 222, 206, 1, "in" },   -- cae del puente al rio
      { 40.7, 222, 206, 0 },
    }),
    clips = {
      { t0 = 0, tag = "freddy_r" },
      { t0 = 4.0, tag = "freddy_stand_r" },
      { t0 = 15.6, tag = "freddy_r" },
      { t0 = 22.4, tag = "freddy_l" },
      { t0 = 25.4, tag = "freddy_stand_l" },
      { t0 = 31.5, tag = "freddy_stand_r" },
      { t0 = 32.0, tag = "freddy_r" },
      { t0 = 35.4, tag = "freddy_rear" },
      { t0 = 39.0, tag = "freddy_fall" },
    },
  },
  amigo = {
    sheet = "cut_cc_jinete",
    keys = track({
      { 0, -24, ROAD - 5, 1 },
      { 1.8, -24, ROAD - 5, 1 },
      { 4.3, 90, ROAD - 5, 1 },
      { 7.89, 90, ROAD - 5, 1 },
      { 7.9, 90, ROAD - 5, 0 },
      { 14.99, 90, ROAD - 5, 0 },
      { 15.0, 90, ROAD - 5, 1 },
      { 15.8, 90, ROAD - 5, 1 },
      { 19.4, 336, ROAD - 5, 1 },
      { 22.7, 336, ROAD - 5, 1 },
      { 25.6, 100, ROAD - 5, 1 },
      { 27.49, 100, ROAD - 5, 1 },
      { 27.5, 100, ROAD - 5, 0 },
      { 31.49, 100, ROAD - 5, 0 },
      { 31.5, 100, ROAD - 5, 1 },
      { 32.3, 100, ROAD - 5, 1 },
      { 36.0, 160, ROAD - 5, 1, "out" },
      { 46.6, 160, ROAD - 5, 1 },
      { 47.6, 160, ROAD - 5, 0 },
    }),
    clips = {
      { t0 = 0, tag = "amigo_r" },
      { t0 = 4.3, tag = "amigo_stand_r" },
      { t0 = 15.8, tag = "amigo_r" },
      { t0 = 22.7, tag = "amigo_l" },
      { t0 = 25.6, tag = "amigo_stand_l" },
      { t0 = 31.5, tag = "amigo_stand_r" },
      { t0 = 32.3, tag = "amigo_r" },
      { t0 = 36.0, tag = "amigo_stand_r" },
    },
  },
  amigo2 = {
    sheet = "cut_cc_jinete",
    keys = track({
      { 0, -24, ROAD + 5, 1 },
      { 2.2, -24, ROAD + 5, 1 },
      { 4.6, 30, ROAD + 5, 1 },
      { 7.89, 30, ROAD + 5, 1 },
      { 7.9, 30, ROAD + 5, 0 },
      { 14.99, 30, ROAD + 5, 0 },
      { 15.0, 30, ROAD + 5, 1 },
      { 16.0, 30, ROAD + 5, 1 },
      { 19.8, 336, ROAD + 5, 1 },
      { 23.0, 336, ROAD + 5, 1 },
      { 25.7, 130, ROAD + 5, 1 },
      { 27.49, 130, ROAD + 5, 1 },
      { 27.5, 130, ROAD + 5, 0 },
      { 31.49, 130, ROAD + 5, 0 },
      { 31.5, 30, ROAD + 5, 1 },
      { 32.6, 30, ROAD + 5, 1 },
      { 36.3, 128, ROAD + 5, 1, "out" },
      { 46.6, 128, ROAD + 5, 1 },
      { 47.6, 128, ROAD + 5, 0 },
    }),
    clips = {
      { t0 = 0, tag = "amigo2_r" },
      { t0 = 4.6, tag = "amigo2_stand_r" },
      { t0 = 16.0, tag = "amigo2_r" },
      { t0 = 23.0, tag = "amigo2_l" },
      { t0 = 25.7, tag = "amigo2_stand_l" },
      { t0 = 31.5, tag = "amigo2_stand_r" },
      { t0 = 32.6, tag = "amigo2_r" },
      { t0 = 36.3, tag = "amigo2_stand_r" },
    },
  },

  -- ===== En la cantina: tomando (a pie) y los caballos amarrados (reusa cut_yegua)
  freddy_pie = {
    sheet = "cut_cc_gente",
    keys = windows(58, 141, { { 7.9, 15.0 }, { 27.5, 31.5 } }),
    clips = {
      { t0 = 0, tag = "freddy_idle_r" },
      { t0 = 8.6, tag = "freddy_drink_r" },
      { t0 = 13.6, tag = "freddy_idle_r" },
      { t0 = 28.0, tag = "freddy_drink_r" },
      { t0 = 30.8, tag = "freddy_idle_r" },
    },
  },
  amigo_pie = {
    sheet = "cut_cc_gente",
    keys = windows(80, 138, { { 7.9, 15.0 }, { 27.5, 31.5 } }),
    clips = {
      { t0 = 0, tag = "amigo_idle_l" },
      { t0 = 9.2, tag = "amigo_drink_l" },
      { t0 = 14.0, tag = "amigo_idle_l" },
      { t0 = 28.4, tag = "amigo_drink_l" },
      { t0 = 30.9, tag = "amigo_idle_l" },
    },
  },
  amigo2_pie = {
    sheet = "cut_cc_gente",
    keys = windows(98, 143, { { 7.9, 15.0 }, { 27.5, 31.5 } }),
    clips = {
      { t0 = 0, tag = "amigo2_idle_l" },
      { t0 = 10.0, tag = "amigo2_drink_l" },
      { t0 = 14.2, tag = "amigo2_idle_l" },
      { t0 = 28.8, tag = "amigo2_drink_l" },
      { t0 = 31.0, tag = "amigo2_idle_l" },
    },
  },
  caballo_amarrado1 = {
    sheet = "cut_yegua",
    keys = windows(72, 131, { { 7.9, 15.0 }, { 27.5, 31.5 } }),
    clips = { { t0 = 0, tag = "stand" } },
  },
  caballo_amarrado2 = {
    sheet = "cut_yegua",
    keys = windows(110, 131, { { 7.9, 15.0 }, { 27.5, 31.5 } }),
    clips = { { t0 = 0, tag = "head_up" } },
  },

  -- ===== El puente: el foco nuevo encandila al caballo; cae al rio
  luz = {
    sheet = "cut_cc_luz",
    keys = windows(206, 140, { { 35.2, 37.6 } }),
    clips = { { t0 = 35.2, tag = "flash" } },
  },
  excl_freddy = emote("excl", 214, 98, 35.6, 37.4),
  excl_amigo = emote("excl", 164, 94, 39.1, 41.0),
  excl_amigo2 = emote("excl", 132, 104, 39.2, 41.0),
  splash = cc("splash", 222, 212, 40.55, 41.4),
  ondas_caida = cc("ondas", 222, 212, 41.2, 46.6),
  sombrero = {
    sheet = "cut_cc_props",
    keys = track({
      { 0, 224, 210, 0 },
      { 41.49, 224, 210, 0 },
      { 41.5, 224, 210, 1 },
      { 46.5, 228, 238, 1 },
      { 46.6, 228, 238, 0 },
    }),
    clips = { { t0 = 41.5, tag = "sombrero" } },
  },

  -- ===== La poza (rio arriba del puente): ondas, niebla y la figura que dicen que sale
  ondas_poza = {
    sheet = "cut_cc_props",
    keys = { { t = 0, x = 228, y = 88, a = 0.5 }, { t = DUR, x = 228, y = 88, a = 0.5, ease = "linear" } },
    clips = { { t0 = 0, tag = "ondas" } },
  },
  niebla = {
    sheet = "cut_cc_niebla",
    keys = track({
      { 0, 228, 96, 0 },
      { 48.0, 226, 96, 0 },
      { 50.0, 228, 96, 0.7 },
      { 58.0, 232, 96, 0.9 },
      { 62.0, 228, 96, 0.6 },
      { 80.0, 224, 96, 0.6 },
      { 84.0, 228, 96, 0.95 },
    }),
    clips = { { t0 = 0, tag = "drift" } },
  },
  figura = {
    sheet = "cut_cc_figura",
    keys = windows(228, 85, { { 58.2, 62.0 }, { 85.0, DUR - 0.02 } }),
    clips = {
      { t0 = 58.2, tag = "rise" },
      { t0 = 59.5, tag = "sway" },
      { t0 = 60.8, tag = "sink" },
      { t0 = 85.0, tag = "rise" },
      { t0 = 86.3, tag = "sway" },
      { t0 = 89.2, tag = "sink" },
    },
  },

  -- ===== Los guilas de entonces: miran la poza de lejos y salen corriendo
  guila1 = {
    sheet = "cut_cc_guilas",
    keys = track({
      { 0, 156, 108, 0 }, { 54.6, 156, 108, 0 }, { 55.2, 156, 108, 1 },
      { 59.8, 156, 108, 1 }, { 60.6, 148, 136, 1 }, { 62.2, -16, 136, 1 }, { 62.21, -16, 136, 0 },
    }),
    clips = {
      { t0 = 0, tag = "g1_idle_r" }, { t0 = 55.8, tag = "g1_look_r" },
      { t0 = 58.6, tag = "g1_scared" }, { t0 = 59.8, tag = "g1_run_l" },
    },
  },
  guila2 = {
    sheet = "cut_cc_guilas",
    keys = track({
      { 0, 167, 111, 0 }, { 54.8, 167, 111, 0 }, { 55.4, 167, 111, 1 },
      { 60.0, 167, 111, 1 }, { 60.9, 160, 138, 1 }, { 62.4, -16, 138, 1 }, { 62.41, -16, 138, 0 },
    }),
    clips = {
      { t0 = 0, tag = "g2_idle_r" }, { t0 = 56.2, tag = "g2_look_r" },
      { t0 = 58.7, tag = "g2_scared" }, { t0 = 60.0, tag = "g2_run_l" },
    },
  },
  guila3 = {
    sheet = "cut_cc_guilas",
    keys = track({
      { 0, 178, 107, 0 }, { 55.0, 178, 107, 0 }, { 55.6, 178, 107, 1 },
      { 59.9, 178, 107, 1 }, { 60.8, 170, 134, 1 }, { 62.3, -16, 134, 1 }, { 62.31, -16, 134, 0 },
    }),
    clips = {
      { t0 = 0, tag = "g3_idle_r" }, { t0 = 56.6, tag = "g3_look_r" },
      { t0 = 58.6, tag = "g3_scared" }, { t0 = 59.9, tag = "g3_run_l" },
    },
  },
  excl_guilas = emote("excl", 167, 91, 58.6, 59.8),

  -- De noche, los guilas se quedan en la puerta de la casa, con luz, sin arrimarse
  guila1_noche = {
    sheet = "cut_cc_guilas",
    keys = windows(124, 126, { { 66.0, DUR - 0.02 } }),
    clips = { { t0 = 66.0, tag = "g1_idle_r" }, { t0 = 71.0, tag = "g1_look_r" }, { t0 = 76.6, tag = "g1_scared" }, { t0 = 78.6, tag = "g1_idle_r" }, { t0 = 85.4, tag = "g1_look_r" } },
  },
  guila2_noche = {
    sheet = "cut_cc_guilas",
    keys = windows(134, 127, { { 66.2, DUR - 0.02 } }),
    clips = { { t0 = 66.2, tag = "g2_idle_r" }, { t0 = 71.6, tag = "g2_look_r" }, { t0 = 76.7, tag = "g2_scared" }, { t0 = 78.8, tag = "g2_idle_r" } },
  },
  guila3_noche = {
    sheet = "cut_cc_guilas",
    keys = windows(144, 126, { { 66.4, DUR - 0.02 } }),
    clips = { { t0 = 66.4, tag = "g3_idle_r" }, { t0 = 72.2, tag = "g3_look_r" }, { t0 = 76.8, tag = "g3_scared" }, { t0 = 79.0, tag = "g3_idle_r" }, { t0 = 86.0, tag = "g3_look_r" } },
  },
  excl_noche = emote("excl", 134, 106, 76.6, 78.2),

  -- ===== Se oyen los caballos corriendo hasta el puente: jinete fantasma que se desvanece en el puente
  fantasma1 = {
    sheet = "cut_cc_jinete",
    keys = track({
      { 0, -24, ROAD, 0 }, { 64.99, -24, ROAD, 0 }, { 65.0, -24, ROAD, 0.6 },
      { 69.8, 206, ROAD, 0.6 }, { 70.8, 214, ROAD, 0 },
    }),
    clips = { { t0 = 0, tag = "ghost_r" } },
  },
  fantasma2 = {
    sheet = "cut_cc_jinete",
    keys = track({
      { 0, -24, ROAD, 0 }, { 75.49, -24, ROAD, 0 }, { 75.5, -24, ROAD, 0.45 },
      { 80.3, 206, ROAD, 0.45 }, { 81.3, 214, ROAD, 0 },
    }),
    clips = { { t0 = 0, tag = "ghost_r" } },
  },
  ruido1 = cc("ruido", 44, 118, 65.6, 67.4),
  ruido2 = cc("ruido", 124, 118, 67.4, 69.2),
  ruido3 = cc("ruido", 196, 116, 69.2, 70.8),
  ruido4 = cc("ruido", 84, 118, 76.2, 78.2),
  ruido5 = cc("ruido", 172, 118, 78.2, 80.3),

  -- ===== Capa de noche (dibujada sobre todo menos el primer plano: pies en y=240; id "zz" la deja de ultima)
  zz_noche = {
    sheet = "cut_cc_noche",
    keys = track({
      { 0, 160, 240, 0 },
      { 25.7, 160, 240, 0 },
      { 27.7, 160, 240, 1 },
      { 47.6, 160, 240, 1 },
      { 47.65, 160, 240, 0 },        -- amanece mientras la pantalla esta en negro
      { 62.2, 160, 240, 0 },
      { 64.2, 160, 240, 1 },
    }),
    clips = { { t0 = 0, tag = "noche" } },
  },
}

-- Polvo (cut_cm_props) cuando se bajan o se montan: tapa el cambio de hoja jinete <-> gente
do
  local puffs = {
    { 60, ROAD + 1, 7.9 }, { 90, ROAD - 4, 7.9 }, { 30, ROAD + 6, 7.9 },     -- se bajan en la cantina
    { 60, ROAD + 1, 15.0 }, { 90, ROAD - 4, 15.0 }, { 30, ROAD + 6, 15.0 },  -- montan para el pique
    { 60, ROAD + 1, 27.5 }, { 100, ROAD - 4, 27.5 }, { 130, ROAD + 6, 27.5 }, -- de noche, a tomar guaro
    { 60, ROAD + 1, 31.5 }, { 100, ROAD - 4, 31.5 }, { 30, ROAD + 6, 31.5 },  -- y salen corriendo
  }
  for i = 1, #puffs do
    local p = puffs[i]
    actors["polvo" .. i] = pop("cut_cm_props", "polvo", p[1], p[2], p[3], p[3] + 0.3)
  end
end

return {
  id = "cut_carrera_caballos",
  duration = DUR,

  stage = { w = 320, h = 240 },
  view = { w = 320, h = 150 },

  bg = { sheet = "cut_cc_bg", w = 320, h = 240 },
  fg = { sheet = "cut_cc_fg", w = 320, h = 240 },
  agua = { sheet = "cut_cc_rio", tag = "flow", x = 200, y = 148 },

  fade = {
    { t0 = 0, t1 = 1.5, from = 1, to = 0 },
    { t0 = 46.6, t1 = 47.6, from = 0, to = 1 },   -- negro tras la caida
    { t0 = 47.8, t1 = 48.8, from = 1, to = 0 },   -- otro dia: la poza
    { t0 = 89.8, t1 = DUR, from = 0, to = 1 },
  },

  -- Camara vertical: atardecer (0) -> camino y rio (40) -> sigue la caida (90) -> la poza (0) -> camino de noche (40) -> poza (0)
  camera = {
    { t = 0, y = 0 },
    { t = 6.0, y = 0, ease = "linear" },
    { t = 10.0, y = 40, ease = "inout" },
    { t = 39.0, y = 40, ease = "linear" },
    { t = 41.2, y = 90, ease = "inout" },
    { t = 47.6, y = 90, ease = "linear" },
    { t = 47.7, y = 0, ease = "linear" },
    { t = 62.6, y = 0, ease = "linear" },
    { t = 65.0, y = 40, ease = "inout" },
    { t = 82.0, y = 40, ease = "linear" },
    { t = 86.0, y = 0, ease = "inout" },
    { t = DUR, y = 0, ease = "linear" },
  },

  actors = actors,

  cards = {
    { t0 = 0.4, t1 = 3.8, text = "Gente de Buenos Aires" },
    { t0 = 4.9, t1 = 6.7, text = "Freddy" },
    { t0 = 8.2, t1 = 11.8, text = "Dos Ríos" },
    { t0 = 20.9, t1 = 23.8, text = "La parcela de Don Moy" },
    { t0 = 32.4, t1 = 35.0, text = "El puente" },
    { t0 = 49.8, t1 = 53.6, text = "La poza" },
  },

  -- Subtitulos: los 9 cues de docs/transcripciones/carrera-caballos.srt, en segundos. Los cues largos (3, 4 y 9)
  -- se parten en frases con tiempos repartidos por longitud (aproximados, como los del SRT en 3-5): 14 entradas.
  subs = {
    { t0 = 0.05, t1 = 3.83, text = "Una gente que era del pueblo de Buenos Aires. Esta sí es real." },
    { t0 = 4.93, t1 = 6.69, text = "El muchacho se llamaba Freddy" },
    { t0 = 7.87, t1 = 11.07, text = "y, este, ellos tenían la costumbre de venir a tomar a Dos Ríos." },
    { t0 = 11.07, t1 = 17.17, text = "Y después que empezaban a tomar a Dos Ríos, en la tarde se iban corriendo a caballo, hacían piques de caballos, ¿verdad?" },
    { t0 = 17.17, t1 = 20.77, text = "Desde que era-- desde Dos Ríos hasta donde el caballo le diera, ¿verdad?" },
    { t0 = 20.77, t1 = 25.67, text = "Hasta allá por, por la parcela de Don Moy, por ahí se iban a caballo corriendo. Y en una de esas," },
    { t0 = 26.75, t1 = 30.7, text = "eh, vino este muchacho a tomar guaro a Dos Ríos y salieron corriendo." },
    { t0 = 30.7, t1 = 39.0, text = "Y en el puente que está saliendo de Dos Ríos hacia, hacia las parcelas, el caballo llegó encandilado, seguro, de tanta luz y ahí antes no había luz." },
    { t0 = 39.0, t1 = 47.47, text = "Y ahí pasó de viaje el caballo al río. Se fue desde el puente hasta al-- abajo y se murió el caballo y se murió el muchacho." },
    { t0 = 49.57, t1 = 53.65, text = "Y entonces, del lado del, del, del puente hacia arriba, hay una poza" },
    { t0 = 54.77, t1 = 56.99, text = "y nosotros estábamos güila y nadie iba al--" },
    { t0 = 58.01, t1 = 61.51, text = "nadie, nadie iba a la poza esa porque decían que el muchacho salía ahí." },
    { t0 = 62.61, t1 = 81.0, text = "Entonces, se escuchaban ahí, decía la gente que escuchaban donde iba-- los caballos corriendo hasta el puente." },
    { t0 = 81.0, t1 = 90.37, text = "Entonces, nosotros güilas, nadie se acercaba a la poza." },
  },

  sfx = {},
}

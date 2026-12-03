-- Sandbox de Itori: una sola entidad con el script del simulador (scripts/sandbox.lua)
scene = {
  sprites = {},

  fonts = {
    [0] =
    {fontId = "default", filePath = "@common/fonts/DejaVuSansMono.ttf", fontSize = 15},
    {fontId = "small", filePath = "@common/fonts/DejaVuSansMono.ttf", fontSize = 12},
    {fontId = "title", filePath = "@common/fonts/DejaVuSansMono.ttf", fontSize = 24},
  },

  -- Sonidos SINTETICOS de prueba (tools/gen_sounds.py). Reemplazar por clips reales
  -- con el mismo assetId: grabaciones del pre-piloto o de datasets abiertos.
  sounds = {
    [0] =
    {assetId = "bosque", filePath = "sounds/bosque.mp3"},
    {assetId = "motosierra", filePath = "sounds/motosierra.mp3"},
    {assetId = "disparo", filePath = "sounds/disparo.mp3"},
    {assetId = "vehiculo", filePath = "sounds/vehiculo.mp3"},
    {assetId = "congo", filePath = "sounds/congo.mp3"},
    {assetId = "trueno", filePath = "sounds/trueno.mp3"},
  },

  keys = {
    [0] =
    {name = "tool_1", key = 49},
    {name = "tool_2", key = 50},
    {name = "tool_3", key = 51},
    {name = "tool_4", key = 52},
    {name = "tool_5", key = 53},
    {name = "tool_6", key = 54},
    {name = "toggle_confirm", key = 99},  -- c
    {name = "pause", key = 32},           -- espacio
    {name = "reset", key = 114},          -- r
  },

  mouse = {
    [0] =
    {name = "place", button = 1},
    {name = "remove", button = 3},
  },

  entities = {
    [0] =
    {
      components = {
        script = { path = "scripts/sandbox.lua" },
      },
    },
  },
}

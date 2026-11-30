-- Duelos con leyendas: datos puros (sin motor). Usan las mecanicas de la pelea del simio (simio_logic.lua) a traves
-- de duelo.lua; duelos.lua decide cuando empieza cada uno. Docs: games/quebrada/docs/duelos.md
-- Coordenadas en px de mundo; `trigger.rects` y `arena`/`leash` miden los PIES del jugador (como simio_logic).
--   free     mision libre (opcional): nace aceptada y se ve en el mapa en verde. camisa_blanca NO es libre: la
--            desbloquea Tio Enrique (legends/camisa_blanca.lua) y solo hay duelo con la mision aceptada
--   dynamic  la arena se calcula alrededor del jugador al empezar (Tulevieja: aparece entre los arboles)
--   appear_dy +1 = la figura baja desde su punto de aparicion (de la puerta / la sombra del aula al patio)
--   aura     estilo de particulas de duelo_vfx.lua (motas | humo | hojas | polvo | lagrimas)
--   cfg      cambios sobre simio_logic.CONFIG (vida, velocidad, tiempos); sin ARENA/LEASH: los pone duelo.lua
--   map      punto del mapa del mundo y su pista
local M = {}

M.DEFS = {
  {
    id = "enfermera", aura = "motas", sprite = "enfermera", mission = "enfermera", free = true,
    title = "La enfermera del Ebais (opcional)",
    label = "Enfermera",
    -- Patio y parqueo del Ebais (cols 298-311, filas 172-177)
    trigger = { rects = { { x = 4768, y = 2752, w = 224, h = 96 } }, dwell = 0.8 },
    spawn = { x = 4880, y = 2736 }, appear_dy = 1, appear_to_y = 2800,
    arena = { x = 4736, y = 2744, w = 272, h = 136 },
    leash = { x = 4690, y = 2660, w = 370, h = 270 },
    retry = { x = 4788, y = 2796, facing = "right" },
    light = { 200, 230, 255 },
    cfg = { simio_hp = 6, chase_speed = 98, chase_speed_furia = 120, windup = 0.55, windup_furia = 0.4, attack_cooldown = 1.15, furia_hp = 3, combo_furia = true, appear_speed = 40 },
    intro = "enfermera_aparece", win = "enfermera_huye",
    map = { x = 4880, y = 2790, hint = "El Ebais, al sur del parque. Dicen que de noche atiende ella sola." },
  },
  {
    id = "sombra", aura = "humo", sprite = "sombra", mission = "sombra", free = true,
    title = "La sombra de la escuela (opcional)",
    label = "Sombra",
    -- Patio de la escuela (cols 245-256, filas 137-143)
    trigger = { rects = { { x = 3936, y = 2192, w = 160, h = 112 } }, dwell = 0.8 },
    spawn = { x = 4016, y = 2196 }, appear_dy = 1, appear_to_y = 2244,
    arena = { x = 3920, y = 2184, w = 192, h = 140 },
    leash = { x = 3860, y = 2120, w = 320, h = 270 },
    retry = { x = 4040, y = 2250, facing = "up" },
    light = { 150, 90, 220 },
    cfg = { simio_hp = 5, chase_speed = 130, chase_speed_furia = 150, windup = 0.34, windup_furia = 0.26, recover = 0.6, attack_cooldown = 1.0, furia_hp = 2, combo_furia = true, appear_speed = 70 },
    intro = "sombra_aparece", win = "sombra_huye",
    map = { x = 4016, y = 2250, hint = "El patio de la escuela. Una sombra se queda cuando todos se van." },
  },
  {
    id = "tulevieja", aura = "hojas", sprite = "tulevieja", mission = "tulevieja", free = true,
    title = "La Tulevieja del monte (opcional)",
    label = "Tulevieja",
    dynamic = true,
    -- Monte de hule y nispero: entre los arboles, lejos de la carretera (cols 22-58; norte y sur de la carretera)
    trigger = { rects = { { x = 352, y = 320, w = 608, h = 1344 }, { x = 352, y = 2080, w = 608, h = 800 } }, dwell = 3.5,
                warn = "(Se oye un llanto entre los árboles... cada vez más cerca.)", warn_sfx = "tulevieja_llanto" },
    spawn_dy = -150, appear_dy = 1, appear_to_dy = -70,
    arena_half = { w = 280, h = 230 }, leash_half = { w = 360, h = 300 },
    light = { 170, 255, 150 },
    cfg = { simio_hp = 10, chase_speed = 102, chase_speed_furia = 132, windup = 0.5, windup_furia = 0.36, lunge_speed = 320, attack_cooldown = 1.1, furia_hp = 5, combo_furia = true, appear_speed = 50 },
    intro = "tulevieja_aparece", win = "tulevieja_huye",
    map = { x = 640, y = 1000, hint = "El monte de hule y níspero, adentro, entre los árboles." },
  },
  {
    id = "llorona", aura = "lagrimas", sprite = "llorona", mission = "llorona", free = true,
    title = "La Llorona de la quebrada (opcional)",
    label = "Llorona",
    -- Orilla sur de la quebrada, detras de la casa de Abuela Ana (cols 528-548, filas 97-105)
    trigger = { rects = { { x = 8448, y = 1552, w = 320, h = 144 } }, dwell = 2.5,
                warn = "(¿Quién llora junto al agua...? «¡Ay, mis hijos!»)", warn_sfx = "llorona_llanto" },
    spawn = { x = 8600, y = 1568 }, appear_dy = 1, appear_to_y = 1630,
    arena = { x = 8416, y = 1556, w = 400, h = 150 },
    leash = { x = 8370, y = 1500, w = 490, h = 250 },
    retry = { x = 8500, y = 1630, facing = "up" },
    light = { 150, 205, 255 },
    cfg = { simio_hp = 7, chase_speed = 100, chase_speed_furia = 126, windup = 0.5, windup_furia = 0.37, lunge_speed = 310, attack_cooldown = 1.1, furia_hp = 4, combo_furia = true, appear_speed = 45 },
    intro = "llorona_aparece", win = "llorona_huye",
    map = { x = 8600, y = 1640, hint = "La orilla de la quebrada, detrás de la casa de Abuela Ana. Se oye un llanto." },
  },
  {
    id = "camisa", aura = "polvo", sprite = "camisa", mission = "camisa_blanca", free = false,
    title = "Buscar al hombre de camisa blanca",
    label = "Camisa blanca",
    -- Finca San Luis, al otro lado de la quebrada detras de la casa de Abuela Paula (cols 547-573, filas 71-87)
    trigger = { rects = { { x = 8752, y = 1136, w = 416, h = 256 } }, dwell = 1.5 },
    spawn = { x = 8960, y = 1160 }, appear_dy = 1, appear_to_y = 1230,
    arena = { x = 8752, y = 1130, w = 416, h = 270 },
    leash = { x = 8700, y = 1080, w = 520, h = 360 },
    retry = { x = 8948, y = 1356, facing = "up" },
    light = { 255, 255, 230 },
    cfg = { simio_hp = 8, chase_speed = 108, chase_speed_furia = 130, windup = 0.48, windup_furia = 0.36, attack_cooldown = 1.1, furia_hp = 4, combo_furia = true, appear_speed = 45 },
    intro = "camisa_aparece", win = "camisa_huye",
    map = { x = 8960, y = 1330, hint = "Finca San Luis, al otro lado de la quebrada, detrás de la casa de Abuela Paula." },
  },
}

function M.def(id)
  for _, d in ipairs(M.DEFS) do if d.id == id then return d end end
  return nil
end

function M.in_rect(x, y, r) return x >= r.x and x <= r.x + r.w and y >= r.y and y <= r.y + r.h end

-- true si el punto cae en alguno de los rects del disparador
function M.in_trigger(d, x, y)
  for _, r in ipairs(d.trigger.rects) do
    if M.in_rect(x, y, r) then return true end
  end
  return false
end

-- Configuracion de la pelea: simio_logic.CONFIG con los cambios del duelo y la arena (fija o alrededor de (px, py))
function M.fight_cfg(base, d, px, py)
  local cfg = {}
  for k, v in pairs(base) do cfg[k] = v end
  for k, v in pairs(d.cfg or {}) do cfg[k] = v end
  cfg.appear_dy = d.appear_dy
  if d.dynamic then
    local a, l = d.arena_half, d.leash_half
    cfg.ARENA = { x = px - a.w, y = py - a.h, w = a.w * 2, h = a.h * 2 }
    cfg.LEASH = { x = px - l.w, y = py - l.h, w = l.w * 2, h = l.h * 2 }
    cfg.appear_to_y = py + d.appear_to_dy
  else
    cfg.ARENA, cfg.LEASH = d.arena, d.leash
    cfg.appear_to_y = d.appear_to_y
  end
  return cfg
end

-- Punto de aparicion (pies)
function M.spawn_at(d, px, py)
  if d.dynamic then return px, py + d.spawn_dy end
  return d.spawn.x, d.spawn.y
end

return M

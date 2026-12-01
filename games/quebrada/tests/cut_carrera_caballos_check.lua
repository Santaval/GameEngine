-- Comprueba los datos de la cinematica cut_carrera_caballos (orden de claves, duracion 91.2, 14 subtitulos
-- sacados de los 9 cues del SRT,
-- actores dentro del escenario y que cada tag exista en scripts/cutscenes/atlas_<hoja>.lua).
-- Se corre desde la raiz del repo:
--   lua games/quebrada/tests/cut_carrera_caballos_check.lua
-- Sin motor. Un atlas faltante cuenta como FALLO (las hojas las generan tools/tilegen/cut_*.mjs).

package.path = "./games/quebrada/scripts/cutscenes/?.lua;./games/quebrada/scripts/?.lua;" .. package.path

local failures = 0
local function check(cond, msg)
  if not cond then failures = failures + 1; print("FAIL: " .. msg) end
end

local ok, def = pcall(require, "cut_carrera_caballos")
if not ok then print("FAIL: no carga cut_carrera_caballos: " .. tostring(def)); os.exit(1) end

check(def.id == "cut_carrera_caballos", "id")
check(def.duration == 91.2, "duration debe ser 91.2, es " .. tostring(def.duration))
check(def.stage and def.stage.w == 320 and def.stage.h == 240, "stage 320x240")
check(def.view and def.view.w == 320 and def.view.h == 150, "view 320x150")

local function ascending(list, field, name)
  local prev = -1
  for i, k in ipairs(list or {}) do
    local v = k[field]
    check(type(v) == "number", name .. "[" .. i .. "] sin " .. field)
    if type(v) == "number" then
      check(v > prev, name .. "[" .. i .. "]: " .. field .. "=" .. v .. " no es ascendente (previo " .. prev .. ")")
      check(v >= 0 and v <= def.duration, name .. "[" .. i .. "]: " .. field .. " fuera de [0,duration]")
      prev = v
    end
  end
end

-- camara
ascending(def.camera, "t", "camera")
for i, k in ipairs(def.camera) do
  check(k.y >= 0 and k.y + def.view.h <= def.stage.h, "camera[" .. i .. "]: y=" .. k.y .. " saca el viewport del fondo")
end
-- fades
for i, f in ipairs(def.fade) do
  check(f.t0 < f.t1 and f.t1 <= def.duration, "fade[" .. i .. "] tiempos")
end

-- subtitulos
check(#def.subs == 14, "subs debe tener 14 entradas, tiene " .. #def.subs)
do
  local prev_t1 = 0
  for i, s in ipairs(def.subs) do
    check(s.t0 < s.t1, "sub[" .. i .. "]: t0 < t1")
    check(s.t0 >= prev_t1, "sub[" .. i .. "] se solapa con el anterior")
    check(type(s.text) == "string" and #s.text > 0, "sub[" .. i .. "] sin texto")
    prev_t1 = s.t1
  end
  check(prev_t1 <= def.duration, "ultimo sub t1 <= duration")
end
for i, c in ipairs(def.cards) do check(c.t0 < c.t1 and c.t1 <= def.duration, "card[" .. i .. "] tiempos") end

-- atlas
local atlas_cache, missing, used = {}, {}, {}
local function atlas(sheet)
  if atlas_cache[sheet] == nil then
    local okA, a = pcall(require, "atlas_" .. sheet)
    atlas_cache[sheet] = okA and a or false
    if not okA then missing[sheet] = true end
  end
  return atlas_cache[sheet]
end

-- actores: claves, limites y tags
local MARGIN = 24 -- los jinetes entran desde x=-24 y salen hasta x=336 (fuera de pantalla)
local names = {}
for id in pairs(def.actors) do names[#names + 1] = id end
-- sin table.sort en el motor, pero el test corre en Lua estandar
table.sort(names)
for _, id in ipairs(names) do
  local a = def.actors[id]
  ascending(a.keys, "t", id .. ".keys")
  ascending(a.clips, "t0", id .. ".clips")
  for i, k in ipairs(a.keys) do
    if k.x then check(k.x >= -MARGIN and k.x <= def.stage.w + MARGIN, id .. ".keys[" .. i .. "]: x=" .. k.x .. " fuera del escenario") end
    if k.y then check(k.y >= 0 and k.y <= def.stage.h, id .. ".keys[" .. i .. "]: y=" .. k.y .. " fuera del escenario") end
    if k.a then check(k.a >= 0 and k.a <= 1, id .. ".keys[" .. i .. "]: alpha fuera de 0..1") end
  end
  check(a.keys[1] and a.keys[1].x and a.keys[1].y, id .. ": la primera clave debe dar x,y")
  local at = atlas(a.sheet)
  for i, c in ipairs(a.clips or {}) do
    used[a.sheet] = used[a.sheet] or {}
    used[a.sheet][c.tag] = true
    if at then
      check(at.tags and at.tags[c.tag], id .. ".clips[" .. i .. "]: tag '" .. tostring(c.tag) .. "' no existe en atlas_" .. a.sheet)
    end
  end
end
if def.agua and def.agua.sheet then
  local at = atlas(def.agua.sheet)
  used[def.agua.sheet] = used[def.agua.sheet] or {}
  used[def.agua.sheet][def.agua.tag] = true
  if at then check(at.tags and at.tags[def.agua.tag], "agua: tag '" .. tostring(def.agua.tag) .. "' no existe") end
end

for sheet in pairs(missing) do
  failures = failures + 1
  print("FAIL: falta scripts/cutscenes/atlas_" .. sheet .. ".lua (genera las hojas con tools/tilegen/cut_*.mjs)")
end

if failures > 0 then
  print(failures .. " fallos")
  os.exit(1)
end
print("cut_carrera_caballos_check OK")

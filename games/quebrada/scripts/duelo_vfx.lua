-- Efectos visuales de los duelos con leyendas (duelo.lua): particulas dibujadas con draw_rect_world (sin arte
-- nuevo; el color sale de cada duelo). Aura propia de cada figura, aparicion / desvanecimiento, destello al golpear,
-- aviso en el suelo antes de la embestida y estela de la embestida. Todo vive solo mientras dura la pelea.
-- Estilos (aura): "motas" (enfermera), "humo" (sombra), "hojas" (Tulevieja), "polvo" (camisa blanca).
-- Docs: games/quebrada/docs/duelos.md
local M = {}

local parts = {}   -- { x, y, vx, vy, t, life, s, c = {r,g,b}, g (gravedad), drag, fade = "out"|"flick" }
local swipes = {} -- machetazos: { x, y, a (angulo central), t, hit }
local acc = 0      -- reloj para las auras
local MAX = 220

local function rnd(a, b) return a + (b - a) * math.random() end

local function add(p)
  if #parts >= MAX then return end
  p.t = p.t or 0
  parts[#parts + 1] = p
end

function M.clear() parts, acc = {}, 0 end -- (los machetazos en curso se dejan terminar)

-- Estallido de n particulas desde (x, y); color c; velocidad max sp; vida lf; tamano s
function M.burst(x, y, n, c, sp, lf, s, grav)
  for _ = 1, n do
    local a = rnd(0, 6.2832)
    local v = rnd(sp * 0.3, sp)
    add({ x = x, y = y, vx = math.cos(a) * v, vy = math.sin(a) * v, life = rnd(lf * 0.6, lf), s = s or 2, c = c, g = grav or 0, drag = 2.2 })
  end
end

-- Anillo que se abre (n puntos que salen en circulo)
function M.ring(x, y, n, c, sp, lf)
  for i = 0, n - 1 do
    local a = i / n * 6.2832
    add({ x = x, y = y, vx = math.cos(a) * sp, vy = math.sin(a) * sp * 0.6, life = lf, s = 2, c = c, drag = 3.5 })
  end
end

-- Aparicion y desvanecimiento: anillo + estallido; el desvanecimiento sube como espiritus
function M.appear(x, y, c) M.ring(x, y - 8, 18, c, 120, 0.55); M.burst(x, y - 14, 14, { 255, 255, 255 }, 70, 0.6, 2) end
function M.vanish(x, y, c)
  M.ring(x, y - 8, 22, c, 150, 0.7)
  for _ = 1, 24 do
    add({ x = x + rnd(-10, 10), y = y - rnd(0, 26), vx = rnd(-14, 14), vy = rnd(-70, -30), life = rnd(0.7, 1.3), s = rnd(2, 3), c = c, drag = 0.5 })
  end
end

-- Golpe al enemigo: chispas blancas + color; fuerte = el ultimo golpe
function M.hit(x, y, c, big)
  M.burst(x, y - 14, big and 22 or 11, { 255, 255, 235 }, big and 170 or 120, 0.35, 2)
  M.burst(x, y - 14, big and 14 or 7, c, 90, 0.5, 3)
end

-- Golpe al jugador: sangre-chispas rojas
function M.hurt(x, y) M.burst(x, y - 14, 14, { 230, 60, 50 }, 140, 0.4, 2) end

-- Estela de la embestida: un fantasma que se desvanece donde estuvo la figura
function M.ghost(x, y, c) add({ x = x, y = y - 14, vx = 0, vy = 0, life = 0.28, s = 9, c = c, ghost = true }) end

-- Aura del estilo `style` alrededor de (x, y) (pies); `furia` la hace mas densa y mas viva. Llamar cada frame
function M.aura(style, x, y, dt, c, furia)
  acc = acc + dt
  local rate = furia and 0.045 or 0.1
  if acc < rate then return end
  acc = acc - rate
  if style == "motas" then
    add({ x = x + rnd(-10, 10), y = y - rnd(0, 30), vx = rnd(-6, 6), vy = rnd(-26, -10), life = rnd(0.7, 1.2), s = 2, c = c, fade = "flick" })
  elseif style == "humo" then
    add({ x = x + rnd(-8, 8), y = y - rnd(2, 20), vx = rnd(-10, 10), vy = rnd(-34, -14), life = rnd(0.5, 0.9), s = rnd(3, 5), c = c })
  elseif style == "lagrimas" then -- niebla del rio y lagrimas que caen de los ojos
    if math.random() < 0.5 then
      add({ x = x + rnd(-6, 6), y = y - 29, vx = rnd(-3, 3), vy = rnd(10, 24), life = rnd(0.6, 1.0), s = 2, c = { 150, 215, 255 }, g = 140 })
    else
      add({ x = x + rnd(-16, 16), y = y - rnd(0, 18), vx = rnd(-8, 8), vy = rnd(-14, -4), life = rnd(0.7, 1.2), s = rnd(4, 6), c = { 190, 215, 235 } })
    end
  elseif style == "hojas" then
    local a = rnd(0, 6.2832)
    add({ x = x + math.cos(a) * 22, y = y - 16 + math.sin(a) * 14, vx = -math.sin(a) * 40, vy = rnd(-10, 14), life = rnd(0.6, 1.1), s = 2, c = a > 3.1 and c or { 120, 90, 50 }, g = 20 })
  else -- polvo
    add({ x = x + rnd(-14, 14), y = y - rnd(0, 6), vx = rnd(-14, 14), vy = rnd(-18, -4), life = rnd(0.5, 0.9), s = 2, c = c })
  end
end

-- Aviso en el suelo antes de la embestida: linea que parpadea desde la figura en la direccion fijada
function M.telegraph(x, y, dx, dy, len, t, furia)
  local n = math.floor(len / 8)
  local on = (math.floor(t * 18) % 2 == 0)
  local a = on and 190 or 90
  for i = 1, n do
    local px, py = x + dx * i * 8, y + dy * i * 8
    draw_rect_world(px - 2, py - 2, 4, 4, 255, furia and 40 or 90, 40, a, true)
  end
  draw_rect_world(x - 6, y - 1, 12, 3, 255, 60, 40, a, true) -- marca bajo la figura
end

-- Machetazo: arco de acero que barre delante del jugador (visible aunque falte el sprite del motor).
-- (x, y) = pies del jugador; facing = "up"|"down"|"left"|"right"; hit = acerto (mas brillante, con chispas)
local ANG = { right = 0, down = 1.5708, left = 3.1416, up = -1.5708 }
local SWIPE_T = 0.2
function M.slash(x, y, facing, hit)
  swipes[#swipes + 1] = { x = x, y = y - 14, a = ANG[facing] or 0, t = 0, hit = hit }
  if hit then
    local a = ANG[facing] or 0
    M.burst(x + math.cos(a) * 30, y - 14 + math.sin(a) * 30, 8, { 255, 245, 200 }, 130, 0.3, 2)
  end
end

local function draw_swipes(dt)
  local keep = {}
  for _, w in ipairs(swipes) do
    w.t = w.t + dt
    if w.t < SWIPE_T then
      local k = w.t / SWIPE_T                       -- 0..1: avance del barrido
      local head = -1.15 + 2.3 * (1 - (1 - k) * (1 - k)) -- empieza rapido y frena
      for i = 0, 11 do                              -- cola: 12 puntos detras de la punta
        local ang = w.a + head - i * 0.11
        if ang >= w.a - 1.15 then
          local fade = (1 - i / 12) * (1 - k * 0.6)
          local a = math.floor(255 * fade * (w.hit and 1 or 0.7))
          for _, rad in ipairs({ 22, 25, 28, 31 }) do -- 4 anillos: filo blanco, borde de acero
            local px, py = w.x + math.cos(ang) * rad, w.y + math.sin(ang) * rad
            local edge = rad == 22 or rad == 31
            local sz = (edge and 2 or 3) * (0.6 + 0.4 * fade)
            if edge then draw_rect_world(px - sz / 2, py - sz / 2, sz, sz, 150, 190, 255, a, true)
            else draw_rect_world(px - sz / 2, py - sz / 2, sz, sz, 255, 255, 245, a, true) end
          end
        end
      end
      keep[#keep + 1] = w
    end
  end
  swipes = keep
end

-- Actualiza y dibuja (cada frame)
function M.update(dt)
  draw_swipes(dt)
  local alive = {}
  for _, p in ipairs(parts) do
    p.t = p.t + dt
    if p.t < p.life then
      if not p.ghost then
        local d = p.drag and math.max(0, 1 - p.drag * dt) or 1
        p.vx, p.vy = p.vx * d, p.vy * d + (p.g or 0) * dt
        p.x, p.y = p.x + p.vx * dt, p.y + p.vy * dt
      end
      local k = 1 - p.t / p.life
      local a = math.floor(255 * k)
      if p.fade == "flick" and math.floor(p.t * 20) % 2 == 0 then a = math.floor(a * 0.4) end
      if p.ghost then
        draw_rect_world(p.x - p.s / 2, p.y - p.s, p.s, p.s * 2, p.c[1], p.c[2], p.c[3], math.floor(110 * k), true)
      else
        local sz = p.s * (0.5 + 0.5 * k)
        draw_rect_world(p.x - sz / 2, p.y - sz / 2, sz, sz, p.c[1], p.c[2], p.c[3], a, true)
      end
      alive[#alive + 1] = p
    end
  end
  parts = alive
end

return M

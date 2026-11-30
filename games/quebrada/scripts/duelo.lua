-- Pelea generica contra una figura de leyenda (enfermera del Ebais, sombra de la escuela, Tulevieja, hombre de
-- camisa blanca). Es la pelea del simio (simio.lua) parametrizada con un duelo de duelos_data.lua: misma logica
-- (simio_logic.step), mismo machete con el clic, misma vida y mismo HUD. Una sola pelea a la vez.
-- Si el jugador no tiene machete se le presta mientras dura la pelea (flag duelo.machete_prestado).
-- Entrada del jugador: igual que simio.lua (soltar SIEMPRE el override antes de dialogue.start y fade.start_out).
-- Docs: games/quebrada/docs/duelos.md
local ws = require("world_state")
local tod = require("time_of_day")
local fade = require("fade")
local dialogue = require("dialogue")
local npc = require("npc_placeholder")
local logic = require("simio_logic")
local data = require("duelos_data")
local fx = require("duelo_vfx")
local simio = require("simio") -- su require fija el global machete_hook; mas abajo lo repartimos

local BASE = logic.CONFIG
local M = {}

local D, CFG, st = nil, nil, nil   -- duelo actual, config y estado logico (nil = no hay pelea)
local ent, light = nil, nil
local vfx = {}
local held_fn, saved_input = nil, nil
local knock_t, knock_dx, knock_dy = 0, 0, 0
local flash, notice, notice_left = 0, "", 0
local slash_pending = false
local stage = nil           -- "lost" | "rearm"
local rearm_id, retry_at = nil, nil
local telegraph = false
local hit_flash, hit_pop = 0, nil
local was_furia, ghost_t = false, 0
local amb_h, beat_h = nil, nil   -- bucle de ambiente tenso de la leyenda y latido con poca vida
local won_cb = nil          -- fn(id) al vencer (la pone duelos.lua)

local STUB = function() return 0, 0, false end
local KNOCK = function() return knock_dx, knock_dy, true end

local function story_open()
  local ok, s = pcall(require, "story")
  return ok and s.is_open() or false
end

local function hold(fn)
  if not player_walker then return false end
  if held_fn == nil then
    if dialogue.is_open() or story_open() then return false end
    saved_input = player_walker.input
  end
  player_walker.input = fn
  held_fn = fn
  return true
end

local function release()
  if held_fn and player_walker and player_walker.input == held_fn then player_walker.input = saved_input end
  held_fn, saved_input = nil, nil
end

-- Efecto de sonido del duelo (assetId duelo_<nombre>); nunca falla si falta el sonido
local function sfx(name, vol)
  pcall(play_sound, "duelo_" .. name, { volume = vol or 0.8, bus = "sfx" })
end
function M.sfx(name, vol) sfx(name, vol) end

function M.say(text, secs) notice, notice_left = text, secs or 2 end

local function label() return (D and D.label) or "¿...?" end

local function spawn_figure()
  ent = npc.spawn({ id = D.sprite, x = st.sx - 12, y = st.sy - 34, dir = "down" })
  local c = D.light or { 255, 255, 255 }
  light = add_light(st.sx, st.sy - 14, 46, c[1], c[2], c[3], 0.5)
  if light and light <= 0 then light = nil end
end

-- Devuelve el machete prestado (solo si no es del jugador de verdad)
local function give_back_machete()
  if not ws.has("duelo.machete_prestado") then return end
  ws.set("duelo.machete_prestado", nil)
  pcall(function() require("tools").take("machete") end)
end

local function stop_loops()
  for _, h in ipairs({ amb_h or 0, beat_h or 0 }) do
    if h ~= 0 then pcall(stop_sound, h, 500) end
  end
  amb_h, beat_h = nil, nil
end

local function destroy()
  stop_loops()
  if ent then pcall(destroy_entity, ent) end
  if light then pcall(remove_light, light) end
  for _, v in ipairs(vfx) do pcall(destroy_entity, v.e) end
  ent, light, vfx, st, telegraph = nil, nil, {}, nil, false
  hit_flash, hit_pop = 0, nil
  if ws.has("mona.battle") and not simio.is_fighting() then ws.set("mona.battle", nil) end
  give_back_machete()
end

local function effect(tag, x, y, flip)
  local e = create_entity()
  add_transform(e, x, y, 1, 1, 0)
  add_sprite(e, "vfx_machete", 32, 32)
  add_animation_atlas(e, "vfx_machete", tag, false)
  if flip and set_sprite_flip then set_sprite_flip(e, true) end
  vfx[#vfx + 1] = { e = e, t = 0.3 }
end

-- ---- API ----
function M.is_fighting() return st ~= nil or stage == "rearm" or stage == "lost" end
function M.current_id() return D and D.id or nil end
function M.on_won(fn) won_cb = fn end

-- El machete (tools.lua) pide un golpe. true = habra golpe
function M.attack()
  if not st or st.phase == "appear" or st.phase == "flee" or st.slash_cd > 0 then return false end
  slash_pending = true
  return true
end
-- El machete tiene UN gancho global: reparte entre la pelea del simio y la de los duelos
machete_hook = function()
  if simio.is_fighting() then return simio.attack() end
  return M.attack()
end

function M.reset()
  release()
  destroy()
  fx.clear()
  stage, slash_pending, knock_t, rearm_id, D = nil, false, 0, nil, nil
end

-- id: duelo de duelos_data; short = reintento (sin dialogo largo); (px, py) pies del jugador (arena dinamica)
function M.start(id, short, px, py)
  local d = data.def(id)
  if not d then print("[duelo] duelo desconocido: " .. tostring(id)); return false end
  release()
  destroy()
  D = d
  fx.clear()
  was_furia, ghost_t = false, 0
  if not px then
    local ex, ey = get_position(player_entity)
    px, py = ex + 12, ey + 32
  end
  CFG = data.fight_cfg(BASE, d, px, py)
  -- punto de retorno del jugador al reintentar: el fijo del duelo o donde empezo (arena dinamica)
  retry_at = d.retry or { x = px - 12, y = py - 32, facing = "down" }
  ws.set("mona.battle", true)
  local tools = require("tools")
  if not tools.has("machete") then
    tools.give("machete")
    ws.set("duelo.machete_prestado", true)
  end
  pcall(function() tools.select_id("machete") end)
  local sx, sy = data.spawn_at(d, px, py)
  st = logic.new(CFG, sx, sy)
  st.dir = d.appear_dy > 0 and "down" or "up"
  spawn_figure()
  fx.appear(sx, sy, d.light or { 255, 255, 255 })
  slash_pending, stage = false, nil
  sfx(d.id .. "_aparece", 0.9)
  pcall(function() require("leyendas").mark_seen(d.id) end) -- album de leyendas: ya la vi
  local ok, h = pcall(play_sound, "duelo_amb_" .. d.id, { loop = true, volume = 0.6, bus = "ambience" })
  if ok and h and h ~= 0 then amb_h = h end
  if short then
    M.say("(Otra vez...)", 2.5)
  else
    dialogue.start(dialogue.scripts[d.intro])
  end
  return true
end

local function retry()
  local id = D and D.id
  release()
  destroy()
  if player_entity and player_walker and retry_at then
    set_position(player_entity, retry_at.x, retry_at.y)
    set_velocity(player_entity, 0, 0)
    player_walker:set_facing(retry_at.facing)
    player_walker.cam_state = {}
  end
  stage, rearm_id = "rearm", id
  fade.start_in()
end

local function win()
  local d = D
  if st then fx.vanish(st.sx, st.sy, d.light or { 255, 255, 255 }) end
  release()
  destroy()
  ws.set("duelo." .. d.id .. ".vencido", true)
  sfx(d.id .. "_huye", 0.9)
  sfx("vence", 0.7)
  local function done()
    if won_cb then pcall(won_cb, d.id) else pcall(function() require("save").autosave() end) end
  end
  if not dialogue.start(dialogue.scripts[d.win], { on_end = done }) then done() end
  D = nil
end

-- ---- HUD ----
local function draw_box(text, y, r, g, b)
  local sw = get_screen_size()
  local w, lh = measure_text(text, "default") + 16, get_line_height("default") + 6
  local x = math.floor((sw - w) / 2)
  draw_rect(x, y, w, lh, 10, 10, 20, 220, true)
  draw_rect(x, y, w, lh, r, g, b, 255, false)
  draw_text(x + 8, y + 3, text, "default", r, g, b, 255)
end

local function draw_hud()
  local sw, sh = get_screen_size()
  if flash > 0 then draw_rect(0, 0, sw, sh, 150, 0, 0, math.floor(120 * math.min(1, flash / 0.5)), true) end
  if notice_left > 0 then draw_box(notice, 90, 255, 200, 130) end
  if not st then return end
  -- ambiente tenso: vineta oscura que se cierra, con un tinte de la leyenda y parpadeos de luz (enfermera, sombra)
  do
    local c = D.light or { 255, 255, 255 }
    local k = logic.furia(st, CFG) and 1.35 or 1
    for i = 0, 3 do
      local th, a = 14 + i * 14, math.floor((70 - i * 15) * k)
      draw_rect(0, 0, sw, th, 0, 0, 0, a, true); draw_rect(0, sh - th, sw, th, 0, 0, 0, a, true)
      draw_rect(0, 0, th, sh, 0, 0, 0, a, true); draw_rect(sw - th, 0, th, sh, 0, 0, 0, a, true)
    end
    draw_rect(0, 0, sw, sh, math.floor(c[1] / 10), math.floor(c[2] / 10), math.floor(c[3] / 10), 22, true)
    if (D.id == "sombra" or D.id == "enfermera") and math.sin(st.t * 9) * math.sin(st.t * 5.3) > 0.9 then
      draw_rect(0, 0, sw, sh, 0, 0, 0, 90, true) -- la luz parpadea
    end
  end
  if ent and get_camera_position then
    local cx, cy = get_camera_position()
    local bx, by = math.floor(st.sx - cx - 18), math.floor(st.sy - cy - 52)
    draw_rect(bx - 1, by - 1, 38, 7, 10, 10, 20, 230, true)
    draw_rect(bx, by, math.floor(36 * math.max(0, st.hp) / CFG.simio_hp), 5, 220, 70, 60, 255, true)
    draw_rect(bx - 1, by - 1, 38, 7, 235, 225, 200, 255, false)
    if hit_pop then
      local k = 1 - hit_pop.t / 0.6
      draw_text(math.floor(hit_pop.x - cx), math.floor(hit_pop.y - cy - k * 16), "-1", "default", 255, 230, 120, 255)
    end
  end
  if logic.furia(st, CFG) then -- furia: borde rojo que late
    local a = 70 + math.floor(50 * math.sin(st.t * 8))
    draw_rect(0, 0, sw, 3, 220, 40, 30, a, true); draw_rect(0, sh - 3, sw, 3, 220, 40, 30, a, true)
    draw_rect(0, 0, 3, sh, 220, 40, 30, a, true); draw_rect(sw - 3, 0, 3, sh, 220, 40, 30, a, true)
  end
  for i = 1, CFG.player_hp do
    local on = i <= st.php
    draw_rect(8 + (i - 1) * 10, 8, 8, 8, on and 220 or 60, on and 50 or 50, on and 50 or 60, 255, true)
  end
  local w = 120
  local x = math.floor((sw - w) / 2)
  local lab = label()
  draw_text(math.floor((sw - measure_text(lab, "default")) / 2), 58, lab, "default", 255, 140, 120, 255)
  draw_rect(x, 70, w, 5, 40, 30, 30, 230, true)
  draw_rect(x, 70, math.floor(w * math.max(0, st.hp) / CFG.simio_hp), 5, 220, 70, 60, 255, true)
  draw_rect(x, 70, w, 5, 235, 225, 200, 255, false)
end

-- ---- cada frame (duelos.tick) ----
function M.tick(dt)
  if flash > 0 then flash = flash - dt end
  if notice_left > 0 then notice_left = notice_left - dt end
  if hit_pop then hit_pop.t = hit_pop.t + dt; if hit_pop.t >= 0.6 then hit_pop = nil end end
  if hit_flash > 0 then
    hit_flash = hit_flash - dt
    if hit_flash <= 0 and ent and not telegraph then set_text_color(ent, 255, 140, 120, 255) end
  end
  local alive = {}
  for _, v in ipairs(vfx) do
    v.t = v.t - dt
    if v.t <= 0 then pcall(destroy_entity, v.e) else alive[#alive + 1] = v end
  end
  vfx = alive
  fx.update(dt)
  if not player_entity then return end
  if stage == "rearm" then
    if not fade.is_active() and not tod.is_busy() then
      local id = rearm_id
      stage, rearm_id = nil, nil
      M.start(id, true)
    end
    return
  end
  if stage == "lost" then return end
  if held_fn == KNOCK then
    knock_t = knock_t - dt
    if knock_t <= 0 then release() end
  end
  if not st then
    if notice_left > 0 and fade.alpha() <= 0 then draw_box(notice, 90, 255, 200, 130) end -- avisos tras huir
    return
  end

  local px, py = get_position(player_entity)
  px, py = px + 12, py + 32
  local blocked = tod.is_busy() or fade.is_active()
  local paused = dialogue.is_open() or story_open() or ws.has("libreta.open")
  if fade.alpha() <= 0 and not dialogue.is_open() then draw_hud() end
  if blocked then return end
  local mover = st.phase == "appear" or st.phase == "flee"
  if paused and not mover then slash_pending = false; return end

  local do_slash = slash_pending and not paused
  slash_pending = false
  local facing = player_walker and player_walker:get_facing() or "down"
  if do_slash and get_mouse_world_position then
    local mx, my = get_mouse_world_position()
    if mx and (math.abs(mx - px) > 4 or math.abs(my - (py - 8)) > 4) then
      facing = logic.dir_name(mx - px, my - (py - 8))
      if player_walker then player_walker:set_facing(facing) end
    end
  end
  local evs = logic.step(st, CFG, dt, { px = px, py = py, slash = do_slash, facing = facing })
  -- efectos continuos: aura, aviso de la embestida, estela, y el cambio a furia
  local col = D.light or { 255, 255, 255 }
  local furia = logic.furia(st, CFG)
  fx.aura(D.aura or "polvo", st.sx, st.sy, dt, col, furia)
  if st.phase == "windup" then fx.telegraph(st.sx, st.sy, st.ldx, st.ldy, CFG.lunge_speed * CFG.lunge_time, st.t, furia) end
  if st.phase == "lunge" then
    ghost_t = ghost_t - dt
    if ghost_t <= 0 then ghost_t = 0.035; fx.ghost(st.sx, st.sy, col) end
  end
  if furia and not was_furia then
    fx.ring(st.sx, st.sy - 10, 26, { 255, 70, 50 }, 190, 0.7)
    M.say("¡Se enfureció!", 1.6)
    sfx(D.id .. "_furia", 1.0)
  end
  was_furia = furia
  -- latido con una o dos vidas
  if st.php <= 2 then
    if not beat_h or not is_playing(beat_h) then
      local ok2, hb = pcall(play_sound, "duelo_latido", { volume = st.php <= 1 and 0.9 or 0.6, bus = "sfx" })
      beat_h = (ok2 and hb and hb ~= 0) and hb or nil
    end
  end

  if ent then
    set_position(ent, st.sx - 12, st.sy - 34)
    local moving = st.phase == "appear" or st.phase == "chase" or st.phase == "lunge" or st.phase == "flee"
    play_animation(ent, (moving and "walk_" or "idle_") .. st.dir, true)
    if telegraph and st.phase ~= "windup" then
      telegraph = false
      set_text(ent, label()); set_text_color(ent, 255, 140, 120, 255)
    end
  end
  if light then set_light(light, { x = st.sx, y = st.sy - 14 }) end

  local vx, vy = logic.facing_vec(facing)
  for _, e in ipairs(evs) do
    if e == "windup" and ent then
      telegraph = true
      fx.burst(st.sx, st.sy - 30, 6, { 255, 90, 60 }, 60, 0.35, 2)
      sfx("aviso", 0.55)
      set_text(ent, "!!"); set_text_color(ent, 255, 60, 40, 255)
    elseif e == "simio_hit" then
      effect("hit", st.sx - 16, st.sy - 33)
      fx.hit(st.sx, st.sy, col, st.hp <= 0)
      sfx("golpe", 0.9)
      M.say("¡Le diste!", 1)
      hit_pop = { t = 0, x = st.sx - 4, y = st.sy - 40 }
      hit_flash = 0.15
      if ent then set_text_color(ent, 255, 255, 255, 255) end
    elseif e == "simio_down" then
      M.say("¡Lo tumbaste!", 2)
    elseif e == "player_hit" then
      knock_dx, knock_dy, knock_t = st.kdx, st.kdy, CFG.knock_time
      hold(KNOCK)
      flash = 0.5
      fx.hurt(px, py)
      sfx("herido", 0.9)
      M.say("¡Te alcanzó!", 1.2)
    elseif e == "player_down" then
      release()
      hold(STUB)
      stage = "lost"
      fade.start_out(retry)
    elseif e == "gone" then
      win()
      return
    end
    if e == "miss" then sfx("falla", 0.7) end
    if e == "simio_hit" or e == "miss" then
      fx.slash(px, py, facing, e == "simio_hit")
      effect("slash", px + vx * 22 - 16, py - 8 + vy * 22 - 16, facing == "left")
    end
  end

  -- huir de la pelea: se reinicia sin bloquear nada (duelos.lua volvera a empezarla al re-entrar)
  if st and (st.phase == "chase" or st.phase == "windup" or st.phase == "lunge" or st.phase == "recover" or st.phase == "stagger")
      and not logic.leashed(CFG, px, py) then
    M.reset()
    M.say("(Se esfumó entre las sombras...)", 3)
  end
end

return M

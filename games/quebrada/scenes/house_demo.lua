-- Demo de puertas, interiores y zonas (issue #62): interior de la casa.
-- WASD o flechas para andar, Shift corre, E / Enter interactua con la puerta,
-- F alterna el flag unlock.house.chayo (depuracion), 0 vuelve a la escena principal,
-- N alterna dia / noche (ambiente, issue #65; al amanecer pasa al dia siguiente, issue #70), F3 abre el overlay de flags y misiones (issue #51).
-- Mama tiene la historia "El chequelo" (issue #68): E la escucha; Espacio pausa, Retroceso o Q detienen.
-- Pensado para 480x270 logico (pixel_perfect). Teclas SDL: Right 1073741903,
-- Left 1073741904, Down 1073741905, Up 1073741906, LShift 1073742049, RShift 1073742053.
scene = {
    sprites = {
        [0] =
        { assetId = "hero", filePath = "sprites/hero.png", atlas = "sprites/hero.json" },
        { assetId = "dummy", filePath = "sprites/dummy.png", atlas = "sprites/dummy.json" },
        -- Personajes (tools/tilegen/chars_cast.mjs): npc_pj es el jugador
        { assetId = "npc_pj", filePath = "sprites/npc_pj.png", atlas = "sprites/npc_pj.json" },
        { assetId = "hallazgos", filePath = "sprites/hallazgos.png" }, -- huevos de pascua (hallazgos.lua)
        { assetId = "hallazgos_sil", filePath = "sprites/hallazgos_sil.png" }, -- siluetas del album de la libreta
        { assetId = "leyendas", filePath = "sprites/leyendas.png" }, -- retratos del album de leyendas
        { assetId = "leyendas_sil", filePath = "sprites/leyendas_sil.png" },
        { assetId = "npc_mama", filePath = "sprites/npc_mama.png", atlas = "sprites/npc_mama.json" },
        { assetId = "npc_papa", filePath = "sprites/npc_papa.png", atlas = "sprites/npc_papa.json" },
        { assetId = "npc_abuela_paula", filePath = "sprites/npc_abuela_paula.png", atlas = "sprites/npc_abuela_paula.json" },
        { assetId = "npc_abuelo_pepe", filePath = "sprites/npc_abuelo_pepe.png", atlas = "sprites/npc_abuelo_pepe.json" },
        { assetId = "npc_abuela_ana", filePath = "sprites/npc_abuela_ana.png", atlas = "sprites/npc_abuela_ana.json" },
        { assetId = "npc_maria", filePath = "sprites/npc_maria.png", atlas = "sprites/npc_maria.json" },
        { assetId = "npc_lito", filePath = "sprites/npc_lito.png", atlas = "sprites/npc_lito.json" },
        { assetId = "npc_enrique", filePath = "sprites/npc_enrique.png", atlas = "sprites/npc_enrique.json" },
        { assetId = "npc_vecino", filePath = "sprites/npc_vecino.png", atlas = "sprites/npc_vecino.json" },
        { assetId = "npc_lencho", filePath = "sprites/npc_lencho.png", atlas = "sprites/npc_lencho.json" },
        { assetId = "npc_henry", filePath = "sprites/npc_henry.png", atlas = "sprites/npc_henry.json" },
        { assetId = "npc_tina", filePath = "sprites/npc_tina.png", atlas = "sprites/npc_tina.json" },
        { assetId = "npc_tio", filePath = "sprites/npc_tio.png", atlas = "sprites/npc_tio.json" },
        { assetId = "npc_simio", filePath = "sprites/npc_simio.png", atlas = "sprites/npc_simio.json" },
        { assetId = "cut_camisa_bg", filePath = "sprites/cut_camisa_bg.png" },
        { assetId = "cut_camisa_fg", filePath = "sprites/cut_camisa_fg.png" },
        { assetId = "cut_agua", filePath = "sprites/cut_agua.png" },
        { assetId = "cut_props", filePath = "sprites/cut_props.png" },
        { assetId = "cut_ui", filePath = "sprites/cut_ui.png" },
        { assetId = "cut_enrique", filePath = "sprites/cut_enrique.png" },
        { assetId = "cut_hombre", filePath = "sprites/cut_hombre.png" },
        { assetId = "cut_yegua", filePath = "sprites/cut_yegua.png" },
        { assetId = "cut_potranca", filePath = "sprites/cut_potranca.png" },
        { assetId = "cut_ternera", filePath = "sprites/cut_ternera.png" },
        { assetId = "cut_mono_bg", filePath = "sprites/cut_mono_bg.png" },
        { assetId = "cut_mono_fg", filePath = "sprites/cut_mono_fg.png" },
        { assetId = "cut_mono_brisa", filePath = "sprites/cut_mono_brisa.png" },
        { assetId = "cut_papa", filePath = "sprites/cut_papa.png" },
        { assetId = "cut_simio", filePath = "sprites/cut_simio.png" },
        { assetId = "cut_cm_bg", filePath = "sprites/cut_cm_bg.png" },
        { assetId = "cut_cm_fg", filePath = "sprites/cut_cm_fg.png" },
        { assetId = "cut_cm_props", filePath = "sprites/cut_cm_props.png" },
        { assetId = "cut_parcelero", filePath = "sprites/cut_parcelero.png" },
        { assetId = "cut_cm_mono", filePath = "sprites/cut_cm_mono.png" },
        { assetId = "cut_cm_fauna", filePath = "sprites/cut_cm_fauna.png" },
        { assetId = "cut_cc_bg", filePath = "sprites/cut_cc_bg.png" }, -- cinematica La carrera de caballos (cut_carrera_caballos.lua)
        { assetId = "cut_cc_fg", filePath = "sprites/cut_cc_fg.png" },
        { assetId = "cut_cc_noche", filePath = "sprites/cut_cc_noche.png" },
        { assetId = "cut_cc_rio", filePath = "sprites/cut_cc_rio.png" },
        { assetId = "cut_cc_niebla", filePath = "sprites/cut_cc_niebla.png" },
        { assetId = "cut_cc_luz", filePath = "sprites/cut_cc_luz.png" },
        { assetId = "cut_cc_props", filePath = "sprites/cut_cc_props.png" },
        { assetId = "cut_cc_jinete", filePath = "sprites/cut_cc_jinete.png" },
        { assetId = "cut_cc_gente", filePath = "sprites/cut_cc_gente.png" },
        { assetId = "cut_cc_guilas", filePath = "sprites/cut_cc_guilas.png" },
        { assetId = "cut_cc_figura", filePath = "sprites/cut_cc_figura.png" },
    },
    fonts = {
        [0] =
        { fontId = "default", filePath = "@common/fonts/DejaVuSansMono.ttf", fontSize = 13 },
        { fontId = "dialogue", filePath = "@common/fonts/DejaVuSansMono.ttf", fontSize = 20 },
    },
    -- Pasos por superficie y ambiente de la casa (issue #65)
    sounds = {
        [0] =
        { assetId = "step_lastre_walk", filePath = "sounds/sfx/sfx_step_lastre_walk.mp3" },
        { assetId = "step_lastre_run", filePath = "sounds/sfx/sfx_step_lastre_run.mp3" },
        { assetId = "step_zacate_walk", filePath = "sounds/sfx/sfx_step_zacate_walk.mp3" },
        { assetId = "step_zacate_run", filePath = "sounds/sfx/sfx_step_zacate_run.mp3" },
        { assetId = "step_madera_walk", filePath = "sounds/sfx/sfx_step_madera_walk.mp3" },
        { assetId = "step_madera_run", filePath = "sounds/sfx/sfx_step_madera_run.mp3" },
        { assetId = "step_concreto_walk", filePath = "sounds/sfx/sfx_step_concreto_walk.mp3" },
        { assetId = "step_concreto_run", filePath = "sounds/sfx/sfx_step_concreto_run.mp3" },
        { assetId = "amb_casa_day", filePath = "sounds/amb/amb_casa_day.mp3", stream = true },
        { assetId = "amb_casa_night", filePath = "sounds/amb/amb_casa_night.mp3", stream = true },
        { assetId = "sfx_libreta_new", filePath = "sounds/sfx/sfx_new.mp3" }, -- aviso "Nuevo" (issue #80)
        -- Grabacion completa de la leyenda (issue #68): en streaming
        { assetId = "story_come_monos", filePath = "sounds/stories/come-mono.mp3", stream = true },
        { assetId = "story_camisa_blanca", filePath = "sounds/stories/camisa-blanca.mp3", stream = true },
        { assetId = "story_mono", filePath = "sounds/stories/mono.mp3", stream = true },
        { assetId = "story_carrera_caballos", filePath = "sounds/stories/carrera-caballos.mp3", stream = true },
    },
    keys = {
        [0] =
        { name = "walk_up", key = 119 },    -- w
        { name = "walk_up_alt", key = 1073741906 },
        { name = "walk_down", key = 115 },  -- s
        { name = "walk_down_alt", key = 1073741905 },
        { name = "walk_left", key = 97 },   -- a
        { name = "walk_left_alt", key = 1073741904 },
        { name = "walk_right", key = 100 }, -- d
        { name = "walk_right_alt", key = 1073741903 },
        { name = "run", key = 1073742049 },
        { name = "run_alt", key = 1073742053 },
        { name = "interact", key = 101 },   -- e
        { name = "interact_alt", key = 13 }, -- Enter
        { name = "debug_toggle", key = 102 }, -- f
        { name = "back", key = 48 },        -- 0
        { name = "toggle_time", key = 110 }, -- n: dia / noche
        { name = "tool1", key = 49 },  -- 1-4: elegir herramienta (issue #53)
        { name = "tool2", key = 50 },
        { name = "tool3", key = 51 },
        { name = "tool4", key = 52 },
        { name = "debug_overlay", key = 1073741884 }, -- F3: overlay de flags y misiones
        { name = "help", key = 1073741882 }, -- F1: ayuda de controles (scripts/tutorial.lua)
        { name = "reset_game", key = 1073741893 }, -- F12: reiniciar toda la partida (con confirmacion, scripts/reset_game.lua)
        { name = "reset_cancel", key = 27 }, -- Esc: cancelar el reinicio
        { name = "libreta", key = 9 },       -- Tab: libreta (issue #80)
        { name = "libreta_alt", key = 108 }, -- l
        { name = "story_pause", key = 32 },      -- Espacio: pausa / reanudar la historia
        { name = "story_stop", key = 8 },        -- Retroceso: detener (Esc cierra el motor)
        { name = "story_stop_alt", key = 113 },  -- q
        { name = "story_view", key = 118 },      -- v: cinematica / overlay clasico
        { name = "story_subs", key = 99 },       -- c: subtitulos on/off
    },
    -- Clic izquierdo = usar la herramienta elegida (antes tecla X; el nombre de accion sigue siendo tool_use)
    mouse = {
        [0] =
        { name = "tool_use", button = 1 },
    },
    entities = {
        [0] =
        {
            -- Entidad auxiliar: controlador de mapa (puertas, zonas, fundido)
            components = {
                transform = { position = { x = 0, y = 0 } },
                script = { path = "scripts/house_scene.lua" },
            },
        },
        {
            components = {
                transform = { position = { x = 88, y = 104 }, scale = { x = 1, y = 1 } },
                rigid_body = {},
                sprite = { assetId = "npc_pj", width = 24, height = 38 },
                animation = { atlas = "npc_pj", tag = "idle_down" },
                box_collider = { width = 14, height = 8, offset_x = 5, offset_y = 28, solid = true, mover = true },
                script = { path = "scripts/house_player.lua" },
            },
        },
    },
}

-- (TOP_PAD = 93: el heroe nace en y = 300 + 93 * 16 = 1788 px; el rio y su tierra norte se agregaron arriba, ver docs/rio.md.)
-- (LEFT_PAD = 255: el heroe nace en la puerta de la iglesia, desplazada 255 tiles = 4080 px a la derecha del layout original; el monte esta 500 m = 250 tiles al este, a la izquierda.)
-- Zona 1 (issue #78): maps/zona1.tmx, reconstruida elemento por elemento. Base actual: la iglesia
-- y su calle de adoquin de 100 m (1 tile = 1 m). El resto (casas, cafetal, ...) lo coloca el usuario.
-- ESCENA PRINCIPAL del juego (la que arranca `make run-quebrada`): el pueblo Quebrada Grande.
-- Controlador: scripts/zona1_scene.lua; jugador sin limites de camara fijos: zona1_player.lua.
-- Al abrir el juego se continua la partida guardada si existe; tecla 8 = nueva partida. Tecla 7 continua la partida guardada; tecla z reinicia con el atajo de la noche del chequelo.
-- (Texto original de town_demo.lua:) Demo de puertas, interiores y zonas (issue #62): el barrio.
-- WASD o flechas para andar, Shift corre, E / Enter interactua con la puerta,
-- F alterna el flag unlock.house.chayo (depuracion), 0 vuelve a la escena principal,
-- N alterna dia / noche (ambiente, issue #65; al amanecer pasa al dia siguiente, issue #70), F3 abre el overlay de flags y misiones (issue #51).
-- G enciende / apaga el foco del jugador (issue #67).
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
        { assetId = "npc_enfermera", filePath = "sprites/npc_enfermera.png", atlas = "sprites/npc_enfermera.json" },
        { assetId = "npc_sombra", filePath = "sprites/npc_sombra.png", atlas = "sprites/npc_sombra.json" },
        { assetId = "npc_tulevieja", filePath = "sprites/npc_tulevieja.png", atlas = "sprites/npc_tulevieja.json" },
        { assetId = "npc_camisa", filePath = "sprites/npc_camisa.png", atlas = "sprites/npc_camisa.json" },
        { assetId = "npc_llorona", filePath = "sprites/npc_llorona.png", atlas = "sprites/npc_llorona.json" },
        { assetId = "vfx_luz", filePath = "sprites/vfx_luz.png", atlas = "sprites/vfx_luz.json" },
        { assetId = "vfx_machete", filePath = "sprites/vfx_machete.png", atlas = "sprites/vfx_machete.json" }, -- golpe del machete (simio.lua)
        { assetId = "cut_camisa_bg", filePath = "sprites/cut_camisa_bg.png" },
        { assetId = "cut_camisa_fg", filePath = "sprites/cut_camisa_fg.png" },
        { assetId = "cut_agua", filePath = "sprites/cut_agua.png" },
        { assetId = "cut_props", filePath = "sprites/cut_props.png" },
        { assetId = "cut_ui", filePath = "sprites/cut_ui.png" },
        { assetId = "map_zona1", filePath = "sprites/map_zona1.png" }, -- mapa del mundo (worldmap.lua)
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
    -- Pasos por superficie (issue #65) y ambiente por zona/hora (issue #65)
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
        -- Bucles de ambiente: en streaming (solo se decodifican al sonar)
        { assetId = "amb_pueblo_day", filePath = "sounds/amb/amb_pueblo_day.mp3", stream = true },
        -- efectos de los duelos con leyendas (tools/tilegen/sfx_duelos.mjs, duelo.lua)
        { assetId = "duelo_golpe", filePath = "sounds/sfx/sfx_duelo_golpe.mp3" },
        { assetId = "duelo_falla", filePath = "sounds/sfx/sfx_duelo_falla.mp3" },
        { assetId = "duelo_herido", filePath = "sounds/sfx/sfx_duelo_herido.mp3" },
        { assetId = "duelo_vence", filePath = "sounds/sfx/sfx_duelo_vence.mp3" },
        { assetId = "duelo_enfermera_aparece", filePath = "sounds/sfx/sfx_duelo_enfermera_aparece.mp3" },
        { assetId = "duelo_enfermera_huye", filePath = "sounds/sfx/sfx_duelo_enfermera_huye.mp3" },
        { assetId = "duelo_sombra_aparece", filePath = "sounds/sfx/sfx_duelo_sombra_aparece.mp3" },
        { assetId = "duelo_sombra_huye", filePath = "sounds/sfx/sfx_duelo_sombra_huye.mp3" },
        { assetId = "duelo_tulevieja_llanto", filePath = "sounds/sfx/sfx_duelo_tulevieja_llanto.mp3" },
        { assetId = "duelo_tulevieja_aparece", filePath = "sounds/sfx/sfx_duelo_tulevieja_aparece.mp3" },
        { assetId = "duelo_tulevieja_huye", filePath = "sounds/sfx/sfx_duelo_tulevieja_huye.mp3" },
        { assetId = "duelo_camisa_aparece", filePath = "sounds/sfx/sfx_duelo_camisa_aparece.mp3" },
        { assetId = "duelo_camisa_huye", filePath = "sounds/sfx/sfx_duelo_camisa_huye.mp3" },
        { assetId = "duelo_amb_enfermera", filePath = "sounds/sfx/sfx_duelo_amb_enfermera.mp3", stream = true },
        { assetId = "duelo_amb_sombra", filePath = "sounds/sfx/sfx_duelo_amb_sombra.mp3", stream = true },
        { assetId = "duelo_amb_tulevieja", filePath = "sounds/sfx/sfx_duelo_amb_tulevieja.mp3", stream = true },
        { assetId = "duelo_amb_camisa", filePath = "sounds/sfx/sfx_duelo_amb_camisa.mp3", stream = true },
        { assetId = "duelo_latido", filePath = "sounds/sfx/sfx_duelo_latido.mp3" },
        { assetId = "duelo_aviso", filePath = "sounds/sfx/sfx_duelo_aviso.mp3" },
        { assetId = "duelo_enfermera_furia", filePath = "sounds/sfx/sfx_duelo_enfermera_furia.mp3" },
        { assetId = "duelo_sombra_furia", filePath = "sounds/sfx/sfx_duelo_sombra_furia.mp3" },
        { assetId = "duelo_tulevieja_furia", filePath = "sounds/sfx/sfx_duelo_tulevieja_furia.mp3" },
        { assetId = "duelo_camisa_furia", filePath = "sounds/sfx/sfx_duelo_camisa_furia.mp3" },
        { assetId = "duelo_simio_aparece", filePath = "sounds/sfx/sfx_duelo_simio_aparece.mp3" },
        { assetId = "duelo_simio_huye", filePath = "sounds/sfx/sfx_duelo_simio_huye.mp3" },
        { assetId = "duelo_simio_furia", filePath = "sounds/sfx/sfx_duelo_simio_furia.mp3" },
        -- La Llorona: el audio de sounds/llorona.mp3 es su ambiente; el resto se genero con sfx_duelos.mjs
        { assetId = "duelo_amb_llorona", filePath = "sounds/llorona.mp3", stream = true },
        { assetId = "duelo_llorona_llanto", filePath = "sounds/sfx/sfx_duelo_llorona_llanto.mp3" },
        { assetId = "duelo_llorona_aparece", filePath = "sounds/sfx/sfx_duelo_llorona_aparece.mp3" },
        { assetId = "duelo_llorona_huye", filePath = "sounds/sfx/sfx_duelo_llorona_huye.mp3" },
        { assetId = "duelo_llorona_furia", filePath = "sounds/sfx/sfx_duelo_llorona_furia.mp3" },
        { assetId = "duelo_amb_simio", filePath = "sounds/sfx/sfx_duelo_amb_simio.mp3", stream = true },
        { assetId = "sfx_libreta_new", filePath = "sounds/sfx/sfx_new.mp3" }, -- aviso "Nuevo" (issue #80)
        -- Grabacion de la leyenda para volver a oirla desde la libreta (issue #80)
        { assetId = "story_come_monos", filePath = "sounds/stories/come-mono.mp3", stream = true },
        { assetId = "story_camisa_blanca", filePath = "sounds/stories/camisa-blanca.mp3", stream = true },
        { assetId = "story_mono", filePath = "sounds/stories/mono.mp3", stream = true },
        { assetId = "story_carrera_caballos", filePath = "sounds/stories/carrera-caballos.mp3", stream = true },
        { assetId = "amb_pueblo_night", filePath = "sounds/amb/amb_pueblo_night.mp3", stream = true },
        { assetId = "amb_monte_day", filePath = "sounds/amb/amb_monte_day.mp3", stream = true },
        { assetId = "amb_monte_night", filePath = "sounds/amb/amb_monte_night.mp3", stream = true },
        { assetId = "amb_quebrada_day", filePath = "sounds/amb/amb_quebrada_day.mp3", stream = true },
        { assetId = "amb_quebrada_night", filePath = "sounds/amb/amb_quebrada_night.mp3", stream = true },
        -- Sonidos de un disparo del ambiente (pasan cerca del jugador)
        { assetId = "moto_pass_01", filePath = "sounds/sfx/sfx_moto_pass_01.mp3" },
        { assetId = "moto_pass_02", filePath = "sounds/sfx/sfx_moto_pass_02.mp3" },
        { assetId = "moto_pass_03", filePath = "sounds/sfx/sfx_moto_pass_03.mp3" },
        { assetId = "moto_far_01", filePath = "sounds/sfx/sfx_moto_far_01.mp3" },
        { assetId = "dog_far_01", filePath = "sounds/sfx/sfx_dog_far_01.mp3" },
        { assetId = "dog_far_02", filePath = "sounds/sfx/sfx_dog_far_02.mp3" },
        { assetId = "dog_far_03", filePath = "sounds/sfx/sfx_dog_far_03.mp3" },
        { assetId = "dog_far_04", filePath = "sounds/sfx/sfx_dog_far_04.mp3" },
        { assetId = "rooster_far_01", filePath = "sounds/sfx/sfx_rooster_far_01.mp3" },
        { assetId = "rooster_far_02", filePath = "sounds/sfx/sfx_rooster_far_02.mp3" },
        { assetId = "dogs_chorus_far_01", filePath = "sounds/sfx/sfx_dogs_chorus_far_01.mp3" },
        { assetId = "dogs_chorus_far_02", filePath = "sounds/sfx/sfx_dogs_chorus_far_02.mp3" },
        { assetId = "dogs_chorus_far_03", filePath = "sounds/sfx/sfx_dogs_chorus_far_03.mp3" },
        { assetId = "owl_01", filePath = "sounds/sfx/sfx_owl_01.mp3" },
        { assetId = "owl_02", filePath = "sounds/sfx/sfx_owl_02.mp3" },
        { assetId = "owl_03", filePath = "sounds/sfx/sfx_owl_03.mp3" },
        { assetId = "owl_04", filePath = "sounds/sfx/sfx_owl_04.mp3" },
        { assetId = "wind_gust", filePath = "sounds/sfx/sfx_wind_gust.mp3" },
        { assetId = "cow_far_01", filePath = "sounds/sfx/sfx_cow_far_01.mp3" },
        { assetId = "cow_far_02", filePath = "sounds/sfx/sfx_cow_far_02.mp3" },
        { assetId = "cow_far_03", filePath = "sounds/sfx/sfx_cow_far_03.mp3" },
        { assetId = "cow_far_04", filePath = "sounds/sfx/sfx_cow_far_04.mp3" },
        { assetId = "chickens_01", filePath = "sounds/sfx/sfx_chickens_01.mp3" },
        { assetId = "chickens_02", filePath = "sounds/sfx/sfx_chickens_02.mp3" },
        { assetId = "chickens_03", filePath = "sounds/sfx/sfx_chickens_03.mp3" },
        { assetId = "chickens_04", filePath = "sounds/sfx/sfx_chickens_04.mp3" },
        { assetId = "horse_neigh_far_01", filePath = "sounds/sfx/sfx_horse_neigh_far_01.mp3" },
        { assetId = "horse_neigh_far_02", filePath = "sounds/sfx/sfx_horse_neigh_far_02.mp3" },
        { assetId = "horse_neigh_far_03", filePath = "sounds/sfx/sfx_horse_neigh_far_03.mp3" },
        { assetId = "rooster_far_03", filePath = "sounds/sfx/sfx_rooster_far_03.mp3" },
        { assetId = "rooster_far_04", filePath = "sounds/sfx/sfx_rooster_far_04.mp3" },
        { assetId = "dogs_chorus_far_04", filePath = "sounds/sfx/sfx_dogs_chorus_far_04.mp3" },
        -- Emisores de la noche del chequelo (issue #78, emitters.lua)
        -- Apagon de la noche del chequelo (scripts/blackout.lua; docs/blackout.md)
        { assetId = "power_cut", filePath = "sounds/sfx/sfx_power_cut.mp3" },
        { assetId = "blackout_loop", filePath = "sounds/amb/amb_blackout_loop.mp3", stream = true },
        { assetId = "whistle_01", filePath = "sounds/sfx/sfx_whistle_01.mp3" },
        { assetId = "whistle_02", filePath = "sounds/sfx/sfx_whistle_02.mp3" },
        { assetId = "whistle_03", filePath = "sounds/sfx/sfx_whistle_03.mp3" },
        { assetId = "horse_snort_01", filePath = "sounds/sfx/sfx_horse_snort_01.mp3" },
        { assetId = "horse_snort_02", filePath = "sounds/sfx/sfx_horse_snort_02.mp3" },
        { assetId = "horse_hooves_far_01", filePath = "sounds/sfx/sfx_horse_hooves_far_01.mp3" },
        { assetId = "leaves_rustle", filePath = "sounds/sfx/sfx_leaves_rustle.mp3" },
        { assetId = "door_creak_far", filePath = "sounds/sfx/sfx_door_creak_far.mp3" },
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
        { name = "continue", key = 55 }, -- 7: continuar la partida guardada (issue #52)
        { name = "new_game", key = 56 }, -- 8: nueva partida (borra el progreso, scripts/new_game.lua)
        { name = "zona1", key = 122 },   -- z: reiniciar con el atajo de la noche del chequelo (issue #78)
        { name = "libreta", key = 9 },       -- Tab: libreta (issue #80)
        { name = "libreta_alt", key = 108 }, -- l
        { name = "mapa", key = 109 },        -- m: mapa del mundo (worldmap.lua)
        { name = "story_pause", key = 32 },      -- Espacio: pausa / reanudar la historia (repeticion desde la libreta)
        { name = "story_stop", key = 8 },        -- Retroceso: detener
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
                script = { path = "scripts/zona1_scene.lua" },
            },
        },
        {
            components = {
                transform = { position = { x = 4632, y = 1788 }, scale = { x = 1, y = 1 } },
                rigid_body = {},
                sprite = { assetId = "npc_pj", width = 24, height = 38 },
                animation = { atlas = "npc_pj", tag = "idle_down" },
                box_collider = { width = 14, height = 8, offset_x = 5, offset_y = 28, solid = true, mover = true },
                script = { path = "scripts/zona1_player.lua" },
            },
        },
        {
            -- Partida nueva: arranca en la casa de mama (scripts/new_game.lua)
            components = {
                transform = { position = { x = 0, y = 0 } },
                script = { path = "scripts/new_game.lua" },
            },
        },
        {
            -- Tecla 7: continuar la partida guardada
            components = {
                transform = { position = { x = 0, y = 0 } },
                script = { path = "scripts/continue_launch.lua" },
            },
        },
        {
            -- Tecla z: reinicia la zona con el atajo de la noche del chequelo (zona1.demo_start)
            components = {
                transform = { position = { x = 0, y = 0 } },
                script = { path = "scripts/zona1_launch.lua" },
            },
        },
    },
}

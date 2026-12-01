-- Escena de grabacion offline (motor: --record <leyenda>). No se juega: solo reproduce la
-- cinematica de una leyenda con el reloj de frames del motor (scripts/record_scene.lua).
-- Reutiliza los assets (hojas cut_*, fuentes, sonidos de las historias) de la casa de la demo.
-- Uso: make record LEGEND=carrera_caballos   (ver docs/cutscenes.md, seccion "Exportar a mp4")
dofile("games/quebrada/scenes/house_demo.lua")
scene.entities = {
    [0] =
    {
        components = {
            transform = { position = { x = 0, y = 0 } },
            script = { path = "scripts/record_scene.lua" },
        },
    },
}

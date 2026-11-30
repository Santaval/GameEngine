# Cinematica animada de las leyendas (camisa blanca)

Especificacion de los assets y de la linea de tiempo. Las rutas son relativas a `games/quebrada/`.

## 1. Enfoque (resumen)
- La leyenda `camisa_blanca` ya suena como audio (`scripts/legends/camisa_blanca.lua`, `sounds/stories/camisa-blanca.mp3`, 1:58). Transcripcion en `docs/transcripciones/camisa-blanca.srt` (21 cues).
- Es un overlay, no una escena nueva (`load_scene` detendria los sonidos). `story.update` llama a `cutscene.frame(def, s, lg)` cuando la leyenda tiene `animation = "cut_camisa_blanca"`. Teclas: `v` (overlay clasico) y `c` (subtitulos on/off).
- Reloj = posicion del audio `s.pos`; el frame es funcion pura de t, asi la pausa sincroniza sola.
- Tabla de beats escrita a mano (portada del SRT): el Lua del motor no tiene `io` ni `table.*`.
- Escenario: fondo baked 320x240; viewport 320x150 a x4 (1280x600) entre una banda superior de 40px y una inferior de 80px (subtitulos, barra de progreso). La camara solo se mueve en vertical. La UI usa `draw_image` en la capa `hud` con una tira de paleta (`cut_ui.png`), porque las imagenes hud dibujan por encima de `draw_rect`.
- Trampas de `draw_image`: `src` usa campos con nombre `{x=,y=,w=,h=}`; no hay flip (se hornean frames izquierda/derecha); assets desconocidos se omiten en silencio.
- Nombres de modulo unicos (`cut_*`). Decisiones: gamarron desaparece con el hombre; dia luminoso; sin fantasma extra (`echo_glimpse=false`, `gamarron_stays=false`).

## 2. Hojas de sprites
Todas son una sola fila de frames iguales, PNG + JSON Aseprite (array) + atlas Lua generado `scripts/cutscenes/atlas_<name>.lua`
(`return { w=, h=, n=, tags = { nombre = {from=, to=, ms=, dir="forward"|"pingpong"|"oneshot"} } }`, indices base 0).
Generadores: `tools/tilegen/cut_stage.mjs`, `cut_people.mjs`, `cut_animals.mjs` (comparten `cut_shared.mjs`). Los animales miran a la izquierda (la ternera, a la derecha).

| Hoja | Frame | N | Tags (frames, direccion, ms) |
|---|---|---|---|
| `cut_camisa_bg` | 320x240 | 1 | fondo: potrero, silueta del Rincon de la Vieja, ojo de agua, cercas de alambre |
| `cut_camisa_fg` | 320x240 | 1 | primer plano (cercas, pasto) con transparencia |
| `cut_agua` | 96x32 | 4 | `shimmer` 0-3 pingpong 280 |
| `cut_props` | 16x16 | 10 | `gamarron_coil` 0; `gamarron_ground` 1; `excl` 2-3 200; `quest` 4-5 200; `zzz` 6-8 400; `poste` 9 |
| `cut_ui` | 8x1 | 8 | paleta, un pixel por color: 0 negro, 1 oro (255,220,80), 2 (40,36,60), 3 crema (235,225,200), 4 negro alfa 160, 5 blanco, 6 verde (120,220,140), 7 gris (150,150,160) |
| `cut_enrique` | 16x24 | 22 | `idle_r` 0; `idle_l` 1; `walk_r` 2-5; `walk_l` 6-9; `walk_up` 10-13 (los tres walk a 140); `look_up` 14-15 pingpong 350; `surprised` 16-17 oneshot 180; `tie` 18-21 160 |
| `cut_hombre` | 16x26 | 22 | `idle_carry_l` 0; `idle_carry_r` 1; `walk_carry_l` 2-5 y `walk_carry_r` 6-9 (150); `halter` 10-13 oneshot 300; `idle_l` 14; `idle_r` 15; `vanish` 16-21 oneshot 150 |
| `cut_yegua` | 40x28 | 19 | `stand` 0-1 pingpong 500; `drink` 2-5 pingpong 350; `head_up` 6-7 400; `stand_halter` 8-9; `head_up_halter` 10-11; `lie_down` 12-14 oneshot 250; `sleep` 15-16 pingpong 700; `sleep_halter` 17-18 |
| `cut_potranca` | 28x22 | 8 | `stand` 0-1 500; `nuzzle` 2-3 400; `lie_down` 4-5 oneshot 300; `sleep` 6-7 700 |
| `cut_ternera` | 24x16 | 10 | `idle` 0-1 500; `graze` 2-3 450; `pull` 4-5 250; `tied` 6-7 600; `moo` 8-9 oneshot 300 |

Notas de duracion: donde la tabla no da ms para un tag (`idle_*`, `stand_halter`, `head_up_halter`, `sleep_halter`, `gamarron_*`, `poste`) el tag es de un frame estatico o hereda el ms del tag hermano (`stand_halter` 500, `head_up_halter` 400, `sleep_halter` 700); los frames sin tag valen 100 ms en el JSON.

Personajes: Enrique joven (gorra, camiseta); hombre de camisa blanca manga larga, sombrero, impecable (con halter/gamarron y disolucion `vanish`); yegua colorada; potranca; ternera. Los generadores usan `PALETTE` de `cut_shared.mjs`.

## 3. Linea de tiempo (segundos -> accion)

| t (s) | Accion |
|---|---|
| 0-15 | fade in, potrero; la yegua bebe, la potranca, la ternera pasta |
| 12.9-17 | tarjeta "Finca San Luis" |
| 25.7-34.7 | yegua y potranca descansan |
| 36.6-45 | paneo a la cerca sur; el narrador camina a lo largo de ella |
| 48-55 | mira hacia arriba (excl) |
| 53-55 | el hombre aparece (fade in) en la cerca lejana |
| 58-64 | plano fijo en el hombre |
| 64-68 | el hombre camina hacia la yegua |
| 68-72 | animacion del halter |
| 75-83 | narrador sorprendido, quest |
| 84.5-86.4 | el narrador amarra a la ternera; el hombre se desvanece (dither), el halter desaparece |
| 88-98 | yegua y potranca se acuestan y duermen; el narrador mira alrededor |
| 102-114 | paneo lento hacia arriba al potrero vacio |
| 117-118 | fade a negro; luego el dialogo de cierre |

## 4. Paquetes y verificacion
- WP-A: `cut_shared.mjs` (writeSheet, outline, mirror, dither, CHECK/PREVIEW_DIR), stub `scripts/cutscene_logic.lua`, esqueleto `scripts/cutscenes/cut_camisa_blanca.lua`, este documento.
- Paralelos: B1 `cut_stage.mjs`; B2 `cut_people.mjs`; B3 `cut_animals.mjs`; B4 `cutscene_logic.lua` + `tests/cutscene_logic.lua` (pone `table=nil`); B5 timeline + 21 subs + `tests/cut_camisa_blanca_check.lua`; B6 `scripts/cutscene.lua`, hook en `story.lua`, registro de sprites en escenas, Makefile (`cutscenes`, CHECK=1), `docs/stories.md`.
- Verificacion: generadores con `PREVIEW_DIR` para revisar a ojo; `CHECK=1` para detectar deriva; `lua tests/cutscene_logic.lua`; `make test`.

## 5. Segunda cinematica: "El simio de los Caliles" (`cut_mono`)
- Leyenda `mono` (`animation = "cut_mono"`), audio `sounds/stories/mono.mp3` (132 s), 36 cues de `docs/transcripciones/mono.srt`. Datos: `scripts/cutscenes/cut_mono.lua`. `cutscene.lua` carga solo las hojas del def (bg, fg, agua, actores, `cut_ui`).
- Hojas (generadores `cut_mono_stage.mjs`, `cut_mono_people.mjs`): `cut_mono_bg`/`cut_mono_fg` 320x240; `cut_papa` 16x26 (idle_r, idle_l, walk_r, walk_l, walk_down, walk_up, scared, look_back); `cut_simio` 32x36 (walk_up_l/r, walk_quad_l/r, stand_up_l/r, rise_l); `cut_mono_brisa` 32x16 (swirl); reusa `cut_props` (excl, quest).

| t (s) | evento |
|---|---|
| 0-1.5 | fade in en el parque; tarjetas 11-16 "Semana Santa, abril de 2012", 16-19.5 "11:30 p.m." |
| 19.5-30 | Papa entra al parque (x -10 -> 60) y sigue por el camino |
| 30-38 | brisa (swirl) lo acompana |
| 36-48 | camara baja de y=0 a y=90; Papa baja a (120,178) |
| 50-55 | tarjeta "La entrada de los Caliles"; 53-58 Papa camina a x=190 y se detiene; excl 55-58 |
| 57.2-76 | el simio aparece lejos a la derecha (330,190) y camina a la izquierda |
| 76.4-92 | alterna cuatro patas / erguido; Papa asustado desde 91.5 |
| 101.7-109 | excl del simio; pasan casi rozandose (x 205 -> 175) |
| 111-119 | Papa camina a x=250, look_back 115.6; el simio sigue a x=60 y se desvanece (120-121) |
| 125-130 | emote quest; 131-132 fade out |

## 6. Tercera cinematica: "Los come-monos" (`cut_come_monos`)
- Leyenda `come_monos` (`animation = "cut_come_monos"`), audio `sounds/stories/come-mono.mp3` (80,5 s), 16 cues de `docs/transcripciones/come-mono.srt`. Datos: `scripts/cutscenes/cut_come_monos.lua`. No es leyenda: es una comedia caricaturesca, sin sangre.
- Hojas (generadores `cut_cm_stage.mjs`, `cut_cm_people.mjs`): `cut_cm_bg`/`cut_cm_fg` 320x240; `cut_parcelero` 16x26 (idle_r, idle_l, walk_r, walk_l, walk_bundle_r, hungry, wave, stir, shrug, point); `cut_cm_mono` 16x16 (idle, peek, walk_l, walk_r, run_l, run_r, disguise, shrug, chill); `cut_cm_fauna` 28x20 (cuzuco, pizote, jabali, venado); `cut_cm_props` 32x28 (olla, cartel, hatillo, jaja, polvo, sudor, grr); reusa `cut_props` (excl, quest).
- Aviso: el Lua del motor no tiene `table.*`, `os.*` ni `io.*`; los datos usan solo `#` y `t[#t+1]`.

| t (s) | evento |
|---|---|
| 0-1.2 | fade in; tres monos espian desde los arbustos; parceleros entran con hatillo (3, 4.2, 5.5) |
| 11.7-15.9 | tarjeta "Parceleros de Las Lilas", 4.o parcelero; olla con polvo en 13 |
| 17.5-19.3 | "gente de afuera": señalan y saludan |
| 22-24.6 | burbuja jaja sobre el campamento (risa del narrador) |
| 29-34.4 | desfile de fauna derecha a izquierda con tarjetas (mono, cuzuco, pizote, jabali, venados) |
| 34.2-41 | gag: mono disfrazado entre los animales; el parcelero lo mira (hungry, quest), el mono suda, el parcelero se encoge de hombros |
| 41.5-45.5 | parceleros con hambre (grr); 45.5 los monos huyen (uno corre en el sitio) con polvo |
| 47.8-52.3 | parceleros revuelven la olla; monos asustados espian de lejos |
| 52.4-67 | recogen hatillos y se van saludando; tarjetas San Lima, Buenos Aires, Colonia Las Lilas |
| 73.5-80.5 | aparece el cartel COME MONOS (polvo); un mono con lentes se recuesta (chill) y jaja; fade out 79.3 |

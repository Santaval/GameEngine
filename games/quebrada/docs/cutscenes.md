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

## 7. Cuarta cinematica: "La carrera de caballos" (`cut_carrera_caballos`)
- Leyenda `carrera_caballos` (Tio Henry, parque; `animation = "cut_carrera_caballos"`), audio `sounds/stories/carrera-caballos.mp3` (91,2 s, recortado). Datos: `scripts/cutscenes/cut_carrera_caballos.lua`. Subtitulos de los 9 cues de `docs/transcripciones/carrera-caballos.srt`; los cues largos (3, 4 y 9) se parten en frases con tiempos repartidos por longitud (14 entradas; los tiempos de 3-5 ya eran aproximados). Check: `tests/cut_carrera_caballos_check.lua`.
- Tono: leyenda inquietante para todo publico. La caida es un giro del caballo y un chapuzon (sin sangre): quedan las ondas y el sombrero flotando. La figura de la poza es una silueta palida sin cara, entre niebla.
- Escenario en vista 3/4 (como `cut_mono`): camino horizontal y128-146, puente x196-252, foco nuevo en la entrada del puente (193,100), cantina x28-104 con baranda de amarre, casita x118-146, claro de los guilas x150-186 y102-114, poza rio arriba en (228,82), rio bajo el puente x200-248 (y148-240, `def.agua` = `cut_cc_rio`).
- Noche: `cut_cc_noche` es un actor 320x240 con pies en (160,240) e id `zz_noche` (queda encima de todos los actores y debajo del `fg`); tiene huecos con luz calida en el foco, las ventanas y la puerta de la cantina. Sus claves de alfa hacen la transicion tarde -> noche (25,7-27,7), el amanecer en negro (47,65) y la noche final (62,2-64,2). El destello `cut_cc_luz` cae dentro del hueco del foco, asi no lo oscurece la capa.
- Hojas nuevas (generadores `tools/tilegen/cut_caballos_stage.mjs`, `cut_caballos_people.mjs`):

| Hoja | Frame | N | Tags |
|---|---|---|---|
| `cut_cc_bg` / `cut_cc_fg` | 320x240 | 1 | fondo al atardecer; primer plano (zacate, rama) |
| `cut_cc_noche` | 320x240 | 1 | `noche` |
| `cut_cc_rio` | 48x92 | 4 | `flow` 150 (corriente bajo el puente) |
| `cut_cc_niebla` | 96x32 | 4 | `drift` pingpong 600 |
| `cut_cc_luz` | 64x48 | 4 | `flash` pingpong 90 |
| `cut_cc_props` | 32x24 | 11 | `splash` oneshot 130; `ondas` 320; `sombrero` pingpong 450; `ruido` pingpong 220 |
| `cut_cc_jinete` | 48x40 | 44 | `freddy_r/_l`, `amigo_r/_l`, `amigo2_r/_l` (galope 90); `*_stand_r/_l`; `freddy_rear` pingpong 170; `freddy_fall` oneshot 170; `ghost_r/_l` 100 |
| `cut_cc_gente` | 16x26 | 13 | `freddy_idle_r`, `freddy_drink_r`, `freddy_walk_r`, `amigo_idle_l`, `amigo_drink_l`, `amigo2_idle_l`, `amigo2_drink_l` |
| `cut_cc_guilas` | 12x18 | 27 | `g1/g2/g3` x (`_idle_r`, `_look_r`, `_scared`, `_run_l`) |
| `cut_cc_figura` | 20x32 | 11 | `rise` oneshot 260; `sway` pingpong 700; `sink` oneshot 260 (pies = superficie del agua) |

- Reusa: `cut_yegua` (caballos amarrados en la cantina), `cut_cm_props` (`polvo` al montar/desmontar, tapa el cambio de hoja jinete <-> gente), `cut_props` (`excl`), `cut_ui`.

| t (s) | evento |
|---|---|
| 0-4.6 | fade in al atardecer; tres jinetes llegan a Dos Rios; tarjetas "Gente de Buenos Aires", 4.9-6.7 "Freddy" |
| 6-10 | la camara baja al camino y al rio; 7.9 se bajan (polvo) y toman en la cantina; tarjeta "Dos Rios" |
| 15-19.8 | montan y corren el pique hacia las parcelas (Freddy gana); 20.9-23.8 tarjeta "La parcela de Don Moy"; 22.4-25.7 vuelven |
| 25.7-27.7 | anochece (capa de noche); 27.5-31.5 otra vez a tomar guaro |
| 31.5-35.4 | salen corriendo; tarjeta "El puente"; Freddy llega al puente |
| 35.2-38.9 | el foco lo encandila: destello, el caballo se para de manos (excl) |
| 39-41.2 | cae del puente al rio; la camara sigue la caida; splash, ondas, el sombrero flota rio abajo |
| 46.6-48.8 | fundido a negro; otro dia, la poza; tarjeta "La poza" (49.8-53.6), niebla |
| 54.6-62.4 | los guilas miran de lejos; 58.2 la figura sale en la poza; se asustan y salen corriendo |
| 62.2-81.3 | noche: los guilas en la puerta de la casita; jinetes fantasma (65-70.8 y 75.5-81.3) con ruido de cascos, se desvanecen en el puente |
| 82-91.2 | la camara sube a la poza; la figura palida entre la niebla; fade out 89.8 |

## Exportar a mp4
Render offline de la cinematica: el motor corre con reloj fijo (1/30 s por frame, sin esperas, audio mudo) y guarda cada frame como PNG; el mp4 se codifica aparte con ffmpeg.
- `make record LEGEND=<id>` (o `./engine/engine-bin --game quebrada --record <id> [--record-out dir] [--record-fps N]`) escribe `recordings/<id>/frames/frame_000000.png...` y `recordings/<id>/meta.txt` (fps, frames, tamano, audio). `make record-all` hace las cuatro (`camisa_blanca mono come_monos carrera_caballos`).
- `make record-mp4 LEGEND=<id>` (o `games/quebrada/tools/export_story_mp4.sh <id> [salida.mp4]`) junta los frames con el mp3 de la leyenda (H.264 yuv420p + AAC). Necesita `ffmpeg` en el PATH. `make record-mp4-all` para todas.
- Salida: 1440x900 (tamano logico de `game.lua`), solo la cinematica y los subtitulos; sin barra de progreso ni teclas. Duracion = la del audio. Una leyenda de ~90 s renderiza en pocos minutos (~2700 frames PNG, ~160 MB en disco; `recordings/` esta en `.gitignore`).
- Como funciona: `scenes/record.lua` (reusa los assets de `house_demo.lua`) + `scripts/record_scene.lua` arrancan la leyenda; `story.lua` toma `s.pos` de `record_time()` en vez de `sound_position`, y al llegar a `s.dur` llama `record_finish(audio)`. La grabacion no guarda progreso ni toca la partida. Bindings: `record_legend()`, `record_time()`, `record_finish(audio)` (nil / no-op fuera del modo `--record`).

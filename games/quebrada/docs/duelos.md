# Duelos con leyendas

Cinco peleas contra figuras de leyenda, con las mecánicas del simio de los Caliles (`simio_logic.lua`, machete con el clic, 5 corazones, barra de vida).

| Duelo | Dónde | Cómo empieza | Misión |
| --- | --- | --- | --- |
| `enfermera` — mujer de blanco con cofia y cruz roja | Patio y parqueo del Ebais | Quedarse 0,8 s en el patio: sale por la puerta del Ebais | `enfermera` (libre) |
| `sombra` — silueta negra de ojos rojos | Patio de la escuela | Quedarse 0,8 s en el patio: se despega del corredor | `sombra` (libre) |
| `tulevieja` — mujer flaca de pelo blanco, vestido negro | Dentro del monte de hule y níspero (cols 22-58, norte y sur de la carretera) | 3,5 s entre los árboles (avisa con un llanto); la arena se calcula alrededor del jugador | `tulevieja` (libre) |
| `llorona` — mujer de blanco con el pelo negro hasta los pies, ojos celestes | Orilla sur de la quebrada, detrás de la casa de Abuela Ana (cols 528-548, filas 97-105) | 2,5 s en la orilla (avisa con un llanto: «¡Ay, mis hijos!»); sale del agua. Su ambiente es `sounds/llorona.mp3`; aura de niebla y lágrimas | `llorona` (libre) |
| `camisa` — hombre de camisa blanca y sombrero | Finca San Luis | 1,5 s dentro de la finca | `camisa_blanca` (**no libre**: la desbloquea Tío Enrique) |

**Misiones libres**: nacen aceptadas la primera vez que se carga el pueblo (`duelos.tick`), salen en la libreta y en el mapa (tecla M) en verde ("opcional"). `camisa_blanca` es secundaria (blanca) y solo hay duelo con la misión aceptada. Al vencer: flag `duelo.<id>.vencido`, misión a `done` (outcome `vencido`), autoguardado; con los cuatro, logro `cazaleyendas`.

## Piezas

- `scripts/duelos_data.lua`: datos puros (zona de disparo, aparición, arena, ajustes de `simio_logic.CONFIG`, diálogos, punto del mapa). Añadir un duelo = una entrada nueva + diálogos `<x>_aparece` / `<x>_huye` en `dialogues.lua` + hoja `npc_<sprite>` en `chars_cast.mjs` y en `scenes/main.lua`.
- `scripts/duelo.lua`: la pelea (generalización de `simio.lua`, que no se tocó). Una sola a la vez. Si el jugador no tiene machete se le presta durante la pelea (`duelo.machete_prestado`) y se devuelve al terminar. `machete_hook` reparte entre la pelea del simio y esta.
- `scripts/duelos.lua`: decide cuándo empieza cada una (tiempo dentro de la zona, nunca de noche del chequelo ni en `volver_casa`, ni durante otra pelea), rearma al salir de la zona si el jugador huye, cierra la misión. `tick(dt)` lo llama `zona1_scene.lua`.
- `simio_logic.lua`: `cfg.appear_dy` (+1 = la figura baja desde su punto de aparición; por defecto -1, como el simio).
- `worldmap_logic.lua`: entradas del mapa de los duelos (con flecha en el mundo).
- `tests/duelos_logic.lua`: datos y fase de aparición (sin motor; no está en `make test`, igual que `simio_logic`).

Perder: fundido y vuelves al punto de partida (el simio hace igual); huir fuera del `leash`: la figura se esfuma y se rearma al salir y volver a entrar.

## Mapa: puente y Finca San Luis (`zona1_map.mjs`)

- **Pasarela** (`FOOT`, elemento `pasarela`): puente de tablas de 2 de ancho detrás de la casa de Abuela Paula (cols 556-557, filas 90-98), con barandas y postes. La cerca norte del patio de Paula tiene 2 `fence_gap` en esas columnas. El agua no se toca (la máscara sigue; las celdas sólo pintan tablas), y `gen.mjs` verifica que la pasarela es transitable y que el norte sigue aislado sin los dos puentes.
- **Finca San Luis** (`SANLUIS`: cols 546-574, filas 70-88): potrero con cerca de alambre, portón frente a la pasarela, camino de lastre, tres guanacastes, maleza, yegua y vaca, rótulo `vida_rotulo_san_luis` y zona "Finca San Luis".
- Tests actualizados sin correrlos: 12 rótulos (`vida_check.lua`, `zona1_check.lua`).

## Sonido

`tools/tilegen/sfx_duelos.mjs` genera 13 efectos con la API de ElevenLabs (`ELEVEN_API_KEY` solo del entorno; `DRY=1` lista sin gastar; no regenera los que existen) en `sounds/sfx/sfx_duelo_*.mp3`, registrados en `scenes/main.lua` como `duelo_<nombre>`. `duelo.lua` los toca con `sfx()` (a prueba de fallos): `<id>_aparece` al empezar, `golpe`/`falla`/`herido` en la pelea, `<id>_huye` y `vence` al ganar; `tulevieja_llanto` suena con el aviso de `duelos.lua`.

## Efectos visuales y dificultad

- `scripts/duelo_vfx.lua`: partículas con `draw_rect_world` (sin arte; color = `light` del duelo). Aura propia (`aura` en `duelos_data.lua`: `motas` enfermera, `humo` sombra, `hojas` Tulevieja, `polvo` camisa), anillo + chispas al aparecer, espíritus que suben al desvanecerse, chispas al golpear (más fuertes en el último golpe), chispas rojas si te alcanza, **aviso rojo parpadeante en el suelo** con la dirección de la embestida, estela fantasma durante la embestida, y borde rojo que late en pantalla durante la furia.
- Dificultad (antes → ahora): enfermera 5→6 de vida, sombra 4→5, Tulevieja 8→10, camisa 6→8; todas más rápidas (+10-15 px/s), preparan el golpe más rápido (-0,1 s) y descansan menos. Nuevo `combo_furia` (`simio_logic`, solo duelos): en furia encadenan **dos embestidas seguidas**; al entrar en furia avisa "¡Se enfureció!". El simio no cambia.
- **Machetazo** (`duelo_vfx.slash`, desde `duelo.lua` y `simio.lua`): arco de acero blanco con borde azulado que barre 0,2 s delante del jugador hacia donde mira, más brillante y con chispas si acierta. Se dibuja por código además del sprite `vfx_machete` (32x32, muy pequeño y rápido), que seguía ahí pero casi no se veía.

## Ambiente tenso (sonido y pantalla)

Cada pelea toca un **bucle de ambiente propio** (`duelo_amb_<id>`: hospital vacío con luz zumbando, escuela con susurros, selva en silencio con llanto lejano, potrero con viento y alambre) que se corta al terminar. Además: `duelo_aviso` (subida de terror) al preparar la embestida, `duelo_<id>_furia` al enfurecerse y `duelo_latido` cuando te quedan 2 vidas o menos (más fuerte con 1). En pantalla: viñeta oscura que se cierra (más en furia) con un tinte de la leyenda, y parpadeos de luz en la enfermera y la sombra. Los sonidos salen de `tools/tilegen/sfx_duelos.mjs` (23 en total; los bucles piden `loop` a la API y, si no lo admite, se generan normales).

**El simio también suena**: `simio.lua` toca `duelo_simio_aparece`, `duelo_amb_simio` (bucle), `golpe`/`falla`/`herido`, `aviso` al preparar la embestida, `duelo_simio_furia`, el latido con poca vida y `simio_huye` + `vence` al ganar (mismos mecanismos que `duelo.lua`).

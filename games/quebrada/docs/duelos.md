# Duelos con leyendas

Cuatro peleas contra figuras de leyenda, con las mecánicas del simio de los Caliles (`simio_logic.lua`, machete con el clic, 5 corazones, barra de vida).

| Duelo | Dónde | Cómo empieza | Misión |
| --- | --- | --- | --- |
| `enfermera` — mujer de blanco con cofia y cruz roja | Patio y parqueo del Ebais | Quedarse 0,8 s en el patio: sale por la puerta del Ebais | `enfermera` (libre) |
| `sombra` — silueta negra de ojos rojos | Patio de la escuela | Quedarse 0,8 s en el patio: se despega del corredor | `sombra` (libre) |
| `tulevieja` — mujer flaca de pelo blanco, vestido negro | Dentro del monte de hule y níspero (cols 22-58, norte y sur de la carretera) | 3,5 s entre los árboles (avisa con un llanto); la arena se calcula alrededor del jugador | `tulevieja` (libre) |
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

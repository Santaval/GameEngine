# Libreta (issue #80)

A notebook screen with a small recorder look. `scripts/libreta_ui.lua` draws it and handles input;
all data logic is in `scripts/libreta_logic.lua` (tested in `tests/libreta_logic.lua`). The storage
of clues and leads is still `scripts/libreta.lua` ([stories.md](stories.md)).

## Controls

| Key | Action |
| --- | --- |
| Tab or L | Open / close (works in the town and the house) |
| Left / Right (A / D) | Previous / next tab |
| Up / Down (W / S) | Move in the list |
| E / Enter | On a story with a recorder: listen to the full recording again |

While open the player cannot move and doors, interactions, clues and the HUD wait (like the F3
overlay). The ambience keeps playing; the world is not frozen.

## Tabs

- **Historias**: every legend found (started or heard, resolved, or that left a clue), with teller,
  summary, *Empezada* / *Escuchada* status and the ending reached. After them there are always
  `BLANK_PAGES = 2` empty ruled pages. That number is fixed and never counts the missing legends,
  because the collection is open.
- **Pistas**: the clues, grouped under the legend they came from.
- **Misiones**: *Activas*, *Por hacer* (recommendations: leads whose house or zone marker you have
  not visited yet, e.g. "Ña Chayo vio algo raro...") and *Terminadas* with the outcome.

## Recorder icon and replay

The icon appears **only** when the legend has `kind = "real"` **and** a `sound`
(`libreta_logic.has_recorder`). A legend like `chayo` (real but without a recording) shows none,
and so do generated ones. `E` calls `story.play(id, { replay = true })`: the full recording plays from
the start with the same player as #68 (pause with Space, stop with Backspace / Q), without the
greeting, the mission offer or the closing/recommendation dialogue. The player has no seek, so a replay
is always complete from the start.

The recording must be declared in the scene's `sounds`; `town_demo.lua` and `house_demo.lua` both
declare its sound key (and the story keys). A new real recording needs the same in both scenes. The chequelo legend has no recording any more (Abuela Ana tells it in dialogue), so `story_chequelo` is no longer declared.

## Ending reached

A legend may declare `ending_flag = "chequelo.ending"` and `endings = { stayed_home = "Te quedaste en casa", ... }`.
The page shows `Final: <text>` when the flag has a value (an unmapped value is shown as is).
A legend may also declare `lived = { <ending> = text }` (issue #82): the text is shown below the
summary for that ending. A rejected chequelo (`stayed_home`) has no `lived` entry, so its page
shows only the title, the summary and the ending.

## "Nuevo"

Each entry has a flag `libreta.seen.<kind>.<id>` (`story`, `clue`, `mission`, `lead`); it is set when the
entry is selected, so it is saved with the game. Unseen entries show a red *Nuevo*, a small sparkle
(a few twinkling `draw_rect` points: there is no particle binding) and a dot on the tab. When the libreta
opens with something new, and also when a new clue, lead or story is added (`libreta.notify()` in
`libreta.lua`, called from `add_clue`, `add_lead` and when a story first starts), it plays `sfx_libreta_new` softly.

The sound is `sounds/sfx/sfx_new.mp3`, declared as `sfx_libreta_new` in both scenes (volume 0.4 on the
`sfx` bus, set in `libreta_ui.lua`). A scene that does not declare it plays nothing.

## Manual checklist

- Tab in a fresh game: no story, two blank pages; Tab again closes it and the player moves.
- Chequelo has no recording (Abuela Ana tells it in her dialogue): for a real recording with `sound`, Tab shows it with the recorder icon, *Escuchada* and the ending
  once the mission ends; `E` replays it, also from the town, and no closing dialogue appears.
- `chayo` (after entering her house) shows as *Encontrada* with no icon and no replay.
- Clues are grouped by legend; *Por hacer* shows the Chayo lead until you enter her house.
- *Nuevo* disappears after selecting the entry; it stays gone after save and continue (key 7).

## Diario (rediseño visual)

La libreta es ahora un **diario abierto**: tapa de cuero con costura, dos páginas con renglones y margen rojo, lomo con sombra, listón de marcador, esquina doblada, y pestañas de colores (Historias, Misiones, Hallazgos). Selección como resaltador amarillo. Todo se dibuja con rects (`libreta_ui.lua`); se adapta al tamaño de pantalla.

**Hallazgos = álbum de pegatinas** (`libreta_logic.hallazgo_cells`): cuadrícula de 5 columnas con una celda fija por objeto, en el orden del arte (no se mueven al encontrar). Encontrado: cartón blanco con el dibujo y cinta adhesiva (punto rojo si es nuevo). Sin descubrir: hueco con borde discontinuo, **silueta** del objeto (`sprites/hallazgos_sil.png`, generado por `hallazgos.mjs`) y un «?» grande. Barra de progreso "N de 24 pegatinas — faltan X". Navegación: flechas por la cuadrícula; izquierda en la primera columna / derecha en la última cambian de pestaña.
Página derecha: polaroid grande, «Hallazgo nº NN», título, descripción y una **nota de diario** en tinta azul (`M.LORE` en `hallazgos.lua`, una por objeto, en primera persona y ligada a la familia y el pueblo). Sin descubrir solo muestra la silueta, «Sin descubrir» y la pista (el título y el lore no se filtran).

## Álbum de leyendas (pestaña "Leyendas")

Cuarta pestaña, igual que el álbum de hallazgos pero con retratos de 64x64 (`sprites/leyendas.png`, silueta en `leyendas_sil.png`; `tools/tilegen/leyendas.mjs`, busto de cada personaje sobre un fondo con el ambiente de la leyenda). Datos en `scripts/leyendas.lua` (8: chequelo, simio de los Caliles, hombre de camisa blanca, enfermera del Ebais, sombra de la escuela, Tulevieja, Llorona, come-monos), celdas en `libreta_logic.leyenda_cells`, cuadrícula de 4 columnas.
Dos niveles: **conocida** (se oyó su historia, `story.<id>.heard`, o se vio a la figura: los duelos ponen `leyenda.<id>.visto` al empezar) y **enfrentada** (duelo ganado / noche del chequelo / simio vencido: sello dorado "V" en la pegatina y sello rojo "¡VENCIDA!" en la hoja). Sin descubrir: silueta, "?" y pista; el título y el lore no se filtran. Cada leyenda trae su nota de diario en tinta azul.

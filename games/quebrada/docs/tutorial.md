# Mini tutorial y ayuda de controles

`scripts/tutorial.lua`, conectado en `town_controller.lua` (pueblo y casas).

**Consejos** (tarjeta oscura abajo, con las teclas dibujadas como botones; no pausan ni bloquean): solo en una **partida nueva** (flag `tutorial.on`, lo pone `reset_game.perform`, así que también al reiniciar con F12 o la tecla 8). Se muestran con la pantalla despejada (sin diálogo, libreta, mapa, fundido…), uno a la vez, y cada uno queda marcado (`tutorial.<id>`) para no repetirse. Pasan solos al hacer lo pedido o por tiempo.

| Consejo | Cuándo | Se da por hecho al… |
| --- | --- | --- |
| `mover` | al empezar (tras el primer diálogo de mamá) | caminar ~80 px |
| `interactuar` | después de `mover` | pulsar E |
| `libreta` | al aceptar `papas` | abrir la libreta (Tab / L) |
| `mapa` | en el pueblo, tras `libreta` | abrir el mapa (M, flag `worldmap.opened`) |
| `colores` | tras `mapa` | (por tiempo) flechas dorada / blanca / verde; hay hallazgos y leyendas |
| `herramientas` | al tener una herramienta | (por tiempo) 1-4, X o clic |
| `hallazgo` | al recoger el primero | (por tiempo) se pegó en el álbum |
| `ayuda` | al final | (por tiempo) F1 y F12 |

Añadir uno = una entrada en `TIPS` (`id`, `lines` con `[Tecla]`, `when`, `done`, `after`, `max`).

**Ayuda (F1)**: hoja de "Cómo se juega" con todos los controles (movimiento, interactuar, libreta y sus teclas, mapa, herramientas, reinicio). Funciona siempre, también en partidas ya empezadas; se cierra con F1, Esc o E / Enter y bloquea al jugador mientras está abierta (`tutorial_state.help` también bloquea las interacciones). La libreta muestra además su ayuda en la esquina ("A/D pestañas  W/S elegir  Tab/L cerrar").

## Pantalla y tipografía de la demo

`game.lua`: sin `width`/`height` el juego va en **pantalla completa** a tamaño del escritorio, y `logical_size` = **1440x900** (portátil de la demo, 16:10; escala 1 o 2 exacta, sin barras). Cambiar de equipo = cambiar esos dos números (y los `zoom` de los interiores: el cuarto debe llenar `logical / zoom`). Fuentes: `default` 13 px y `dialogue` 20 px (antes 10 y 16), en los 5 `scenes/*.lua`; los anchos de texto salen de `measure_text` (ya no hay "6 px por carácter").

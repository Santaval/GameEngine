# Transcripciones de las historias

Subtítulos (`.srt`) de las grabaciones de `sounds/stories/`, para usarlos después (animaciones sincronizadas, subtítulos, pistas). Los tiempos son los de cada audio **tal como está en el juego**.

| Historia | Audio en el juego | Transcripción | Notas |
| --- | --- | --- | --- |
| El hombre de camisa blanca (Tío Enrique) | `camisa-blanca.mp3` (1:58, recortado) | `camisa-blanca.srt` | Solo la primera parte: hasta "camisa blanca y manga larga". |
| | `camisa-blanca-completo.mp3` (4:19) | `camisa-blanca.completo.srt` | Original sin recortar (perros, hachas y cementerios de indios incluidos). |
| El simio de los Caliles (papá) | `mono.mp3` (2:12, resumido) | `mono.srt` | Los tiempos están reajustados al audio resumido (10 fragmentos, 0,45 s de silencio entre ellos). |
| Los come-monos (Lito) | `come-mono.mp3` (80,5 s) | `come-mono.srt` | Quitados `[Speaker 0]` y `[ríe]`; el cue largo (20,6-80,4 s) se partió en frases con tiempos proporcionales al número de caracteres. |
| | `mono-completo.mp3` (5:12) | `mono.completo.srt` | Original sin recortar; termina con "Gracias, amigos. Se despide Tauro." |

Falta la transcripción de `chequelo.mp3` (Lito): no se ha pasado todavía. Ese audio ya no se reproduce en el juego (Abuela Ana cuenta el chequelo en diálogo); el archivo queda en `sounds/stories/`.

## Formato
SRT estándar: índice, `HH:MM:SS,mmm --> HH:MM:SS,mmm` y el texto. Se quitó la etiqueta `[Speaker 0]`; las anotaciones de sonido entre corchetes (`[gritos de niño recurrentes]`, `[sonido de fricción]`) se mantienen.

## Cómo se reajustó `mono.srt`
`mono.mp3` se armó con `lame` uniendo fragmentos del original (margen de 0,18 s antes y 0,30 s después, 0,45 s de silencio entre fragmentos). Cada frase de `mono.srt` es una frase del original desplazada a su nueva posición; las frases que quedaron fuera del resumen no están. Fragmentos usados (segundos del audio completo): 0,9–15,82 · 103,78–110,86 · 134,8–149,02 · 156,72–169,96 · 183,06–187,64 · 202,86–230,3 · 233,78–251,1 · 252,54–261,76 · 267,9–275,38 · 290,44–298,48.

## Carrera de caballos (Tío Henry, parque)
`carrera-caballos.mp3` (91 s) es el original (`carrera-caballos-completo.mp3`, 94 s) sin los primeros 2,95 s ("Hay otra Aaron, de que había un--"), donde se nombra a quien lo grabó. `carrera-caballos.srt` ya va con los tiempos del recorte. Los cortes entre las frases 3-5 son aproximados (la transcripción original venía revuelta en ese tramo).

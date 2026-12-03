# Itori sandbox

A top-down sandbox of one forest corridor for the Itori prototype (GSSC 2027).
Place nodes and sound sources with the mouse. Every second, each node "listens",
classifies the window, applies the trigger rules and, when they fire, sends an
alert to the ranger panel.

```
make release
make run-itori
```

> **The classification is SIMULATED.** `detector_stub.lua` does not listen to
> audio: it uses what the simulator knows (which sources reach the node and with
> what SNR) and adds noise. Anything shown in the sandbox is a simulated result
> and must be labelled as such in the pitch. The real model plugs in later
> behind the same interface (`classify -> label, confidence`).

## Controls

| Input | Action |
| --- | --- |
| `1` | Node |
| `2`..`6` | Chainsaw, gunshot, vehicle, howler monkey (confuser), thunder (confuser) |
| Left click | Place the selected tool |
| Right click | Remove the closest node or source |
| `C` | Two-node confirmation on/off |
| `Space` | Pause |
| `R` | Reset (three nodes along the entrance trail) |

The listener is the cursor: you hear the forest from wherever the mouse is.

## Modules

| File | Role |
| --- | --- |
| `scripts/acoustics.lua` | Pure. Received level per node: spherical spreading (`20*log10(d)`) plus extra loss per metre of dense forest. Detection footprint per node. |
| `scripts/detector_stub.lua` | Pure. Stand-in for the AI model (see warning above). |
| `scripts/trigger_logic.lua` | Pure. Persistence rules (chainsaw >= 5 windows, vehicle >= 3, gunshot 1 strong window), cooldown and two-node confirmation. Meant to be the same logic that runs on the ESP32. |
| `scripts/sandbox.lua` | Engine glue: input, drawing, audio, the 1 s window clock, metrics. |
| `tools/gen_sounds.py` | Synthetic test sounds (`make itori-sounds`). |
| `tests/sandbox_logic.lua` | Tests for the three pure modules (run by `make test`). |

## Alerts out

Each alert is printed to stdout as one line:

```
ITORI_ALERT {"nodo":4,"tipo":"motosierra","confianza":0.93,"t":8,"simulado":true}
```

The Lua sandbox has no `io` or `os`, so a small bridge (to be written) can read
these lines and post them to the backend or a webhook.

## Numbers are estimates

The source levels at 1 m, the forest loss (`VEG_DB_PER_M`), the noise floor and
the detector curves are placeholders. Replace them with what the pre-pilot
measures (sound level meter at 1 m, calibrated playback, real background audio).

## Sounds

`sounds/*.mp3` are synthetic and only for hearing something. Replace each one with
a real clip under the same name; the scene loads them by asset id.

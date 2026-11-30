// Genera los efectos de sonido de los duelos con leyendas con la API de efectos de ElevenLabs.
//   ELEVEN_API_KEY=... node tools/tilegen/sfx_duelos.mjs      genera los que falten en sounds/sfx/sfx_duelo_<id>.mp3
//   DRY=1 node tools/tilegen/sfx_duelos.mjs                    solo lista que generaria (no necesita clave, no gasta creditos)
//   FORCE=1 ... / ONLY=golpe,falla ...                         regenerar todo / solo algunos
// La clave SOLO se lee del entorno: nunca se escribe en un archivo. Cada sonido gasta creditos de la cuenta.
import { writeFileSync, existsSync, mkdirSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const OUT = join(dirname(fileURLToPath(import.meta.url)), "..", "..", "sounds", "sfx");
const NEG = " No music, no voice, no speech.";

// id, duracion (s), prompt (en ingles: la API lo entiende mejor)
export const SFX = [
  ["golpe", 1, "Sharp machete blade slicing and hitting something solid, short impact, dry, close up." + NEG],
  ["falla", 1, "Quick machete swing whoosh through the air, no impact, short." + NEG],
  ["herido", 1, "A short dull thud of a body hit, a pained grunt of effort without words, dramatic." + NEG.replace(" No voice,", "")],
  ["vence", 2, "Short relieved release of tension: a low soft resolving tone and a calm night wind, mystical." + NEG],
  ["enfermera_aparece", 3, "Eerie hospital ambience: faint metallic surgical instruments clinking on a tray, a soft cold whisper, slow footsteps on concrete, creepy." + NEG],
  ["enfermera_huye", 2, "A ghost dissolving: airy descending whisper and a faint glass chime fading out, creepy." + NEG],
  ["sombra_aparece", 3, "Distant dull old school bell ringing once, then a low dark hissing rustle, like a shadow sliding along a wall, horror." + NEG],
  ["sombra_huye", 2, "A dark hissing whoosh sucked into the distance, fading, horror." + NEG],
  ["tulevieja_llanto", 3, "Distorted echoing baby crying deep in a jungle at night, far away and unsettling, horror folklore." + NEG.replace(" No voice,", "")],
  ["tulevieja_aparece", 2, "A piercing witch shriek from a creature dropping out of a tree, branches rustling and snapping, horror." + NEG.replace(" No voice,", "")],
  ["tulevieja_huye", 2, "A fading screech echoing through a rainforest, leaves rustling as something leaps away through the branches." + NEG.replace(" No voice,", "")],
  ["camisa_aparece", 3, "A horse neighing and snorting in an open pasture, then a dry uncanny wind blowing through tall grass and a wire fence creaking." + NEG],
  ["camisa_huye", 2, "A gust of dry wind fading away over a pasture, a horse snorting softly, calm after fear." + NEG],
  // Ambiente tenso de cada pelea (bucle, mientras dura) y avisos de peligro. 4.o campo: { loop: true } = bucle sin costura
  ["amb_enfermera", 12, "Unsettling empty hospital at night: low electrical hum, a fluorescent light flickering and buzzing, distant slow squeaking wheels, faint dripping, a very low dissonant drone, horror tension." + NEG, { loop: true }],
  ["amb_sombra", 12, "Empty abandoned school at night: deep dark drone, faint whispering children far away, a slow creak of wood, cold wind in a corridor, rising unease, horror tension." + NEG.replace(" No voice,", ""), { loop: true }],
  ["amb_tulevieja", 12, "Dense tropical jungle at night, tense: crickets abruptly going silent, distant echoing baby crying, rustling branches, low dissonant drone, horror folklore, dread." + NEG.replace(" No voice,", ""), { loop: true }],
  ["amb_camisa", 12, "Open cattle pasture at dusk, uncanny: howling dry wind through grass, a wire fence creaking, a distant horse nervously snorting, low ominous drone, folk horror tension." + NEG, { loop: true }],
  ["latido", 3, "Loud slow human heartbeat thumping, deep bass, tense, getting faster, close up." + NEG],
  ["aviso", 1, "A short sharp horror riser stinger, rising dissonant screech and a sudden hit, warning of an attack." + NEG],
  ["enfermera_furia", 3, "A ghostly nurse's distorted scream mixed with screeching metal surgical tools and a flickering electrical surge, horror." + NEG.replace(" No voice,", "")],
  ["sombra_furia", 3, "A deep demonic whispering growl and a bone-chilling hiss, dark swirling wind, horror." + NEG.replace(" No voice,", "")],
  ["tulevieja_furia", 3, "A blood-curdling witch screech and cackle echoing in the jungle, branches violently shaking, horror." + NEG.replace(" No voice,", "")],
  ["camisa_furia", 3, "A violent horse scream and a roaring supernatural gust of wind, fence wire snapping, horror." + NEG.replace(" No voice,", "")],
  // La Llorona (el ambiente de la pelea es sounds/llorona.mp3, no se genera)
  ["llorona_llanto", 3, "Distant mournful woman weeping and wailing near a river at night, echoing, a faint cry of 'ay mis hijos' without clear words, folk horror, lonely." + NEG.replace(" No voice,", "")],
  ["llorona_aparece", 3, "A ghostly woman's long piercing wail rising out of flowing river water, water splashing, an unearthly cold wind, horror." + NEG.replace(" No voice,", "")],
  ["llorona_huye", 2, "A sorrowful wail fading away over a river, water rippling, descending into silence." + NEG.replace(" No voice,", "")],
  ["llorona_furia", 3, "A terrifying screaming wail of a weeping ghost woman, distorted and echoing over a river, violent water splash, horror." + NEG.replace(" No voice,", "")],
  // El simio de los Caliles (volver_casa, simio.lua): la pelea tambien suena
  ["simio_aparece", 3, "A huge ape-like creature emerging at night: deep guttural growl, heavy breathing and low chest drumming, a branch snapping, horror." + NEG.replace(" No voice,", "")],
  ["simio_huye", 2, "An ape screeching in pain and crashing away through the dark, fading into the distance." + NEG.replace(" No voice,", "")],
  ["simio_furia", 3, "An enraged ape roar, violent chest pounding and a savage scream, terrifying, close." + NEG.replace(" No voice,", "")],
  ["amb_simio", 12, "Dark empty village street at night, tense: distant dogs barking nervously, low unsettling drone, faint heavy footsteps far away, a cold wind, horror dread." + NEG, { loop: true }],
];

const only = process.env.ONLY ? new Set(process.env.ONLY.split(",")) : null;
const todo = SFX.filter(([id]) => (!only || only.has(id)) && (process.env.FORCE || !existsSync(join(OUT, `sfx_duelo_${id}.mp3`))));
const key = process.env.ELEVEN_API_KEY;

console.log(`sfx_duelos: ${todo.length} de ${SFX.length} sonidos por generar (${todo.reduce((s, t) => s + t[1], 0)} s en total)`);
for (const [id, secs] of todo) console.log(`  sfx_duelo_${id}.mp3  ${secs}s`);
if (process.env.DRY || todo.length === 0) process.exit(0);
if (!key) { console.error("sfx_duelos: falta ELEVEN_API_KEY en el entorno"); process.exit(1); }

mkdirSync(OUT, { recursive: true });
let fails = 0;
for (const [id, secs, text, opts] of todo) {
  const call = (extra) => fetch("https://api.elevenlabs.io/v1/sound-generation?output_format=mp3_44100_128", {
    method: "POST",
    headers: { "xi-api-key": key, "Content-Type": "application/json" },
    body: JSON.stringify({ text, duration_seconds: secs, prompt_influence: 0.5, ...extra }),
  });
  let res = await call(opts?.loop ? { loop: true, model_id: "eleven_text_to_sound_v2" } : {});
  if (!res.ok && opts?.loop && res.status !== 401) { console.error(`  ${id}: sin bucle nativo (HTTP ${res.status}), se genera normal`); res = await call({}); }
  if (!res.ok) { fails++; console.error(`  ${id}: HTTP ${res.status} ${(await res.text()).slice(0, 200)}`); if (res.status === 401) break; continue; }
  writeFileSync(join(OUT, `sfx_duelo_${id}.mp3`), Buffer.from(await res.arrayBuffer()));
  console.log(`  ${id}: ok`);
}
process.exit(fails ? 1 : 0);

// Utilidades compartidas de los generadores de la cinematica "camisa blanca" (cut_stage / cut_people / cut_animals).
//   writeSheet(name, fw, fh, frames, tags)  escribe sprites/<name>.png, sprites/<name>.json (Aseprite array)
//                                           y scripts/cutscenes/atlas_<name>.lua (tabla de tags para el motor Lua).
//   outline(f), mirror(f), dither(f, amount, seed), PALETTE
// Modos por variable de entorno:
//   CHECK=1        no escribe: compara bytes con lo que hay en disco y sale con codigo 1 si hay deriva.
//   PREVIEW_DIR=d  ademas escribe previews x4 sobre el color del pasto en d/<name>_grass.png.
// Todo es determinista (rng de vendor/pixelfx/math.mjs, nada de Math.random).
import { writeFileSync, readFileSync, existsSync, mkdirSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { Frame, rgb } from "./draw.mjs";
import { encodePng } from "./png.mjs";
import { rand } from "./vendor/pixelfx/math.mjs";

const HERE = dirname(fileURLToPath(import.meta.url));
export const SPRITES = join(HERE, "..", "..", "sprites");
export const ATLAS_DIR = join(HERE, "..", "..", "scripts", "cutscenes");

/** Color del pasto del potrero, para los previews. */
export const GRASS = [92, 140, 62, 255];

/** Paleta compartida (valores RGBA). Los generadores deben tomar los colores de aqui para que todo case. */
export const PALETTE = {
  outline: rgb("#2b2433"), // contorno oscuro de personajes y animales
  skin: rgb("#c98f64"),
  skinShade: rgb("#a56f4a"),
  hair: rgb("#2e2018"),
  shirtWhite: rgb("#f2efe6"),
  shirtWhiteShade: rgb("#cfcbbd"),
  hat: rgb("#8a6a43"),
  hatShade: rgb("#6a4f30"),
  trousers: rgb("#4a4f66"),
  boots: rgb("#3a2a20"),
  enriqueShirt: rgb("#c24b3a"),
  enriqueCap: rgb("#2f5d8a"),
  mare: rgb("#a8452c"),
  mareShade: rgb("#7e3222"),
  mareLight: rgb("#c9643f"),
  mane: rgb("#2b1a14"),
  foal: rgb("#b9603a"),
  calf: rgb("#e0cfae"),
  calfSpot: rgb("#6b4a33"),
  halter: rgb("#d9c07a"), // gamarron (cabestro de cuerda)
  halterShade: rgb("#a48c4e"),
  grass: GRASS,
  grassDark: rgb("#4a7a3a"),
  grassLight: rgb("#7cae55"),
  dirt: rgb("#8b6b4a"),
  wood: rgb("#6b5236"),
  wire: rgb("#b8bcc4"),
  water: rgb("#4f93c4"),
  waterLight: rgb("#9fd3ea"),
  sky: rgb("#8fc7ee"),
  skyLight: rgb("#cfe8f6"),
  mountain: rgb("#5f7d8f"),
  mountainFar: rgb("#8aa4b4"),
  // texto y UI (cut_ui, ver docs/cutscenes.md)
  black: [0, 0, 0, 255],
  gold: [255, 220, 80, 255],
  uiDark: [40, 36, 60, 255],
  cream: [235, 225, 200, 255],
  blackA160: [0, 0, 0, 160],
  white: [255, 255, 255, 255],
  green: [120, 220, 140, 255],
  grey: [150, 150, 160, 255],
};

/** Voltea horizontalmente (el motor no tiene flip: se hornean frames izquierda/derecha). */
export function mirror(f) {
  const o = new Frame(f.w, f.h);
  for (let y = 0; y < f.h; y++) for (let x = 0; x < f.w; x++) o.set(f.w - 1 - x, y, f.get(x, y));
  return o;
}

/** Contorno de 1px alrededor de los pixeles opacos (4-vecinos). Deja margen en el frame para que quepa. */
export function outline(f, color = PALETTE.outline) {
  const o = new Frame(f.w, f.h);
  o.blit(f, 0, 0);
  for (let y = 0; y < f.h; y++) for (let x = 0; x < f.w; x++) {
    if (f.get(x, y)[3] > 0) continue;
    if (f.get(x - 1, y)[3] > 0 || f.get(x + 1, y)[3] > 0 || f.get(x, y - 1)[3] > 0 || f.get(x, y + 1)[3] > 0) o.set(x, y, color);
  }
  return o;
}

/** Disuelve: borra una fraccion `amount` (0..1) de los pixeles opacos, de forma determinista segun `seed`. */
export function dither(f, amount, seed = 1) {
  const o = new Frame(f.w, f.h);
  for (let y = 0; y < f.h; y++) for (let x = 0; x < f.w; x++) {
    const c = f.get(x, y);
    if (c[3] === 0) continue;
    if (rand(seed, x, y) >= amount) o.set(x, y, c);
  }
  return o;
}

const bytesEqual = (p, buf) => existsSync(p) && Buffer.compare(readFileSync(p), Buffer.from(buf)) === 0;

function emit(path, buf, label) {
  if (process.env.CHECK) {
    if (!bytesEqual(path, buf)) {
      console.error(`cut: DERIVA en ${label}`);
      process.exitCode = 1;
    }
    return;
  }
  writeFileSync(path, buf);
}

/** Texto del atlas Lua (indices de frame base 0, como en Aseprite). */
function atlasLua(name, fw, fh, n, tags) {
  const lines = [`-- Generado por tools/tilegen/cut_shared.mjs (no editar a mano). Hoja: sprites/${name}.png`, "return {", `  w = ${fw}, h = ${fh}, n = ${n},`, "  tags = {"];
  for (const t of tags) {
    lines.push(`    ${t.name} = { from = ${t.from}, to = ${t.to}, ms = ${t.ms}, dir = "${t.direction || "forward"}" },`);
  }
  lines.push("  },", "}", "");
  return lines.join("\n");
}

/**
 * Escribe la hoja (una sola fila), su JSON Aseprite y el atlas Lua.
 * tags: [{name, from, to, direction: "forward"|"pingpong"|"oneshot", ms}] sobre `frames`.
 * "oneshot" se guarda como "forward" en el JSON y como "oneshot" en el atlas Lua.
 */
export function writeSheet(name, fw, fh, frames, tags) {
  const sheet = new Frame(fw * frames.length, fh);
  frames.forEach((f, i) => sheet.blit(f, i * fw, 0));
  const dur = new Array(frames.length).fill(100);
  for (const t of tags) for (let i = t.from; i <= t.to; i++) dur[i] = t.ms;
  const json = {
    frames: frames.map((_, i) => ({
      filename: `${name} ${i}`,
      frame: { x: i * fw, y: 0, w: fw, h: fh },
      rotated: false,
      trimmed: false,
      spriteSourceSize: { x: 0, y: 0, w: fw, h: fh },
      sourceSize: { w: fw, h: fh },
      duration: dur[i],
    })),
    meta: {
      app: "pixelfx-demo",
      version: "1.0",
      format: "RGBA8888",
      size: { w: sheet.w, h: sheet.h },
      scale: "1",
      frameTags: tags.map(({ name: n, from, to, direction }) => ({ name: n, from, to, direction: direction === "oneshot" ? "forward" : direction || "forward" })),
    },
  };
  if (!process.env.CHECK) mkdirSync(ATLAS_DIR, { recursive: true });
  emit(join(SPRITES, `${name}.png`), encodePng(sheet.w, sheet.h, sheet.data), `sprites/${name}.png`);
  emit(join(SPRITES, `${name}.json`), Buffer.from(JSON.stringify(json, null, 1) + "\n"), `sprites/${name}.json`);
  emit(join(ATLAS_DIR, `atlas_${name}.lua`), Buffer.from(atlasLua(name, fw, fh, frames.length, tags)), `scripts/cutscenes/atlas_${name}.lua`);
  console.log(`cut: ${process.env.CHECK ? "checked" : "wrote"} ${name} (${sheet.w}x${sheet.h}, ${frames.length} frames)`);
  if (process.env.PREVIEW_DIR) {
    mkdirSync(process.env.PREVIEW_DIR, { recursive: true });
    const p = sheet.onBackground(GRASS).scaled(4);
    writeFileSync(join(process.env.PREVIEW_DIR, `${name}_grass.png`), encodePng(p.w, p.h, p.data));
  }
}

// Reparto de personajes de Quebrada (pixel art procedural, 24x38, mismo formato que sprites/dummy.*).
//   node tools/tilegen/chars_cast.mjs            escribe sprites/npc_<id>.png/.json (uno por personaje)
//   PREVIEW_DIR=dir node ...                     ademas escribe cast_x4.png (todos juntos, x4)
//   CHECK=1 node ...                             falla si lo escrito en disco difiere (deriva)
// Hoja = 20 fotogramas de 24x38 (480x38), etiquetas: idle_down/up/left/right, walk_down/up/left/right (4 cada una).
// Izquierda = derecha espejada. El jugador es `npc_pj`.
import { writeFileSync, readFileSync, existsSync, mkdirSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { Frame, rgb, shade } from "./draw.mjs";
import { encodePng } from "./png.mjs";

const HERE = dirname(fileURLToPath(import.meta.url));
const SPRITES = join(HERE, "..", "..", "sprites");
const W = 24, H = 38, FRAME_MS = 120;
const C = (h) => rgb(h);

// spec: skin, hair, hairStyle (short|long|bun|bald|cap|hat|curly|braid), shirt, sleeve ("long"|"short"), pants, shoes,
//       dress (color de falda/vestido), apron, glasses, mustache, beard, hatColor, scarf, shawl, ape, shorts, build (1 = normal, 0 = flaco, 2 = robusto)
export const CAST = {
  pj: { skin: "#d9a577", hair: "#2b1d16", hairStyle: "cap", hatColor: "#c0392b", shirt: "#2f9e8f", sleeve: "short", pants: "#3b5a8c", shoes: "#5a3a22" },
  mama: { skin: "#d2a077", hair: "#2a1a14", hairStyle: "bun", shirt: "#c9566b", sleeve: "short", dress: "#5b3a5e", apron: "#efe4cf", shoes: "#4a3426" },
  papa: { skin: "#c58c60", hair: "#1e1612", hairStyle: "short", mustache: "#1e1612", shirt: "#5b8a3c", sleeve: "long", pants: "#3b4a6b", shoes: "#3a2a1c", build: 2 },
  abuela_paula: { skin: "#d9ae88", hair: "#d8d8d8", hairStyle: "bun", glasses: true, shirt: "#8e6bb0", sleeve: "long", dress: "#8e6bb0", shawl: "#d9c9a0", shoes: "#4a3a3a", build: 0 },
  abuelo_pepe: { skin: "#c99a70", hair: "#e8e8e8", hairStyle: "hat", hatColor: "#d8bc6a", mustache: "#e8e8e8", shirt: "#d9c9a0", sleeve: "long", pants: "#6b5238", shoes: "#3a2a1c", build: 0 },
  abuela_ana: { skin: "#cf9d78", hair: "#bdbdbd", hairStyle: "braid", shirt: "#9a3b3b", sleeve: "long", dress: "#9a3b3b", shawl: "#3d3d4d", shoes: "#3a2a2a", build: 0 },
  maria: { skin: "#d4a07a", hair: "#2a1a14", hairStyle: "curly", shirt: "#f1ede2", sleeve: "short", dress: "#2f6b45", apron: "#4a9a62", shoes: "#4a3426", build: 2 },
  lito: { skin: "#d4a07a", hair: "#2a1a14", hairStyle: "cap", hatColor: "#e08a2e", shirt: "#e08a2e", sleeve: "short", pants: "#5a6a8c", shorts: true, shoes: "#8a4a2a", build: 0 },
  enrique: { skin: "#c58c60", hair: "#6a5a4a", hairStyle: "hat", hatColor: "#6b4a2a", mustache: "#6a5a4a", shirt: "#4f78a8", sleeve: "long", pants: "#3a3a44", shoes: "#d8b030", build: 1 },
  vecino: { skin: "#d2a077", hair: "#2a1a14", hairStyle: "hat", hatColor: "#e8d08a", shirt: "#d86a2a", sleeve: "short", pants: "#d8d4c4", shoes: "#4a3426" },
  lencho: { skin: "#c58c60", hair: "#8a8a8a", hairStyle: "bald", beard: "#8a8a8a", shirt: "#b83a3a", sleeve: "long", pants: "#44444c", shoes: "#2a2a2a", build: 2 },
  henry: { skin: "#d2a077", hair: "#2a1a14", hairStyle: "short", shirt: "#e8e2d0", sleeve: "short", pants: "#3b5a8c", shoes: "#3a2a1c", build: 1 },
  tina: { skin: "#d9ae88", hair: "#8a8a8a", hairStyle: "bun", scarf: "#d86a8a", shirt: "#e6a0b8", sleeve: "short", dress: "#e6a0b8", apron: "#f1ede2", shoes: "#4a3a3a" },
  tio: { skin: "#c58c60", hair: "#1e1612", hairStyle: "cap", hatColor: "#3f7a3c", shirt: "#8a6a3a", sleeve: "long", pants: "#3a3a44", shoes: "#3a2a1c" },
  simio: { skin: "#d2a58a", hair: "#4a2c1c", hairStyle: "ape", ape: true, shirt: "#4a2c1c", sleeve: "long", pants: "#3a2216", shoes: "#2a1a12", build: 2 },
  // Duelos con leyendas (scripts/duelos_data.lua): enfermera del Ebais, sombra de la escuela, Tulevieja y el hombre de camisa blanca
  enfermera: { skin: "#e4c4a8", hair: "#241812", hairStyle: "bun", nurse: true, shirt: "#f4f4f2", sleeve: "short", dress: "#f4f4f2", shoes: "#f0f0ee", eyes: "#2a6a8a", build: 1 },
  sombra: { skin: "#17171f", hair: "#17171f", hairStyle: "short", shirt: "#101018", sleeve: "long", pants: "#101018", shoes: "#0c0c12", eyes: "#ff3b2f", build: 1 },
  tulevieja: { skin: "#9aa890", hair: "#d6d6d0", hairStyle: "long", shirt: "#241d2e", sleeve: "long", dress: "#241d2e", shawl: "#4a3a56", shoes: "#1c1620", eyes: "#ffd23a", build: 0 },
  llorona: { skin: "#d4dde2", hair: "#0c0c14", hairStyle: "long", shirt: "#e8ecf4", sleeve: "long", dress: "#e8ecf4", shawl: "#c4cedc", shoes: "#c4cedc", eyes: "#7ad0ff", build: 0 },
  camisa: { skin: "#c99a70", hair: "#2a1a14", hairStyle: "hat", hatColor: "#d9cfa8", shirt: "#f7f6f0", sleeve: "long", pants: "#3a3a44", shoes: "#2a2018", build: 1 },
};

const dk = (c, f) => shade(c, f);

/** Una pose. dir: "down" | "up" | "right". s: fase de zancada -1, 0, 1. */
function pose(sp, dir, s) {
  const f = new Frame(W, H);
  const skin = C(sp.skin), hair = C(sp.hair), shirt = C(sp.shirt), shoes = C(sp.shoes);
  const pants = C(sp.pants || sp.shirt);
  const wide = sp.build === 2 ? 1 : 0, thin = sp.build === 0 ? 1 : 0;
  const long = sp.sleeve === "long";
  const armLen = sp.ape ? 13 : 9;
  const tx0 = dir === "right" ? 9 : 8 - wide, tw = dir === "right" ? 7 + wide : 8 + wide * 2;
  const fl = s > 0 ? 1 : 0, bl = s < 0 ? 1 : 0;

  // ---- piernas / falda ----
  const legC = sp.shorts ? skin : (sp.dress ? skin : pants);
  const dressC = sp.dress ? C(sp.dress) : null;
  const legTop = 26;
  const legs = dir === "right"
    ? [[9 - s, 3, bl], [12 + s, 3, fl]]
    : [[8 - wide + (thin ? 1 : 0), 4, fl], [12 + wide - (thin ? 1 : 0), 4, bl]];
  for (const [x, w, lift] of legs) {
    f.rect(x, legTop, w, 11 - lift, legC);
    if (sp.shorts) f.rect(x, legTop, w, 5, pants);
    f.rect(x, 37 - lift - 1, w, 2, shoes);
  }
  if (sp.build === 2 && !sp.ape && !sp.dress) { /* robusto: ya cuenta en torso */ }
  // ---- torso ----
  f.rect(tx0, 15, tw, 12, shirt);
  if (dressC) { // falda: trapecio hasta la rodilla
    for (let y = 24; y < 32; y++) { const e = Math.floor((y - 24) / 3); f.rect(tx0 - 1 - e, y, tw + 2 + e * 2, 1, dressC); }
  }
  if (sp.apron) {
    const a = C(sp.apron);
    if (dir === "down") f.rect(tx0 + 1, 18, tw - 2, 12, a), f.rect(tx0 + 1, 18, tw - 2, 1, dk(a, 0.85));
    if (dir === "right") f.rect(tx0 + 3, 19, 4, 11, a);
  }
  if (sp.shawl) {
    const sc = C(sp.shawl);
    f.rect(tx0 - 1, 14, tw + 2, 4, sc);
    if (dir === "down") for (let i = 0; i < 4; i++) f.px(tx0 + 1 + i, 18 + (i % 2), sc);
  }
  if (sp.ape) { // pecho claro
    if (dir === "down") f.rect(tx0 + 2, 17, tw - 4, 7, dk(C(sp.skin), 0.8));
  }
  // ---- brazos ----
  const sleeveC = shirt;
  const drawArm = (x, w, dy, back) => {
    const c = back ? dk(sleeveC, 0.8) : sleeveC;
    const sl = long || sp.ape ? armLen - 2 : 4;
    f.rect(x, 16 + dy, w, sl, c);
    f.rect(x, 16 + dy + sl, w, armLen - sl, back ? dk(skin, 0.85) : skin);
  };
  if (dir === "right") {
    drawArm(9, 2, s, true);
    drawArm(13, 2, -s, false);
  } else {
    drawArm(6 - wide, 2, -s, false);
    drawArm(16 + wide, 2, s, false);
  }
  // ---- cabeza ----
  const eyeC = C(sp.eyes || "#1e1e1e");
  const hx = dir === "right" ? 12.5 : 12;
  f.ellipse(hx, 8.5, dir === "right" ? 5 : 5.5, 6.5, skin);
  if (sp.scarf && dir !== "right") f.rect(7, 12, 10, 2, C(sp.scarf));
  const hairHead = (cond) => {
    for (let y = 1; y < 16; y++) for (let x = 3; x < 22; x++) {
      const c = f.get(x, y);
      if (c[3] && c[0] === skin[0] && c[1] === skin[1] && c[2] === skin[2] && cond(x, y)) f.set(x, y, hair);
    }
  };
  const style = sp.hairStyle;
  if (dir === "up") {
    // nuca: pelo cubre toda la cabeza (menos pelones y gorras)
    if (style !== "bald") hairHead((x, y) => y < 13);
  } else if (dir === "down") {
    if (style !== "bald") hairHead((x, y) => y < 5 || (y < 8 && (x < 8 || x > 15)));
  } else if (style !== "bald") {
    hairHead((x, y) => y < 5 || x < 12 && y < 11);
  }
  // cara
  if (dir === "down") {
    if (sp.ape) { f.rect(8, 6, 8, 6, C("#d9b8a0")); }
    f.px(10, 8, eyeC); f.px(14, 8, eyeC);
    if (sp.eyes) { f.px(10, 7, eyeC); f.px(14, 7, eyeC); } // ojos que brillan (2 px)
    f.hline(11, 11, 2, dk(skin, 0.7));
    if (sp.glasses) { f.hline(9, 8, 3, C("#2a2a2a")); f.hline(13, 8, 3, C("#2a2a2a")); f.px(12, 8, C("#2a2a2a")); }
    if (sp.mustache) f.hline(10, 10, 5, C(sp.mustache));
    if (sp.beard) { f.rect(8, 11, 8, 4, C(sp.beard)); f.px(11, 11, dk(skin, 0.7)); f.px(12, 11, dk(skin, 0.7)); }
  } else if (dir === "right") {
    if (sp.ape) f.rect(14, 6, 4, 6, C("#d9b8a0"));
    f.px(15, 8, eyeC);
    if (sp.eyes) f.px(15, 7, eyeC);
    f.px(17, 10, skin);
    if (sp.glasses) { f.hline(14, 8, 3, C("#2a2a2a")); }
    if (sp.mustache) f.hline(15, 11, 3, C(sp.mustache));
    if (sp.beard) f.rect(12, 11, 6, 4, C(sp.beard));
  }
  // ---- pelo largo / moño / trenza / rizos ----
  if (style === "long" || style === "braid") {
    const len = style === "braid" ? 24 : 20;
    if (dir === "up") f.rect(7, 12, 10, len - 12, hair);
    else if (dir === "down") { f.rect(6, 8, 2, 9, hair); f.rect(16, 8, 2, 9, hair); }
    else f.rect(8, 8, 3, len - 8, hair);
    if (style === "braid" && dir === "down") f.rect(17, 14, 2, 10, hair);
  }
  if (style === "bun") {
    if (dir === "up") f.ellipse(12, 3, 3, 2.5, hair);
    else if (dir === "right") f.ellipse(9, 4, 2.5, 2.5, hair);
    else f.ellipse(12, 1.5, 3, 2, hair);
  }
  if (style === "curly") {
    f.ellipse(12, 4, 7, 4, hair);
    if (dir === "up") f.rect(6, 4, 12, 9, hair);
    else { f.rect(5, 5, 2, 6, hair); f.rect(17, 5, 2, 6, hair); }
  }
  if (style === "ape") { // pelo largo y orejas
    f.ellipse(12, 5, 6.5, 4.5, hair);
    f.rect(5, 6, 2, 4, hair); f.rect(17, 6, 2, 4, hair);
  }
  // ---- sombreros ----
  if (style === "cap") {
    const hc = C(sp.hatColor);
    f.rect(7, 2, 10, 4, hc);
    if (dir === "down") f.rect(7, 5, 10, 1, dk(hc, 0.8));
    if (dir === "right") f.rect(15, 5, 6, 2, dk(hc, 0.8));
    if (dir === "up") f.rect(7, 2, 10, 5, hc);
  }
  if (style === "hat") {
    const hc = C(sp.hatColor);
    f.rect(8, 0, 8, 5, hc);
    f.rect(3, 4, 18, 2, dk(hc, 0.9));
    f.hline(8, 4, 8, dk(hc, 0.7));
  }
  if (sp.nurse) { // cofia blanca con una cruz roja y cruz roja al pecho
    const w = C("#f7f7f5"), r = C("#d8262c");
    if (dir === "down") { f.rect(8, 1, 8, 3, w); f.rect(7, 3, 10, 1, dk(w, 0.88)); f.px(11, 2, r); f.px(12, 2, r); f.rect(11, 18, 3, 1, r); f.rect(12, 17, 1, 3, r); }
    else if (dir === "right") { f.rect(9, 1, 7, 3, w); f.rect(8, 3, 8, 1, dk(w, 0.88)); f.rect(11, 18, 3, 1, r); f.rect(12, 17, 1, 3, r); }
    else { f.rect(8, 1, 8, 4, w); f.rect(7, 4, 10, 1, dk(w, 0.88)); }
  }
  return f;
}

function tone(f) {
  for (let y = 0; y < f.h; y++) for (let x = 0; x < f.w; x++) {
    const c = f.get(x, y);
    if (c[3] === 0) continue;
    if (x >= 16 && y >= 16) f.set(x, y, shade(c, 0.86));
  }
  return f;
}

function outline(f, col) {
  const o = new Frame(f.w, f.h);
  for (let y = 0; y < f.h; y++) for (let x = 0; x < f.w; x++) o.set(x, y, f.get(x, y));
  for (let y = 0; y < f.h; y++) for (let x = 0; x < f.w; x++) {
    if (f.get(x, y)[3]) continue;
    if ([[1, 0], [-1, 0], [0, 1], [0, -1]].some(([dx, dy]) => f.get(x + dx, y + dy)[3] > 0)) o.set(x, y, col);
  }
  return o;
}

function mirror(f) {
  const o = new Frame(f.w, f.h);
  for (let y = 0; y < f.h; y++) for (let x = 0; x < f.w; x++) o.set(f.w - 1 - x, y, f.get(x, y));
  return o;
}

const OUT = rgb("#241a18");
const render = (sp, dir, s) => outline(tone(pose(sp, dir, s)), OUT);
const PHASES = [0, 1, 0, -1];
const DIRS = ["down", "up", "left", "right"];

export function sheetOf(sp) {
  const frames = [];
  for (const d of DIRS) frames.push(d === "left" ? mirror(render(sp, "right", 0)) : render(sp, d, 0));
  for (const d of DIRS) for (const s of PHASES) frames.push(d === "left" ? mirror(render(sp, "right", s)) : render(sp, d, s));
  const sheet = new Frame(W * frames.length, H);
  frames.forEach((f, i) => sheet.blit(f, i * W, 0));
  return sheet;
}

function jsonOf(id, n) {
  const frameTags = [
    ...DIRS.map((d, i) => ({ name: `idle_${d}`, from: i, to: i, direction: "forward" })),
    ...DIRS.map((d, i) => ({ name: `walk_${d}`, from: 4 + i * 4, to: 4 + i * 4 + 3, direction: "forward" })),
  ];
  return JSON.stringify({
    frames: Array.from({ length: n }, (_, i) => ({
      filename: `${id} ${i}`, frame: { x: i * W, y: 0, w: W, h: H }, rotated: false, trimmed: false,
      spriteSourceSize: { x: 0, y: 0, w: W, h: H }, sourceSize: { w: W, h: H }, duration: FRAME_MS,
    })),
    meta: { app: "quebrada-cast", version: "1.0", format: "RGBA8888", size: { w: W * n, h: H }, scale: "1", frameTags },
  }, null, 1) + "\n";
}

const check = !!process.env.CHECK;
let drift = 0;
const preview = [];
for (const [id, sp] of Object.entries(CAST)) {
  const sheet = sheetOf(sp);
  const png = Buffer.from(encodePng(sheet.w, sheet.h, sheet.data));
  const js = jsonOf(`npc_${id}`, sheet.w / W);
  const pp = join(SPRITES, `npc_${id}.png`), jp = join(SPRITES, `npc_${id}.json`);
  if (check) {
    if (!existsSync(pp) || !readFileSync(pp).equals(png) || !existsSync(jp) || readFileSync(jp, "utf8") !== js) { console.error(`deriva: npc_${id}`); drift++; }
  } else { writeFileSync(pp, png); writeFileSync(jp, js); }
  preview.push(sheet);
}
if (check) process.exit(drift ? 1 : 0);
console.log(`chars_cast: ${preview.length} personajes -> sprites/npc_<id>.png/.json`);
if (process.env.PREVIEW_DIR) {
  mkdirSync(process.env.PREVIEW_DIR, { recursive: true });
  // por personaje: idle down, up, right + walk_down 2 + walk_right 2
  const pick = [0, 1, 3, 5, 7, 17, 19];
  const out = new Frame(pick.length * W + 2, preview.length * H + 2);
  for (let r = 0; r < preview.length; r++) pick.forEach((fi, c) => out.blit(preview[r].slice(fi * W, 0, W, H), 1 + c * W, 1 + r * H));
  const big = out.onBackground([96, 150, 70, 255]).scaled(3);
  writeFileSync(join(process.env.PREVIEW_DIR, "cast_x4.png"), encodePng(big.w, big.h, big.data));
}

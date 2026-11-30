// Arte del album de leyendas de la libreta: un retrato de 64x64 por leyenda (busto del personaje de chars_cast.mjs sobre un
// fondo con el ambiente de la leyenda) y una hoja de siluetas (solo la figura, para lo que aun no se ha descubierto).
//   node tools/tilegen/leyendas.mjs            escribe sprites/leyendas.png y sprites/leyendas_sil.png (tiras de 64x64)
//   PREVIEW_DIR=dir node ...                   ademas escribe leyendas_x4.png
//   CHECK=1 node ...                           falla si lo escrito en disco difiere (deriva)
// Orden de las tarjetas = scripts/leyendas.lua (DEFS): chequelo, mono, camisa_blanca, enfermera, sombra, tulevieja, llorona, come_monos.
import { writeFileSync, readFileSync, existsSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { Frame, rgb, mix, withAlpha } from "./draw.mjs";
import { encodePng } from "./png.mjs";

// chars_cast.mjs escribe sus hojas al importarse (y sale con CHECK): se importa sin CHECK y se repone
const ck = process.env.CHECK; delete process.env.CHECK;
const { CAST, sheetOf } = await import("./chars_cast.mjs");
if (ck) process.env.CHECK = ck;

const HERE = dirname(fileURLToPath(import.meta.url));
const GAME = join(HERE, "..", "..");
const S = 64;
const C = (h) => rgb(h);

const gradient = (f, top, bot) => { for (let y = 0; y < S; y++) f.rect(0, y, S, 1, mix(C(top), C(bot), y / (S - 1))); };
const stars = (f, n, seed, maxY = 36) => { let s = seed; for (let i = 0; i < n; i++) { s = (s * 1103515245 + 12345) & 0x7fffffff; const x = s % S; s = (s * 1103515245 + 12345) & 0x7fffffff; const y = s % maxY; f.px(x, y, C("#f4f0d8")); } };

/** Busto (cabeza y torso) del personaje, escalado x2, pegado abajo y centrado. */
function bust(id) {
  const sheet = sheetOf(CAST[id]); // fotograma 0 = idle_down (24x38)
  const b = new Frame(24, 28);
  for (let y = 0; y < 28; y++) for (let x = 0; x < 24; x++) b.set(x, y, sheet.get(x, y));
  const big = b.scaled(2);
  const f = new Frame(S, S);
  f.blit(big, 8, S - big.h);
  return f;
}

// ---- fondos y figuras: cada leyenda devuelve { bg(f), fig(f) } ----
const LEG = [
  { // El chequelo: un alma en pena con una lucecita; sin personaje, la luz es la figura
    bg: (f) => {
      gradient(f, "#04060f", "#0d1830"); stars(f, 14, 7, 30);
      for (let i = 0; i < 3; i++) f.ellipse(32, 28, 22 - i * 5, 18 - i * 4, withAlpha(C("#ffd870"), 26 + i * 14)); // halo
      for (const [x, y] of [[6, 52], [14, 56], [48, 54], [56, 50]]) f.ellipse(x, y, 4, 2, withAlpha(C("#0a1a10"), 220)); // matorrales
    },
    fig: (f) => { f.ellipse(32, 28, 9, 10, C("#fff2b0")); f.ellipse(32, 28, 5, 6, C("#ffffff")); f.line(32, 38, 30, 46, C("#fff2b0")); f.line(32, 38, 35, 45, C("#fff2b0")); },
    figOnly: true,
  },
  { // El simio de los Caliles: calle de noche bajo un poste
    bg: (f) => {
      gradient(f, "#080d26", "#1c2754"); stars(f, 10, 11, 28);
      f.ellipse(12, 14, 18, 16, withAlpha(C("#ffd870"), 40)); f.rect(11, 14, 2, 44, C("#2a2a36")); f.rect(8, 12, 8, 3, C("#3a3a48")); f.ellipse(12, 14, 3, 2, C("#fff0a0"));
      f.rect(0, 52, S, 12, C("#2a2c3a")); for (let x = 4; x < S; x += 12) f.rect(x, 58, 6, 1, C("#a8a060"));
    },
    id: "simio",
  },
  { // El hombre de camisa blanca: potrero al atardecer
    bg: (f) => {
      gradient(f, "#f0a860", "#6a3a5c"); f.ellipse(46, 40, 11, 11, withAlpha(C("#ffe090"), 200));
      f.rect(0, 50, S, 14, C("#3a5a2a")); f.rect(0, 50, S, 1, C("#5a7a3a"));
      for (let x = 2; x < S; x += 10) { f.rect(x, 40, 2, 14, C("#4a3220")); } f.rect(0, 43, S, 1, C("#2a1c12")); f.rect(0, 48, S, 1, C("#2a1c12"));
    },
    id: "camisa",
  },
  { // La enfermera del Ebais: pared celeste y luz fluorescente
    bg: (f) => {
      gradient(f, "#c9e4e6", "#8db4b8"); f.rect(0, 40, S, 24, C("#7aa0a6")); f.rect(0, 40, S, 1, C("#b8d8da"));
      f.rect(12, 3, 40, 4, C("#f6fdff")); f.ellipse(32, 8, 26, 8, withAlpha(C("#ffffff"), 50));
      f.rect(51, 14, 9, 9, C("#f4f4f2")); f.rect(54, 15, 3, 7, C("#d8262c")); f.rect(52, 17, 7, 3, C("#d8262c"));
    },
    id: "enfermera",
  },
  { // La sombra de la escuela: corredor al atardecer y ventanas
    bg: (f) => {
      gradient(f, "#2c1f4e", "#5f4482"); stars(f, 8, 3, 20);
      for (const x of [4, 22, 40]) { f.rect(x, 12, 14, 20, C("#e8c870")); f.rect(x, 12, 14, 20, withAlpha(C("#5f4482"), 90)); f.rect(x + 6, 12, 2, 20, C("#3a2a5a")); f.rect(x, 21, 14, 2, C("#3a2a5a")); }
      f.rect(0, 52, S, 12, C("#3a2a56")); f.ellipse(44, 54, 30, 4, withAlpha(C("#0a0618"), 160)); // sombra larga en el piso
    },
    id: "sombra",
  },
  { // La Tulevieja: monte de noche con luna, ramas y bejucos
    bg: (f) => {
      gradient(f, "#07170e", "#1c4228"); f.ellipse(50, 11, 7, 7, C("#f2eecc")); f.ellipse(50, 11, 11, 11, withAlpha(C("#f2eecc"), 40));
      f.rect(0, 0, 6, S, C("#06100a")); f.rect(58, 0, 6, S, C("#06100a")); f.line(6, 14, 24, 8, C("#06100a")); f.line(58, 20, 40, 12, C("#06100a"));
      for (const x of [14, 22, 44]) f.line(x, 0, x + 1, 18 + (x % 7), C("#10301a"));
    },
    id: "tulevieja",
  },
  { // La Llorona: orilla de la quebrada de noche, con luna y niebla
    bg: (f) => {
      gradient(f, "#070d24", "#16385a"); stars(f, 12, 21, 26);
      f.ellipse(14, 12, 7, 7, C("#eef0d8")); f.ellipse(14, 12, 12, 12, withAlpha(C("#eef0d8"), 38));
      f.rect(0, 44, S, 20, C("#0e2a44")); for (const [x, y, w] of [[4, 47, 14], [30, 50, 18], [8, 56, 20], [40, 58, 16], [22, 53, 10]]) f.rect(x, y, w, 1, C("#5f8fb4"));
      f.ellipse(32, 46, 34, 5, withAlpha(C("#c8d8e8"), 70)); // niebla sobre el agua
      for (const x of [3, 8, 55, 60]) { f.line(x, 44, x - 1, 32, C("#0a2018")); f.line(x + 1, 44, x + 2, 34, C("#0a2018")); }
    },
    id: "llorona",
  },
  { // Los come-monos: dia soleado, platanos y una banana
    bg: (f) => {
      gradient(f, "#8ad0f4", "#dff3ff"); f.ellipse(14, 10, 6, 6, C("#fff3a0"));
      f.rect(0, 46, S, 18, C("#5aa040")); f.ellipse(40, 50, 34, 8, C("#6cb84a"));
      f.rect(54, 22, 3, 30, C("#7a5a30")); for (const [x, y] of [[48, 22], [60, 20], [46, 28], [62, 27]]) f.line(55, 24, x, y, C("#3f8a2a"));
      f.line(50, 56, 56, 52, C("#f4d03a")); f.line(51, 57, 58, 53, C("#e8b82a")); f.line(52, 58, 58, 55, C("#f4d03a")); // banana
    },
    id: "simio",
  },
];

function buildSheets() {
  const cards = new Frame(S * LEG.length, S), sils = new Frame(S * LEG.length, S);
  LEG.forEach((l, i) => {
    const card = new Frame(S, S);
    l.bg(card);
    const fig = new Frame(S, S);
    if (l.figOnly) l.fig(fig); else fig.blit(bust(l.id), 0, 0);
    card.blit(fig, 0, 0);
    if (l.figOnly) { card.blit(fig, 0, 0); }
    cards.blit(card, i * S, 0);
    // silueta: solo la figura, plana
    const sil = new Frame(S, S);
    for (let y = 0; y < S; y++) for (let x = 0; x < S; x++) {
      if (!fig.get(x, y)[3]) continue;
      const edge = [[1, 0], [-1, 0], [0, 1], [0, -1]].some(([dx, dy]) => !fig.get(x + dx, y + dy)[3]);
      sil.set(x, y, edge ? C("#6a5a46") : C("#9a8a70"));
    }
    sils.blit(sil, i * S, 0);
  });
  return { cards, sils };
}

const { cards, sils } = buildSheets();
const out = [[join(GAME, "sprites", "leyendas.png"), cards], [join(GAME, "sprites", "leyendas_sil.png"), sils]];
let drift = 0;
for (const [p, f] of out) {
  const png = Buffer.from(encodePng(f.w, f.h, f.data));
  if (process.env.CHECK) { if (!existsSync(p) || !readFileSync(p).equals(png)) { console.error(`leyendas: deriva en ${p}`); drift++; } }
  else writeFileSync(p, png);
}
if (process.env.CHECK) process.exit(drift ? 1 : 0);
if (process.env.PREVIEW_DIR) {
  const big = cards.scaled(4);
  writeFileSync(join(process.env.PREVIEW_DIR, "leyendas_x4.png"), encodePng(big.w, big.h, big.data));
}
console.log(`leyendas: ${LEG.length} retratos -> sprites/leyendas.png, sprites/leyendas_sil.png`);

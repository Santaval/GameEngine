// Hallazgos (huevos de pascua): arte de los objetos escondidos y sus posiciones en zona1.
//   node tools/tilegen/hallazgos.mjs            escribe sprites/hallazgos.png (14 iconos de 16x16 en una tira)
//                                               y scripts/hallazgos_data.lua (posiciones en pixeles)
//   PREVIEW_DIR=dir node ...                    ademas escribe hallazgos_x8.png
//   CHECK=1 node ...                            falla si lo escrito en disco difiere (deriva)
// Las posiciones salen de maps/zona1.tmx: se eligen (con semilla fija) tiles alcanzables desde el spawn,
// con margen de 1 tile alrededor, dentro de una caja de busqueda por objeto y lejos de los demas.
import { writeFileSync, readFileSync, existsSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { Frame, rgb, shade } from "./draw.mjs";
import { encodePng } from "./png.mjs";

const HERE = dirname(fileURLToPath(import.meta.url));
const GAME = join(HERE, "..", "..");
const S = 16;
const C = rgb;
const OUT = C("#2a1c14");

// id, caja de busqueda en tiles [x0, x1, y0, y1], dibujo
const EGGS = [
  { id: "bota", box: [80, 200, 6, 22] },
  { id: "mono", box: [90, 150, 60, 100] },
  { id: "moneda", box: [180, 260, 160, 185] },
  { id: "carta", box: [330, 420, 118, 135] },
  { id: "pelota", box: [225, 262, 105, 125] },
  { id: "radio", box: [440, 520, 122, 145] },
  { id: "sombrero", box: [300, 380, 40, 80] },
  { id: "olla", box: [380, 470, 30, 60] },
  { id: "farol", box: [480, 570, 100, 112] },
  { id: "huevo", box: [150, 230, 125, 160] },
  { id: "foto", box: [330, 420, 150, 185] },
  { id: "guitarra", box: [440, 575, 140, 185] },
  { id: "cometa", box: [250, 330, 70, 100] },
  { id: "piedra", box: [60, 140, 110, 170] },
  // Guanacaste
  { id: "espuelas", box: [380, 470, 100, 118] },
  { id: "marimba", box: [260, 330, 125, 150] },
  { id: "jicaro", box: [150, 240, 25, 60] },
  { id: "comal", box: [480, 570, 125, 150] },
  { id: "lazo", box: [330, 420, 60, 100] },
  { id: "oreja", box: [200, 290, 60, 100] },
  { id: "machete", box: [420, 500, 60, 100] },
  { id: "cacho", box: [100, 180, 110, 150] },
  { id: "metate", box: [200, 330, 140, 170] },
  { id: "guaria", box: [500, 575, 60, 100] },
];

// ---------- arte ----------
function disc(f, cx, cy, r, c) { f.ellipse(cx, cy, r, r, c); }

const DRAW = {
  bota(f) {
    const y = C("#e0b52a"), yd = C("#b08a1c"), k = C("#3a3a3a");
    f.rect(6, 2, 5, 9, y); f.rect(6, 2, 1, 9, shade(y, 1.15)); f.rect(10, 2, 1, 9, yd);
    f.rect(6, 10, 9, 4, y); f.rect(13, 11, 2, 3, yd);
    f.rect(6, 13, 9, 2, k); f.rect(6, 2, 5, 1, yd);
    f.px(8, 5, shade(y, 1.3));
  },
  mono(f) {
    const b = C("#8a5a34"), l = C("#d9b48a"), d = C("#5a3a22");
    f.ellipse(8, 11.5, 3.6, 3.4, b); f.ellipse(8, 12, 2, 2.2, l);
    f.rect(3, 9, 2, 5, b); f.rect(11, 9, 2, 5, b);
    f.rect(5, 14, 2, 2, d); f.rect(9, 14, 2, 2, d);
    disc(f, 3.5, 5, 1.7, b); disc(f, 12.5, 5, 1.7, b); disc(f, 3.5, 5, 0.8, l); disc(f, 12.5, 5, 0.8, l);
    f.ellipse(8, 5.5, 4, 3.6, b); f.ellipse(8, 6.5, 2.6, 2, l);
    f.px(6, 5, C("#1a1010")); f.px(10, 5, C("#1a1010")); f.px(8, 7, d);
    f.rect(13, 12, 2, 1, b); f.rect(14, 10, 1, 3, b);
  },
  moneda(f) {
    const g = C("#e8c23a"), gd = C("#a8861c"), gl = C("#fff3a8");
    f.ellipse(8, 9, 5.5, 5.5, gd); f.ellipse(8, 8.6, 5, 5, g); f.ellipse(8, 8.6, 3.6, 3.6, gd); f.ellipse(8, 8.6, 3.2, 3.2, g);
    f.rect(7, 6, 3, 1, gd); f.rect(7, 6, 1, 2, gd); f.rect(7, 8, 3, 1, gd); f.rect(9, 9, 1, 2, gd); f.rect(7, 11, 3, 1, gd);
    f.px(4, 6, gl); f.px(5, 5, gl);
  },
  carta(f) {
    const p = C("#f1e6c8"), pd = C("#c8b890"), ln = C("#8a7a60");
    f.rect(3, 3, 10, 11, p); f.rect(3, 13, 10, 1, pd); f.rect(12, 3, 1, 11, pd);
    for (let i = 0; i < 4; i++) f.rect(5, 5 + i * 2, 6 - (i === 3 ? 3 : 0), 1, ln);
    f.ellipse(11, 12, 2, 2, C("#b83a3a")); f.px(10, 11, C("#e06a6a"));
  },
  pelota(f) {
    const w = C("#f4f2ea"), k = C("#33363c"), sh = C("#c6c4ba");
    f.ellipse(8, 8.6, 6, 6, sh); f.ellipse(8, 8.2, 5.6, 5.6, w);
    f.rect(7, 6, 3, 3, k); f.px(6, 7, k); f.px(10, 7, k); f.px(8, 9, k);
    f.rect(3, 9, 2, 2, k); f.rect(12, 9, 2, 2, k); f.rect(7, 12, 3, 2, k); f.px(4, 5, k); f.px(11, 4, k);
    f.px(5, 6, C("#ffffff"));
  },
  radio(f) {
    const b = C("#8a3a2a"), bd = C("#5a2418"), m = C("#d8c9a0"), k = C("#2a2a2a");
    f.rect(2, 6, 12, 9, b); f.rect(2, 14, 12, 1, bd); f.rect(2, 6, 12, 1, shade(b, 1.25));
    f.rect(3, 8, 5, 5, m); for (let i = 0; i < 3; i++) f.rect(4, 9 + i * 2, 3, 1, k);
    disc(f, 11, 9, 1.8, k); disc(f, 11, 9, 0.8, C("#d8b030")); f.rect(9, 12, 4, 1, m);
    f.line(12, 6, 14, 1, C("#b0b0b8"));
  },
  sombrero(f) {
    const s = C("#d8b86a"), sd = C("#a88a44"), r = C("#b83a3a");
    f.ellipse(8, 11, 7.5, 3.2, sd); f.ellipse(8, 10.4, 7.5, 3, s);
    f.ellipse(8, 7, 4, 4, s); f.rect(4, 7, 8, 2, r); f.rect(4, 7, 8, 1, shade(r, 1.2));
    f.ellipse(8, 4.6, 3, 1.6, shade(s, 1.12));
    for (let x = 2; x < 14; x += 3) f.px(x, 11, sd);
  },
  olla(f) {
    const k = C("#3b3b44"), kl = C("#6a6a78"), kd = C("#22222a");
    f.ellipse(8, 10.5, 6, 5, k); f.rect(3, 5, 10, 2, kd); f.rect(4, 5, 8, 1, kl);
    f.rect(1, 8, 2, 2, kd); f.rect(13, 8, 2, 2, kd);
    f.rect(4, 14, 2, 2, kd); f.rect(10, 14, 2, 2, kd);
    f.px(5, 9, kl); f.px(5, 10, kl); f.px(6, 8, kl);
    f.ellipse(8, 5.5, 3.6, 1, C("#1a1a20"));
  },
  farol(f) {
    const m = C("#6a4a2a"), gl = C("#f0a838"), fl = C("#fff0a0");
    f.rect(4, 13, 8, 2, m); f.rect(4, 3, 8, 2, m); f.rect(5, 5, 6, 8, gl);
    f.rect(5, 5, 1, 8, shade(gl, 1.2)); f.rect(10, 5, 1, 8, shade(gl, 0.7));
    f.rect(7, 7, 2, 4, fl); f.px(8, 6, fl);
    f.rect(7, 1, 2, 2, m); f.px(6, 2, m); f.px(9, 2, m);
  },
  huevo(f) {
    const s = C("#c8a248"), sd = C("#9a7a30"), e = C("#f4ecd8"), ed = C("#d0c4a0");
    f.ellipse(8, 12, 7, 3, sd); f.ellipse(8, 11.4, 7, 2.8, s);
    for (let x = 2; x < 14; x += 2) f.px(x, 10, sd);
    f.ellipse(8, 8, 3.2, 4.2, ed); f.ellipse(7.8, 7.6, 3, 4, e);
    f.px(6, 5, C("#ffffff")); f.px(9, 9, ed);
  },
  foto(f) {
    const w = C("#7a4e2a"), wl = C("#a8764a"), sky = C("#8ac4e8"), gr = C("#5aa044"), mt = C("#4a6a58");
    f.rect(2, 3, 12, 10, w); f.rect(2, 3, 12, 1, wl); f.rect(2, 3, 1, 10, wl);
    f.rect(4, 5, 8, 6, sky); f.rect(4, 9, 8, 2, gr);
    f.px(8, 6, mt); f.rect(7, 7, 3, 2, mt); f.px(8, 6, mt); f.rect(5, 6, 1, 1, C("#ffffff")); f.rect(10, 5, 1, 1, C("#fff6a0"));
    f.rect(6, 13, 4, 2, shade(w, 0.8));
  },
  guitarra(f) {
    const w = C("#b8743a"), wd = C("#7a4a22"), k = C("#2a1c14");
    f.line(12, 2, 7, 8, wd); f.line(13, 2, 8, 8, wd); f.rect(12, 1, 3, 2, k);
    f.ellipse(6.5, 11, 3.6, 3.4, w); f.ellipse(5, 9.2, 2.6, 2.4, w); f.ellipse(6, 10.4, 1.3, 1.3, k);
    f.px(4, 12, wd); f.px(7, 13, wd); f.px(3, 9, shade(w, 1.2));
  },
  cometa(f) {
    const r = C("#d83a3a"), y = C("#f0c840"), k = C("#7a5a3a");
    for (let i = 0; i < 6; i++) { f.rect(8 - i, 1 + i, 1 + i * 2, 1, i < 3 ? r : y); }
    for (let i = 0; i < 4; i++) f.rect(3 + i, 7 + i, 1 + (5 - i) * 2 - 2, 1, i < 2 ? y : r);
    f.line(8, 1, 8, 11, k);
    f.px(8, 12, C("#e8e8e8")); f.px(9, 13, r); f.px(8, 14, y); f.px(7, 15, r);
  },
  piedra(f) {
    const g = C("#8a8d94"), gd = C("#5c5f68"), gl = C("#b4b7be");
    f.ellipse(8, 10, 6.4, 4.8, gd); f.ellipse(8, 9.4, 6.2, 4.6, g); f.ellipse(6.4, 7.6, 3, 1.6, gl);
    const p = C("#e8508a"), y = C("#f0d040");
    f.px(6, 8, p); f.px(8, 8, p); f.px(5, 9, p); f.px(6, 9, p); f.px(7, 9, p); f.px(8, 9, p); f.px(9, 9, p);
    f.px(6, 10, p); f.px(7, 10, p); f.px(8, 10, p); f.px(7, 11, p);
    f.px(11, 7, y); f.px(11, 11, y); f.px(4, 11, y);
  },
  espuelas(f) {
    const m = C("#b8bcc4"), md = C("#7a7e88"), l = C("#7a4a28");
    f.rect(2, 4, 3, 9, l); f.rect(11, 4, 3, 9, l); f.rect(2, 12, 12, 2, l); f.rect(2, 4, 12, 1, shade(l, 1.2)); // correa en U
    f.rect(2, 12, 12, 1, md);
    disc(f, 8, 12, 2.3, md); disc(f, 8, 12, 1.3, m);
    for (let a = 0; a < 6; a++) { const t = a * Math.PI / 3; f.px(8 + Math.cos(t) * 3.4, 12 + Math.sin(t) * 3.4, m); }
    f.rect(7, 13, 2, 1, C("#2a1c14"));
  },
  marimba(f) {
    const w = C("#9a5a2a"), wd = C("#6a3a18"), t = C("#d8a860");
    f.rect(1, 12, 14, 2, wd); f.rect(2, 14, 2, 2, wd); f.rect(12, 14, 2, 2, wd);
    for (let i = 0; i < 7; i++) { const h = 9 - i; f.rect(1 + i * 2, 12 - h, 2, h, i % 2 ? w : t); f.rect(1 + i * 2, 12 - h, 2, 1, shade(t, 1.15)); }
    f.rect(1, 3, 14, 1, C("#00000000"));
    f.rect(0, 13, 16, 1, wd);
  },
  jicaro(f) {
    const g = C("#a8742a"), gd = C("#6e4a1a"), gl = C("#d9a850");
    f.ellipse(8, 9.5, 6.5, 4.8, gd); f.rect(1, 7, 14, 2, gd); f.ellipse(8, 9, 6.2, 4.5, g);
    f.ellipse(8, 7, 6, 1.6, C("#3a2410")); f.ellipse(8, 7.4, 5, 1.1, C("#5a3a18"));
    f.px(4, 10, gl); f.px(5, 11, gl); f.px(3, 9, gl);
    f.rect(6, 4, 4, 1, C("#d8b048")); f.px(5, 5, C("#d8b048"));
  },
  comal(f) {
    const k = C("#3a3a40"), kl = C("#5a5a64"), t = C("#e8cc8a"), td = C("#b8924a");
    f.ellipse(8, 11, 7.5, 3.6, k); f.ellipse(8, 10.4, 7.5, 3.3, kl);
    f.ellipse(6, 9.6, 3, 1.8, td); f.ellipse(6, 9.2, 3, 1.7, t); f.ellipse(11, 11, 2.8, 1.5, td); f.ellipse(11, 10.7, 2.8, 1.4, t);
    f.px(5, 9, td); f.px(7, 9, td); f.px(11, 10, td); f.px(10, 11, td);
    f.px(8, 4, C("#cccccc")); f.px(9, 3, C("#cccccc")); f.px(7, 2, C("#cccccc")); // humo
  },
  lazo(f) {
    const r = C("#c8a05a"), rd = C("#8a6a30");
    for (let i = 0; i < 3; i++) { f.ellipse(8, 10, 6 - i * 1.7, 4.6 - i * 1.3, rd); f.ellipse(8, 9.6, 5.6 - i * 1.7, 4.2 - i * 1.3, r); }
    f.ellipse(8, 9.6, 1.4, 1, C("#00000000"));
    f.rect(8, 9, 2, 1, rd);
    for (let x = 3; x < 14; x += 2) f.px(x, 6, rd);
    f.rect(12, 12, 3, 1, r); f.rect(14, 13, 2, 1, r); f.px(15, 14, rd);
  },
  oreja(f) {
    const b = C("#4a2c1a"), bl = C("#7a4a2c"), bd = C("#2e1a0e");
    f.ellipse(8, 9, 6.6, 5.6, bd); f.ellipse(8, 8.6, 6.4, 5.2, b);
    f.rect(10, 4, 4, 2, b); f.rect(3, 6, 2, 2, C("#00000000"));
    f.ellipse(8, 8.6, 3.6, 2.8, bl); f.ellipse(8, 8.6, 2.2, 1.6, b);
    f.px(5, 6, bl); f.px(6, 5, bl); f.px(11, 11, bl);
    f.px(13, 5, bl);
  },
  machete(f) {
    const m = C("#c0c4cc"), md = C("#7e828c"), h = C("#6a3a1c");
    f.line(2, 13, 11, 4, md); f.line(3, 13, 12, 4, m); f.line(2, 12, 11, 3, m); f.line(3, 12, 12, 3, md);
    f.line(11, 5, 13, 3, h); f.line(12, 5, 14, 3, h); f.line(12, 4, 14, 2, h); f.px(14, 2, C("#2a1c14"));
    f.rect(10, 3, 2, 2, C("#8a8e98"));
    f.px(5, 11, C("#ffffff"));
  },
  cacho(f) {
    const c = C("#e8dcc0"), cd = C("#a89870"), t = C("#3a3028");
    f.ellipse(4.5, 11, 3.6, 3.4, cd); f.ellipse(4.5, 10.6, 3.4, 3.1, c);
    f.rect(4, 6, 4, 3, c); f.rect(6, 4, 3, 3, c); f.rect(8, 2, 3, 3, c); f.rect(10, 1, 3, 2, t); f.px(13, 1, t);
    f.rect(3, 9, 3, 3, C("#2a1c14")); f.px(6, 6, cd); f.px(7, 4, cd); f.px(3, 8, cd);
    f.px(5, 12, cd); f.px(2, 11, cd);
  },
  metate(f) {
    const s = C("#6a6258"), sl = C("#8a8274"), sd = C("#443e36");
    f.rect(2, 8, 12, 5, sd); f.rect(2, 6, 12, 3, s); f.rect(3, 6, 10, 1, sl);
    f.rect(3, 13, 2, 2, sd); f.rect(11, 13, 2, 2, sd);
    f.rect(3, 7, 10, 1, C("#4a443c"));
    f.rect(4, 3, 8, 3, C("#8a8274")); f.rect(4, 3, 8, 1, C("#aaa296")); f.rect(11, 4, 1, 2, sd);
    f.px(6, 8, sl); f.px(9, 8, sl);
  },
  guaria(f) {
    const p = C("#a85ac8"), pl = C("#d090e8"), pd = C("#7a3a98"), g = C("#4a8a3a"), y = C("#f0e0a0");
    f.line(8, 15, 8, 8, g); f.line(8, 12, 12, 10, g); f.ellipse(12, 10, 1.6, 0.8, g); f.ellipse(5, 12, 2, 1, g);
    f.ellipse(8, 5, 2.8, 3, pd); f.ellipse(8, 5, 2.4, 2.6, p);
    f.ellipse(4.5, 6, 2.4, 2.6, pd); f.ellipse(4.5, 6, 2, 2.2, pl);
    f.ellipse(11.5, 6, 2.4, 2.6, pd); f.ellipse(11.5, 6, 2, 2.2, pl);
    f.ellipse(6.5, 3, 2, 2, p); f.ellipse(9.5, 3, 2, 2, pl);
    disc(f, 8, 6.2, 1.3, y); f.px(8, 6, C("#c88a20"));
  },
};

// contorno oscuro + sombra suave en el suelo
function finish(f) {
  const o = new Frame(S, S);
  for (let y = 0; y < S; y++) for (let x = 0; x < S; x++) {
    if (f.get(x, y)[3] > 0) continue;
    const near = [[1, 0], [-1, 0], [0, 1], [0, -1]].some(([dx, dy]) => f.get(x + dx, y + dy)[3] > 200);
    if (near) o.px(x, y, OUT);
  }
  const out = new Frame(S, S);
  // sombra bajo el objeto (ultima fila ocupada + 1)
  let last = 0; for (let y = 0; y < S; y++) for (let x = 0; x < S; x++) if (f.get(x, y)[3] > 0 || o.get(x, y)[3] > 0) last = Math.max(last, y);
  const sy = Math.min(S - 1, last);
  for (let x = 2; x < S - 2; x++) if (o.get(x, sy)[3] === 0 && f.get(x, sy)[3] === 0) out.px(x, sy, [0, 0, 0, 70]);
  out.blit(o, 0, 0); out.blit(f, 0, 0);
  return out;
}

function sheet() {
  const sh = new Frame(S * EGGS.length, S);
  EGGS.forEach((e, i) => {
    const f = new Frame(S, S);
    DRAW[e.id](f);
    sh.blit(finish(f), i * S, 0);
  });
  return sh;
}

// ---------- posiciones ----------
function mulberry(seed) {
  let a = seed >>> 0;
  return () => { a |= 0; a = (a + 0x6d2b79f5) | 0; let t = Math.imul(a ^ (a >>> 15), 1 | a); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
}

function goodGrid() {
  const tmx = readFileSync(join(GAME, "maps", "zona1.tmx"), "utf8");
  const W = 580, H = 187;
  const solid = new Set();
  for (const m of tmx.matchAll(/<tileset firstgid="(\d+)" source="\.\.\/([^"]+)"/g)) {
    const t = readFileSync(join(GAME, m[2]), "utf8");
    for (const tm of t.matchAll(/<tile id="(\d+)">([\s\S]*?)<\/tile>/g)) if (/name="solid"[^>]*value="true"/.test(tm[2])) solid.add(+m[1] + +tm[1]);
  }
  const blocked = new Uint8Array(W * H);
  for (const name of ["ground", "overlay", "objects", "buildings"]) {
    const mm = tmx.match(new RegExp(`<layer id="\\d+" name="${name}"[^>]*>[\\s\\S]*?<data encoding="csv">([\\s\\S]*?)</data>`));
    mm[1].split(",").forEach((s, i) => { if (solid.has(+s.trim() & 0x1fffffff)) blocked[i] = 1; });
  }
  const col = tmx.match(/name="collision">([\s\S]*?)<\/objectgroup>/)[1];
  for (const o of col.matchAll(/ x="(-?[\d.]+)" y="(-?[\d.]+)" width="([\d.]+)" height="([\d.]+)"/g)) {
    const [x, y, w, h] = o.slice(1).map(Number);
    for (let ty = Math.floor(y / 16); ty <= Math.floor((y + h - 1) / 16); ty++) for (let tx = Math.floor(x / 16); tx <= Math.floor((x + w - 1) / 16); tx++) if (tx >= 0 && ty >= 0 && tx < W && ty < H) blocked[ty * W + tx] = 1;
  }
  // puertas, spawns e interactuables: se mantienen despejados (4 tiles)
  const keep = [];
  for (const m of tmx.matchAll(/<object id="\d+" name="[^"]*"(?: class="[^"]*")? x="(-?[\d.]+)" y="(-?[\d.]+)"/g)) keep.push([+m[1] / 16, +m[2] / 16]);
  const seen = new Uint8Array(W * H);
  const st = [[Math.floor(4640 / 16), Math.floor(1796 / 16)]];
  while (st.length) {
    const [x, y] = st.pop();
    if (x < 0 || y < 0 || x >= W || y >= H) continue;
    const i = y * W + x;
    if (seen[i] || blocked[i]) continue;
    seen[i] = 1; st.push([x + 1, y], [x - 1, y], [x, y + 1], [x, y - 1]);
  }
  const ok = (x, y) => {
    for (let dy = -1; dy <= 1; dy++) for (let dx = -1; dx <= 1; dx++) if (!seen[(y + dy) * W + x + dx]) return false;
    return !keep.some(([kx, ky]) => Math.abs(kx - x) < 5 && Math.abs(ky - y) < 5);
  };
  return { ok, W, H };
}

function pick() {
  const { ok, W, H } = goodGrid();
  const rnd = mulberry(20240611);
  const placed = [];
  for (const e of EGGS) {
    let [x0, x1, y0, y1] = e.box;
    let cand = [];
    for (let grow = 0; grow < 4 && cand.length === 0; grow++) {
      cand = [];
      for (let y = Math.max(2, y0 - grow * 30); y <= Math.min(H - 3, y1 + grow * 30); y++)
        for (let x = Math.max(2, x0 - grow * 30); x <= Math.min(W - 3, x1 + grow * 30); x++)
          if (ok(x, y) && placed.every((p) => Math.hypot(p.tx - x, p.ty - y) >= 25)) cand.push([x, y]);
    }
    if (!cand.length) throw new Error("hallazgos: sin sitio para " + e.id);
    const [tx, ty] = cand[Math.floor(rnd() * cand.length)];
    placed.push({ id: e.id, tx, ty });
  }
  return placed;
}

function dataLua(placed) {
  const lines = placed.map((p, i) => `  { id = "${p.id}", frame = ${i}, x = ${p.tx * 16 + 8}, y = ${p.ty * 16 + 8} },`);
  return `-- GENERADO por tools/tilegen/hallazgos.mjs (make tiles): posiciones de los hallazgos en zona1 (centro, px).\n-- No editar a mano: cambia las cajas de busqueda en el generador.\nreturn {\n${lines.join("\n")}\n}\n`;
}

// ---------- salida ----------
const sh = sheet();
const png = Buffer.from(encodePng(sh.w, sh.h, sh.data));
const lua = dataLua(pick());
// Siluetas para la libreta (hallazgos sin descubrir): mismo recorte, relleno plano de tinta desvaida y borde mas oscuro
const sil = new Frame(sh.w, sh.h);
for (let y = 0; y < sh.h; y++) for (let x = 0; x < sh.w; x++) {
  if (!sh.get(x, y)[3]) continue;
  const edge = [[1, 0], [-1, 0], [0, 1], [0, -1]].some(([dx, dy]) => !sh.get(x + dx, y + dy)[3]);
  sil.set(x, y, edge ? C("#6a5a46") : C("#9a8a70"));
}
const silPng = Buffer.from(encodePng(sil.w, sil.h, sil.data));
const sp = join(GAME, "sprites", "hallazgos_sil.png");
const pp = join(GAME, "sprites", "hallazgos.png"), lp = join(GAME, "scripts", "hallazgos_data.lua");
if (process.env.CHECK) {
  const same = existsSync(pp) && readFileSync(pp).equals(png) && existsSync(lp) && readFileSync(lp, "utf8") === lua && existsSync(sp) && readFileSync(sp).equals(silPng);
  if (!same) { console.error("hallazgos: deriva entre el generador y lo escrito en disco"); process.exit(1); }
} else {
  writeFileSync(pp, png); writeFileSync(lp, lua); writeFileSync(sp, silPng);
}
if (process.env.PREVIEW_DIR) {
  const big = sh.scaled(8);
  const bg = new Frame(big.w, big.h); bg.rect(0, 0, big.w, big.h, C("#5f8f4a")); bg.blit(big, 0, 0);
  writeFileSync(join(process.env.PREVIEW_DIR, "hallazgos_x8.png"), encodePng(bg.w, bg.h, bg.data));
}
console.log(`hallazgos: ${EGGS.length} objetos -> sprites/hallazgos.png, scripts/hallazgos_data.lua`);

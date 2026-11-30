// Escenario de la cinematica "Los come-monos": fondo diurno, primer plano, props y fauna.
// Hojas: cut_cm_bg (320x240), cut_cm_fg (320x240), cut_cm_props (32x28 x14), cut_cm_fauna (28x20 x8). Ver docs/cutscenes.md.
// Contrato: camino y140-175 de lado a lado; claro x150-230 (fogata en 190,160); poste del cartel en (275,165) vacio en el bg.
// Uso: node tools/tilegen/cut_cm_stage.mjs   (CHECK=1 compara; PREVIEW_DIR=dir previews)
import { Frame, mix, shade, withAlpha } from "./draw.mjs";
import { writeFileSync, mkdirSync } from "node:fs";
import { join } from "node:path";
import { encodePng } from "./png.mjs";
import { writeSheet, outline, PALETTE } from "./cut_shared.mjs";
import { drawText } from "./font.mjs";
import { rand } from "./vendor/pixelfx/math.mjs";

const W = 320, H = 240;
const c = (r, g, b, a = 255) => [r, g, b, a];
const ln = (f, a, b, x, y, col) => f.line(Math.round(a), Math.round(b), Math.round(x), Math.round(y), col);
const LEAF = [c(22, 92, 40), c(34, 130, 52), c(52, 170, 66), c(94, 205, 84), c(150, 230, 110)];
const BARK = [c(70, 44, 30), c(104, 68, 42), c(140, 94, 58), c(176, 124, 78)];
const DIRT = c(176, 128, 78), DIRT_D = c(138, 94, 56), DIRT_L = c(212, 164, 104), DIRT_DD = c(106, 70, 44);
const FLOWERS = [c(255, 80, 110), c(255, 200, 40), c(255, 140, 40), c(240, 90, 220), c(255, 255, 255)];

function blob(f, cx, cy, rx, ry, seed, pal = LEAF, hl = 0.35) {
  // masa de follaje con luz arriba-izquierda
  for (let y = Math.floor(cy - ry); y <= Math.ceil(cy + ry); y++) for (let x = Math.floor(cx - rx); x <= Math.ceil(cx + rx); x++) {
    const dx = (x + 0.5 - cx) / rx, dy = (y + 0.5 - cy) / ry;
    const wob = 1 + (rand(seed, x >> 1, y >> 1) - 0.5) * 0.25;
    if (dx * dx + dy * dy > wob) continue;
    const l = -dx * 0.5 - dy * 0.9 + (rand(seed + 1, x, y) - 0.5) * 0.7;
    const i = l > hl + 0.5 ? 4 : l > hl ? 3 : l > -0.25 ? 2 : l > -0.7 ? 1 : 0;
    f.px(x, y, pal[Math.min(pal.length - 1, i)]);
  }
}

function trunk(f, cx, top, base, w, seed) {
  for (let y = top; y <= base; y++) {
    const t = (y - top) / (base - top);
    const hw = w / 2 + t * t * w * 0.45 + Math.sin(y * 0.15 + seed) * 0.8; // base ensanchada
    for (let x = Math.floor(cx - hw); x <= Math.ceil(cx + hw); x++) {
      const u = (x - (cx - hw)) / (2 * hw);
      let i = u < 0.2 ? 2 : u < 0.5 ? 3 : u < 0.8 ? 2 : u < 0.93 ? 1 : 0;
      if (u < 0.1 || u > 0.97) i = 0;
      const r = rand(seed, x, y >> 1);
      if (r > 0.86 && u > 0.15) i = Math.max(0, i - 1);
      f.px(x, y, BARK[Math.min(3, i)]);
    }
    if (y % 9 === 0) for (let k = 0; k < 2; k++) f.px(cx - hw + 3 + k * 4 + (y % 4), y, BARK[0]);
  }
  // raices
  for (const d of [-1, 1]) for (let k = 0; k < 6; k++) ln(f, cx + d * (w * 0.7), base - 4 + k, cx + d * (w * 0.7 + 7 - k), base + 1, BARK[1]);
  // musgo
  for (let k = 0; k < 14; k++) f.px(cx - w / 2 + 1 + Math.floor(rand(seed + 5, k, 0) * w), top + 6 + Math.floor(rand(seed + 6, k, 0) * (base - top - 20)), LEAF[2]);
}

function vine(f, x, top, len, seed) {
  for (let j = 0; j < len; j++) {
    const xx = x + Math.round(Math.sin(j * 0.18 + seed) * 1.5);
    f.px(xx, top + j, LEAF[0]); f.px(xx + 1, top + j, LEAF[1]);
    if (j % 7 === 3) { f.ellipse(xx - 2, top + j + 1, 2.5, 1.5, LEAF[2]); f.px(xx - 3, top + j, LEAF[3]); }
    if (j % 7 === 6) { f.ellipse(xx + 3, top + j + 1, 2.5, 1.5, LEAF[1]); }
  }
  f.ellipse(x + 1, top + len + 1, 2.5, 2, LEAF[3]); f.px(x, top + len, LEAF[4]);
}

function bush(f, cx, base, w, h, seed) {
  for (let i = 0; i < 6; i++) {
    const dx = (rand(seed, i, 1) - 0.5) * w * 1.2, rx = w * (0.2 + rand(seed, i, 2) * 0.12), ry = h * (0.35 + rand(seed, i, 3) * 0.25);
    blob(f, cx + dx, base - ry * 0.8, rx, ry, seed + i);
  }
  blob(f, cx, base - h * 0.4, w * 0.42, h * 0.4, seed + 9);
}

function bigLeaf(f, x, y, len, ang, wid, seed) {
  // hoja grande de platanillo: nervadura central y dos mitades
  const ca = Math.cos(ang), sa = Math.sin(ang);
  for (let t = 0; t <= len; t++) {
    const s = Math.sin((t / len) * Math.PI) * wid + 0.6;
    for (let k = -Math.ceil(s); k <= Math.ceil(s); k++) {
      if (Math.abs(k) > s) continue;
      const px = x + ca * t - sa * k, py = y + sa * t + ca * k;
      const i = k < 0 ? 2 : 1;
      f.px(px, py, k === 0 ? LEAF[3] : (Math.abs(k) > s - 1 ? LEAF[Math.max(0, i - 1)] : LEAF[i + (t % 5 === 0 ? 1 : 0)]));
    }
  }
}

function fern(f, x, y, n, len, seed, pal = LEAF) {
  for (let i = 0; i < n; i++) {
    const a = -Math.PI / 2 + (i - (n - 1) / 2) * (2.6 / n), L = len * (0.7 + rand(seed, i, 0) * 0.5);
    for (let t = 0; t < L; t++) {
      const droop = (t / L) * (t / L) * 0.5 * Math.sign(Math.cos(a) || 1);
      const px = x + Math.cos(a + droop) * t, py = y + Math.sin(a + droop) * t * 0.9 + (t / L) * (t / L) * 4;
      f.px(px, py, pal[2]);
      if (t % 2 === 0 && t > 2) { f.px(px - 1, py + 1, pal[1]); f.px(px + 1, py + 1, pal[3]); f.px(px, py - 1, pal[3]); }
    }
  }
}

function flower(f, x, y, col) {
  f.px(x, y + 1, LEAF[0]); f.px(x, y + 2, LEAF[0]);
  for (const [dx, dy] of [[-1, 0], [1, 0], [0, -1], [0, 1]]) f.px(x + dx, y + dy, col);
  f.px(x, y, c(255, 240, 150));
}

// ---------- fondo ----------
const trailTop = (x) => 140 + Math.round(Math.sin(x * 0.045) * 1.4 + Math.sin(x * 0.13 + 1) * 0.8);
const trailBot = (x) => 175 - Math.round(Math.sin(x * 0.05 + 2) * 1.3 + Math.sin(x * 0.17) * 0.7);

function makeBg() {
  const f = new Frame(W, H);
  // cielo (apenas asoma) + fondo verde oscuro
  for (let y = 0; y < 140; y++) for (let x = 0; x < W; x++) f.px(x, y, mix(c(18, 70, 40), c(30, 100, 52), y / 140));
  // lomas lejanas azul-verdosas entre claros
  for (let x = 0; x < W; x++) { const h = 62 + Math.sin(x * 0.03) * 8 + Math.sin(x * 0.09) * 3; for (let y = Math.round(h); y < 120; y++) f.px(x, y, mix(c(70, 150, 120), c(30, 100, 60), (y - h) / 60)); }
  // copas atras (3 filas)
  for (let x = -10; x < W + 20; x += 24) blob(f, x + Math.floor(rand(1, x, 0) * 10), 6 + Math.floor(rand(2, x, 0) * 14), 24, 16, x + 11);
  for (let x = -6; x < W + 20; x += 30) blob(f, x + Math.floor(rand(3, x, 0) * 12), 40 + Math.floor(rand(4, x, 0) * 14), 22, 18, x + 31, LEAF.map((q) => shade(q, 0.8)));
  for (let x = 0; x < W + 20; x += 26) blob(f, x + Math.floor(rand(5, x, 0) * 12), 80 + Math.floor(rand(6, x, 0) * 14), 20, 16, x + 51, LEAF.map((q) => shade(q, 0.72)));
  // troncos lejanos mas finos
  for (const [x, t, w, s] of [[60, 30, 8, 11], [140, 36, 9, 12], [200, 30, 8, 13], [285, 34, 9, 14]]) trunk(f, x, t, 128, w, s);
  // troncos enormes
  for (const [x, w, s] of [[24, 22, 21], [112, 18, 22], [172, 14, 23], [250, 20, 24], [312, 24, 25]]) trunk(f, x, -2, 132, w, s);
  // grandes ramas y copas delante de los troncos
  for (const [x, y, rx, ry] of [[24, 6, 34, 16], [112, 2, 30, 14], [250, 4, 34, 16], [312, 8, 26, 16], [172, 10, 26, 12], [68, 16, 24, 12], [200, 22, 22, 10], [284, 24, 24, 12]]) blob(f, x, y, rx, ry, x + y, LEAF.map((q) => shade(q, 1.05)));
  // rayos de sol
  for (const [x0, w, a] of [[40, 16, 0.5], [130, 22, 0.55], [196, 14, 0.4], [270, 18, 0.5]]) {
    for (let y = 8; y < 150; y++) for (let k = 0; k < w; k++) {
      const x = Math.round(x0 + y * 0.35 + k);
      const al = Math.round(40 * a * (1 - y / 170) * (1 - Math.abs(k - w / 2) / (w / 2) * 0.6));
      if (al > 3) f.px(x, y, c(255, 250, 170, al));
    }
  }
  // lianas colgantes
  for (const [x, t, l, s] of [[8, 0, 70, 1], [44, 10, 52, 2], [78, 0, 80, 3], [96, 20, 40, 4], [132, 0, 66, 5], [152, 12, 36, 6], [190, 6, 74, 7], [226, 0, 56, 8], [238, 20, 46, 9], [268, 0, 84, 10], [296, 8, 58, 11], [182, 30, 30, 12]]) vine(f, x, t, l, s);
  // matas y platanillos entre troncos
  for (let x = 4; x < W; x += 20) bush(f, x + Math.floor(rand(7, x, 0) * 8), 134 + Math.floor(rand(8, x, 0) * 4), 28, 22, x + 70);
  for (const [x, y, a] of [[56, 128, -2.3], [92, 130, -0.9], [140, 130, -2.2], [214, 130, -0.8], [236, 128, -2.4], [284, 130, -0.7], [8, 130, -0.9]]) { bigLeaf(f, x, y, 20, a, 5, x); bigLeaf(f, x, y, 16, a + 0.7, 4, x + 1); }
  // flores
  for (const [x, y, k] of [[14, 120, 0], [66, 124, 1], [100, 118, 2], [148, 126, 3], [202, 122, 0], [240, 118, 1], [290, 124, 2], [48, 106, 3], [226, 108, 4], [268, 112, 0]]) flower(f, x, y, FLOWERS[k]);
  // ---- camino de tierra ----
  for (let x = 0; x < W; x++) {
    const t = trailTop(x), b = trailBot(x);
    for (let y = t; y <= b; y++) {
      const u = (y - t) / (b - t);
      let col = u < 0.12 ? DIRT_D : u > 0.88 ? DIRT_D : u < 0.4 ? DIRT : DIRT_L;
      if (u > 0.4 && u < 0.62) col = mix(DIRT_L, DIRT, 0.5);
      const r = rand(31, x, y);
      if (r < 0.1) col = shade(col, 0.82); else if (r > 0.94) col = shade(col, 1.12);
      f.px(x, y, col);
    }
    f.px(x, t - 1, rand(32, x, 0) < 0.5 ? DIRT_DD : DIRT_D);
    f.px(x, b + 1, rand(33, x, 0) < 0.6 ? DIRT_DD : DIRT_D);
  }
  // rodadas y piedritas
  for (let x = 0; x < W; x++) { if (rand(34, x, 0) < 0.8) f.px(x, 152 + Math.round(Math.sin(x * 0.04) * 1.2), DIRT_D); if (rand(35, x, 0) < 0.75) f.px(x, 164 + Math.round(Math.sin(x * 0.05 + 1) * 1.2), DIRT_D); }
  for (let i = 0; i < 46; i++) { const x = Math.floor(rand(36, i, 1) * W), y = trailTop(x) + 4 + Math.floor(rand(36, i, 2) * 26); f.px(x, y, c(236, 214, 170)); f.px(x + 1, y, DIRT_DD); }
  // claro: tierra mas pisada y pasto aplastado
  f.ellipse(190, 160, 42, 14, c(206, 156, 98, 120));
  f.ellipse(190, 161, 30, 9, c(222, 176, 116, 110));
  // ---- pasto de abajo ----
  for (let y = 176; y < H; y++) for (let x = 0; x < W; x++) {
    const r = rand(41, x, y);
    let col = mix(c(70, 170, 60), c(34, 120, 46), (y - 176) / 64);
    if (r < 0.14) col = shade(col, 0.8); else if (r > 0.93) col = shade(col, 1.25);
    f.px(x, y, col);
  }
  for (let x = 0; x < W; x++) for (let y = trailBot(x) + 2; y < 180; y++) f.px(x, y, rand(42, x, y) < 0.5 ? c(70, 170, 60) : c(100, 200, 80));
  for (let x = 0; x < W; x += 2) { const h = 2 + Math.floor(rand(43, x, 0) * 4); for (let j = 0; j < h; j++) f.px(x, 178 - j, c(110, 210, 84)); }
  for (let i = 0; i < 90; i++) { const x = Math.floor(rand(44, i, 1) * W), y = 182 + Math.floor(rand(44, i, 2) * 56); f.px(x, y, c(150, 232, 110)); f.px(x, y - 1, c(150, 232, 110)); f.px(x + 1, y, c(30, 100, 40)); }
  for (const [x, y, n, l] of [[18, 200, 7, 20], [70, 214, 6, 18], [128, 196, 7, 22], [182, 210, 6, 18], [244, 200, 7, 22], [296, 212, 6, 20], [40, 232, 7, 22], [160, 232, 7, 20], [270, 234, 7, 22]]) fern(f, x, y, n, l, x + y);
  for (let i = 0; i < 22; i++) flower(f, 6 + Math.floor(rand(45, i, 1) * 308), 184 + Math.floor(rand(45, i, 2) * 52), FLOWERS[i % 5]);
  // matorral que tapa la linea trasera del camino
  for (let x = 0; x < W; x += 9) { const t = trailTop(x); blob(f, x + 4, t - 4, 7, 5, x + 99, LEAF.map((q) => shade(q, 0.9))); if (x > 140 && x < 240) { /* el claro queda mas limpio */ } }
  for (const x of [186, 194, 202, 210, 218]) { /* hueco del claro: se repinta tierra encima del matorral */ }
  // repintar camino sobre el matorral del claro
  for (let x = 140; x < 240; x++) for (let y = trailTop(x) - 4; y < trailTop(x) + 1; y++) f.px(x, y, rand(46, x, y) < 0.4 ? DIRT_D : DIRT);
  return f;
}

// ---------- primer plano ----------
function makeFg() {
  const f = new Frame(W, H);
  const dark = LEAF.map((q) => shade(q, 0.78));
  for (let x = 0; x < W; x += 3) { const h = 8 + Math.floor(rand(81, x, 0) * 16); for (let j = 0; j < h; j++) { const xx = x + Math.round(Math.sin(j * 0.15 + x) * 1.2); f.px(xx, 240 - j, j > h - 4 ? dark[3] : dark[1]); f.px(xx + 1, 240 - j, dark[2]); } }
  for (const [x, y, n, l] of [[10, 240, 6, 30], [60, 240, 5, 26], [110, 240, 6, 32], [170, 240, 5, 28], [228, 240, 6, 32], [280, 240, 6, 30], [318, 240, 5, 26]]) fern(f, x, y, n, l, x + 3, dark);
  for (const [x, y, a] of [[40, 240, -1.2], [140, 240, -1.9], [200, 240, -1.1], [262, 240, -1.9], [300, 240, -1.3]]) bigLeaf(f, x, y, 26, a, 6, x);
  // esquinas superiores
  for (const [x, y, a, l] of [[0, 0, 0.9, 54], [0, 10, 0.5, 50], [10, 0, 1.2, 40], [W, 0, 2.2, 54], [W, 10, 2.65, 50], [W - 10, 0, 1.95, 40]]) bigLeaf(f, x, y, l, a, 9, x + y);
  blob(f, 6, 4, 24, 12, 777, dark); blob(f, W - 6, 4, 24, 12, 778, dark);
  vine(f, 30, 8, 26, 3); vine(f, W - 34, 8, 30, 4);
  return f;
}

// ---------- props ----------
const IRON = [c(30, 28, 36), c(58, 56, 68), c(96, 96, 112), c(150, 150, 170)];
function makeOlla(i) {
  const f = new Frame(32, 28);
  // leños + piedras
  f.rect(8, 24, 16, 2, BARK[0]); f.hline(8, 23, 16, BARK[1]);
  for (const x of [7, 11, 20, 24]) f.ellipse(x + 1, 25, 2.5, 1.8, c(128, 126, 132)), f.px(x, 24, c(190, 188, 196));
  ln(f, 9, 25, 22, 22, BARK[2]); ln(f, 10, 22, 22, 25, BARK[1]);
  // llamas
  const flick = [0, 2, 1, 3][i];
  const flame = (x, h, col) => { for (let j = 0; j < h; j++) { const w = j < h - 2 ? 1 : 0; f.rect(x - w, 23 - j, 2 * w + 1, 1, col); } };
  flame(11 + (i % 2), 5 + flick % 2 + 1, c(255, 120, 30)); flame(21 - (i % 2), 5 + (i + 1) % 2 + 1, c(255, 120, 30));
  flame(16, 8 + flick % 3, c(255, 150, 30)); flame(14 + i % 2, 5, c(255, 210, 60)); flame(18 - i % 2, 6, c(255, 210, 60)); flame(16, 4, c(255, 250, 170));
  // olla
  f.ellipse(16, 15, 10.5, 7.5, IRON[1]);
  for (let y = 8; y <= 22; y++) for (let x = 5; x <= 27; x++) { const dx = (x + 0.5 - 16) / 10.5, dy = (y + 0.5 - 15) / 7.5; if (dx * dx + dy * dy <= 1) f.px(x, y, dx < -0.35 && dy < 0.2 ? IRON[2] : dx > 0.45 ? IRON[0] : IRON[1]); }
  f.px(9, 11, IRON[3]); f.px(10, 10, IRON[3]); f.px(8, 12, IRON[3]);
  f.hline(8, 9, 17, IRON[2]); // borde
  f.ellipse(16, 9, 8.5, 2, c(120, 70, 40)); f.ellipse(16, 9, 7, 1.3, c(214, 130, 60)); f.px(13, 9, c(255, 200, 120)); f.px(19, 9, c(255, 200, 120));
  f.rect(4, 12, 2, 3, IRON[0]); f.rect(26, 12, 2, 3, IRON[0]);
  // cuchara de palo
  ln(f, 17, 9, 23, 3, BARK[2]); ln(f, 18, 9, 24, 3, BARK[3]); f.ellipse(24, 3, 2.2, 1.6, BARK[2]);
  // carita boba en la olla (ojos)
  f.rect(12, 14, 2, 3, c(255, 255, 255)); f.rect(18, 14, 2, 3, c(255, 255, 255)); f.px(13, 16, IRON[0]); f.px(19, 16, IRON[0]); f.px(12 + (i % 2), 16, IRON[0]); 
  // vapor
  const puff = (x, y, r) => { f.ellipse(x, y, r, r * 0.85, c(245, 247, 250, 230)); f.px(x - 1, y - 1, c(255, 255, 255)); };
  const st = i * 4;
  puff(12 - (i % 2), 6 - (i >> 1), 1.6 + (i >> 1) * 0.5); puff(9 + i, 3 - (i % 2), 1.2 + (i % 2) * 0.4);
  return outlineKeep(f);
}
function outlineKeep(f) { return outline(f); }

function makeCartel() {
  const f = new Frame(32, 28);
  f.rect(15, 10, 3, 17, BARK[1]); f.vline(15, 10, 17, BARK[2]); f.vline(17, 10, 17, BARK[0]);
  f.rect(13, 26, 7, 1, DIRT_D);
  // tablero
  f.rect(3, 2, 26, 13, c(222, 178, 112)); f.hline(3, 2, 26, c(244, 208, 142)); f.hline(3, 14, 26, c(160, 112, 66));
  f.rect(3, 2, 1, 13, c(160, 112, 66)); f.rect(28, 2, 1, 13, c(160, 112, 66));
  for (const [x, y] of [[5, 4], [26, 4], [5, 12], [26, 12]]) f.px(x, y, BARK[0]);
  const ink = c(60, 30, 20);
  drawText(f, "COME", 8, 3, ink);   // 15px
  drawText(f, "MONOS", 6, 9, ink);  // 19px
  f.hline(6, 8, 19, withAlpha(ink, 0)); 
  return outline(f);
}

function makeHatillo() {
  const f = new Frame(32, 28);
  ln(f, 7, 24, 25, 6, BARK[2]); ln(f, 8, 24, 26, 6, BARK[1]);
  f.px(27, 5, BARK[1]);
  // atado de tela a cuadros rojo
  const R = c(214, 60, 60), R2 = c(246, 236, 220), RD = c(150, 36, 44);
  f.ellipse(24, 10, 7.5, 6.5, R);
  for (let y = 3; y <= 17; y++) for (let x = 16; x <= 32; x++) { const dx = (x + 0.5 - 24) / 7.5, dy = (y + 0.5 - 10) / 6.5; if (dx * dx + dy * dy <= 1) f.px(x, y, ((x >> 1) + (y >> 1)) % 2 ? R : R2); }
  for (let y = 3; y <= 17; y++) for (let x = 16; x <= 32; x++) { const dx = (x + 0.5 - 24) / 7.5, dy = (y + 0.5 - 10) / 6.5; if (dx * dx + dy * dy <= 1 && dx + dy * 0.5 > 0.45) f.px(x, y, RD); }
  f.rect(22, 16, 4, 2, R); f.rect(21, 17, 2, 3, R); f.rect(25, 17, 2, 2, R2); // nudo
  f.px(18, 16, c(120, 90, 40));
  return outline(f);
}

function bubble(f, x, y, w, h, tail) {
  f.rect(x + 1, y, w - 2, h, c(255, 255, 255)); f.rect(x, y + 1, w, h - 2, c(255, 255, 255));
  if (tail) { f.px(tail[0], y + h, c(255, 255, 255)); f.px(tail[0] - 1, y + h, c(255, 255, 255)); f.px(tail[0] - 1, y + h + 1, c(255, 255, 255)); }
}
function makeJaja(i) {
  const f = new Frame(32, 28);
  const dy = i ? 0 : 1;
  bubble(f, 3, 6 + dy, 26, 11, [10, 0]);
  f.px(9, 18 + dy, c(255, 255, 255)); f.px(8, 19 + dy, c(255, 255, 255));
  drawText(f, "JA JA", 6, 9 + dy + (i ? -1 : 0), c(30, 30, 40));
  return outline(f);
}

function makePolvo(i) {
  const f = new Frame(32, 28);
  const r = i === 0 ? 7 : 11;
  const col = [c(236, 220, 188), c(214, 192, 154), c(255, 248, 226)];
  const puffs = i === 0 ? [[16, 20, 6], [11, 21, 4.5], [21, 21, 4.5], [16, 16, 4.5]] : [[16, 15, 7], [7, 18, 5.5], [25, 18, 5.5], [11, 9, 5], [21, 9, 5], [16, 6, 4.5], [5, 23, 3], [27, 23, 3]];
  for (const [x, y, rr] of puffs) f.ellipse(x, y, rr, rr * 0.9, col[0]);
  for (const [x, y, rr] of puffs) { f.ellipse(x - rr * 0.25, y - rr * 0.3, rr * 0.55, rr * 0.5, col[2]); }
  for (const [x, y, rr] of puffs) f.hline(Math.round(x - rr * 0.6), Math.round(y + rr * 0.7), Math.round(rr * 1.2), col[1]);
  if (i === 1) for (const [x, y] of [[2, 12], [29, 12], [16, 1], [3, 3], [28, 4]]) { f.px(x, y, col[1]); f.px(x + 1, y, col[0]); }
  return outline(f, c(120, 100, 76));
}

function makeSudor(i) {
  const f = new Frame(32, 28);
  const oy = i ? 1 : 0, S = i ? 0 : 1; // gota que se estira
  const B = c(70, 180, 245), BL = c(190, 240, 255), BD = c(30, 110, 200);
  const cx = 16, top = 4 + oy;
  // punta
  for (let j = 0; j < 7 + S; j++) { const hw = Math.floor(j * 0.7); f.rect(cx - hw, top + j, 2 * hw + 1, 1, B); }
  f.ellipse(cx, top + 14, 7.5 - S * 0.5, 7.5, B);
  for (let y = top; y < top + 22; y++) for (let x = 6; x < 26; x++) { const p = f.get(x, y); if (p[3] && x > cx + 2 && y > top + 9) f.px(x, y, BD); }
  f.rect(cx - 5, top + 11, 2, 4, BL); f.px(cx - 4, top + 9, BL);
  return outline(f, c(20, 70, 140));
}

function makeGrr(i) {
  const f = new Frame(32, 28);
  const dy = i ? 1 : 0, sx = i ? 1 : 0;
  bubble(f, 3, 3 + dy, 26, 12, [10, 0]);
  drawText(f, "GRR", 10 + sx, 7 + dy, c(190, 40, 40));
  // lineas de rugido
  f.hline(1 - sx, 12 + dy, 2, c(190, 40, 40)); f.hline(29 + sx, 12 + dy, 2, c(190, 40, 40));
  f.hline(1, 8 + dy, 2 + sx, c(190, 40, 40)); f.hline(29 - sx, 8 + dy, 2 + sx, c(190, 40, 40));
  // tripa cartoon abajo
  f.ellipse(16, 22, 6, 3.5, c(240, 170, 140)); f.hline(12, 22 - i, 8, c(180, 90, 80)); f.px(14, 20, c(255, 210, 190));
  f.px(13, 21, c(60, 30, 30)); f.px(18, 21, c(60, 30, 30));
  return outline(f);
}

// ---------- fauna (miran a la izquierda) ----------
function legs(f, xs, y, len, col, phase, i) {
  xs.forEach((x, k) => { const up = (k + i) % 2 === 0 ? 1 : 0; f.rect(x, y - up, 2, len + up - 0 - (up ? 0 : 0), col); f.px(x - 0, y + len - up, shade(col, 0.6)); });
}
function makeCuzuco(i) {
  const f = new Frame(28, 20);
  const SH = c(150, 128, 120), SH2 = c(190, 168, 156), SHD = c(104, 86, 84), SK = c(226, 170, 150);
  const bob = i;
  // cola (derecha)
  ln(f, 22, 12 + bob, 26, 10 + bob, SH); ln(f, 22, 13 + bob, 26, 11 + bob, SHD);
  // patas
  for (const [x, k] of [[8, 0], [12, 1], [16, 0], [19, 1]]) f.rect(x, 14 + bob, 2, 3 - ((k + i) % 2), SK), f.px(x, 17 - ((k + i) % 2) + bob, SHD);
  // caparazon
  f.ellipse(15, 11 + bob, 9, 6, SH2);
  for (let y = 4; y < 18; y++) for (let x = 5; x < 25; x++) { const dx = (x + 0.5 - 15) / 9, dy = (y + 0.5 - 11 - bob) / 6; if (dx * dx + dy * dy <= 1) f.px(x, y + 0, dx > 0.3 || dy > 0.4 ? SH : dx < -0.4 && dy < 0 ? c(214, 194, 184) : SH2); }
  for (const x of [10, 13, 16, 19]) for (let y = 6; y < 17; y++) { const p = f.get(x, y + bob); if (p[3]) f.px(x, y + bob, SHD); }
  // cabeza
  f.ellipse(6, 11 + bob, 4.2, 3.5, SK); f.rect(2, 12 + bob, 3, 2, SK); f.px(2, 13 + bob, c(240, 130, 140)); f.px(2, 12 + bob, c(40, 30, 40));
  f.px(5, 9 + bob, SK); f.rect(7, 7 + bob, 2, 3, SK); f.px(7, 7 + bob, SH); // oreja
  f.px(5, 10 + bob, c(20, 16, 24)); f.px(5, 9 + bob, c(255, 255, 255)); f.px(4, 10 + bob, c(20, 16, 24));
  return outline(f);
}

function makePizote(i) {
  const f = new Frame(28, 20);
  const B = c(176, 104, 54), BL = c(210, 140, 76), BD = c(122, 70, 40), T = c(52, 34, 28), CR = c(240, 224, 190);
  const bob = i;
  // cola arriba con anillos, curva hacia delante
  for (let t = 0; t < 14; t++) { const x = 22 + Math.round(Math.sin(t * 0.22) * 2) + (t > 9 ? -(t - 9) : 0), y = 10 - t + bob; f.rect(x, y, 3, 1, t % 4 < 2 ? T : B); f.px(x + 1, y, t % 4 < 2 ? c(80, 54, 40) : BL); }
  for (const [x, k] of [[8, 0], [11, 1], [18, 0], [21, 1]]) { const up = (k + i) % 2; f.rect(x, 14 + bob, 2, 4 - up, k ? BD : B); f.rect(x, 17 - up + bob, 3, 1, T); }
  f.ellipse(15, 12 + bob, 8, 4.5, B);
  for (let y = 7; y < 18; y++) for (let x = 6; x < 24; x++) { const dx = (x + 0.5 - 15) / 8, dy = (y + 0.5 - 12 - bob) / 4.5; if (dx * dx + dy * dy <= 1) f.px(x, y, dy < -0.3 ? BL : dy > 0.5 ? BD : B); }
  // cabeza con hocico largo
  f.ellipse(7, 10 + bob, 3.5, 3, B); f.rect(1, 11 + bob, 5, 3, CR); f.rect(0, 11 + bob, 2, 2, T); f.px(1, 13 + bob, BD);
  f.rect(4, 8 + bob, 3, 1, T); // antifaz
  f.px(5, 9 + bob, c(255, 255, 255)); f.px(5, 10 + bob, T);
  f.px(8, 7 + bob, B); f.px(9, 7 + bob, B); f.px(8, 6 + bob, T);
  return outline(f);
}

function makeJabali(i) {
  const f = new Frame(28, 20);
  const B = c(78, 70, 76), BL = c(112, 102, 106), BD = c(46, 40, 48), WH = c(240, 236, 220), SN = c(220, 150, 150);
  const bob = i;
  f.px(25, 8 + bob, BD); f.px(26, 7 + bob, BD); // colita
  for (const [x, k] of [[8, 0], [11, 1], [19, 0], [22, 1]]) { const up = (k + i) % 2; f.rect(x, 14 + bob, 2, 4 - up, BD); f.rect(x, 17 - up + bob, 2, 1, c(210, 200, 190)); }
  f.ellipse(15, 11 + bob, 10, 6, B);
  for (let y = 4; y < 18; y++) for (let x = 4; x < 27; x++) { const dx = (x + 0.5 - 15) / 10, dy = (y + 0.5 - 11 - bob) / 6; if (dx * dx + dy * dy <= 1) { f.px(x, y, dy < -0.45 ? BL : dy > 0.5 ? BD : B); if (rand(55, x, y) > 0.93) f.px(x, y, BL); } }
  // collar blanco
  for (let y = 5; y < 17; y++) { const p = f.get(9, y + bob); if (p[3]) { f.px(8, y + bob, WH); f.px(9, y + bob, WH); f.px(10, y + bob, shade(WH, 0.85)); } }
  // cabeza + hocico chato
  f.ellipse(5, 11 + bob, 4, 3.5, B); f.rect(1, 11 + bob, 3, 3, SN); f.px(1, 12 + bob, BD); f.px(2, 12 + bob, BD);
  f.px(2, 14 + bob, WH); f.px(3, 14 + bob, WH);
  f.px(5, 9 + bob, c(255, 255, 255)); f.px(4, 9 + bob, BD); f.px(5, 10 + bob, BD);
  f.rect(6, 6 + bob, 2, 3, B); f.px(6, 6 + bob, BD);
  for (let x = 9; x < 21; x += 2) f.px(x, 5 + bob, BD), f.px(x, 4 + bob, BD); // cerdas
  return outline(f);
}

function makeVenado(i) {
  const f = new Frame(28, 20);
  const B = c(190, 128, 72), BL = c(224, 168, 104), BD = c(142, 88, 50), WH = c(250, 244, 230), AN = c(238, 224, 186), AND = c(190, 170, 120);
  const bob = i;
  // cola blanca
  f.rect(24, 6 + bob, 2, 3, WH); f.px(25, 5 + bob, WH);
  // patas largas
  for (const [x, k] of [[8, 0], [10, 1], [19, 0], [21, 1]]) { const up = (k + i) % 2; f.rect(x, 12 + bob, 2, 6 - up, k ? BD : B); f.px(x, 17 - up + bob, c(60, 40, 34)); f.px(x + 1, 17 - up + bob, c(60, 40, 34)); }
  f.ellipse(16, 10 + bob, 8, 4.5, B);
  for (let y = 5; y < 16; y++) for (let x = 7; x < 25; x++) { const dx = (x + 0.5 - 16) / 8, dy = (y + 0.5 - 10 - bob) / 4.5; if (dx * dx + dy * dy <= 1) f.px(x, y, dy < -0.4 ? BL : dy > 0.45 ? WH : B); }
  for (const [x, y] of [[13, 8], [16, 7], [19, 9], [11, 10]]) f.px(x, y + bob, WH);
  // cuello y cabeza
  ln(f, 8, 9 + bob, 6, 5 + bob, B); ln(f, 9, 9 + bob, 7, 5 + bob, B); ln(f, 10, 9 + bob, 8, 5 + bob, BL); f.px(7, 8 + bob, BL);
  f.ellipse(5, 4 + bob, 2.8, 2.2, B); f.rect(1, 4 + bob, 3, 2, WH); f.px(1, 4 + bob, c(30, 24, 30));
  f.px(5, 3 + bob, c(255, 255, 255)); f.px(4, 3 + bob, c(20, 16, 24)); // ojo
  f.rect(7, 2 + bob, 2, 2, B); f.px(8, 2 + bob, c(240, 170, 150));
  // astas
  ln(f, 5, 2 + bob, 5, 0, AN); ln(f, 5, 0, 3, -1 + 0, AN); f.px(4, 1 + bob, AN); f.px(6, 1, AN);
  ln(f, 6, 2 + bob, 8, 0, AND); f.px(9, 0, AND);
  return outline(f);
}

const fauna = [makeCuzuco, makePizote, makeJabali, makeVenado].flatMap((m) => [m(0), m(1)]);

const bg = makeBg(), fg = makeFg();
writeSheet("cut_cm_bg", W, H, [bg], []);
writeSheet("cut_cm_fg", W, H, [fg], []);
const props = [0, 1, 2, 3].map(makeOlla).concat([makeCartel(), makeHatillo(), makeJaja(0), makeJaja(1), makePolvo(0), makePolvo(1), makeSudor(0), makeSudor(1), makeGrr(0), makeGrr(1)]);
writeSheet("cut_cm_props", 32, 28, props, [
  { name: "olla", from: 0, to: 3, direction: "forward", ms: 160 },
  { name: "cartel", from: 4, to: 4, direction: "forward", ms: 200 },
  { name: "hatillo", from: 5, to: 5, direction: "forward", ms: 200 },
  { name: "jaja", from: 6, to: 7, direction: "pingpong", ms: 250 },
  { name: "polvo", from: 8, to: 9, direction: "oneshot", ms: 120 },
  { name: "sudor", from: 10, to: 11, direction: "pingpong", ms: 300 },
  { name: "grr", from: 12, to: 13, direction: "pingpong", ms: 250 },
]);
writeSheet("cut_cm_fauna", 28, 20, fauna, [
  { name: "cuzuco", from: 0, to: 1, direction: "pingpong", ms: 200 },
  { name: "pizote", from: 2, to: 3, direction: "pingpong", ms: 200 },
  { name: "jabali", from: 4, to: 5, direction: "pingpong", ms: 200 },
  { name: "venado", from: 6, to: 7, direction: "pingpong", ms: 200 },
]);

if (process.env.PREVIEW_DIR) {
  mkdirSync(process.env.PREVIEW_DIR, { recursive: true });
  const comp = new Frame(W, H); comp.blit(bg, 0, 0);
  const olla = props[0], cartel = props[4];
  comp.blit(olla, 190 - 16, 160 - 27); comp.blit(cartel, 275 - 16, 165 - 26);
  fauna.filter((_, k) => k % 2 === 0).forEach((a, k) => comp.blit(a, 30 + k * 34, 150));
  comp.blit(fg, 0, 0);
  const p = comp.scaled(4);
  writeFileSync(join(process.env.PREVIEW_DIR, "cut_cm_comp.png"), encodePng(p.w, p.h, p.data));
  const pp = (arr, name, cell) => { const s = new Frame(arr.length * cell[0], cell[1]); s.fill(() => c(110, 190, 90)); arr.forEach((a, k) => s.blit(a, k * cell[0], 0)); const q = s.scaled(6); writeFileSync(join(process.env.PREVIEW_DIR, name), encodePng(q.w, q.h, q.data)); };
  pp(props.slice(0, 7), "props_a.png", [32, 28]); pp(props.slice(7), "props_b.png", [32, 28]); pp(fauna, "fauna.png", [28, 20]);
}

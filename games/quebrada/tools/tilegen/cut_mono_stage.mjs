// Escenario nocturno de la cinematica "El simio de los Caliles": fondo, primer plano y rafaga de viento.
// Hojas: cut_mono_bg (320x240), cut_mono_fg (320x240), cut_mono_brisa (32x16 x4). Ver docs/cutscenes.md.
// Contrato de coordenadas: parque x0-130,y40-110; camino (20,70)->(120,78)->(120,175); la bajadita horizontal y~190 (banda libre y176-204).
// Uso: node tools/tilegen/cut_mono_stage.mjs   (CHECK=1 compara; PREVIEW_DIR=dir previews)
import { Frame, mix, shade, withAlpha } from "./draw.mjs";
import { writeFileSync } from "node:fs";
import { join } from "node:path";
import { encodePng } from "./png.mjs";
import { writeSheet } from "./cut_shared.mjs";
import { rand } from "./vendor/pixelfx/math.mjs";

const W = 320, H = 240;
const SKY_T = [8, 14, 34, 255], SKY_B = [26, 50, 72, 255];
const MTN = [18, 30, 50, 255];
const GROUND = [20, 40, 46, 255], GROUND_L = [30, 58, 60, 255], GROUND_D = [12, 26, 34, 255];
const TREE = [10, 22, 30, 255], TREE_L = [18, 40, 44, 255], TREE_D = [6, 14, 22, 255];
const DIRT = [150, 148, 134, 255], DIRT_D = [104, 106, 104, 255], DIRT_L = [190, 190, 170, 255];
const WOOD = [34, 30, 34, 255], WIRE = [120, 140, 150, 255];
const LAMP = [255, 214, 120, 255];

const distSeg = (px, py, ax, ay, bx, by) => {
  const dx = bx - ax, dy = by - ay;
  const t = Math.max(0, Math.min(1, ((px - ax) * dx + (py - ay) * dy) / (dx * dx + dy * dy)));
  return Math.hypot(px - (ax + t * dx), py - (ay + t * dy));
};
// ruta: [x,y,semiancho]
const ROUTE = [[20, 70, 5], [120, 78, 5], [120, 175, 6], [124, 190, 13]];
function roadDist(x, y) {
  let best = 99;
  const segs = [[20, 70, 120, 78, 5], [120, 78, 120, 176, 5.5]];
  for (const [ax, ay, bx, by, hw] of segs) best = Math.min(best, distSeg(x, y, ax, ay, bx, by) - hw);
  // la bajadita
  if (x >= 0 && x <= W) best = Math.min(best, Math.abs(y - (190 + Math.sin(x * 0.04) * 1.2)) - 13);
  // empalme redondeado
  best = Math.min(best, Math.hypot(x - 120, y - 176) - 8);
  return best;
}
const onRoad = (x, y) => roadDist(x, y) <= 0;

function sky(f) {
  for (let y = 0; y < 60; y++) for (let x = 0; x < W; x++) f.px(x, y, mix(SKY_T, SKY_B, Math.min(1, y / 52)));
  for (let i = 0; i < 90; i++) {
    const x = Math.floor(rand(41, i, 1) * W), y = Math.floor(rand(41, i, 2) * 40);
    const b = rand(41, i, 3);
    f.px(x, y, b > 0.8 ? [255, 255, 235, 255] : b > 0.4 ? [190, 205, 230, 255] : [110, 130, 170, 255]);
    if (b > 0.93) { f.px(x - 1, y, [120, 140, 180, 200]); f.px(x + 1, y, [120, 140, 180, 200]); f.px(x, y - 1, [120, 140, 180, 200]); f.px(x, y + 1, [120, 140, 180, 200]); }
  }
  // luna con halo
  const mx = 262, my = 14;
  for (let r = 16; r > 8; r--) f.ellipse(mx, my, r, r, [150, 180, 210, Math.round(8 + (16 - r) * 3)]);
  f.ellipse(mx, my, 7, 7, [238, 238, 214, 255]);
  f.ellipse(mx + 2, my - 1, 6, 6, [248, 246, 226, 255]);
  for (const [dx, dy] of [[-2, 1], [1, 3], [-1, -3]]) f.px(mx + dx, my + dy, [205, 205, 184, 255]);
  // Rincon de la Vieja
  const peak = (x) => { const d = Math.abs(x - 190); return d > 95 ? 99 : 33 - (d < 12 ? 11 - d * 0.1 : 9.8 - (d - 12) * 0.3) + Math.sin(x * 0.4) * 0.5; };
  for (let x = 0; x < W; x++) {
    const far = 44 + Math.sin(x * 0.05) * 2 + Math.sin(x * 0.14) * 1.2;
    for (let y = Math.round(far); y < 52; y++) f.px(x, y, mix(MTN, SKY_B, 0.45));
    const t = Math.round(peak(x));
    for (let y = t; y < 52; y++) f.px(x, y, x > 190 ? shade(MTN, 0.8) : MTN);
  }
  for (let x = 178; x <= 202; x++) f.px(x, Math.round(peak(x)), [60, 80, 100, 255]);
}

function ground(f) {
  for (let y = 48; y < H; y++) for (let x = 0; x < W; x++) {
    const r = rand(5, x, y);
    let c = mix(GROUND_L, GROUND, Math.min(1, (y - 48) / 60));
    if (y > 120) c = mix(c, GROUND_D, Math.min(1, (y - 120) / 120));
    if (r < 0.1) c = shade(c, 0.78); else if (r > 0.95) c = shade(c, 1.3);
    f.px(x, y, c);
  }
  // linea de horizonte de arboles lejanos
  for (let x = 0; x < W; x++) {
    const hgt = 3 + Math.round(Math.abs(Math.sin(x * 0.11) * 3 + Math.sin(x * 0.31 + 2) * 2));
    for (let y = 50 - hgt + 2; y < 56; y++) f.px(x, y, mix(TREE_D, TREE, 0.6));
  }
}

function road(f) {
  for (let y = 60; y < 215; y++) for (let x = 0; x < W; x++) {
    const d = roadDist(x, y);
    if (d > 1.5) continue;
    if (d > 0) { if (rand(8, x, y) < 0.6) f.px(x, y, shade(DIRT_D, 0.7)); continue; } // orilla irregular
    // luz de luna: centro mas claro, bordes oscuros
    const t = Math.min(1, -d / 8);
    let c = mix(DIRT_D, DIRT, t);
    const r = rand(9, x, y);
    if (r < 0.12) c = shade(c, 0.8); else if (r > 0.93) c = DIRT_L; else if (r > 0.88) c = shade(c, 1.12);
    f.px(x, y, c);
  }
  // rodadas en la bajadita
  for (const yy of [184, 196]) for (let x = 0; x < W; x++) if (rand(12, x, yy) < 0.75) f.px(x, yy + Math.round(Math.sin(x * 0.04) * 1.2), shade(DIRT_D, 0.85));
  // piedritas
  for (let i = 0; i < 40; i++) {
    const x = Math.floor(rand(13, i, 1) * W), y = 178 + Math.floor(rand(13, i, 2) * 24);
    f.px(x, y, DIRT_L); f.px(x + 1, y, DIRT_D);
  }
}

function bush(f, cx, base, w, h, seed) {
  for (let i = 0; i < 5; i++) {
    const dx = (rand(seed, i, 1) - 0.5) * w, rx = w * (0.22 + rand(seed, i, 2) * 0.15), ry = h * (0.4 + rand(seed, i, 3) * 0.3);
    f.ellipse(cx + dx, base - ry * 0.7, rx, ry, TREE);
  }
  f.ellipse(cx, base - h * 0.35, w * 0.45, h * 0.35, TREE);
  for (let y = base - h - 2; y <= base; y++) for (let x = cx - w; x <= cx + w; x++) {
    const c = f.get(x, y);
    if (c[0] !== TREE[0] || c[1] !== TREE[1] || c[2] !== TREE[2]) continue;
    const r = rand(seed + 3, x, y);
    if (y < base - h * 0.55 && r < 0.2) f.px(x, y, TREE_L);
    else if (r > 0.9) f.px(x, y, TREE_D);
  }
}
function tree(f, cx, base, seed) {
  f.rect(cx - 1, base - 14, 3, 14, TREE_D);
  f.line(cx, base - 10, cx - 8, base - 18, TREE_D); f.line(cx + 1, base - 10, cx + 9, base - 17, TREE_D);
  for (const [dx, dy, rx, ry] of [[-12, -22, 10, 5], [0, -26, 14, 6], [12, -21, 10, 5], [0, -20, 18, 4]]) f.ellipse(cx + dx, base + dy, rx, ry, TREE);
  for (let y = base - 34; y < base - 14; y++) for (let x = cx - 28; x < cx + 28; x++) {
    const c = f.get(x, y);
    if (c[0] !== TREE[0] || c[1] !== TREE[1]) continue;
    const r = rand(seed, x, y);
    if (y < base - 26 && r < 0.18) f.px(x, y, TREE_L); else if (r > 0.9) f.px(x, y, TREE_D);
  }
}

function fence(f, pts, h) {
  // pts: [[x,y]...] posturas; alambre entre ellas
  for (let i = 0; i < pts.length - 1; i++) {
    const [ax, ay] = pts[i], [bx, by] = pts[i + 1];
    for (const k of [h - 2, Math.round(h * 0.55), 2]) f.line(ax, ay - k, bx, by - k, WIRE);
  }
  for (const [x, y] of pts) { f.rect(x - 1, y - h, 2, h, WOOD); f.px(x - 1, y - h, [70, 64, 66, 255]); }
}

function lamp(f, x, y) {
  // halo calido
  for (let r = 26; r > 3; r--) f.ellipse(x, y - 14, r, r * 0.8, [255, 200, 90, Math.round(3 + (26 - r) * 1.1)]);
  // luz en el suelo
  f.ellipse(x, y, 20, 6, [255, 210, 110, 36]);
  f.ellipse(x, y, 11, 3.5, [255, 220, 130, 50]);
  f.rect(x, y - 24, 2, 24, [20, 20, 28, 255]);
  f.rect(x - 1, y - 2, 4, 2, [20, 20, 28, 255]);
  f.hline(x - 2, y - 27, 6, [20, 20, 28, 255]);
  f.rect(x - 1, y - 26, 4, 3, LAMP); f.px(x, y - 25, [255, 250, 210, 255]); f.px(x + 1, y - 25, [255, 250, 210, 255]);
}

function park(f) {
  // pasto del parque algo mas claro
  f.ellipse(62, 76, 62, 30, [40, 74, 66, 70]);
  for (let i = 0; i < 160; i++) { const x = 4 + Math.floor(rand(21, i, 1) * 120), y = 46 + Math.floor(rand(21, i, 2) * 62); if (!onRoad(x, y)) { f.px(x, y, [70, 112, 88, 255]); f.px(x + 1, y - 1, [70, 112, 88, 255]); } }
  // sendero interno
  for (let x = 38; x < 100; x++) f.px(x, 94 + Math.round(Math.sin(x * 0.08) * 1), [90, 96, 92, 255]);
  lamp(f, 40, 70); lamp(f, 100, 64);
  // banca
  const bx = 62, by = 62;
  f.rect(bx - 7, by - 6, 14, 2, [58, 44, 40, 255]); f.rect(bx - 7, by - 3, 14, 2, [74, 56, 48, 255]);
  f.rect(bx - 6, by - 1, 2, 3, [28, 24, 28, 255]); f.rect(bx + 4, by - 1, 2, 3, [28, 24, 28, 255]);
  f.hline(bx - 7, by - 3, 14, [110, 86, 64, 255]);
  // kiosco
  const kx = 86, ky = 58;
  f.rect(kx - 8, ky - 12, 16, 12, [16, 24, 34, 255]);
  for (let i = 0; i < 9; i++) f.hline(kx - 9 + Math.floor(i * 0.9) - 0, ky - 17 + i * 0, 0, TREE); // noop
  for (let i = 0; i < 6; i++) f.hline(kx - 10 + i, ky - 18 + i, 20 - i * 2, [14, 20, 30, 255]);
  f.px(kx, ky - 19, [14, 20, 30, 255]);
  f.rect(kx - 2, ky - 6, 4, 6, [8, 12, 20, 255]);
  f.rect(kx - 6, ky - 9, 3, 3, [210, 170, 90, 255]); // ventana con luz tenue
  // arbolitos del parque
  tree(f, 12, 50, 61); tree(f, 118, 46, 62);
}

function houses(f) {
  for (const [x, y] of [[286, 66], [300, 70], [312, 64], [276, 74]]) {
    f.rect(x - 6, y - 2, 12, 4, [10, 20, 28, 255]);
    f.ellipse(x, y, 6, 6, [255, 200, 100, 14]);
    f.rect(x - 1, y - 1, 2, 2, [255, 210, 120, 255]);
  }
}

function makeBg() {
  const f = new Frame(W, H);
  sky(f); ground(f);
  // follaje al fondo, atras del camino superior
  for (let x = 140; x < W; x += 15) bush(f, x + Math.floor(rand(1, x, 0) * 8), 100 + Math.floor(rand(2, x, 0) * 30), 22, 14, x);
  for (let x = 8; x < 118; x += 22) if (x > 0) bush(f, x, 118 + Math.floor(rand(3, x, 0) * 12), 22, 12, x + 7);
  houses(f);
  road(f);
  park(f);
  // cerca y arbustos a ambos lados de la bajada vertical
  fence(f, Array.from({ length: 6 }, (_, i) => [108, 90 + i * 17]), 11);
  fence(f, Array.from({ length: 6 }, (_, i) => [133, 92 + i * 17]), 11);
  // cerca a lo largo de la bajadita (arriba y abajo)
  const top = [], bot = [];
  for (let x = 0; x <= W; x += 22) { top.push([x + (x > 100 && x < 150 ? 40 : 0), 174]); }
  const topF = top.filter(([x]) => x < 100 || x > 140);
  for (let x = 0; x <= W + 22; x += 22) bot.push([x, 214]);
  fence(f, topF.filter(([x]) => x < 100), 12); fence(f, topF.filter(([x]) => x > 140), 12);
  fence(f, bot, 12);
  // vegetacion densa (nunca en y176-204)
  for (const [x, y, w, h] of [[96, 150, 16, 12], [100, 130, 14, 10], [146, 140, 18, 12], [152, 120, 16, 10], [140, 108, 14, 10], [90, 112, 14, 10], [170, 160, 22, 12], [200, 168, 22, 14], [240, 166, 22, 14], [280, 162, 22, 14], [310, 158, 20, 12], [60, 160, 22, 14], [26, 166, 24, 14], [4, 150, 20, 12], [190, 140, 20, 12], [230, 130, 24, 14], [270, 120, 22, 12]]) bush(f, x, y, w, h, x * 3 + y);
  tree(f, 160, 150, 71); tree(f, 250, 150, 72); tree(f, 44, 160, 73); tree(f, 300, 128, 74);
  for (const [x, y, w, h] of [[10, 236, 26, 18], [50, 232, 28, 14], [90, 238, 30, 20], [140, 236, 30, 16], [190, 238, 28, 18], [230, 234, 30, 16], [275, 238, 30, 20], [310, 232, 24, 14]]) bush(f, x, y, w, h, x + y);
  for (const [x, y] of [[20, 248], [120, 246], [200, 247], [290, 249]]) tree(f, x, y, x);
  return f;
}

function makeFg() {
  const f = new Frame(W, H);
  const FG = [4, 10, 16, 255], FG_L = [10, 24, 28, 255];
  const blade = (x, y, hh, lean) => { for (let j = 0; j < hh; j++) { const xx = x + Math.round(lean * Math.pow(j / hh, 1.6) * 4); f.px(xx, y - j, j > hh - 3 ? FG_L : FG); f.px(xx + 1, y - j, FG); } };
  for (let x = 0; x < W; x += 3) {
    const hh = 6 + Math.floor(rand(81, x, 0) * 14) + (rand(82, x, 0) > 0.9 ? 8 : 0);
    blade(x, 240, hh, rand(83, x, 0) * 2 - 1);
  }
  for (let x = 0; x < W; x += 2) { const hh = 3 + Math.floor(rand(84, x, 0) * 5); blade(x, 240, hh, 0); }
  // hojas anchas
  for (const [x, y] of [[22, 232], [88, 230], [150, 233], [214, 231], [281, 230]]) { f.line(x, y, x - 7, y - 9, FG); f.line(x, y, x + 6, y - 11, FG); f.ellipse(x - 8, y - 10, 3, 1.5, FG); f.ellipse(x + 7, y - 12, 3, 1.5, FG); }
  // ramas colgantes en las esquinas superiores
  const branch = (x0, y0, dir) => {
    let x = x0, y = y0;
    for (let i = 0; i < 70; i++) { x += dir * 1; y += Math.sin(i * 0.15) * 0.4 + 0.22; f.rect(Math.round(x), Math.round(y), 2, 2, FG);
      if (i % 6 === 3) { const ly = Math.round(y); f.ellipse(Math.round(x), ly + 3, 3.5, 2, FG); f.ellipse(Math.round(x) + dir * 2, ly + 6, 3, 1.8, FG_L); } }
  };
  branch(0, 2, 1); branch(0, 14, 1); branch(W, 4, -1); branch(W, 18, -1);
  f.ellipse(8, 8, 20, 12, FG); f.ellipse(W - 8, 8, 20, 10, FG);
  for (const [x, y] of [[26, 22], [38, 16], [30, 30], [W - 28, 20], [W - 40, 14], [W - 24, 30]]) f.ellipse(x, y, 5, 3, FG_L);
  return f;
}

function brisaFrame(i) {
  const f = new Frame(32, 16);
  const ph = i * (Math.PI / 2);
  const pale = [[214, 222, 210, 230], [170, 190, 170, 200], [240, 238, 210, 255]];
  // espiral
  for (let t = 0; t < 40; t++) {
    const a = ph + t * 0.45, r = 2 + t * 0.34;
    const x = 16 + Math.cos(a) * r * 1.1, y = 8 + Math.sin(a) * r * 0.42;
    f.px(Math.round(x), Math.round(y), t % 5 === 0 ? pale[2] : t < 24 ? pale[0] : pale[1]);
  }
  // hojitas y polvo girando
  for (let k = 0; k < 5; k++) {
    const a = ph * (k % 2 ? -1 : 1) + k * 1.3, r = 5 + k * 2.3;
    const x = Math.round(16 + Math.cos(a) * r), y = Math.round(8 + Math.sin(a) * r * 0.4);
    f.px(x, y, pale[2]); f.px(x + 1, y, pale[0]); f.px(x, y + 1, [150, 175, 130, 220]);
  }
  for (let k = 0; k < 6; k++) f.px(Math.floor(rand(91, k, i) * 30) + 1, Math.floor(rand(92, k, i) * 14) + 1, withAlpha(pale[0], 150));
  return f;
}

writeSheet("cut_mono_bg", W, H, [makeBg()], []);
writeSheet("cut_mono_fg", W, H, [makeFg()], []);
writeSheet("cut_mono_brisa", 32, 16, [0, 1, 2, 3].map(brisaFrame), [{ name: "swirl", from: 0, to: 3, direction: "forward", ms: 180 }]);

if (process.env.PREVIEW_DIR) { // composicion bg+fg x4 para revisar
  const c = new Frame(W, H); c.blit(makeBg(), 0, 0); c.blit(makeFg(), 0, 0);
  const p = c.scaled(4);
  writeFileSync(join(process.env.PREVIEW_DIR, "cut_mono_comp.png"), encodePng(p.w, p.h, p.data));
}

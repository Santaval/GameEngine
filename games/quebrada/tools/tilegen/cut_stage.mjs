// Escenario de la cinematica "camisa blanca": fondo, primer plano, agua animada, props y paleta de UI.
// Hojas: cut_camisa_bg, cut_camisa_fg, cut_agua, cut_props, cut_ui (ver docs/cutscenes.md).
// Uso: node tools/tilegen/cut_stage.mjs   (CHECK=1 compara; PREVIEW_DIR=dir escribe previews)
import { Frame, mix, shade, withAlpha } from "./draw.mjs";
import { PALETTE as P, writeSheet } from "./cut_shared.mjs";
import { rand } from "./vendor/pixelfx/math.mjs";

const W = 320, H = 240;
const TRUNK = [84, 62, 40, 255];
const LEAF = [58, 112, 52, 255];
const LEAF_D = [40, 86, 44, 255];
const LEAF_L = [96, 150, 66, 255];
const MUD = [112, 84, 56, 255];
const MUD_D = [86, 62, 42, 255];
const REED = [70, 120, 60, 255];
const GRASS_DRY = [150, 160, 80, 255];
const CREAM = P.cream;

// ---------- pasto ----------
function pasture(f, y0, y1, seed) {
  for (let y = y0; y < y1; y++) {
    const t = (y - y0) / Math.max(1, y1 - y0);
    for (let x = 0; x < W; x++) {
      let c = mix(P.grassLight, P.grass, Math.min(1, t * 1.4));
      const r = rand(seed, x, y);
      if (r < 0.08) c = P.grassDark;
      else if (r > 0.95) c = P.grassLight;
      else if (r > 0.9 && t < 0.6) c = mix(c, GRASS_DRY, 0.55); // parches secos de verano
      f.px(x, y, c);
    }
  }
  // matas de pasto (v pequenas)
  for (let i = 0; i < 260; i++) {
    const x = Math.floor(rand(seed, i, 1) * W), y = y0 + 2 + Math.floor(rand(seed, i, 2) * (y1 - y0 - 3));
    const c = rand(seed, i, 3) < 0.5 ? P.grassDark : P.grassLight;
    f.px(x, y, c); f.px(x - 1, y - 1, c); f.px(x + 1, y - 1, c);
  }
}

// ---------- cielo y volcan ----------
function skyAndMountain(f) {
  for (let y = 0; y < 20; y++) for (let x = 0; x < W; x++) f.px(x, y, mix(P.skyLight, P.sky, 1 - y / 19));
  // nubes
  for (const [cx, cy, rx] of [[50, 5, 16], [200, 3, 20], [290, 8, 12]]) {
    f.ellipse(cx, cy, rx, 2.5, [255, 255, 255, 230]);
    f.ellipse(cx + 5, cy - 2, rx * 0.5, 2, [255, 255, 255, 230]);
  }
  // cordillera lejana y Rincon de la Vieja (cono truncado con crater)
  const far = (x) => 13 + Math.sin(x * 0.045) * 2 + Math.sin(x * 0.13 + 1) * 1.2;
  for (let x = 0; x < W; x++) for (let y = Math.round(far(x)); y < 19; y++) f.px(x, y, P.mountainFar);
  const peak = (x) => {
    const d = Math.abs(x - 215);
    if (d > 80) return 99;
    return 3 + d * 0.16 + (d < 14 ? 0 : (d - 14) * 0.06) + Math.sin(x * 0.3) * 0.5;
  };
  for (let x = 0; x < W; x++) {
    const t = Math.round(peak(x));
    for (let y = t; y < 19; y++) {
      let c = x > 215 ? shade(P.mountain, 0.86) : P.mountain;
      if (x > 215 && rand(7, x, y) < 0.18) c = P.mountain;
      f.px(x, y, c);
    }
  }
  // crater y fumarola
  for (let x = 204; x <= 226; x++) { const t = Math.round(peak(x)); f.px(x, t, shade(P.mountain, 0.7)); }
  for (const [x, y] of [[214, 1], [215, 0], [218, 1]]) f.px(x, y, [235, 240, 244, 200]);
  // bruma en la base
  for (let x = 0; x < W; x++) f.px(x, 18, mix(P.mountainFar, P.grassLight, 0.5));
}

// ---------- arboles de guanacaste ----------
function tree(f, cx, base) {
  // tronco bajo y ancho, copa muy ancha y plana (silueta de sombrilla)
  f.rect(cx - 2, base - 16, 4, 16, TRUNK);
  f.vline(cx - 2, base - 16, 16, shade(TRUNK, 0.75));
  f.line(cx, base - 12, cx - 9, base - 20, TRUNK);
  f.line(cx + 1, base - 12, cx + 10, base - 19, TRUNK);
  f.line(cx - 6, base - 5, cx - 3, base, TRUNK);
  f.line(cx + 5, base - 5, cx + 3, base, TRUNK);
  // sombra en el suelo
  f.ellipse(cx, base + 1, 24, 4, [40, 80, 40, 120]);
  // copa
  const cy = base - 28;
  const blobs = [[-22, 2, 12, 6], [-10, -3, 15, 8], [6, -4, 16, 8], [20, 2, 13, 6], [0, 3, 22, 6]];
  for (const [dx, dy, rx, ry] of blobs) f.ellipse(cx + dx, cy + dy, rx, ry, LEAF);
  for (const [dx, dy, rx, ry] of blobs) f.ellipse(cx + dx - 1, cy + dy - 2, rx * 0.75, ry * 0.6, LEAF_L);
  // textura de hojas y lado oscuro bajo
  for (let y = cy - 14; y < cy + 12; y++) for (let x = cx - 40; x < cx + 40; x++) {
    const c = f.get(x, y);
    if (c[3] === 0) continue;
    const isLeaf = (c[0] === LEAF[0] && c[1] === LEAF[1]) || (c[0] === LEAF_L[0] && c[1] === LEAF_L[1]);
    if (!isLeaf) continue;
    const r = rand(11, x, y);
    if (y > cy + 4 && r < 0.6) f.px(x, y, LEAF_D);
    else if (r < 0.1) f.px(x, y, LEAF_D);
    else if (r > 0.93) f.px(x, y, LEAF_L);
  }
}

// ---------- cerca de alambre ----------
function wireFence(f, y, posts, h, seed, sag = 1) {
  const ys = [y - h + 2, y - Math.round(h * 0.55), y - 2];
  for (let i = 0; i < posts.length - 1; i++) {
    const a = posts[i], b = posts[i + 1];
    for (const wy of ys) for (let x = a; x <= b; x++) {
      const t = (x - a) / (b - a);
      f.px(x, wy + Math.round(Math.sin(t * Math.PI) * sag), P.wire);
    }
  }
  for (const x of posts) {
    f.rect(x - 1, y - h, 3, h, P.wood);
    f.vline(x - 1, y - h, h, shade(P.wood, 1.25));
    f.vline(x + 1, y - h, h, shade(P.wood, 0.7));
    f.px(x, y - h, shade(P.wood, 1.4));
    f.hline(x - 1, y, 3, [50, 90, 40, 140]);
  }
}

// ---------- ojo de agua ----------
function pond(f, cx, cy) {
  f.ellipse(cx, cy + 1, 55, 20, [60, 90, 40, 120]); // sombra humeda
  f.ellipse(cx, cy, 53, 19, MUD);
  f.ellipse(cx, cy, 51, 17.6, MUD_D);
  for (let y = cy - 20; y <= cy + 20; y++) for (let x = cx - 56; x <= cx + 56; x++) {
    const dx = (x + 0.5 - cx) / 53, dy = (y + 0.5 - cy) / 19;
    const d = dx * dx + dy * dy;
    if (d <= 1 && d > 0.78 && rand(21, x, y) < 0.35) f.px(x, y, MUD);
    if (d <= 1 && rand(22, x, y) < 0.06) f.px(x, y, shade(MUD, 0.7));
  }
  // agua (la animacion cut_agua la cubre exactamente)
  f.blit(waterFrame(0), cx - 48, cy - 16);
  // juncos
  for (const [dx, dy, hh] of [[-50, 6, 8], [-47, 9, 6], [-52, 2, 7], [49, 4, 7], [52, 7, 8], [46, 10, 5], [-30, 17, 6], [24, 18, 7], [30, 17, 5]]) {
    const x = cx + dx, y = cy + dy;
    f.vline(x, y - hh, hh, REED);
    f.line(x + 1, y - hh + 1, x + 1, y - 1, shade(REED, 1.2));
    f.line(x - 1, y - hh + 2, x - 2, y - hh + 1, REED);
    f.px(x, y - hh - 1, [120, 80, 50, 255]); // espiga
  }
}

function waterFrame(i) {
  const f = new Frame(96, 32);
  const cx = 48, cy = 16;
  for (let y = 0; y < 32; y++) for (let x = 0; x < 96; x++) {
    const dx = (x + 0.5 - cx) / 48, dy = (y + 0.5 - cy) / 16;
    const d = dx * dx + dy * dy;
    if (d > 1) continue;
    let c = mix(P.water, shade(P.water, 0.7), Math.min(1, y / 32 + 0.1));
    if (d > 0.8) c = mix(c, MUD_D, 0.35); // orilla fangosa
    f.px(x, y, c);
  }
  // reflejo del cielo
  for (let y = 5; y < 13; y++) for (let x = 20; x < 76; x++) if (f.get(x, y)[3] && rand(31, x, y) < 0.22) f.px(x, y, mix(f.get(x, y), P.skyLight, 0.4));
  // destellos animados (desplazados por frame)
  const marks = [[22, 10, 5], [40, 8, 7], [60, 13, 5], [30, 19, 6], [52, 22, 5], [70, 18, 4], [44, 15, 4]];
  marks.forEach(([x, y, len], k) => {
    const ph = (i + k) % 4;
    const ox = ph - 1;
    if (ph === 3) { f.px(x + ox + 1, y, P.waterLight); return; }
    f.hline(x + ox, y, len - (ph === 0 ? 1 : 0), ph === 1 ? [235, 248, 252, 255] : P.waterLight);
    if (ph === 1) f.hline(x + ox + 1, y + 1, len - 2, withAlpha(P.waterLight, 160));
  });
  return f;
}

// ---------- fondo ----------
function makeBg() {
  const f = new Frame(W, H);
  skyAndMountain(f);
  pasture(f, 19, 206, 3);
  // franja de pasto mas oscuro al fondo, bajo la bruma
  for (let x = 0; x < W; x++) { f.px(x, 19, shade(P.grass, 0.85)); f.px(x, 20, shade(P.grass, 0.92)); }
  // sendero de tierra tenue al sur del ojo de agua
  for (let x = 0; x < W; x++) {
    const y = 168 + Math.round(Math.sin(x * 0.03) * 4);
    for (let k = 0; k < 4; k++) if (rand(5, x, k) < 0.5) f.px(x, y + k, mix(P.grass, P.dirt, 0.5));
  }
  // cerca del fondo (potrero norte), y~70
  const far = []; for (let x = 8; x < W; x += 24) far.push(x);
  wireFence(f, 70, far, 9, 1, 1);
  tree(f, 60, 50);
  tree(f, 270, 40);
  pond(f, 140, 128);
  // piedras y matas sueltas
  for (const [x, y] of [[40, 110], [210, 150], [250, 95], [100, 185], [290, 170]]) {
    f.ellipse(x, y, 3, 1.6, [130, 126, 118, 255]); f.hline(x - 2, y - 1, 3, [170, 166, 156, 255]);
  }
  // cerca sur y~206, postes cada 24px
  const south = []; for (let x = 0; x <= W + 24; x += 24) south.push(x);
  wireFence(f, 206, south, 14, 2, 1);
  // pasto bajo la cerca
  for (let y = 207; y < H; y++) for (let x = 0; x < W; x++) {
    const r = rand(4, x, y);
    f.px(x, y, r < 0.15 ? P.grassDark : r > 0.92 ? P.grassLight : mix(P.grass, P.grassDark, 0.25));
  }
  return f;
}

// ---------- primer plano ----------
function makeFg() {
  const f = new Frame(W, H);
  // cerca delantera: postes grandes y alambre y 200-240 (decorativa; deja libre el centro)
  const posts = [10, 106, 202, 298];
  for (const x of posts) {
    f.rect(x - 2, 202, 5, 38, P.wood);
    f.vline(x - 2, 202, 38, shade(P.wood, 1.3));
    f.vline(x + 2, 202, 38, shade(P.wood, 0.65));
    f.hline(x - 2, 202, 5, shade(P.wood, 1.45));
    for (let k = 0; k < 6; k++) f.px(x - 1 + (k % 3), 208 + k * 5, shade(P.wood, 0.6));
  }
  for (let i = 0; i < posts.length - 1; i++) {
    for (const wy of [212, 224, 234]) for (let x = posts[i] + 3; x < posts[i + 1] - 2; x++) {
      const t = (x - posts[i]) / (posts[i + 1] - posts[i]);
      f.px(x, wy + Math.round(Math.sin(t * Math.PI) * 2), shade(P.wire, 1.05));
    }
  }
  // pelos de pua
  for (const [x, y] of [[40, 212], [70, 224], [150, 212], [175, 234], [250, 224], [280, 212]]) { f.px(x, y - 1, P.wire); f.px(x, y + 1, P.wire); f.px(x - 1, y, [230, 232, 236, 255]); }
  // matas altas
  const tuft = (x, y, hh) => {
    for (let k = -3; k <= 3; k++) {
      const len = hh - Math.abs(k) * 2 + Math.floor(rand(8, x + k, y) * 3);
      const c = k < 0 ? P.grassDark : k > 0 ? P.grassLight : P.grass;
      for (let j = 0; j < len; j++) f.px(x + k + Math.round(k * j * 0.12), y - j, j > len - 3 && k % 2 === 0 ? P.grassLight : c);
    }
  };
  for (const [x, y, hh] of [[4, 240, 14], [24, 240, 10], [58, 240, 12], [92, 240, 9], [126, 240, 13], [160, 240, 10], [196, 240, 15], [230, 240, 9], [262, 240, 12], [296, 240, 14], [314, 240, 10], [44, 239, 7], [180, 239, 7], [276, 239, 6]]) tuft(x, y, hh);
  return f;
}

// ---------- props 16x16 ----------
function makeProps() {
  const out = [];
  const nf = () => new Frame(16, 16);
  const ROPE = P.halter, ROPE_D = P.halterShade;
  // 0: gamarron enrollado
  let f = nf();
  f.ellipse(8, 9, 6, 4.5, ROPE_D); f.ellipse(8, 8, 6, 4.5, ROPE);
  f.ellipse(8, 8, 3.5, 2.2, ROPE_D); f.ellipse(8, 8, 2.2, 1.2, [0, 0, 0, 0]);
  for (let x = 3; x < 13; x += 2) f.px(x, 6 + (x % 3), ROPE_D);
  f.rect(8, 3, 2, 3, ROPE); f.px(9, 2, ROPE_D); // cabo suelto
  out.push(f);
  // 1: gamarron en el suelo (serpenteando)
  f = nf();
  const pts = [[1, 10], [3, 8], [6, 9], [8, 11], [11, 10], [13, 8], [14, 9]];
  for (let i = 0; i < pts.length - 1; i++) { f.line(pts[i][0], pts[i][1] + 1, pts[i + 1][0], pts[i + 1][1] + 1, ROPE_D); }
  for (let i = 0; i < pts.length - 1; i++) { f.line(pts[i][0], pts[i][1], pts[i + 1][0], pts[i + 1][1], ROPE); }
  f.rect(1, 9, 2, 3, ROPE_D); f.px(1, 9, ROPE);
  out.push(f);
  // 2-3: exclamacion
  for (const bob of [0, -1]) {
    f = nf();
    const y = 2 + bob;
    f.rect(6, y, 4, 7, P.black); f.rect(7, y + 1, 2, 5, [255, 230, 60, 255]); f.px(7, y + 1, [255, 250, 190, 255]);
    f.rect(6, y + 8, 4, 4, P.black); f.rect(7, y + 9, 2, 2, [255, 230, 60, 255]);
    out.push(f);
  }
  // 4-5: interrogacion
  for (const bob of [0, -1]) {
    f = nf();
    const y = 2 + bob;
    const q = [[5, 3], [5, 2], [6, 1], [7, 0], [8, 0], [9, 1], [10, 2], [10, 3], [9, 4], [8, 5], [8, 6], [8, 7]];
    for (const [dx, dy] of q) f.rect(dx - 1, y + dy - 1, 3, 3, P.black);
    for (const [dx, dy] of q) f.px(dx, y + dy, [150, 220, 255, 255]);
    f.rect(7, y + 10, 3, 3, P.black); f.rect(8, y + 11, 1, 1, [150, 220, 255, 255]);
    out.push(f);
  }
  // 6-8: zzz (z creciente, sube)
  [[0, 0, 0], [1, 1, -1], [2, 2, -2]].forEach(([n]) => {
    f = nf();
    const zs = [[2, 12, 3], [6, 8, 4], [10, 3, 5]];
    for (let k = 0; k <= n; k++) {
      const [x, y, s] = zs[k];
      const yy = y - (n - k > 0 ? 0 : 0);
      f.hline(x, yy, s, P.cream); f.line(x + s - 1, yy, x, yy + s - 1, P.cream); f.hline(x, yy + s - 1, s, P.cream);
      f.hline(x, yy - 1 + s, s, P.cream);
    }
    out.push(f);
  });
  // 9: poste de cerca
  f = nf();
  f.rect(6, 2, 4, 14, P.wood); f.vline(6, 2, 14, shade(P.wood, 1.3)); f.vline(9, 2, 14, shade(P.wood, 0.7));
  f.hline(6, 2, 4, shade(P.wood, 1.45));
  f.hline(0, 5, 16, P.wire); f.hline(0, 10, 16, P.wire); f.px(7, 5, [90, 90, 96, 255]); f.px(7, 10, [90, 90, 96, 255]);
  f.hline(5, 15, 6, [50, 90, 40, 140]);
  out.push(f);
  return out;
}

// ---------- paleta UI ----------
function makeUi() {
  const cols = [P.black, P.gold, P.uiDark, P.cream, P.blackA160, P.white, P.green, P.grey];
  return cols.map((c) => { const f = new Frame(1, 1); f.set(0, 0, c); return f; });
}

writeSheet("cut_camisa_bg", W, H, [makeBg()], []);
writeSheet("cut_camisa_fg", W, H, [makeFg()], []);
writeSheet("cut_agua", 96, 32, [0, 1, 2, 3].map(waterFrame), [{ name: "shimmer", from: 0, to: 3, direction: "pingpong", ms: 280 }]);
writeSheet("cut_props", 16, 16, makeProps(), [
  { name: "gamarron_coil", from: 0, to: 0, ms: 100 },
  { name: "gamarron_ground", from: 1, to: 1, ms: 100 },
  { name: "excl", from: 2, to: 3, ms: 200 },
  { name: "quest", from: 4, to: 5, ms: 200 },
  { name: "zzz", from: 6, to: 8, ms: 400 },
  { name: "poste", from: 9, to: 9, ms: 100 },
]);
writeSheet("cut_ui", 1, 1, makeUi(), []);

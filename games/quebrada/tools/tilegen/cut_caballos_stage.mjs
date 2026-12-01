// Escenario de la cinematica "La carrera de caballos" (Freddy y la poza de Dos Rios): vista 3/4 de arriba.
// Hojas: cut_cc_bg (320x240), cut_cc_fg (320x240), cut_cc_noche (320x240, capa de noche con huecos de luz),
//        cut_cc_rio (48x92 x4, corriente bajo el puente), cut_cc_niebla (96x32 x4), cut_cc_luz (64x48 x4, destello),
//        cut_cc_props (32x24 x11: splash, ondas, sombrero, ruido). Ver docs/cutscenes.md (seccion 7).
// Contrato de coordenadas (pies de los actores):
//   camino horizontal y128-146 (centro 137) de lado a lado; puente x196-252; poste de luz en (188,127), foco en (188,99);
//   cantina x28-104 (baranda de amarre x60-100, y132), casita x118-146; claro de los guilas x150-186, y102-114;
//   poza centro (228,82) rx28 ry11; rio bajo el puente x200-248 de y148 a 240 (caida en (226,204)).
// Uso: node tools/tilegen/cut_caballos_stage.mjs   (CHECK=1 compara; PREVIEW_DIR=dir previews)
import { Frame, mix, shade, withAlpha } from "./draw.mjs";
import { writeFileSync, mkdirSync } from "node:fs";
import { join } from "node:path";
import { encodePng } from "./png.mjs";
import { writeSheet } from "./cut_shared.mjs";
import { rand } from "./vendor/pixelfx/math.mjs";

const W = 320, H = 240;
const c = (r, g, b, a = 255) => [r, g, b, a];

// Atardecer: luz baja y calida
const SKY_T = c(92, 120, 176), SKY_M = c(232, 160, 120), SKY_B = c(250, 206, 140);
const HILL_FAR = c(120, 116, 150), HILL = c(76, 96, 96);
const GRASS = c(98, 130, 62), GRASS_D = c(70, 100, 50), GRASS_L = c(134, 160, 76), GRASS_W = c(150, 156, 84);
const DIRT = c(170, 128, 86), DIRT_D = c(134, 96, 64), DIRT_L = c(204, 162, 112);
const WATER = c(58, 108, 128), WATER_D = c(34, 72, 96), WATER_L = c(120, 172, 182), WATER_DEEP = c(32, 64, 82);
const ROCK = c(120, 112, 104), ROCK_D = c(84, 78, 74), ROCK_L = c(160, 152, 140);
const WOOD = c(110, 76, 48), WOOD_D = c(78, 52, 34), WOOD_L = c(150, 108, 68);
const LEAF = [c(36, 66, 40), c(52, 92, 48), c(72, 118, 56), c(104, 144, 66), c(150, 170, 84)];
const BARK = [c(58, 40, 30), c(84, 58, 40), c(112, 80, 54)];
const WALL = c(222, 196, 150), WALL_D = c(180, 150, 110), ROOF = c(150, 70, 52), ROOF_D = c(110, 50, 40), ROOF_L = c(184, 96, 70);
const ZINC = c(150, 156, 160), ZINC_D = c(110, 116, 124);

// ---------- geometria compartida ----------
export const ROAD_T = 128, ROAD_B = 146;
export const BRIDGE_L = 196, BRIDGE_R = 252;
export const LAMP = { x: 188, y: 127, hy: 99 };
export const POZA = { x: 228, y: 82, rx: 28, ry: 11 };
export const RIO = { x: 200, y: 148, w: 48, h: 92 };
const roadTop = (x) => ROAD_T + Math.round(Math.sin(x * 0.05) * 0.8);
const roadBot = (x) => ROAD_B + Math.round(Math.sin(x * 0.07 + 1) * 0.8);
// Rio abajo del puente: centro y semiancho por fila
const lowCx = (y) => 224 + Math.sin(y * 0.06) * 2.5;
const lowHw = (y) => 19 + (y - 148) * 0.03;
// Rio arriba: de la loma (246,30) a la poza, y de la poza al puente
const upCx = (y) => (y < 72 ? 246 - (y - 30) * 0.4 + Math.sin(y * 0.2) * 2 : 226 + Math.sin(y * 0.15) * 1.5);
const upHw = (y) => (y < 72 ? 4 + (y - 30) * 0.06 : 9 + (y - 92) * 0.12);
function inPoza(x, y, grow = 0) {
  const dx = (x + 0.5 - POZA.x) / (POZA.rx + grow), dy = (y + 0.5 - POZA.y) / (POZA.ry + grow * 0.5);
  return dx * dx + dy * dy <= 1;
}
function waterAt(x, y) {
  if (y >= 147) return Math.abs(x + 0.5 - lowCx(y)) <= lowHw(y);
  if (y >= ROAD_T - 2) return x >= 204 && x <= 246; // bajo el tablero (oculto)
  if (inPoza(x, y)) return true;
  if (y >= 30 && y < 72) return Math.abs(x + 0.5 - upCx(y)) <= upHw(y);
  if (y >= 90 && y < ROAD_T - 2) return Math.abs(x + 0.5 - upCx(y)) <= upHw(y);
  return false;
}

// ---------- piezas ----------
function blob(f, cx, cy, rx, ry, seed, pal = LEAF) {
  for (let y = Math.floor(cy - ry); y <= Math.ceil(cy + ry); y++) for (let x = Math.floor(cx - rx); x <= Math.ceil(cx + rx); x++) {
    const dx = (x + 0.5 - cx) / rx, dy = (y + 0.5 - cy) / ry;
    const wob = 1 + (rand(seed, x >> 1, y >> 1) - 0.5) * 0.3;
    if (dx * dx + dy * dy > wob) continue;
    const l = dx * 0.6 - dy * 0.8 + (rand(seed + 1, x, y) - 0.5) * 0.7; // luz del sol bajo, desde la derecha
    const i = l > 0.85 ? 4 : l > 0.35 ? 3 : l > -0.25 ? 2 : l > -0.7 ? 1 : 0;
    f.px(x, y, pal[i]);
  }
}
function bush(f, cx, base, w, h, seed) {
  for (let i = 0; i < 4; i++) blob(f, cx + (rand(seed, i, 1) - 0.5) * w, base - h * (0.3 + rand(seed, i, 2) * 0.3), w * 0.3, h * 0.35, seed + i);
  blob(f, cx, base - h * 0.4, w * 0.45, h * 0.4, seed + 9);
}
function tree(f, cx, base, size, seed) {
  for (let y = base - size; y <= base; y++) { const hw = 1 + (y > base - 3 ? 1 : 0); for (let x = cx - hw; x <= cx + hw; x++) f.px(x, y, x === cx + hw ? BARK[2] : BARK[1]); }
  f.ellipse(cx, base + 1, size * 0.5, 2, c(0, 0, 0, 50));
  blob(f, cx - size * 0.35, base - size * 1.05, size * 0.5, size * 0.38, seed);
  blob(f, cx + size * 0.35, base - size * 1.1, size * 0.5, size * 0.38, seed + 3);
  blob(f, cx, base - size * 1.35, size * 0.6, size * 0.42, seed + 6);
}
function rock(f, x, y, r, seed) {
  f.ellipse(x, y, r, r * 0.65, ROCK_D);
  f.ellipse(x - 0.5, y - 0.6, r * 0.85, r * 0.5, ROCK);
  f.ellipse(x - r * 0.3, y - r * 0.35, r * 0.35, r * 0.2, ROCK_L);
  if (rand(seed, 1, 1) > 0.5) f.px(x + 1, y - 1, ROCK_D);
}
function reeds(f, x, y, seed) {
  for (let k = 0; k < 5; k++) {
    const h = 5 + Math.floor(rand(seed, k, 0) * 5), dx = k * 2 - 4;
    for (let j = 0; j < h; j++) f.px(x + dx + (j > h - 3 ? (k % 2 ? 1 : -1) : 0), y - j, j > h - 2 ? LEAF[3] : LEAF[1]);
  }
}
function fencePosts(f, x0, x1, y, step) {
  for (let x = x0; x <= x1; x += step) { f.rect(x, y - 8, 2, 8, WOOD_D); f.px(x, y - 8, WOOD_L); }
  for (const k of [7, 4]) for (let x = x0; x <= x1 + 1; x++) f.px(x, y - k, c(170, 170, 176));
}

function sky(f) {
  for (let y = 0; y < 40; y++) for (let x = 0; x < W; x++) {
    const t = y / 34;
    f.px(x, y, t < 0.55 ? mix(SKY_T, SKY_M, t / 0.55) : mix(SKY_M, SKY_B, Math.min(1, (t - 0.55) / 0.45)));
  }
  // sol bajo detras de las lomas (a la derecha)
  for (let r = 18; r > 6; r--) f.ellipse(292, 28, r, r, c(255, 230, 160, 10 + (18 - r) * 3));
  f.ellipse(292, 28, 6, 6, c(255, 240, 190));
  // nubes alargadas
  for (const [x, y, w] of [[40, 10, 34], [120, 6, 26], [200, 14, 40]]) {
    f.ellipse(x, y, w / 2, 2.2, c(250, 196, 170, 200)); f.ellipse(x + 6, y - 1, w / 3, 1.6, c(255, 222, 196, 220));
  }
  // lomas: una lejana violeta y otra verde azulada
  for (let x = 0; x < W; x++) {
    const far = 22 + Math.sin(x * 0.03 + 1) * 4 + Math.sin(x * 0.11) * 1.5;
    for (let y = Math.round(far); y < 40; y++) f.px(x, y, HILL_FAR);
    const near = 30 + Math.sin(x * 0.045) * 4 + Math.sin(x * 0.16 + 2) * 1.3;
    for (let y = Math.round(near); y < 42; y++) f.px(x, y, mix(HILL, GRASS_D, (y - near) / 14));
  }
}

function ground(f) {
  for (let y = 38; y < H; y++) for (let x = 0; x < W; x++) {
    const r = rand(5, x, y);
    let col = mix(GRASS_D, GRASS, Math.min(1, (y - 38) / 30));
    if (r < 0.1) col = GRASS_D; else if (r > 0.94) col = GRASS_L; else if (r > 0.9) col = GRASS_W;
    f.px(x, y, col);
  }
  // matas de zacate
  for (let i = 0; i < 260; i++) {
    const x = Math.floor(rand(21, i, 1) * W), y = 42 + Math.floor(rand(21, i, 2) * 198);
    f.px(x, y, GRASS_L); f.px(x + 1, y - 1, GRASS_L); f.px(x - 1, y - 1, GRASS_D);
  }
}

function water(f) {
  for (let y = 28; y < H; y++) for (let x = 0; x < W; x++) {
    if (!waterAt(x, y)) continue;
    let col = WATER;
    if (inPoza(x, y)) {
      const dx = (x + 0.5 - POZA.x) / POZA.rx, dy = (y + 0.5 - POZA.y) / POZA.ry, d = Math.sqrt(dx * dx + dy * dy);
      col = d < 0.55 ? WATER_DEEP : d < 0.8 ? WATER_D : WATER;
      if (rand(31, x, y) > 0.97) col = WATER_L;
    } else {
      // corriente: rayas claras a lo largo del cauce
      const cx = y >= 147 ? lowCx(y) : upCx(y), hw = y >= 147 ? lowHw(y) : upHw(y);
      const u = Math.abs(x + 0.5 - cx) / hw;
      col = u > 0.8 ? WATER_D : WATER;
      if (rand(32, x, y >> 1) > 0.93) col = WATER_L;
    }
    f.px(x, y, col);
  }
  // orillas: borde oscuro y piedras
  for (let y = 28; y < H; y++) for (let x = 0; x < W; x++) {
    if (waterAt(x, y)) continue;
    if (waterAt(x - 1, y) || waterAt(x + 1, y) || waterAt(x, y + 1)) f.px(x, y, c(88, 84, 64));
    else if (waterAt(x, y - 1)) f.px(x, y, c(64, 82, 48));
  }
  // piedras de la poza y del cauce
  for (const [x, y, r] of [[198, 80, 4], [204, 90, 3], [256, 76, 4], [252, 90, 3.5], [214, 70, 3], [244, 68, 2.5], [262, 84, 2.5]]) rock(f, x, y, r, x + y);
  for (let y = 152; y < 238; y += 9) { rock(f, lowCx(y) - lowHw(y) - 2, y + 2, 2.5 + rand(40, y, 0) * 2, y); rock(f, lowCx(y) + lowHw(y) + 2, y + 5, 2 + rand(41, y, 0) * 2, y + 1); }
  for (const [x, y] of [[214, 176], [232, 196], [220, 222], [236, 160]]) { rock(f, x, y, 2.5, x); f.hline(x - 4, y + 2, 8, WATER_L); }
  for (const [x, y] of [[194, 88], [262, 92], [208, 96], [250, 72], [196, 182], [256, 210]]) reeds(f, x, y, x * 7 + y);
}

function road(f) {
  for (let x = 0; x < W; x++) {
    const t = roadTop(x), b = roadBot(x);
    for (let y = t - 1; y <= b + 1; y++) {
      if (y === t - 1 || y === b + 1) { if (rand(8, x, y) < 0.5) f.px(x, y, DIRT_D); continue; }
      let col = DIRT;
      const r = rand(9, x, y);
      if (y - t < 2 || b - y < 2) col = DIRT_D; else if (r < 0.1) col = DIRT_D; else if (r > 0.94) col = DIRT_L;
      f.px(x, y, col);
    }
    // huellas de cascos y rodadas
    for (const yy of [133, 141]) if (rand(12, x, yy) < 0.5) f.px(x, yy, shade(DIRT_D, 0.9));
  }
}

function bridge(f) {
  // tablero de madera sobre el rio
  for (let x = BRIDGE_L; x <= BRIDGE_R; x++) for (let y = ROAD_T - 1; y <= ROAD_B + 1; y++) {
    const plank = (x - BRIDGE_L) % 4 === 0;
    let col = plank ? WOOD_D : ((x >> 2) % 2 ? WOOD : shade(WOOD, 1.08));
    if (rand(13, x, y) > 0.93) col = WOOD_L;
    f.px(x, y, col);
  }
  // vigas debajo (se ven sobre el agua)
  f.rect(BRIDGE_L, ROAD_B + 2, BRIDGE_R - BRIDGE_L + 1, 3, WOOD_D);
  f.hline(BRIDGE_L, ROAD_B + 5, BRIDGE_R - BRIDGE_L + 1, c(30, 50, 60, 160)); // sombra en el agua
  // estribos de piedra
  for (const x of [BRIDGE_L - 6, BRIDGE_R + 1]) { f.rect(x, ROAD_T - 3, 6, ROAD_B - ROAD_T + 9, ROCK_D); f.rect(x + 1, ROAD_T - 2, 4, ROAD_B - ROAD_T + 6, ROCK); f.px(x + 2, ROAD_T, ROCK_L); }
  // barandas: lejana (arriba) y cercana (abajo, baja para no tapar los cascos)
  for (const [y, h] of [[ROAD_T - 1, 6], [ROAD_B + 2, 3]]) {
    for (let x = BRIDGE_L; x <= BRIDGE_R; x += 7) { f.rect(x, y - h, 2, h, WOOD_D); f.px(x, y - h, WOOD_L); }
    f.hline(BRIDGE_L, y - h, BRIDGE_R - BRIDGE_L + 2, WOOD_L); f.hline(BRIDGE_L, y - h + 1, BRIDGE_R - BRIDGE_L + 2, WOOD_D);
  }
}

function house(f, x, w, base, h, roof, door = true, sign = false) {
  // fachada
  f.rect(x, base - h, w, h, WALL); f.hline(x, base - 1, w, WALL_D); f.vline(x + w - 1, base - h, h, WALL_D);
  // techo de teja (a dos aguas, visto de frente)
  for (let k = 0; k < 9; k++) f.hline(x - 3 + k, base - h - 9 + k, w + 6 - k * 2 > 0 ? w + 6 : 0, k < 2 ? roof[2] : k % 3 === 0 ? roof[1] : roof[0]);
  for (let k = 0; k < 9; k++) for (let i = 0; i < w + 6; i += 4) f.px(x - 3 + i, base - h - 9 + k, roof[1]);
  f.hline(x - 3, base - h, w + 6, c(60, 30, 30));
  if (door) { f.rect(x + Math.floor(w / 2) - 3, base - 10, 6, 10, WOOD_D); f.rect(x + Math.floor(w / 2) - 2, base - 9, 4, 9, WOOD); }
  // ventanas
  for (const wx of [x + 4, x + w - 11]) { f.rect(wx, base - h + 6, 7, 6, c(60, 54, 50)); f.rect(wx + 1, base - h + 7, 5, 4, c(250, 220, 150)); f.vline(wx + 3, base - h + 7, 4, WOOD_D); }
  if (sign) { f.rect(x + w / 2 - 12, base - h - 4, 24, 6, WOOD_D); f.rect(x + w / 2 - 11, base - h - 3, 22, 4, c(220, 200, 150)); for (let i = 0; i < 9; i++) if (i !== 4) f.px(x + w / 2 - 9 + i * 2, base - h - 2, c(120, 40, 30)); }
}

function village(f) {
  // cantina de Dos Rios, con corredor y baranda de amarre
  house(f, 28, 76, 126, 22, [ROOF, ROOF_D, ROOF_L], true, true);
  f.rect(26, 124, 80, 3, c(150, 120, 90)); // corredor
  for (const x of [28, 52, 78, 102]) f.rect(x, 104, 2, 21, WOOD_D);
  // casita vecina con techo de zinc
  house(f, 118, 28, 122, 18, [ZINC, ZINC_D, c(190, 196, 200)], true);
  // baranda para amarrar caballos
  for (const x of [60, 100]) f.rect(x, 124, 2, 8, WOOD_D);
  f.hline(60, 125, 42, WOOD_L); f.hline(60, 126, 42, WOOD_D);
  // arboles detras del pueblo
  tree(f, 14, 102, 16, 61); tree(f, 112, 92, 12, 62);
}

function lampPost(f) {
  // poste de luz nuevo en la entrada del puente (de tarde, apagado)
  const { x, y, hy } = LAMP;
  f.ellipse(x + 1, y, 4, 1.5, c(0, 0, 0, 60));
  f.rect(x, hy, 2, y - hy, c(70, 66, 64)); f.vline(x + 1, hy, y - hy, c(110, 104, 100));
  f.hline(x - 1, hy, 7, c(70, 66, 64)); // brazo
  f.rect(x + 4, hy + 1, 3, 2, c(200, 196, 170)); // bombillo
  f.line(x - 3, hy + 3, x, hy, c(40, 40, 44)); // cable
  for (let k = 0; k < 40; k++) f.px(x - 4 - k, hy + 3 + Math.round(Math.sin((k / 40) * Math.PI) * 4), c(40, 40, 44, 200));
}

function parcelas(f) {
  // a la derecha del puente: cerca de alambre y potrero hacia las parcelas
  fencePosts(f, 260, 320, ROAD_T - 2, 9);
  fencePosts(f, 260, 320, ROAD_B + 12, 9);
  for (let i = 0; i < 40; i++) { const x = 262 + Math.floor(rand(51, i, 1) * 58), y = 100 + Math.floor(rand(51, i, 2) * 24); f.px(x, y, GRASS_W); }
  tree(f, 300, 108, 14, 64);
  // rotulo de la parcela
  f.rect(300, 112, 2, 14, WOOD_D); f.rect(294, 110, 14, 6, WOOD); f.hline(295, 112, 12, WOOD_L);
}

function upstream(f) {
  // monte alrededor de la poza: higueron grande y matorrales
  tree(f, 272, 72, 20, 71);
  tree(f, 186, 66, 15, 72);
  for (const [x, y, w, h] of [[168, 84, 20, 12], [200, 58, 18, 10], [262, 56, 16, 10], [290, 82, 22, 12], [310, 62, 20, 12], [150, 60, 22, 12], [120, 70, 22, 12], [96, 58, 18, 10], [60, 70, 26, 14], [20, 62, 22, 12], [270, 104, 16, 10]]) bush(f, x, y, w, h, x * 3 + y);
  // senderito desde el camino hasta donde se quedan los guilas (no llega a la poza)
  for (let y = 106; y < ROAD_T; y++) for (let k = -2; k <= 2; k++) { const x = 168 + Math.round((y - 106) * 0.15) + k; if (rand(55, x, y) < 0.85) f.px(x, y, k === -2 || k === 2 ? DIRT_D : DIRT); }
  for (let y = 102; y < 114; y++) for (let x = 150; x < 186; x++) { const dx = (x - 168) / 18, dy = (y - 108) / 6; if (dx * dx + dy * dy <= 1 && rand(56, x, y) < 0.8) f.px(x, y, dx * dx + dy * dy > 0.7 ? DIRT_D : DIRT); }
}

function lower(f) {
  for (const [x, y, w, h] of [[20, 170, 24, 14], [70, 196, 26, 14], [130, 176, 22, 12], [170, 216, 22, 14], [280, 176, 24, 14], [306, 208, 22, 12], [40, 232, 26, 14], [290, 238, 24, 14]]) bush(f, x, y, w, h, x + y * 5);
  tree(f, 110, 222, 15, 81); tree(f, 160, 170, 12, 82); tree(f, 276, 200, 14, 83);
  // flores silvestres
  for (const [x, y] of [[50, 160], [90, 180], [150, 200], [270, 166], [300, 190], [60, 214]]) { f.px(x, y, c(250, 240, 200)); f.px(x + 3, y + 1, c(250, 200, 80)); }
}

function makeBg() {
  const f = new Frame(W, H);
  sky(f); ground(f); upstream(f); water(f); lower(f);
  village(f); parcelas(f);
  road(f); bridge(f); lampPost(f);
  return f;
}

function makeFg() {
  // primer plano: zacate alto y hojas abajo, ramas arriba a la izquierda (siluetas oscuras)
  const f = new Frame(W, H);
  const FG = c(26, 40, 28), FG_L = c(44, 62, 40);
  const blade = (x, y, hh, lean) => { for (let j = 0; j < hh; j++) { const xx = x + Math.round(lean * Math.pow(j / hh, 1.6) * 4); f.px(xx, y - j, j > hh - 3 ? FG_L : FG); f.px(xx + 1, y - j, FG); } };
  for (let x = 0; x < W; x += 3) {
    if (x > 190 && x < 256) continue; // el rio queda despejado
    blade(x, 240, 5 + Math.floor(rand(81, x, 0) * 10) + (rand(82, x, 0) > 0.9 ? 6 : 0), rand(83, x, 0) * 2 - 1);
  }
  const branch = (x0, y0, dir) => {
    let x = x0, y = y0;
    for (let i = 0; i < 56; i++) { x += dir; y += Math.sin(i * 0.15) * 0.4 + 0.2; f.rect(Math.round(x), Math.round(y), 2, 2, FG);
      if (i % 6 === 3) { f.ellipse(Math.round(x), Math.round(y) + 3, 3.5, 2, FG); f.ellipse(Math.round(x) + dir * 2, Math.round(y) + 6, 3, 1.8, FG_L); } }
  };
  branch(0, 2, 1); branch(0, 12, 1);
  f.ellipse(6, 6, 18, 10, FG);
  return f;
}

function makeNoche() {
  // capa de noche: se dibuja (como actor) encima del escenario; deja huecos donde hay luz
  const f = new Frame(W, H);
  const glow = (x, y, r, amt) => ({ x, y, r, amt });
  const lights = [
    glow(LAMP.x + 10, 124, 40, 1),   // el foco nuevo del puente: mucha luz
    glow(40, 116, 10, 0.7), glow(92, 116, 10, 0.7), // ventanas de la cantina
    glow(66, 128, 22, 0.55),        // luz que sale de la puerta de la cantina
    glow(125, 114, 8, 0.6), glow(138, 114, 8, 0.6),
  ];
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
    let a = y < 40 ? 205 : 168;
    let warm = 0;
    for (const l of lights) {
      const d = Math.hypot((x - l.x) / l.r, (y - l.y) / (l.r * 0.8));
      if (d < 1) { const k = (1 - d) * l.amt; a *= 1 - Math.min(1, k * 1.6); warm = Math.max(warm, k); }
    }
    const base = y < 40 ? mix(c(6, 8, 28), c(24, 30, 64), y / 40) : c(10, 16, 40);
    if (warm > 0.02) f.px(x, y, mix(withAlpha(base, Math.round(a)), c(255, 214, 130, Math.round(70 * warm)), Math.min(1, warm * 1.4)));
    else f.px(x, y, withAlpha(base, Math.round(a)));
  }
  // estrellas y luna
  for (let i = 0; i < 70; i++) {
    const x = Math.floor(rand(61, i, 1) * W), y = Math.floor(rand(61, i, 2) * 26), b = rand(61, i, 3);
    f.set(x, y, b > 0.8 ? c(255, 255, 230) : b > 0.4 ? c(190, 200, 230, 230) : c(120, 130, 170, 200));
  }
  f.ellipse(60, 12, 6, 6, c(236, 236, 212)); f.ellipse(62, 11, 5, 5, c(10, 14, 40, 230));
  // el foco encendido
  f.rect(LAMP.x + 4, LAMP.hy + 1, 3, 2, c(255, 252, 220));
  return f;
}

// corriente bajo el puente: rayas claras que bajan (def.agua en (RIO.x, RIO.y))
function rioFrame(i) {
  const f = new Frame(RIO.w, RIO.h);
  for (let k = 0; k < 26; k++) {
    const sx = Math.floor(rand(71, k, 1) * RIO.w), len = 2 + Math.floor(rand(71, k, 2) * 4);
    const sy = (Math.floor(rand(71, k, 3) * RIO.h) + i * 5) % RIO.h;
    for (let j = 0; j < len; j++) {
      const x = sx, y = sy + j, gx = RIO.x + x, gy = RIO.y + y;
      if (y >= RIO.h || !waterAt(gx, gy) || !waterAt(gx - 2, gy) || !waterAt(gx + 2, gy)) continue;
      f.px(x, y, j === 0 ? c(210, 236, 240, 220) : c(150, 196, 206, 180));
    }
  }
  return f;
}

function nieblaFrame(i) {
  const f = new Frame(96, 32);
  for (let k = 0; k < 7; k++) {
    const cx = 12 + k * 12 + Math.sin(i * 0.9 + k) * 4, cy = 18 + Math.sin(i * 0.7 + k * 1.7) * 3;
    const rx = 14 + rand(91, k, 0) * 8, ry = 4 + rand(92, k, 0) * 3;
    for (let r = 1; r >= 0.35; r -= 0.2) f.ellipse(cx, cy, rx * r, ry * r, c(220, 230, 236, 26));
  }
  for (let k = 0; k < 10; k++) f.px(Math.floor(rand(93, k, i) * 96), 10 + Math.floor(rand(94, k, i) * 16), c(240, 246, 250, 90));
  return f;
}

function luzFrame(i) {
  // destello del foco: halo y rayos que crecen (encandila al caballo)
  const f = new Frame(64, 48);
  const cx = 32, cy = 24, s = [0.45, 0.7, 0.9, 1][i];
  for (let r = 22 * s; r > 2; r -= 1.5) f.ellipse(cx, cy, r, r * 0.9, c(255, 236, 170, Math.round(14 + (22 * s - r) * 3)));
  const rays = 8;
  for (let k = 0; k < rays; k++) {
    const a = (k / rays) * Math.PI * 2 + i * 0.12, len = (k % 2 ? 14 : 26) * s;
    for (let t = 3; t < len; t++) f.px(cx + Math.cos(a) * t, cy + Math.sin(a) * t * 0.85, c(255, 250, 210, Math.round(230 * (1 - t / len))));
  }
  f.ellipse(cx, cy, 4 * s + 1, 4 * s + 1, c(255, 255, 240));
  return f;
}

function propsFrames() {
  const out = [];
  const fr = () => new Frame(32, 24);
  // splash 0-3: columna de agua que sube y cae
  for (let i = 0; i < 4; i++) {
    const f = fr(), h = [8, 16, 12, 5][i], wd = [6, 9, 12, 14][i];
    f.ellipse(16, 21, wd, 3, c(120, 172, 182, 200));
    for (let k = 0; k < 9; k++) {
      const x = 16 + (k - 4) * (wd / 5), top = 22 - h * (1 - Math.abs(k - 4) / 6);
      for (let y = Math.round(top); y < 22; y++) f.px(x, y, y < top + 2 ? c(240, 250, 255) : c(170, 214, 228, 220));
    }
    if (i >= 2) for (let k = 0; k < 6; k++) f.px(16 + Math.cos(k) * (wd + 2), 14 - (i - 2) * 3 + Math.sin(k * 2) * 3, c(230, 246, 252));
    out.push(f);
  }
  // ondas 4-6: anillos que se abren
  for (let i = 0; i < 3; i++) {
    const f = fr();
    for (const r of [4 + i * 4, 4 + ((i + 1) % 3) * 4 + 2]) for (let a = 0; a < 64; a++) {
      const x = 16 + Math.cos((a / 64) * Math.PI * 2) * r, y = 18 + Math.sin((a / 64) * Math.PI * 2) * r * 0.35;
      f.px(x, y, c(170, 210, 222, Math.round(220 - r * 9)));
    }
    out.push(f);
  }
  // sombrero 7-8: sombrero de paja flotando
  for (let i = 0; i < 2; i++) {
    const f = fr(), y = 18 + i;
    f.ellipse(16, y + 1, 9, 2.5, c(150, 196, 206, 160));
    f.ellipse(16, y, 7, 2, c(200, 170, 90)); f.ellipse(16, y - 1, 3.5, 2, c(226, 196, 110)); f.hline(13, y, 7, c(120, 60, 40));
    out.push(f);
  }
  // ruido 9-10: arcos de sonido con una herradura (se oyen los caballos)
  for (let i = 0; i < 2; i++) {
    const f = fr();
    const hx = 9, hy = 13;
    for (let a = 0; a < 20; a++) { const t = Math.PI * (0.15 + 1.7 * (a / 19)); f.px(hx + Math.cos(t + Math.PI / 2) * 4, hy + Math.sin(t + Math.PI / 2) * 4, c(220, 226, 236)); }
    f.px(hx - 3, hy + 3, c(140, 146, 160)); f.px(hx + 3, hy + 3, c(140, 146, 160));
    for (const [r, al] of [[5, 220], [8, 170], [11, 120]]) {
      const rr = r + i;
      for (let a = -10; a <= 10; a++) { const t = (a / 10) * 0.8; f.px(hx + 6 + Math.cos(t) * rr, hy + Math.sin(t) * rr, c(255, 236, 170, al)); }
    }
    out.push(f);
  }
  return out;
}

const bg = makeBg(), fg = makeFg(), noche = makeNoche();
writeSheet("cut_cc_bg", W, H, [bg], []);
writeSheet("cut_cc_fg", W, H, [fg], []);
writeSheet("cut_cc_noche", W, H, [noche], [{ name: "noche", from: 0, to: 0, ms: 100 }]);
writeSheet("cut_cc_rio", RIO.w, RIO.h, [0, 1, 2, 3].map(rioFrame), [{ name: "flow", from: 0, to: 3, ms: 150 }]);
writeSheet("cut_cc_niebla", 96, 32, [0, 1, 2, 3].map(nieblaFrame), [{ name: "drift", from: 0, to: 3, ms: 600, direction: "pingpong" }]);
writeSheet("cut_cc_luz", 64, 48, [0, 1, 2, 3].map(luzFrame), [{ name: "flash", from: 0, to: 3, ms: 90, direction: "pingpong" }]);
writeSheet("cut_cc_props", 32, 24, propsFrames(), [
  { name: "splash", from: 0, to: 3, ms: 130, direction: "oneshot" },
  { name: "ondas", from: 4, to: 6, ms: 320 },
  { name: "sombrero", from: 7, to: 8, ms: 450, direction: "pingpong" },
  { name: "ruido", from: 9, to: 10, ms: 220, direction: "pingpong" },
]);

if (process.env.PREVIEW_DIR) { // composiciones x4: tarde y noche
  mkdirSync(process.env.PREVIEW_DIR, { recursive: true });
  for (const [name, night] of [["cut_cc_comp_tarde", false], ["cut_cc_comp_noche", true]]) {
    const comp = new Frame(W, H); comp.blit(bg, 0, 0); comp.blit(rioFrame(0), RIO.x, RIO.y);
    if (night) comp.blit(noche, 0, 0);
    comp.blit(fg, 0, 0);
    const p = comp.scaled(4);
    writeFileSync(join(process.env.PREVIEW_DIR, `${name}.png`), encodePng(p.w, p.h, p.data));
  }
}

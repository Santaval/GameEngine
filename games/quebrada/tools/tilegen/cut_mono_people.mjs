// Personajes de la cinematica "El simio de los Caliles" (de noche): cut_papa (16x26x22) y cut_simio (32x36x20).
//   node tools/tilegen/cut_mono_people.mjs   (CHECK=1 compara contra disco; PREVIEW_DIR=d escribe previews x4)
// Todo se dibuja mirando a la derecha; los frames a la izquierda se hornean con mirror(). Luz nocturna: sombras azul frio,
// un toque calido de farola en el borde frontal. Ver docs/cutscenes.md.
import { Frame, rgb, shade } from "./draw.mjs";
import { writeSheet, outline, mirror } from "./cut_shared.mjs";
import { encodePng } from "./png.mjs";
import { writeFileSync, mkdirSync } from "node:fs";
import { join } from "node:path";

const OUT = rgb("#0d0b18");
const R = (f) => outline(f, OUT);
const L = (f) => outline(mirror(f), OUT);

// ================================================================= PAPA
const K = {
  skin: rgb("#9a8286"), skinSh: rgb("#6f5c6c"), warm: rgb("#d9a46c"),
  jacket: rgb("#34446a"), jacketSh: rgb("#232e4e"), jacketLt: rgb("#4a5e8c"),
  jeans: rgb("#2a3a66"), jeansSh: rgb("#1c2748"),
  boots: rgb("#221c28"), bootLt: rgb("#3c3548"),
  cap: rgb("#3d4258"), capSh: rgb("#2b2f42"), capLt: rgb("#59607e"),
  hair: rgb("#1b1520"), eye: rgb("#0d0b18"), white: rgb("#e8eef8"), mouth: rgb("#4a2c3c"),
};

function limb(f, x0, y0, x1, y1, c, th = 1) {
  const n = Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0), 1);
  for (let i = 0; i <= n; i++) {
    const x = Math.round(x0 + ((x1 - x0) * i) / n), y = Math.round(y0 + ((y1 - y0) * i) / n);
    for (let k = 0; k < th; k++) f.px(x + k, y, c);
  }
}

const WALK = [
  { legs: [[-3, 0], [3, 0]], arms: [[3, 6], [-3, 6]], bob: 0 },
  { legs: [[-1, 1], [0, 0]], arms: [[1, 7], [-1, 7]], bob: -1 },
  { legs: [[3, 0], [-3, 0]], arms: [[-3, 6], [3, 6]], bob: 0 },
  { legs: [[0, 0], [-1, 1]], arms: [[-1, 7], [1, 7]], bob: -1 },
];

/** Papa de perfil mirando a la derecha. o: {legs,arms,bob,lean,capDy,wide,turn(0|1|2)} */
function side(o = {}) {
  const f = new Frame(16, 26), ground = 24, hip = 17 + (o.bob || 0), ty = hip - 8;
  const lean = o.lean || 0, legs = o.legs || [[-1, 0], [1, 0]], arms = o.arms || [[0, 7], [1, 7]];
  const bx = 6 + lean, sx = 8 + lean;
  legs.forEach(([dx, lift], i) => {
    const fx = 7 + i * 2 + dx, fy = ground - 2 - lift, c = i === 0 ? K.jeansSh : K.jeans;
    limb(f, 7 + i * 2 + lean, hip, fx, Math.min(fy, ground - 2), c, 2);
    f.rect(fx - 1, fy + 1, 4, 2, K.boots); f.px(fx + 2, fy + 1, K.bootLt);
  });
  limb(f, sx - 1, ty + 1, sx - 1 + arms[0][0], ty + 1 + arms[0][1], K.jacketSh, 2);
  f.px(sx - 1 + arms[0][0], ty + 1 + arms[0][1], K.skinSh);
  f.rect(bx, ty, 5, 8, K.jacket);
  f.vline(bx, ty, 8, K.jacketSh); f.hline(bx, ty + 7, 5, K.jacketSh);
  f.vline(bx + 4, ty + 1, 6, K.jacketLt); f.px(bx + 4, ty + 2, K.warm); f.px(bx + 4, ty + 3, K.warm);
  f.hline(bx, hip - 1, 5, K.jacketSh);
  // cabeza
  const hy = ty - 6, hx = 6 + lean + (o.headDx || 0), turn = o.turn || 0;
  f.rect(hx + 1, hy + 5, 3, 2, K.skinSh);
  f.rect(hx, hy + 1, 5, 5, K.skin);
  const cdy = o.capDy || 0;
  if (turn === 0) {
    f.rect(hx, hy + 1, 1, 3, K.hair);
    f.px(hx + 3, hy + 3, K.eye);
    if (o.wide) { f.px(hx + 3, hy + 2, K.white); f.px(hx + 3, hy + 3, K.white); f.px(hx + 4, hy + 3, K.eye); f.px(hx + 4, hy + 2, K.white); f.px(hx + 3, hy + 3, K.eye); f.rect(hx + 3, hy + 5, 1, 1, K.mouth); f.px(hx + 4, hy + 5, K.mouth); }
    else f.px(hx + 4, hy + 4, K.skinSh);
    f.px(hx + 4, hy + 3, o.wide ? K.eye : K.warm);
    f.rect(hx - 1, hy - 1 + cdy, 6, 3, K.cap); f.hline(hx - 1, hy + 1 + cdy, 6, K.capSh);
    f.hline(hx + 5, hy + 1 + cdy, 2, K.cap); f.px(hx + 6, hy + 1 + cdy, K.capSh);
    f.hline(hx + 1, hy - 1 + cdy, 3, K.capLt);
    if (cdy) f.hline(hx, hy + 2, 5, K.hair);
  } else { // cabeza girada hacia atras (mira a la izquierda)
    f.rect(hx + 3, hy + 1, 2, 4, K.hair);
    f.px(hx + 1, hy + 3, K.eye); f.px(hx - (turn === 2 ? 1 : 0), hy + 4, K.skinSh);
    if (turn === 2) { f.px(hx - 1, hy + 3, K.skin); f.px(hx, hy + 3, K.skin); f.px(hx + 1, hy + 3, K.eye); f.px(hx, hy + 2, K.warm); }
    f.px(hx + 1, hy + 2, K.skinSh);
    f.rect(hx, hy - 1, 6, 3, K.cap); f.hline(hx, hy + 1, 6, K.capSh);
    f.hline(hx - (turn === 2 ? 2 : 1), hy + 1, 2, K.cap); f.hline(hx + 1, hy - 1, 3, K.capLt);
  }
  limb(f, sx + 1, ty + 1, sx + 1 + arms[1][0], ty + 1 + arms[1][1], K.jacket, 2);
  f.px(sx + 1 + arms[1][0], ty + 1 + arms[1][1], K.skin);
  return f;
}

/** Vista frontal (dir "down") o de espaldas ("up"). step 0..3 */
function fb(dir, step) {
  const f = new Frame(16, 26), ground = 24, bob = step % 2 ? -1 : 0, hip = 17 + bob, ty = hip - 8;
  const lift = [[0, 0], [1, 0], [0, 0], [0, 1]][step], sw = [0, 1, 0, -1][step];
  [[5, lift[0]], [8, lift[1]]].forEach(([x, l], i) => {
    f.rect(x, hip, 3, ground - 2 - hip - l + 1, i ? K.jeans : K.jeansSh);
    f.rect(x, ground - 1 - l, 3, 2, K.boots); f.px(x + 1, ground - 1 - l, K.bootLt);
  });
  f.vline(7, hip + 2, 5, K.jeansSh);
  f.rect(4, ty + 1 + sw, 2, 7, K.jacketSh); f.px(4, ty + 8 + sw, K.skinSh); f.px(5, ty + 8 + sw, K.skinSh);
  f.rect(10, ty + 1 - sw, 2, 7, K.jacket); f.px(10, ty + 8 - sw, K.skin); f.px(11, ty + 8 - sw, K.skin);
  f.rect(5, ty, 6, 8, K.jacket); f.vline(5, ty, 8, K.jacketSh); f.hline(5, hip - 1, 6, K.jacketSh);
  f.vline(10, ty, 7, K.jacketLt); f.px(10, ty + 2, K.warm);
  if (dir === "down") f.vline(8, ty + 1, 6, K.jacketSh);
  const hy = ty - 6;
  f.rect(6, hy + 5, 4, 2, K.skinSh);
  f.rect(5, hy + 1, 6, 5, dir === "down" ? K.skin : K.hair);
  f.px(4, hy + 3, K.skinSh); f.px(11, hy + 3, K.skin);
  if (dir === "down") {
    f.px(6, hy + 3, K.eye); f.px(9, hy + 3, K.eye); f.hline(7, hy + 5, 2, K.skinSh); f.px(8, hy + 4, K.skinSh);
    f.rect(4, hy - 1, 8, 3, K.cap); f.hline(4, hy + 1, 8, K.capSh); f.hline(6, hy + 2, 4, K.capSh);
    f.hline(5, hy - 1, 4, K.capLt); f.px(10, hy + 2, K.warm);
  } else {
    f.rect(4, hy - 1, 8, 4, K.cap); f.hline(4, hy + 2, 8, K.capSh); f.hline(5, hy - 1, 4, K.capLt); f.px(8, hy, K.capSh);
    f.px(10, hy + 3, K.warm);
  }
  return f;
}

const papa = [R(side()), L(side())];
for (const w of WALK) papa.push(R(side(w)));
for (const w of WALK) papa.push(L(side(w)));
for (let i = 0; i < 4; i++) papa.push(R(fb("down", i)));
for (let i = 0; i < 4; i++) papa.push(R(fb("up", i)));
// scared: tieso, brazos pegados, ojos grandes, gorra levantada
papa.push(R(side({ legs: [[0, 0], [0, 0]], arms: [[0, 7], [0, 7]], wide: true, capDy: -1, lean: 0 })));
papa.push(R(side({ legs: [[0, 0], [0, 0]], arms: [[0, 7], [0, 7]], wide: true, capDy: -1, lean: -1, bob: 0, headDx: 0 })));
// look_back: de frente a la derecha, cabeza mirando sobre el hombro
papa.push(R(side({ turn: 1, arms: [[0, 7], [1, 7]] })));
papa.push(R(side({ turn: 2, arms: [[0, 7], [1, 7]], headDx: -1 })));
writeSheet("cut_papa", 16, 26, papa, [
  { name: "idle_r", from: 0, to: 0, ms: 100 },
  { name: "idle_l", from: 1, to: 1, ms: 100 },
  { name: "walk_r", from: 2, to: 5, ms: 140 },
  { name: "walk_l", from: 6, to: 9, ms: 140 },
  { name: "walk_down", from: 10, to: 13, ms: 140 },
  { name: "walk_up", from: 14, to: 17, ms: 140 },
  { name: "scared", from: 18, to: 19, ms: 250, direction: "pingpong" },
  { name: "look_back", from: 20, to: 21, ms: 400, direction: "pingpong" },
]);

// ================================================================= SIMIO
const A = {
  fur: rgb("#2b2229"), arm: rgb("#3a3045"), armSh: rgb("#2a2133"), furSh: rgb("#1a141c"), furLt: rgb("#43394a"), rim: rgb("#5b6c9e"), warm: rgb("#7a5a46"),
  face: rgb("#8a7366"), faceSh: rgb("#4d3f42"), eye: rgb("#f4e68a"), eyeHalo: rgb("#8c8248"), mouth: rgb("#150f16"),
};
function disc(f, cx, cy, r, c) {
  for (let y = Math.floor(cy - r); y <= Math.ceil(cy + r); y++) for (let x = Math.floor(cx - r); x <= Math.ceil(cx + r); x++)
    if ((x - cx) ** 2 + (y - cy) ** 2 <= r * r + 0.3) f.px(x, y, c);
}
function stroke(f, x0, y0, x1, y1, r0, r1, c) {
  const n = Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0), 1) * 2;
  for (let i = 0; i <= n; i++) { const t = i / n; disc(f, x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, r0 + (r1 - r0) * t, c); }
}
/** Sombreado: borde superior = luz fria de luna, inferior = sombra. */
function lit(f) {
  const o = new Frame(f.w, f.h); o.blit(f, 0, 0);
  for (let y = 0; y < f.h; y++) for (let x = 0; x < f.w; x++) {
    const c = f.get(x, y); if (!c[3]) continue;
    if (c[0] !== A.fur[0] || c[1] !== A.fur[1] || c[2] !== A.fur[2]) continue;
    const up = f.get(x, y - 1)[3], dn = f.get(x, y + 1)[3], rt = f.get(x + 1, y)[3];
    if (!up) o.set(x, y, (x + y) % 3 ? A.rim : A.furLt);
    else if (!rt && (x + y) % 2 === 0) o.set(x, y, A.warm);
    else if (!dn) o.set(x, y, A.furSh);
    else if ((x * 3 + y * 7) % 23 === 0) o.set(x, y, A.furSh); // mechones
    else if ((x * 5 + y) % 29 === 0) o.set(x, y, A.furLt);
  }
  return o;
}
/**
 * Esqueleto mirando a la derecha. p: {hip:[x,y], sh:[x,y], head:[x,y], hands:[[x,y],[x,y]] (trasera, delantera), feet:[[x,y],[x,y]], hr}
 * El baseline (pies) esta en y=34 para que quepa el contorno en la fila 35.
 */
function ape(p) {
  const f = new Frame(32, 36), [hx, hy] = p.hip, [sx, sy] = p.sh, [cx, cy] = p.head;
  const [back, front] = [0, 1];
  stroke(f, sx - 1, sy + 1, p.hands[back][0] - 1, p.hands[back][1], 2, 1.5, A.armSh); // brazo trasero
  disc(f, p.hands[back][0] - 1, p.hands[back][1], 1.8, A.armSh);
  stroke(f, hx - 1, hy, p.feet[back][0] - 1, p.feet[back][1] - 1, 2.4, 1.6, A.furSh); // pierna trasera
  f.rect(p.feet[back][0] - 3, p.feet[back][1] - 1, 5, 2, A.furSh);
  stroke(f, hx, hy, sx, sy, p.hr || 3.4, 4.6, A.fur); // torso: cintura -> pecho
  stroke(f, hx + 1, hy, p.feet[front][0], p.feet[front][1] - 1, 3.3, 2.7, OUT);
  stroke(f, hx + 1, hy, p.feet[front][0], p.feet[front][1] - 1, 2.4, 1.6, A.fur);
  f.rect(p.feet[front][0] - 2, p.feet[front][1] - 1, 5, 2, A.fur);
  // cabeza: craneo + hocico claro
  disc(f, cx, cy, 3.6, A.fur);
  disc(f, cx + 2.2, cy + 1, 2.5, A.face); f.px(cx + 4, cy + 3, A.face);
  f.rect(cx + 1, cy - 1, 4, 1, A.fur); f.px(cx + 2, cy - 2, A.fur); f.px(cx + 3, cy - 2, A.fur); // ceja pesada
  f.rect(cx + 2, cy, 3, 2, A.eye); f.px(cx + 1, cy, A.eyeHalo); f.px(cx + 1, cy + 1, A.eyeHalo); f.px(cx + 3, cy + 1, A.face);
  f.hline(cx + 2, cy + 3, 3, A.mouth); f.px(cx + 5, cy + 1, A.faceSh);
  stroke(f, sx + 1, sy + 1, p.hands[front][0], p.hands[front][1], 3.1, 2.7, OUT); // borde oscuro para separar del torso
  stroke(f, sx + 1, sy + 1, p.hands[front][0], p.hands[front][1], 2.1, 1.7, A.arm); // brazo delantero
  disc(f, p.hands[front][0], p.hands[front][1], 2.1, A.arm);
  disc(f, p.hands[front][0], p.hands[front][1] + 1, 1.2, A.armSh);
  return f;
}
// En lit(): se pinta el pelaje base y luego se reparten luz/sombras. El glow de los ojos se repone despues.
const SA = (p) => { const f = lit(ape(p)); return f; };
const upr = (d = {}) => ({ hip: [12, 22], sh: [14, 10], head: [19, 6], hands: [[11, 30], [19, 30]], feet: [[10, 34], [14, 34]], ...d });
// caminar erguido: [dx pie trasero, lift], [dx pie delantero, lift], brazos opuestos
const UW = [
  { f: [[-3, 0], [3, 0]], h: [[5, 29], [-4, 30]], bob: 0 },
  { f: [[-1, 1], [0, 0]], h: [[3, 30], [-3, 30]], bob: -1 },
  { f: [[3, 0], [-3, 0]], h: [[-5, 30], [5, 29]], bob: 0 },
  { f: [[0, 0], [-1, 1]], h: [[-3, 30], [3, 30]], bob: -1 },
];
function walkUp(w) {
  const b = w.bob;
  return SA(upr({
    hip: [12, 22 + b], sh: [14, 10 + b], head: [19, 6 + b],
    hands: [[12 + w.h[0][0], w.h[0][1] + b], [18 + w.h[1][0], w.h[1][1] + b]],
    feet: [[10 + w.f[0][0], 34 - w.f[0][1]], [14 + w.f[1][0], 34 - w.f[1][1]]],
  }));
}
const quad = (d = {}) => ({ hip: [8, 24], sh: [18, 17], head: [25, 20], hr: 4.2, hands: [[18, 34], [22, 34]], feet: [[6, 34], [10, 34]], ...d });
const QW = [
  { h: [[-3, 0], [3, 0]], f: [[3, 0], [-3, 0]], bob: 0 },
  { h: [[-1, 0], [1, 1]], f: [[1, 1], [-1, 0]], bob: -1 },
  { h: [[3, 0], [-3, 0]], f: [[-3, 0], [3, 0]], bob: 0 },
  { h: [[1, 1], [-1, 0]], f: [[-1, 0], [1, 1]], bob: -1 },
];
function walkQuad(w) {
  const b = w.bob;
  return SA(quad({
    hip: [8, 24 + b], sh: [18, 17 + b], head: [25, 20 + b],
    hands: [[18 + w.h[0][0], 34 - w.h[0][1]], [22 + w.h[1][0], 34 - w.h[1][1]]],
    feet: [[6 + w.f[0][0], 34 - w.f[0][1]], [10 + w.f[1][0], 34 - w.f[1][1]]],
  }));
}
const simio = [];
for (const w of UW) simio.push(L(walkUp(w)));
for (const w of UW) simio.push(R(walkUp(w)));
for (const w of QW) simio.push(L(walkQuad(w)));
for (const w of QW) simio.push(R(walkQuad(w)));
const stand = SA(upr({ hands: [[11, 31], [19, 31]] }));
simio.push(L(stand), R(stand));
simio.push(L(SA(quad({ hip: [9, 25], sh: [15, 14], head: [21, 12], hr: 4.4, hands: [[17, 33], [21, 34]], feet: [[7, 34], [11, 34]] }))));
simio.push(L(SA(upr({ hip: [11, 23], sh: [14, 11], head: [19, 7], hands: [[12, 30], [18, 31]], feet: [[8, 34], [13, 34]] }))));
writeSheet("cut_simio", 32, 36, simio, [
  { name: "walk_up_l", from: 0, to: 3, ms: 170 },
  { name: "walk_up_r", from: 4, to: 7, ms: 170 },
  { name: "walk_quad_l", from: 8, to: 11, ms: 150 },
  { name: "walk_quad_r", from: 12, to: 15, ms: 150 },
  { name: "stand_up_l", from: 16, to: 16, ms: 100 },
  { name: "stand_up_r", from: 17, to: 17, ms: 100 },
  { name: "rise_l", from: 18, to: 19, ms: 300, direction: "oneshot" },
]);

// ---- previews x4 sobre camino azul nocturno (solo con PREVIEW_DIR)
if (process.env.PREVIEW_DIR) {
  mkdirSync(process.env.PREVIEW_DIR, { recursive: true });
  const night = rgb("#1f2a4a");
  for (const [name, fw, fh, fr] of [["cut_papa", 16, 26, papa], ["cut_simio", 32, 36, simio]]) {
    const per = name === "cut_papa" ? 11 : 10, rows = Math.ceil(fr.length / per);
    const s = new Frame(per * (fw + 2), rows * (fh + 2)); s.rect(0, 0, s.w, s.h, night);
    fr.forEach((f, i) => s.blit(f, (i % per) * (fw + 2) + 1, Math.floor(i / per) * (fh + 2) + 1));
    const p = s.scaled(4);
    writeFileSync(join(process.env.PREVIEW_DIR, `${name}_night.png`), encodePng(p.w, p.h, p.data));
  }
}

// Personajes de la cinematica "La carrera de caballos": jinetes a caballo, gente de la cantina, guilas y la figura de la poza.
// Hojas: cut_cc_jinete (48x40 x48), cut_cc_gente (16x26 x13), cut_cc_guilas (12x18 x27), cut_cc_figura (20x32 x11).
//   node tools/tilegen/cut_caballos_people.mjs   (CHECK=1 compara contra disco; PREVIEW_DIR=d escribe previews x4)
// Todo se dibuja mirando a la derecha; los frames a la izquierda se hornean con mirror(). Ver docs/cutscenes.md (seccion 7).
// Tono: leyenda inquietante pero para todo publico (la caida es un giro sin sangre; la figura es una silueta palida sin cara).
import { Frame, rgb, mix, withAlpha } from "./draw.mjs";
import { PALETTE as P, writeSheet, outline, mirror } from "./cut_shared.mjs";

const c = (r, g, b, a = 255) => [r, g, b, a];

// Linea gruesa (2px) para patas, cuello y brazos
function thick(f, x0, y0, x1, y1, col, w = 2) {
  const n = Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0), 1);
  for (let i = 0; i <= n; i++) {
    const x = Math.round(x0 + ((x1 - x0) * i) / n), y = Math.round(y0 + ((y1 - y0) * i) / n);
    for (let k = 0; k < w; k++) f.px(x + k, y, col);
  }
}

/** Rota un frame `deg` grados (horario, y hacia abajo) alrededor de (px,py); vecino mas cercano. */
function rotate(src, deg, px, py) {
  const o = new Frame(src.w, src.h), a = (deg * Math.PI) / 180, ca = Math.cos(a), sa = Math.sin(a);
  for (let y = 0; y < o.h; y++) for (let x = 0; x < o.w; x++) {
    const dx = x + 0.5 - px, dy = y + 0.5 - py;
    const sx = Math.floor(px + dx * ca + dy * sa), sy = Math.floor(py - dx * sa + dy * ca);
    const col = src.get(sx, sy);
    if (col[3]) o.set(x, y, col);
  }
  return o;
}

/** Version fantasma: tonos palidos azulados, semitransparente. */
function ghostly(src) {
  const o = new Frame(src.w, src.h);
  for (let y = 0; y < src.h; y++) for (let x = 0; x < src.w; x++) {
    const col = src.get(x, y);
    if (!col[3]) continue;
    const l = (col[0] + col[1] + col[2]) / 765;
    o.set(x, y, withAlpha(mix(c(120, 160, 210), c(236, 246, 255), Math.min(1, l * 1.6)), 200));
  }
  return o;
}

// ================================================================= CABALLO + JINETE (48x40, suelo y=38)
const RIDERS = {
  freddy: {
    horse: rgb("#c47846"), horseSh: rgb("#96562f"), horseLt: rgb("#de9860"), mane: rgb("#5a321e"), blaze: true,
    shirt: rgb("#466eb4"), shirtSh: rgb("#34548c"), pants: rgb("#3c4670"), hat: rgb("#e2c46e"), hatSh: rgb("#b89848"), band: rgb("#7a3c28"),
  },
  amigo: {
    horse: rgb("#6e4028"), horseSh: rgb("#4e2c1c"), horseLt: rgb("#8c5636"), mane: rgb("#1e1818"), blaze: false,
    shirt: rgb("#ece8dc"), shirtSh: rgb("#c4c0b2"), pants: rgb("#4a4f66"), hat: rgb("#5a3c28"), hatSh: rgb("#3e2a1c"), band: rgb("#2a1c14"),
  },
  amigo2: {
    horse: rgb("#c8c8c2"), horseSh: rgb("#9a9a96"), horseLt: rgb("#e4e4de"), mane: rgb("#6a6a6a"), blaze: false,
    shirt: rgb("#be3c32"), shirtSh: rgb("#902c26"), pants: rgb("#5a4a3a"), hat: rgb("#8a6a43"), hatSh: rgb("#6a4f30"), band: rgb("#3a2a20"),
  },
};
const HOOF = rgb("#2b2433"), BOOT = P.boots, SADDLE = rgb("#6b4228"), SADDLE_LT = rgb("#8e5c38");

// Patas: [rodilla x,y, casco x,y] de delantera lejana, delantera cercana, trasera lejana, trasera cercana
const GALLOP = [
  { bob: 0, legs: [[33, 32, 37, 35], [32, 32, 35, 37], [12, 32, 7, 35], [13, 33, 9, 37]], tail: [[10, 23], [6, 23], [3, 24]] },
  { bob: -1, legs: [[33, 31, 31, 34], [32, 32, 30, 35], [16, 33, 17, 38], [15, 33, 14, 38]], tail: [[10, 23], [6, 24], [3, 26]] },
  { bob: 0, legs: [[30, 33, 30, 38], [31, 33, 33, 38], [13, 32, 10, 36], [14, 33, 12, 37]], tail: [[10, 23], [6, 22], [3, 23]] },
  { bob: -2, legs: [[30, 32, 27, 35], [31, 32, 28, 34], [17, 32, 20, 35], [16, 33, 19, 36]], tail: [[10, 23], [6, 23], [2, 25]] },
];
const STAND = { bob: 0, legs: [[30, 33, 30, 38], [32, 33, 32, 38], [15, 33, 15, 38], [17, 33, 17, 38]], tail: [[10, 24], [8, 29], [8, 33]] };
const REAR = { bob: 0, legs: [[33, 30, 32, 33], [34, 31, 33, 34], [15, 33, 15, 38], [17, 33, 17, 38]], tail: [[10, 24], [7, 29], [6, 33]], headUp: true, scared: true };

function horseRider(k, pose) {
  const R = RIDERS[k], f = new Frame(48, 40), b = pose.bob || 0;
  const sh = 28 + b, hp = 28 + b; // hombro y cadera
  // patas lejanas (mas oscuras)
  const leg = (l, col, top) => { thick(f, top[0], top[1], l[0], l[1], col); thick(f, l[0], l[1], l[2], l[3] - 1, col); f.rect(l[2], l[3] - 1, 2, 1, HOOF); };
  leg(pose.legs[0], R.horseSh, [30, sh]); leg(pose.legs[2], R.horseSh, [15, hp]);
  // cola
  let px = 11, py = 23 + b;
  for (const [tx, ty] of pose.tail) { thick(f, px, py, tx, ty + b, R.mane); px = tx; py = ty + b; }
  // cuerpo
  f.ellipse(22, 25 + b, 11.5, 5.5, R.horse);
  f.ellipse(21, 23 + b, 9, 2.5, R.horseLt);
  f.ellipse(22, 28 + b, 9, 2, R.horseSh);
  f.ellipse(31, 25 + b, 4, 4.5, R.horse); // pecho
  // cuello y cabeza
  const hy = pose.headUp ? -3 : 0;
  thick(f, 29, 22 + b, 34, 14 + b + hy, R.horse, 4);
  f.ellipse(38, 13.5 + b + hy, 4, 2.6, R.horse);
  f.ellipse(41.5, 15.5 + b + hy, 2.6, 2.1, R.horse);
  f.px(43, 15 + b + hy, R.horseSh); f.px(42, 17 + b + hy, R.horseSh);
  f.px(35, 10 + b + hy, R.horse); f.px(35, 9 + b + hy, R.horseSh); f.px(36, 10 + b + hy, R.horseSh); // oreja
  if (R.blaze) { f.px(39, 12 + b + hy, P.shirtWhite); f.px(40, 13 + b + hy, P.shirtWhite); f.px(41, 14 + b + hy, P.shirtWhite); }
  f.px(37, 13 + b + hy, pose.scared ? P.shirtWhite : HOOF); if (pose.scared) f.px(38, 13 + b + hy, HOOF);
  // crin
  for (let i = 0; i < 7; i++) { const x = 29 + i * 0.85, y = 20 + b - i * 1.4 + (hy * i) / 7; f.px(x, y, R.mane); f.px(x - 1, y + 1, R.mane); }
  // patas cercanas
  leg(pose.legs[1], R.horse, [31, sh + 1]); leg(pose.legs[3], R.horse, [17, hp + 1]);
  // montura
  f.rect(17, 19 + b, 9, 3, SADDLE); f.hline(17, 19 + b, 9, SADDLE_LT);
  // jinete: inclinado hacia adelante al galope
  const lean = pose.legs === STAND.legs ? 0 : 1, rb = b + (pose.headUp ? -1 : 0);
  thick(f, 21, 20 + rb, 25, 24 + rb, R.pants); thick(f, 25, 24 + rb, 24, 28 + rb, R.pants); f.rect(23, 28 + rb, 3, 2, BOOT); // pierna
  f.rect(19 + lean, 12 + rb, 5, 8, R.shirt); f.vline(19 + lean, 12 + rb, 8, R.shirtSh); f.hline(19 + lean, 19 + rb, 5, R.shirtSh);
  f.rect(20 + lean * 2, 6 + rb, 5, 6, P.skin); f.px(25 + lean * 2, 8 + rb, P.skin); f.vline(20 + lean * 2, 7 + rb, 4, P.hair);
  f.px(23 + lean * 2, 8 + rb, HOOF); f.px(21 + lean * 2, 11 + rb, P.skinShade);
  // sombrero (Freddy lo pierde al caer: los props tienen el sombrero flotando)
  f.rect(20 + lean * 2, 3 + rb, 5, 3, R.hat); f.hline(18 + lean * 2, 6 + rb, 9, R.hat); f.hline(20 + lean * 2, 5 + rb, 5, R.band); f.px(19 + lean * 2, 6 + rb, R.hatSh);
  // brazo a las riendas
  const hx = pose.headUp ? 26 : 29, hyy = pose.headUp ? 13 : 17;
  thick(f, 22 + lean, 13 + rb, hx, hyy + rb, R.shirt); f.px(hx + 1, hyy + rb, P.skin);
  f.line(hx + 1, hyy + rb, 41, 16 + b + hy, c(60, 40, 30));
  return f;
}

const jin = [], tags = [];
const push = (name, frames, ms, direction) => { tags.push({ name, from: jin.length, to: jin.length + frames.length - 1, ms, direction }); jin.push(...frames); };
for (const k of ["freddy", "amigo", "amigo2"]) {
  const g = GALLOP.map((p) => horseRider(k, p));
  push(`${k}_r`, g.map((f) => outline(f)), 90);
  push(`${k}_l`, g.map((f) => outline(mirror(f))), 90);
  push(`${k}_stand_r`, [outline(horseRider(k, STAND))], 100);
  push(`${k}_stand_l`, [outline(mirror(horseRider(k, STAND)))], 100);
}
// Freddy encandilado: el caballo se para de manos (gira sobre las patas traseras)
const rearBase = horseRider("freddy", REAR);
push("freddy_rear", [outline(rotate(rearBase, -18, 16, 38)), outline(rotate(rearBase, -30, 16, 38))], 170, "pingpong");
// La caida del puente: el caballo da la vuelta hacia adelante (sin sangre, solo el giro)
const fallBase = horseRider("freddy", GALLOP[0]);
push("freddy_fall", [40, 85, 130, 175].map((d) => outline(rotate(fallBase, d, 24, 24))), 170, "oneshot");
// Los caballos que se oyen de noche: Freddy fantasma, palido y semitransparente
push("ghost_r", GALLOP.map((p) => ghostly(outline(horseRider("freddy", p)))), 100);
push("ghost_l", GALLOP.map((p) => ghostly(outline(mirror(horseRider("freddy", p))))), 100);
writeSheet("cut_cc_jinete", 48, 40, jin, tags);

// ================================================================= GENTE DE LA CANTINA (16x26, suelo y=24)
const BOTTLE = c(214, 230, 222), BOTTLE_SH = c(160, 186, 176), LABEL = c(200, 60, 50);
const WALK = [[-3, 3], [-1, 1], [3, -3], [1, -1]];
function person(k, o = {}) {
  const R = RIDERS[k], f = new Frame(16, 26), b = o.bob || 0;
  const [l0, l1] = o.legs || [0, 0];
  thick(f, 7, 17 + b, 7 + l0, 22, R.pants, 2); f.rect(6 + l0, 22, 3, 2, BOOT);
  thick(f, 8, 17 + b, 8 + l1, 22, R.pants, 2); f.rect(7 + l1, 22, 4, 2, BOOT);
  f.rect(6, 10 + b, 5, 8, R.shirt); f.vline(6, 10 + b, 8, R.shirtSh); f.hline(6, 17 + b, 5, P.boots);
  f.rect(7, 4 + b, 5, 6, P.skin); f.px(12, 6 + b, P.skin); f.vline(7, 5 + b, 4, P.hair); f.px(10, 6 + b, HOOF);
  if (o.laugh) { f.hline(9, 8 + b, 3, c(120, 40, 40)); } else f.px(10, 8 + b, P.skinShade);
  f.rect(7, 1 + b, 5, 3, R.hat); f.hline(5, 4 + b, 9, R.hat); f.hline(7, 3 + b, 5, R.band); f.px(5, 4 + b, R.hatSh);
  if (o.drink) {
    // trago de guaro: brazo arriba con la botella en la boca
    const up = o.drink === 2;
    thick(f, 9, 11 + b, 11, (up ? 8 : 9) + b, R.shirt); f.px(12, (up ? 8 : 9) + b, P.skin);
    f.rect(12, (up ? 5 : 7) + b, 2, 4, BOTTLE); f.px(13, (up ? 4 : 6) + b, BOTTLE_SH); f.px(12, (up ? 7 : 9) + b, LABEL);
  } else {
    thick(f, 8 + (o.arm || 0), 11 + b, 8 + (o.arm || 0) * 2, 16 + b, R.shirt); f.px(8 + (o.arm || 0) * 2, 17 + b, P.skin);
  }
  return f;
}
const gen = [], gtags = [];
const gpush = (name, frames, ms, direction) => { gtags.push({ name, from: gen.length, to: gen.length + frames.length - 1, ms, direction }); gen.push(...frames); };
gpush("freddy_idle_r", [outline(person("freddy"))], 100);
gpush("freddy_drink_r", [outline(person("freddy", { drink: 1 })), outline(person("freddy", { drink: 2 }))], 500, "pingpong");
gpush("freddy_walk_r", WALK.map((l, i) => outline(person("freddy", { legs: l, bob: i % 2 ? -1 : 0, arm: l[0] > 0 ? 1 : -1 }))), 140);
gpush("amigo_idle_l", [outline(mirror(person("amigo")))], 100);
gpush("amigo_drink_l", [outline(mirror(person("amigo", { drink: 1, laugh: true }))), outline(mirror(person("amigo", { drink: 2 })))], 560, "pingpong");
gpush("amigo2_idle_l", [outline(mirror(person("amigo2")))], 100);
gpush("amigo2_drink_l", [outline(mirror(person("amigo2", { drink: 1 }))), outline(mirror(person("amigo2", { drink: 2, laugh: true })))], 620, "pingpong");
writeSheet("cut_cc_gente", 16, 26, gen, gtags);

// ================================================================= GUILAS (12x18, suelo y=17)
const KIDS = {
  g1: { shirt: rgb("#e8c040"), shirtSh: rgb("#b8922a"), legs: rgb("#7a5634"), hair: P.hair, dress: false, cap: null },
  g2: { shirt: rgb("#e07aa0"), shirtSh: rgb("#b45a7c"), legs: P.skin, hair: rgb("#3a2418"), dress: true, cap: null },
  g3: { shirt: rgb("#5aa860"), shirtSh: rgb("#3e7e46"), legs: rgb("#4a4f66"), hair: P.hair, dress: false, cap: rgb("#c84a3a") },
};
function kid(k, o = {}) {
  const K = KIDS[k], f = new Frame(12, 18), b = o.bob || 0;
  const [l0, l1] = o.legs || [0, 0];
  const legc = K.dress ? P.skin : K.legs;
  thick(f, 5, 13 + b, 5 + l0, 15, legc, 1); f.rect(4 + l0, 15, 2, 2, BOOT);
  thick(f, 6, 13 + b, 6 + l1, 15, legc, 1); f.rect(6 + l1, 15, 2, 2, BOOT);
  if (K.dress) { f.rect(4, 8 + b, 5, 6, K.shirt); f.hline(3, 13 + b, 7, K.shirtSh); }
  else { f.rect(4, 8 + b, 4, 5, K.shirt); f.vline(4, 8 + b, 5, K.shirtSh); f.hline(4, 12 + b, 4, K.legs); }
  // cabeza grande
  f.rect(4, 2 + b, 5, 6, P.skin); f.px(9, 4 + b, P.skin);
  f.hline(4, 1 + b, 5, K.hair); f.vline(4, 2 + b, 3, K.hair);
  if (K.dress) { f.px(3, 3 + b, K.hair); f.px(2, 4 + b, K.hair); f.px(2, 5 + b, K.hair); } // colita
  if (K.cap) { f.rect(4, 0 + b, 5, 2, K.cap); f.hline(8, 1 + b, 3, K.cap); }
  if (o.wide) { f.px(7, 3 + b, P.shirtWhite); f.px(7, 4 + b, HOOF); f.px(8, 6 + b, c(110, 40, 40)); }
  else { f.px(7, 4 + b, HOOF); f.px(8, 6 + b, P.skinShade); }
  // brazos
  if (o.arms === "up") { f.vline(3, 4 + b, 4, K.shirt); f.vline(9, 4 + b, 4, K.shirt); f.px(3, 3 + b, P.skin); f.px(9, 3 + b, P.skin); }
  else if (o.arms === "point") { f.hline(7, 9 + b, 3, K.shirt); f.px(10, 8 + b + (o.p || 0), P.skin); f.px(11, 8 + b + (o.p || 0), P.skin); }
  else { thick(f, 6 + (o.swing || 0), 9 + b, 6 + (o.swing || 0) * 2, 12 + b, K.shirt, 1); f.px(6 + (o.swing || 0) * 2, 13 + b, P.skin); }
  return f;
}
const kids = [], ktags = [];
const kpush = (name, frames, ms, direction) => { ktags.push({ name, from: kids.length, to: kids.length + frames.length - 1, ms, direction }); kids.push(...frames); };
const KWALK = [[-2, 2], [0, 0], [2, -2], [0, 0]];
for (const k of ["g1", "g2", "g3"]) {
  kpush(`${k}_idle_r`, [outline(kid(k))], 100);
  kpush(`${k}_look_r`, [outline(kid(k, { arms: "point" })), outline(kid(k, { arms: "point", p: -1, bob: 0 }))], 380, "pingpong");
  kpush(`${k}_scared`, [outline(kid(k, { arms: "up", wide: true })), outline(kid(k, { arms: "up", wide: true, bob: -1 }))], 120, "pingpong");
  kpush(`${k}_run_l`, KWALK.map((l, i) => outline(mirror(kid(k, { legs: l, bob: i % 2 ? -1 : 0, swing: l[0] > 0 ? 1 : -1, wide: true })))), 100);
}
writeSheet("cut_cc_guilas", 12, 18, kids, ktags);

// ================================================================= FIGURA DE LA POZA (20x32; pies = superficie del agua, y=31)
function figure(vis, sway = 0) {
  // vis 0..1: cuanto asoma sobre el agua. Silueta palida, sin cara, con halo.
  const body = new Frame(20, 64), cx = 10 + sway;
  const core = c(220, 236, 244, 190), halo = c(170, 200, 230, 70);
  // halo
  body.ellipse(cx, 10, 6, 6, halo); body.ellipse(cx, 24, 8, 12, halo);
  // cabeza, hombros y cuerpo que se desvanece hacia abajo
  body.ellipse(cx, 10, 3.2, 3.6, core);
  body.rect(cx - 1, 13, 3, 2, core);
  for (let y = 15; y < 40; y++) {
    const hw = y < 18 ? 3 + (y - 15) : 6 - (y - 18) * 0.06;
    const a = Math.max(0, Math.round(190 * (1 - (y - 15) / 26)));
    for (let x = Math.round(cx - hw); x <= Math.round(cx + hw); x++) body.px(x, y, withAlpha(core, a));
  }
  // brazos caidos
  for (let y = 17; y < 28; y++) { body.px(cx - 6 - (y > 24 ? 1 : 0), y, withAlpha(core, 140 - (y - 17) * 8)); body.px(cx + 6 + (y > 24 ? 1 : 0), y, withAlpha(core, 140 - (y - 17) * 8)); }
  // se recorta en la superficie (y=31 del frame)
  const off = Math.round((1 - vis) * 30);
  const f = new Frame(20, 32);
  for (let y = 0; y < 31; y++) for (let x = 0; x < 20; x++) { const col = body.get(x, y - off); if (col[3]) f.set(x, y, col); }
  // anillo de agua donde sale
  for (let x = 2; x < 18; x++) f.px(x, 31, c(200, 226, 236, x % 3 === 0 ? 200 : 120));
  f.px(1, 30, c(200, 226, 236, 100)); f.px(18, 30, c(200, 226, 236, 100));
  return f;
}
const fig = [], ftags = [];
const fpush = (name, frames, ms, direction) => { ftags.push({ name, from: fig.length, to: fig.length + frames.length - 1, ms, direction }); fig.push(...frames); };
fpush("rise", [0.3, 0.5, 0.7, 0.85, 1].map((v) => figure(v)), 260, "oneshot");
fpush("sway", [figure(1, 0), figure(1, 1)], 700, "pingpong");
fpush("sink", [0.8, 0.6, 0.42, 0.28].map((v) => figure(v)), 260, "oneshot");
writeSheet("cut_cc_figura", 20, 32, fig, ftags);

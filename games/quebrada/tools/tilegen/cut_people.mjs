// Personas de la cinematica "camisa blanca": cut_enrique (16x24x22) y cut_hombre (16x26x22). Ver docs/cutscenes.md.
//   node tools/tilegen/cut_people.mjs   (CHECK=1 compara contra disco; PREVIEW_DIR=d escribe previews x4)
// Todo se dibuja mirando a la derecha; los frames a la izquierda se hornean con mirror().
import { Frame, rgb, mix, shade } from "./draw.mjs";
import { PALETTE as P, writeSheet, outline, mirror, dither } from "./cut_shared.mjs";
import { rand } from "./vendor/pixelfx/math.mjs";

const T = [0, 0, 0, 0];
const C = {
  green: rgb("#4f9a54"), greenSh: rgb("#3b7a43"),
  blue: rgb("#4a7fb8"), blueSh: rgb("#37608f"),
  jeans: rgb("#3d5a8c"), jeansSh: rgb("#2f466d"),
  straw: rgb("#eadfb5"), strawSh: rgb("#c9bb88"), band: rgb("#2b2433"),
  pants: rgb("#34353f"), pantsSh: rgb("#272831"),
  belt: rgb("#5a3f2a"), buckle: P.gold,
  eye: rgb("#1e1a22"), hairM: rgb("#241a16"),
};

/** Miembro como segmento grueso de (x0,y0) a (x1,y1): los primeros `n1` px con c1, el resto con c2. */
function limb(f, x0, y0, x1, y1, c1, n1, c2, thick = "auto") {
  const n = Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0), 1);
  for (let i = 0; i <= n; i++) {
    const x = Math.round(x0 + ((x1 - x0) * i) / n), y = Math.round(y0 + ((y1 - y0) * i) / n);
    const c = i < n1 ? c1 : c2;
    f.px(x, y, c);
    const horiz = thick === "auto" ? Math.abs(x1 - x0) > Math.abs(y1 - y0) : thick === "h";
    if (horiz) f.px(x, y + 1, c); else f.px(x + 1, y, c);
  }
}
function ring(f, cx, cy, rx, ry, c) {
  const n = 24;
  for (let i = 0; i < n; i++) f.px(cx + Math.cos((i / n) * 6.2832) * rx, cy + Math.sin((i / n) * 6.2832) * ry, c);
}

/** Estilos: medidas del cuerpo segun personaje. */
const ST = {
  enrique: { fh: 24, ground: 22, hip: 16, torsoH: 7 },
  hombre: { fh: 26, ground: 24, hip: 18, torsoH: 8 },
};

// Poses: legs = [[footDx, lift] trasera, [footDx, lift] delantera], arms = [[dx,dy] trasero, [dx,dy] delantero] (mano relativa al hombro)
const WALK = [
  { legs: [[-3, 0], [3, 0]], arms: [[3, 5], [-3, 5]], bob: 0 },
  { legs: [[-1, 1], [0, 0]], arms: [[1, 6], [-1, 6]], bob: -1 },
  { legs: [[3, 0], [-3, 0]], arms: [[-3, 5], [3, 5]], bob: 0 },
  { legs: [[0, 0], [-1, 1]], arms: [[-1, 6], [1, 6]], bob: -1 },
];

/** Figura de perfil mirando a la derecha. o: {kind, legs, arms, bob, lean, headDx, headDy, tilt, mouth, bend, carry, hat} */
function side(kind, o = {}) {
  const s = ST[kind], f = new Frame(16, s.fh);
  const bob = o.bob || 0, lean = o.lean || 0, bend = o.bend || 0;
  const legs = o.legs || [[-1, 0], [1, 0]];
  const arms = o.arms || [[0, 6], [0, 6]];
  const hip = s.hip + bob + bend, ty = hip - s.torsoH; // ty = primera fila del torso
  const white = kind === "hombre";
  const pant = white ? C.pants : C.jeans, pantSh = white ? C.pantsSh : C.jeansSh;
  const shirt = white ? P.shirtWhite : C.green, shirtSh = white ? P.shirtWhiteShade : C.greenSh;
  const sleeve = white ? P.shirtWhite : C.green;
  // piernas (trasera primero, mas oscura)
  legs.forEach(([dx, lift], i) => {
    const hx = 7 + i * 2 + Math.round(lean / 2), fx = 7 + i * 2 + dx, fy = s.ground - 2 - lift;
    const body = i === 0 ? pantSh : pant;
    limb(f, hx, hip, fx, Math.min(fy, s.ground - 2), body, 99, body, "v");
    f.rect(fx - 1, fy + 1 - (i === 0 ? 0 : 0), 4, 2, P.boots);
    f.px(fx + 2, fy + 1, shade(P.boots, 1.25));
  });
  // brazo trasero
  const sx = 8 + Math.round(lean / 2);
  const armB = () => limb(f, sx - 1, ty + 1, sx - 1 + arms[0][0], ty + 1 + arms[0][1], shirtSh, 3, P.skinShade);
  const armF = () => limb(f, sx + 1, ty + 1, sx + 1 + arms[1][0], ty + 1 + arms[1][1], sleeve, 3, P.skin);
  if (white) { // manga larga: casi todo el brazo en camisa, solo la mano a la vista
    const lb = () => limb(f, sx - 1, ty + 1, sx - 1 + arms[0][0], ty + 1 + arms[0][1], shirtSh, 99, P.skin);
    lb();
  } else armB();
  // cuerpo
  const bx = 6 + Math.round(lean / 2);
  f.rect(bx, ty, 5, s.torsoH, shirt);
  f.vline(bx, ty, s.torsoH, shirtSh);
  f.hline(bx, ty + s.torsoH - 1, 5, shirtSh);
  if (white) { // cinturon con hebilla y abertura de camisa
    f.hline(bx, hip - 1, 5, C.belt); f.px(bx + 4, hip - 1, C.buckle);
    f.hline(bx, hip, 5, pant);
    f.vline(bx + 4, ty + 1, 3, shirtSh);
  } else {
    f.hline(bx + 1, ty + 2, 3, shirtSh); // pliegue de camiseta
  }
  // cuello y cabeza
  const hdx = (o.headDx || 0) + Math.round(lean), hdy = (o.headDy || 0) + bend;
  const hy = ty - 6 + hdy, hx = 6 + hdx;
  f.rect(hx + 1, hy + 5, 3, 2, P.skinShade); // cuello
  f.rect(hx, hy + 1, 5, 5, P.skin);
  f.px(hx, hy + 3, P.skinShade); // oreja
  f.rect(hx - 0, hy + 1, 1, 2, white ? C.hairM : P.hair); // pelo trasero
  f.px(hx + 3, hy + 3, C.eye); // ojo
  if (o.eyeTall) f.px(hx + 3, hy + 2, C.eye);
  if (o.mouth) f.rect(hx + 3, hy + 5, 1, 1, rgb("#6a2a2a")); else f.px(hx + 4, hy + 4, P.skinShade); // nariz/boca
  if (white) f.px(hx + 3, hy + 4, P.skinShade); // afeitado: solo sombra de mandibula
  if (!white) { // gorra azul
    f.rect(hx - 1, hy - 1, 6, 3, P.enriqueCap);
    f.hline(hx - 1, hy + 1, 6, shade(P.enriqueCap, 0.8));
    f.hline(hx + 5, hy + 1, 2, P.enriqueCap); // visera
    f.px(hx + 6, hy + 1, shade(P.enriqueCap, 0.7));
  } else { // sombrero de paja con banda oscura
    f.rect(hx, hy - 2, 5, 3, C.straw);
    f.hline(hx, hy, 5, C.band);
    f.hline(hx - 2, hy + 1, 9, C.straw); // ala
    f.hline(hx - 2, hy + 1, 3, C.strawSh);
    f.px(hx + 1, hy - 2, C.strawSh);
  }
  if (!o.noArmF) { if (white) limb(f, sx + 1, ty + 1, sx + 1 + arms[1][0], ty + 1 + arms[1][1], P.shirtWhite, 99, P.skin); else armF(); }
  if (o.carry) { // gamarron enrollado al hombro (hombro trasero) con cabo colgando
    f.ellipse(bx + 1.5, ty + 1.5, 3, 2.2, P.halter);
    f.px(bx + 1, ty + 1, P.halterShade); f.px(bx + 2, ty + 2, P.halterShade); f.px(bx + 1, ty + 2, P.halterShade);
    f.hline(bx - 1, ty + 3, 4, P.halterShade);
    f.vline(bx + 2, ty + 3, 4, P.halter); f.px(bx + 2, ty + 7, P.halterShade);
  }
  return f;
}

/** Figura de espaldas (caminar hacia arriba) solo para Enrique. step: 0..3 */
function back(step) {
  const s = ST.enrique, f = new Frame(16, s.fh);
  const ph = [[0, 0], [1, 0], [0, 0], [0, 1]][step]; // pierna izq/der levantada
  const bob = step % 2 ? -1 : 0, hip = s.hip + bob, ty = hip - s.torsoH;
  const swing = [0, 1, 0, -1][step];
  [[6, ph[0]], [8, ph[1]]].forEach(([x, lift]) => {
    f.rect(x, hip, 2, s.ground - 1 - hip - lift, C.jeans);
    f.rect(x, s.ground - 1 - lift - 0, 2, 2, P.boots);
  });
  f.vline(7, hip + 1, 5, C.jeansSh); 
  f.rect(5, ty, 6, s.torsoH, C.green); f.vline(10, ty, s.torsoH, C.greenSh); f.hline(5, ty + s.torsoH - 1, 6, C.greenSh);
  f.rect(3, ty + 1 + swing, 2, 3, C.green); f.rect(3, ty + 4 + swing, 2, 2, P.skin);
  f.rect(11, ty + 1 - swing, 2, 3, C.green); f.rect(11, ty + 4 - swing, 2, 2, P.skin);
  const hy = ty - 6;
  f.rect(6, hy + 5, 4, 2, P.skinShade);
  f.rect(5, hy + 1, 6, 5, P.hair);
  f.px(4, hy + 3, P.skin); f.px(11, hy + 3, P.skin); // orejas
  f.rect(4, hy - 1, 8, 4, P.enriqueCap);
  f.hline(4, hy + 2, 8, shade(P.enriqueCap, 0.8));
  f.px(7, hy - 1, shade(P.enriqueCap, 1.2)); f.px(8, hy - 1, shade(P.enriqueCap, 1.2));
  return f;
}

const R = (f) => outline(f);
const L = (f) => outline(mirror(f));
const E = (o) => side("enrique", o);
const H = (o) => side("hombre", o);

// ---------------------------------------------------------------- Enrique
const eIdle = E({});
const enrique = [R(eIdle), L(eIdle)];
for (const w of WALK) enrique.push(R(E(w)));
for (const w of WALK) enrique.push(L(E(w)));
for (let i = 0; i < 4; i++) enrique.push(R(back(i)));
// look_up: cabeza hacia atras / arriba
enrique.push(R(E({ headDx: -1, headDy: -1, tilt: 1, arms: [[0, 6], [0, 6]] })));
enrique.push(R(E({ headDx: -1, headDy: -2, lean: -1, tilt: 2, arms: [[-1, 6], [-1, 6]] })));
// surprised: boca abierta, brazos arriba, salto
enrique.push(R(E({ mouth: true, eyeTall: true, headDx: -1, arms: [[-2, 2], [2, 2]] })));
enrique.push(R(E({ mouth: true, eyeTall: true, headDx: -1, bob: -1, legs: [[-2, 1], [2, 1]], arms: [[-3, -1], [3, -1]] })));
// tie: agachado, atando algo al frente
const tie = (hy, hx) => E({ bend: 2, lean: 2, legs: [[-2, 0], [3, 0]], arms: [[hx - 1, hy + 1], [hx, hy]], headDx: 0 });
const tieFrames = [[3, 5], [4, 6], [3, 6], [3, 4]].map(([a, b]) => {
  const f = tie(b - 3, a + 1);
  // cabo de cuerda entre las manos
  f.px(14, 17 + b - 3, P.halter); f.px(15, 18 + b - 3, P.halterShade);
  return R(f);
});
enrique.push(...tieFrames);
writeSheet("cut_enrique", 16, 24, enrique, [
  { name: "idle_r", from: 0, to: 0, ms: 100 },
  { name: "idle_l", from: 1, to: 1, ms: 100 },
  { name: "walk_r", from: 2, to: 5, ms: 140 },
  { name: "walk_l", from: 6, to: 9, ms: 140 },
  { name: "walk_up", from: 10, to: 13, ms: 140 },
  { name: "look_up", from: 14, to: 15, ms: 350, direction: "pingpong" },
  { name: "surprised", from: 16, to: 17, ms: 180, direction: "oneshot" },
  { name: "tie", from: 18, to: 21, ms: 160 },
]);

// ---------------------------------------------------------------- Hombre
const hCarry = { carry: true, arms: [[0, 7], [0, 7]] };
const hIdle = H({});
const hombre = [L(H(hCarry)), R(H(hCarry))];
for (const w of WALK) hombre.push(L(H({ ...w, carry: true, arms: w.arms.map(([x, y]) => [Math.round(x / 2), y + 1]) })));
for (const w of WALK) hombre.push(R(H({ ...w, carry: true, arms: w.arms.map(([x, y]) => [Math.round(x / 2), y + 1]) })));
// halter (mirando a la derecha, hacia el animal): levantar, pasar por la cabeza, ajustar, retroceder
const loop = (f, cx, cy, rx, ry) => ring(f, cx, cy, rx, ry, P.halter);
const h1 = H({ carry: true, arms: [[1, 3], [4, 0]] });
loop(h1, 13, 12, 2, 2);
const h2 = H({ arms: [[2, 2], [5, -2]], lean: 1 });
loop(h2, 13.5, 8, 2, 3); h2.px(11, 10, P.halterShade);
const h3 = H({ arms: [[3, 4], [5, 4]], lean: 1 });
loop(h3, 14, 12, 1, 2); h3.line(12, 14, 14, 13, P.halter);
const h4 = H({ legs: [[-4, 0], [1, 0]], arms: [[-1, 6], [1, 6]], lean: -1, headDx: 0 });
h4.vline(12, 15, 5, P.halter); h4.px(12, 20, P.halterShade);
hombre.push(R(h1), R(h2), R(h3), R(h4));
hombre.push(L(hIdle), R(hIdle));
// vanish: disolucion desde los pies hacia arriba hasta una voluta palida
const base = R(hIdle), fh = 26, pale = rgb("#e8f0f4"), paleLight = rgb("#ffffff");
for (let k = 0; k < 6; k++) {
  const p = (k + 1) / 6, edge = fh - p * (fh + 8); // por debajo de `edge` ya no queda nada
  const f = new Frame(16, fh);
  for (let y = 0; y < fh; y++) for (let x = 0; x < 16; x++) {
    const c = base.get(x, y);
    if (!c[3]) continue;
    const d = (y - edge) / 6; // 0 en el borde, 1 seis filas mas abajo
    if (d >= 1 || rand(7 + k, x, y) < d) {
      // voluta: pixel palido semitransparente un poco mas arriba
      if (rand(31 + k, x, y) > 0.55 && d < 2.2) f.px(x + (rand(5 + k, y, x) > 0.5 ? 1 : 0), y - 2 - k, [pale[0], pale[1], pale[2], Math.round(190 * (1 - p * 0.6))]);
      continue;
    }
    f.set(x, y, mix(c, pale, Math.min(1, Math.max(0, 0.15 + p * 0.5 - d * 0.2))));
    f.set(x, y, [f.get(x, y)[0], f.get(x, y)[1], f.get(x, y)[2], Math.round(255 * (1 - p * 0.35))]);
  }
  if (k === 5) { f.px(8, 3, [255, 255, 255, 120]); f.px(7, 5, [255, 255, 255, 90]); f.px(9, 1, [255, 255, 255, 70]); }
  hombre.push(f);
}
writeSheet("cut_hombre", 16, 26, hombre, [
  { name: "idle_carry_l", from: 0, to: 0, ms: 100 },
  { name: "idle_carry_r", from: 1, to: 1, ms: 100 },
  { name: "walk_carry_l", from: 2, to: 5, ms: 150 },
  { name: "walk_carry_r", from: 6, to: 9, ms: 150 },
  { name: "halter", from: 10, to: 13, ms: 300, direction: "oneshot" },
  { name: "idle_l", from: 14, to: 14, ms: 100 },
  { name: "idle_r", from: 15, to: 15, ms: 100 },
  { name: "vanish", from: 16, to: 21, ms: 150, direction: "oneshot" },
]);

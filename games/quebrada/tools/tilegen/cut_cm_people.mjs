// Personajes de la cinematica "Los come-monos" (de dia, comica): cut_parcelero (16x26x24) y cut_cm_mono (16x16x28).
//   node tools/tilegen/cut_cm_people.mjs   (CHECK=1 compara contra disco; PREVIEW_DIR=d escribe previews x4)
// Todo se dibuja mirando a la derecha (o de frente); los frames a la izquierda se hornean con mirror(). Ver docs/cutscenes.md.
import { Frame, rgb, shade } from "./draw.mjs";
import { PALETTE as P, writeSheet, outline, mirror } from "./cut_shared.mjs";

const R = (f) => outline(f);
const L = (f) => outline(mirror(f));

function limb(f, x0, y0, x1, y1, c1, n1, c2, thick = "v") {
  const n = Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0), 1);
  for (let i = 0; i <= n; i++) {
    const x = Math.round(x0 + ((x1 - x0) * i) / n), y = Math.round(y0 + ((y1 - y0) * i) / n);
    const c = i < n1 ? c1 : c2;
    f.px(x, y, c);
    if (thick === "h") f.px(x, y + 1, c); else if (thick === "v") f.px(x + 1, y, c);
  }
}

// ================================================================= PARCELERO
const C = {
  skin: rgb("#e0a574"), skinSh: rgb("#bd7f52"), nose: rgb("#e98a6a"),
  shirt: rgb("#d8483c"), shirtLt: rgb("#f48c7a"), shirtSh: rgb("#a8332c"),
  pants: rgb("#9a6a3c"), pantsSh: rgb("#74492a"), boots: rgb("#4a2c1c"), bootLt: rgb("#6e4630"),
  straw: rgb("#f2d77a"), strawSh: rgb("#d4b04c"), strawDk: rgb("#b08a36"), band: rgb("#c23b2e"),
  stache: rgb("#3b2414"), hair: rgb("#4a3020"), eye: rgb("#1e1a22"), white: rgb("#ffffff"),
  mouth: rgb("#8a2a2a"), tongue: rgb("#f06a8a"), belt: rgb("#4a2c1c"), buckle: P.gold,
  wood: rgb("#c99552"), woodSh: rgb("#9a6a34"), cloth: rgb("#3f8fd2"), clothLt: rgb("#78bff0"), clothSh: rgb("#2c68a0"),
  pot: rgb("#6a6e7c"), potLt: rgb("#9a9eae"), soup: rgb("#e8a23a"),
};

const WALK = [
  { legs: [[-3, 0], [3, 0]], arms: [[3, 5], [-3, 5]], bob: 0 },
  { legs: [[-1, 1], [0, 0]], arms: [[1, 6], [-1, 6]], bob: -1 },
  { legs: [[3, 0], [-3, 0]], arms: [[-3, 5], [3, 5]], bob: 0 },
  { legs: [[0, 0], [-1, 1]], arms: [[-1, 6], [1, 6]], bob: -1 },
];

/** o: {legs, arms (mano relativa al hombro), bob, lean, headDy, hatDy, face:'smile'|'open'|'lick0'|'lick1'|'flat', eyes:'open'|'happy'|'wide', brow, pre(f,ctx), post(f,ctx)} */
function side(o = {}) {
  const f = new Frame(16, 26), ground = 24, bob = o.bob || 0, lean = o.lean || 0;
  const hip = 17 + bob, ty = hip - 7;
  const legs = o.legs || [[-1, 0], [1, 0]], arms = o.arms || [[0, 6], [0, 6]];
  const sx = 8 + lean, bx = 6 + lean;
  const hx = 7 + lean + (o.headDx || 0), hy = ty - 5 + (o.headDy || 0);
  const ctx = { sx, ty, hx, hy, hip, bx };
  legs.forEach(([dx, lift], i) => {
    const fx = 7 + i * 2 + dx, fy = ground - 2 - lift, c = i === 0 ? C.pantsSh : C.pants;
    limb(f, 7 + i * 2 + Math.round(lean / 2), hip, fx, Math.min(fy, ground - 2), c, 99, c, "v");
    f.rect(fx - 1, fy + 1, 4, 2, C.boots); f.px(fx + 2, fy + 1, C.bootLt);
  });
  if (o.pre) o.pre(f, ctx);
  // brazo trasero: manga arremangada (2px de camisa) + antebrazo piel
  limb(f, sx - 1, ty + 1, sx - 1 + arms[0][0], ty + 1 + arms[0][1], C.shirtSh, 2, C.skinSh);
  // torso a cuadros (gingham)
  f.rect(bx, ty, 5, 7, C.shirt);
  for (let y = 0; y < 7; y++) for (let x = 0; x < 5; x++) if ((((x + 1) >> 1) + (y >> 1)) % 2 === 0) f.px(bx + x, ty + y, C.shirtLt);
  f.vline(bx, ty, 7, C.shirtSh); f.hline(bx, ty + 6, 5, C.shirtSh);
  f.vline(bx + 3, ty, 5, C.belt); // tirante
  f.hline(bx, hip - 1, 5, C.belt); f.px(bx + 3, hip - 1, C.buckle);
  // cabeza
  f.rect(hx, hy + 1, 5, 4, C.skin); f.hline(hx, hy + 4, 5, C.skin);
  f.vline(hx, hy + 1, 4, C.hair); f.px(hx + 1, hy + 4, C.skinSh);
  f.px(hx + 5, hy + 2, C.nose); f.px(hx + 6, hy + 2, C.nose); f.px(hx + 5, hy + 3, C.nose);
  const eyes = o.eyes || "open";
  if (eyes === "open") { f.px(hx + 3, hy + 1, C.white); f.px(hx + 4, hy + 1, C.white); f.px(hx + 3, hy + 2, C.eye); f.px(hx + 4, hy + 2, C.eye); }
  else if (eyes === "happy") { f.px(hx + 3, hy + 1, C.eye); f.px(hx + 4, hy + 1, C.eye); f.px(hx + 2, hy + 2, C.skinSh); }
  else if (eyes === "wide") { f.rect(hx + 2, hy + 1, 3, 2, C.white); f.px(hx + 4, hy + 2, C.eye); }
  // bigote tupido
  f.hline(hx + 3, hy + 3, 4, C.stache); f.px(hx + 3, hy + 4, C.stache); f.px(hx + 6, hy + 4, C.stache); f.px(hx + 2, hy + 3, C.hair);
  const fc = o.face || "smile";
  if (fc === "open") { f.hline(hx + 4, hy + 4, 2, C.mouth); }
  if (fc === "lick0") { f.hline(hx + 4, hy + 4, 2, C.mouth); f.px(hx + 6, hy + 4, C.tongue); f.px(hx + 6, hy + 5, C.tongue); }
  if (fc === "lick1") { f.hline(hx + 4, hy + 4, 2, C.mouth); f.px(hx + 6, hy + 4, C.tongue); f.px(hx + 6, hy + 3, C.tongue); }
  if (fc === "flat") f.hline(hx + 1, hy + 5, 3, C.skinSh);
  if (fc === "smile") f.px(hx + 2, hy + 4, C.skinSh);
  // sombrero de paja
  const hd = o.hatDy || 0;
  f.rect(hx - 1, hy - 3 + hd, 6, 4, C.straw);
  f.hline(hx - 1, hy - 1 + hd, 6, C.band); f.px(hx + 4, hy - 1 + hd, C.shirtSh);
  f.px(hx, hy - 2 + hd, C.strawSh); f.px(hx + 2, hy - 3 + hd, C.strawSh); f.px(hx + 4, hy - 2 + hd, C.strawSh);
  f.hline(hx - 3, hy + hd, 11, C.straw); f.hline(hx - 3, hy + 1 + hd, 4, C.strawSh); f.hline(hx + 5, hy + 1 + hd, 3, C.strawSh);
  f.px(hx - 3, hy + hd, C.strawSh); f.px(hx + 7, hy + hd, C.strawSh); f.px(hx + 1, hy + hd, C.strawSh); f.px(hx + 5, hy + hd, C.strawSh);
  if (o.brow) { f.px(hx + 3, hy + 1, C.stache); f.px(hx + 4, hy + 1, C.skin); }
  // brazo delantero
  limb(f, sx + 1, ty + 1, sx + 1 + arms[1][0], ty + 1 + arms[1][1], C.shirt, 2, C.skin);
  if (o.post) o.post(f, ctx);
  return f;
}

function hand(f, x, y) { f.px(x, y, C.skin); }

const pb = [];
pb.push(R(side()), L(side()));
for (const w of WALK) pb.push(R(side(w)));
for (const w of WALK) pb.push(L(side(w)));
// walk_bundle: fardo en un palo sobre el hombro
const bundle = (f, { sx, ty }, bob) => {
  f.line(sx + 3, ty + 3, sx - 5, ty - 4, C.wood); f.line(sx + 3, ty + 4, sx - 5, ty - 3, C.woodSh);
  f.rect(sx - 8, ty - 7, 5, 5, C.cloth); f.rect(sx - 8, ty - 7, 2, 2, C.clothLt); f.hline(sx - 8, ty - 3, 5, C.clothSh); f.vline(sx - 4, ty - 6, 4, C.clothSh);
  f.px(sx - 4, ty - 8, C.cloth); f.px(sx - 5, ty - 8, C.cloth); f.px(sx - 3, ty - 3, C.white); // nudo y pañuelo
};
for (const w of WALK) pb.push(R(side({ legs: w.legs, bob: w.bob, arms: [w.arms[0], [2, 2 + (w.bob ? 0 : 0)]], pre: (f, c) => bundle(f, c, w.bob), post: (f, c) => { hand(f, c.sx + 3, c.ty + 3); hand(f, c.sx + 2, c.ty + 3); } })));
// hungry: se frota la panza y se relame
const belly = (dy) => (f, c) => { f.rect(c.bx + 2, c.ty + 3 + dy, 2, 2, C.skin); f.px(c.bx + 2, c.ty + 3 + dy, C.skinSh); };
pb.push(R(side({ arms: [[0, 6], [1, 3]], face: "lick0", eyes: "happy", lean: 0, post: belly(0) })));
pb.push(R(side({ arms: [[0, 6], [1, 4]], face: "lick1", eyes: "happy", bob: -1, post: belly(1) })));
// wave: se despide
pb.push(R(side({ arms: [[0, 6], [4, -4]], face: "open", post: (f, c) => { f.rect(c.sx + 4, c.ty - 4, 2, 2, C.skin); f.px(c.sx + 6, c.ty - 5, C.skin); } })));
pb.push(R(side({ arms: [[0, 6], [3, -4]], face: "open", post: (f, c) => { f.rect(c.sx + 2, c.ty - 4, 2, 2, C.skin); f.px(c.sx + 1, c.ty - 5, C.skin); } })));
// stir: revuelve la olla con una cuchara enorme
const pot = (f) => {
  f.rect(10, 20, 5, 4, C.pot); f.hline(10, 20, 5, C.potLt); f.hline(11, 20, 3, C.soup); f.px(14, 22, C.potLt); f.px(9, 21, C.pot); f.px(15, 21, C.pot);
};
const stir = (tipX, topX) => (f, c) => {
  pot(f);
  f.line(topX, c.ty + 2, tipX, 21, C.wood); f.line(topX + 1, c.ty + 2, tipX + 1, 21, C.woodSh);
  f.rect(topX - 1, c.ty - 1, 3, 3, C.wood); f.px(topX, c.ty, C.woodSh);
  f.rect(c.sx + 3, c.ty + 3, 2, 2, C.skin);
};
pb.push(R(side({ lean: -1, arms: [[0, 6], [3, 3]], face: "smile", post: stir(12, 11) })));
pb.push(R(side({ lean: -1, arms: [[0, 6], [3, 3]], face: "smile", bob: 0, post: stir(13, 13) })));
// shrug: manos arriba, palmas abiertas, sin idea
const palms = (dy) => (f, c) => { f.rect(c.sx - 6, c.ty + 3 + dy, 2, 2, C.skin); f.rect(c.sx + 4, c.ty + 3 + dy, 2, 2, C.skin); };
pb.push(R(side({ arms: [[-5, 3], [5, 3]], face: "flat", brow: true, post: palms(0) })));
pb.push(R(side({ arms: [[-5, 2], [5, 2]], face: "flat", brow: true, headDy: 1, post: palms(-1) })));
// point: señala emocionado hacia la derecha
pb.push(R(side({ arms: [[0, 6], [7, 0]], face: "open", eyes: "wide", post: (f, c) => { f.rect(c.sx + 7, c.ty, 2, 2, C.skin); f.px(c.sx + 9, c.ty, C.skin); f.px(c.sx + 9, c.ty + 1, C.skinSh); } })));
pb.push(R(side({ arms: [[0, 6], [7, -1]], face: "open", eyes: "wide", bob: -1, post: (f, c) => { f.rect(c.sx + 7, c.ty - 1, 2, 2, C.skin); f.px(c.sx + 9, c.ty - 1, C.skin); f.px(c.sx + 9, c.ty - 2, C.skinSh); } })));
writeSheet("cut_parcelero", 16, 26, pb, [
  { name: "idle_r", from: 0, to: 0, ms: 100 },
  { name: "idle_l", from: 1, to: 1, ms: 100 },
  { name: "walk_r", from: 2, to: 5, ms: 140 },
  { name: "walk_l", from: 6, to: 9, ms: 140 },
  { name: "walk_bundle_r", from: 10, to: 13, ms: 140 },
  { name: "hungry", from: 14, to: 15, ms: 300, direction: "pingpong" },
  { name: "wave", from: 16, to: 17, ms: 250, direction: "pingpong" },
  { name: "stir", from: 18, to: 19, ms: 250, direction: "pingpong" },
  { name: "shrug", from: 20, to: 21, ms: 400, direction: "pingpong" },
  { name: "point", from: 22, to: 23, ms: 300, direction: "pingpong" },
]);

// ================================================================= MONO
const M = {
  fur: rgb("#9a6234"), furSh: rgb("#734524"), furLt: rgb("#bd8148"),
  face: rgb("#f6d3a4"), faceSh: rgb("#d9a872"), ear: rgb("#f0a08c"),
  white: rgb("#ffffff"), eye: rgb("#1e1a22"), mouth: rgb("#8a2a2a"),
  leaf: rgb("#3fa83e"), leafLt: rgb("#7fd45a"), leafDk: rgb("#2a7a30"), stache: rgb("#1c1a20"),
  glass: rgb("#14121c"), glint: rgb("#9fd3ea"), sweat: rgb("#8fd0f4"),
};
const d = (f, cx, cy, rx, ry, c) => f.ellipse(cx, cy, rx, ry, c);

/** cola rizada (de frente): sale a la derecha */
function tailFront(f, ph = 0) {
  const pts = ph ? [[11, 13], [12, 13], [13, 12], [13, 11], [13, 10], [12, 9], [12, 8], [13, 8]] : [[11, 13], [12, 13], [13, 12], [13, 11], [13, 10], [13, 9], [12, 8], [11, 8]];
  pts.forEach(([x, y]) => f.px(x, y, M.furSh));
  const e = pts[pts.length - 1]; f.px(e[0], e[1], M.furLt);
}

/** mono de frente. o: {dy, eyes:'big'|'blink'|'left'|'right', mouth, arms:[[xL,yL],[xR,yR]] (manos), brows, tail, headDy} */
function front(o = {}) {
  const f = new Frame(16, 16), dy = o.dy || 0, hdy = o.headDy || 0;
  tailFront(f, o.tail || 0);
  const arms = o.arms || [[3, 11], [13, 11]];
  const draw = (hx, hy, x0) => { limb(f, x0, 9 + dy, hx, hy, M.fur, 99, M.fur, "v"); d(f, hx, hy, 1, 1, M.furLt); };
  draw(arms[0][0], arms[0][1], 5); draw(arms[1][0] - 1, arms[1][1], 10);
  d(f, 8, 11 + dy, 3.4, 3.2, M.fur); d(f, 8, 11.5 + dy, 2.2, 2.2, M.face);
  f.rect(5, 14, 3, 1, M.furLt); f.rect(9, 14, 3, 1, M.furLt); f.px(5, 13, M.furSh); f.px(11, 13, M.furSh);
  head(f, 8, 5 + dy + hdy, o);
  return f;
}
function head(f, cx, cy, o = {}) {
  d(f, cx - 4.5, cy, 1.6, 1.6, M.fur); d(f, cx + 4.5, cy, 1.6, 1.6, M.fur);
  f.px(cx - 4, cy, M.ear); f.px(cx + 4, cy, M.ear); f.px(cx - 5, cy, M.ear); f.px(cx + 5, cy, M.ear);
  d(f, cx, cy, 4.2, 3.7, M.fur);
  f.hline(cx - 2, cy - 3, 5, M.furLt);
  d(f, cx, cy + 1, 3.4, 2.6, M.face); // mascara clara
  d(f, cx - 1.5, cy - 1, 1.5, 1.4, M.face); d(f, cx + 1.5, cy - 1, 1.5, 1.4, M.face);
  const e = o.eyes || "big";
  const ex = [cx - 2, cx + 1];
  if (e === "blink") { ex.forEach((x) => f.hline(x, cy, 2, M.eye)); }
  else if (e === "glasses") {
    f.hline(cx - 3, cy - 1, 7, M.glass); f.rect(cx - 3, cy - 1, 3, 3, M.glass); f.rect(cx + 1, cy - 1, 3, 3, M.glass);
    f.px(cx - 3 + (o.glint || 0), cy - 1, M.glint); f.px(cx + 1 + (o.glint || 0), cy - 1, M.glint);
  } else {
    const px = e === "left" ? 0 : e === "right" ? 1 : 0.5;
    ex.forEach((x) => { f.rect(x, cy - 1, 2, 3, M.white); f.px(x + Math.round(px), cy, M.eye); f.px(x + Math.round(px), cy + 1, M.eye); });
  }
  const m = o.mouth || "smile";
  if (m === "smile") { f.hline(cx - 1, cy + 2, 3, M.mouth); f.px(cx - 2, cy + 1, M.faceSh); f.px(cx + 2, cy + 1, M.faceSh); }
  else if (m === "o") { f.rect(cx, cy + 2, 2, 2, M.mouth); }
  else if (m === "smirk") { f.hline(cx - 1, cy + 2, 3, M.mouth); f.px(cx + 2, cy + 1, M.mouth); f.px(cx - 2, cy + 2, M.faceSh); }
  else if (m === "flat") f.hline(cx - 1, cy + 2, 3, M.faceSh);
  else if (m === "wavy") { f.px(cx - 1, cy + 2, M.mouth); f.px(cx, cy + 3, M.mouth); f.px(cx + 1, cy + 2, M.mouth); f.px(cx + 2, cy + 3, M.mouth); }
  f.px(cx - 1, cy + 1, M.faceSh); f.px(cx, cy + 1, M.faceSh);
}

const mono = [];
// idle 0-1
mono.push(R(front({ eyes: "big" })));
mono.push(R(front({ eyes: "blink", dy: 0, headDy: 1, tail: 1, arms: [[3, 12], [13, 12]] })));
// peek 2-3: solo cabeza y manos asomando (detras de un arbusto, el arbusto lo pone la escena)
const peek = (up, eyes) => {
  const f = new Frame(16, 16);
  head(f, 8, 8 - up, { eyes, mouth: up ? "o" : "smile" });
  [4, 12].forEach((x) => { d(f, x, 13 - up, 1.4, 1.4, M.fur); f.px(x, 13 - up, M.furLt); });
  f.rect(3, 14, 3, 1, M.fur); f.rect(11, 14, 3, 1, M.fur);
  return f;
};
mono.push(R(peek(0, "left")), R(peek(1, "right")));

/** mono de perfil mirando a la derecha. o: {bob, legs, arms (manos absolutas), lean, eyes, mouth, tail:'curl'|'stream'|'up'} */
function sideM(o = {}) {
  const f = new Frame(16, 16), bob = o.bob || 0, ln = o.lean || 0;
  const legs = o.legs || [[0, 0], [0, 0]], arms = o.arms || [[5, 12], [10, 12]];
  const tails = {
    curl: [[5, 12], [4, 12], [3, 11], [3, 10], [3, 9], [4, 8], [5, 8], [5, 9]],
    up: [[5, 12], [4, 12], [3, 12], [2, 11], [2, 10], [2, 9], [3, 8], [4, 8]],
    stream: [[4, 11], [3, 11], [2, 11], [2, 10], [1, 10], [1, 9]],
  };
  const tl = tails[o.tail || "curl"];
  tl.forEach(([x, y]) => f.px(x + (o.tail === "stream" ? 0 : ln - (ln > 0 ? 1 : 0)), y + bob, M.furSh));
  const te = tl[tl.length - 1]; f.px(te[0] + (o.tail === "stream" ? 0 : ln - (ln > 0 ? 1 : 0)), te[1] + bob, M.furLt);
  const sh = [8 + ln, 8 + bob];
  // brazo trasero
  limb(f, sh[0] - 1, sh[1], arms[0][0], arms[0][1], M.furSh, 99, M.furSh, "v"); d(f, arms[0][0], arms[0][1], 1.4, 1.4, M.furSh);
  if (o.armsUp) { limb(f, sh[0] + 1, sh[1], arms[1][0], arms[1][1], M.fur, 99, M.fur, "v"); d(f, arms[1][0], arms[1][1], 1.4, 1.4, M.furLt); }
  // piernas
  legs.forEach(([dx, lift], i) => {
    const c = i === 0 ? M.furSh : M.fur, fx = 6 + i * 2 + dx, fy = 13 - lift;
    limb(f, 6 + i * 2 + ln, 11 + bob, fx, fy, c, 99, c, "v");
    f.rect(fx - 1, fy + 1 - 0, 3, 1, M.furLt);
  });
  d(f, 7 + ln, 10 + bob, 3.2, 3.2, M.fur); d(f, 9 + ln, 11 + bob, 1.6, 2, M.face);
  // cabeza
  const hx = 9 + ln, hy = 5 + bob;
  d(f, hx - 1.5, hy - 0.5, 3.4, 3.4, M.fur);
  f.px(hx - 3, hy - 1, M.fur); f.rect(hx - 3, hy - 1, 2, 2, M.ear); f.px(hx - 3, hy - 1, M.fur);
  d(f, hx + 1.8, hy + 0.8, 2.3, 2.2, M.face);
  f.hline(hx - 1, hy - 3, 3, M.furLt);
  const big = o.eyes === "huge";
  if (big) { f.rect(hx, hy - 2, 3, 4, M.white); f.px(hx + 2, hy - 1, M.eye); f.px(hx + 2, hy, M.eye); }
  else { f.rect(hx + 1, hy - 1, 2, 3, M.white); f.px(hx + 2, hy, M.eye); f.px(hx + 2, hy + 1, M.eye); }
  f.px(hx + 4, hy + 1, M.eye);
  const mo = o.mouth || "smile";
  if (mo === "o") { f.rect(hx + 2, hy + 2, 2, 2, M.mouth); f.px(hx + 3, hy + 3, M.ear); }
  else { f.hline(hx + 2, hy + 3, 2, M.mouth); }
  // brazo delantero
  if (!o.armsUp) { limb(f, sh[0] + 1, sh[1], arms[1][0], arms[1][1], M.fur, 99, M.fur, "v"); d(f, arms[1][0], arms[1][1], 1.4, 1.4, M.furLt); }
  return f;
}
const MW = [
  { legs: [[-2, 0], [2, 0]], arms: [[5, 12], [10, 12]], bob: 0 },
  { legs: [[0, 1], [0, 0]], arms: [[6, 12], [9, 12]], bob: -1 },
  { legs: [[2, 0], [-2, 0]], arms: [[9, 12], [6, 12]], bob: 0 },
  { legs: [[0, 0], [0, 1]], arms: [[8, 12], [7, 12]], bob: -1 },
];
for (const w of MW) mono.push(L(sideM(w)));   // walk_l 4-7
for (const w of MW) mono.push(R(sideM(w)));   // walk_r 8-11
const RUN = [
  { legs: [[-4, 0], [4, 0]], arms: [[5, 1], [13, 2]], bob: -1 },
  { legs: [[-1, 2], [0, 0]], arms: [[6, 2], [12, 1]], bob: -2 },
  { legs: [[4, 0], [-4, 0]], arms: [[5, 2], [13, 1]], bob: -1 },
  { legs: [[0, 0], [-1, 2]], arms: [[6, 1], [12, 2]], bob: -2 },
];
const run = (w) => sideM({ ...w, lean: 1, eyes: "huge", mouth: "o", tail: "stream", armsUp: true });
for (const w of RUN) mono.push(L(run(w)));    // run_l 12-15
for (const w of RUN) mono.push(R(run(w)));    // run_r 16-19
// disguise 20-21: peluca de hojas + bigote falso
const wig = (f, tilt) => {
  d(f, 8, 2.5, 5, 2.6, M.leaf); d(f, 3.2, 5, 1.4, 2.6, M.leaf); d(f, 12.8, 5, 1.4, 2.6, M.leaf);
  [[4, 1], [7, 0], [10, 1], [12, 3], [3, 3], [8, 2], [5, 3]].forEach(([x, y]) => f.px(x, y, M.leafLt));
  [[6, 2], [10, 3], [2, 6], [13, 6], [9, 1]].forEach(([x, y]) => f.px(x, y, M.leafDk));
  f.px(1, 5, M.leaf); f.px(14, 5, M.leaf); f.px(2, 7, M.leafDk); f.px(13, 7, M.leafDk); f.px(8, -1 + 0, M.leaf);
};
const stache = (f, tilt) => {
  f.hline(5, 7, 7, M.stache); f.hline(6, 8, 5, M.stache);
  f.px(4, 8 - (tilt ? 2 : 0), M.stache); f.px(12, 8, M.stache);
  if (tilt) f.px(4, 7, M.stache);
};
const dis = (eyes, tilt) => {
  const f = front({ eyes, mouth: "flat", arms: [[7, 12], [9, 12]], tail: tilt ? 1 : 0 });
  wig(f, tilt); stache(f, tilt);
  if (tilt) { f.px(14, 3, M.sweat); f.px(14, 4, M.sweat); f.px(14, 5, M.sweat); }
  return f;
};
mono.push(R(dis("left", 0)), R(dis("right", 1)));
// shrug 22-23
mono.push(R(front({ eyes: "big", mouth: "wavy", arms: [[2, 9], [14, 9]] })));
mono.push(R(front({ eyes: "big", mouth: "wavy", arms: [[2, 7], [14, 7]], dy: 0, headDy: 1, tail: 1 })));
// chill 24-27: sentado, gafas de sol, sonrisa de lado, un brazo detras de la cabeza
const chill = (g, dy, tail) => {
  const f = new Frame(16, 16);
  // cola
  const tp = tail ? [[4, 13], [3, 13], [2, 12], [2, 11], [2, 10], [3, 9]] : [[4, 13], [3, 13], [2, 13], [1, 12], [1, 11], [2, 10]];
  tp.forEach(([x, y]) => f.px(x, y, M.furSh)); f.px(tp[tp.length - 1][0], tp[tp.length - 1][1], M.furLt);
  // brazo derecho levantado detras de la cabeza
  limb(f, 11, 9 + dy, 13, 6 + dy, M.fur, 99, M.fur, "v"); limb(f, 13, 6 + dy, 11, 3 + dy, M.fur, 99, M.fur, "v"); d(f, 11, 3 + dy, 1.2, 1.2, M.furLt);
  // cuerpo sentado
  d(f, 8, 11 + dy, 4, 3.2, M.fur); d(f, 8, 11.5 + dy, 2.4, 2.2, M.face);
  limb(f, 5, 10 + dy, 4, 13, M.fur, 99, M.fur, "v"); d(f, 4, 13, 1.2, 1, M.furLt);   // brazo izq descansando en la rodilla
  f.rect(5, 14, 3, 1, M.furLt); f.rect(9, 14, 4, 1, M.furLt); f.px(13, 14, M.furLt); f.px(4, 14, M.furSh);
  head(f, 8, 5 + dy, { eyes: "glasses", glint: g, mouth: "smirk" });
  return f;
};
mono.push(R(chill(0, 0, 0)), R(chill(1, 0, 0)), R(chill(2, 1, 1)), R(chill(1, 0, 1)));
writeSheet("cut_cm_mono", 16, 16, mono, [
  { name: "idle", from: 0, to: 1, ms: 500, direction: "pingpong" },
  { name: "peek", from: 2, to: 3, ms: 350, direction: "pingpong" },
  { name: "walk_l", from: 4, to: 7, ms: 140 },
  { name: "walk_r", from: 8, to: 11, ms: 140 },
  { name: "run_l", from: 12, to: 15, ms: 90 },
  { name: "run_r", from: 16, to: 19, ms: 90 },
  { name: "disguise", from: 20, to: 21, ms: 400, direction: "pingpong" },
  { name: "shrug", from: 22, to: 23, ms: 400, direction: "pingpong" },
  { name: "chill", from: 24, to: 27, ms: 500, direction: "pingpong" },
]);

// ---- previews en cuadricula x6 sobre pasto (solo con PREVIEW_DIR)
if (process.env.PREVIEW_DIR) {
  const { encodePng } = await import("./png.mjs");
  const { writeFileSync, mkdirSync } = await import("node:fs");
  const { join } = await import("node:path");
  mkdirSync(process.env.PREVIEW_DIR, { recursive: true });
  for (const [name, fw, fh, fr, per] of [["cut_parcelero", 16, 26, pb, 6], ["cut_cm_mono", 16, 16, mono, 7]]) {
    const rows = Math.ceil(fr.length / per), s = new Frame(per * (fw + 2), rows * (fh + 2));
    s.rect(0, 0, s.w, s.h, P.grass);
    fr.forEach((f, i) => s.blit(f, (i % per) * (fw + 2) + 1, Math.floor(i / per) * (fh + 2) + 1));
    const p = s.scaled(name === "cut_cm_mono" ? 8 : 12);
    writeFileSync(join(process.env.PREVIEW_DIR, `${name}_grid.png`), encodePng(p.w, p.h, p.data));
  }
}

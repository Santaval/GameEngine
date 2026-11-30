// Animales de la cinematica "camisa blanca": yegua colorada, potranca y ternera.
//   node tools/tilegen/cut_animals.mjs     (PREVIEW_DIR=d para previews x4, CHECK=1 para verificar deriva)
// Cada animal se dibuja por partes (patas, cuerpo, cola, cuello, cabeza, crin) con una funcion comun `quad`,
// y el halter/cuerda es una capa aparte (`halterOverlay`) que se suma al frame base.
// Yegua y potranca miran a la izquierda; la ternera se dibuja a la izquierda y se voltea (mira a la derecha).
import { Frame, shade } from "./draw.mjs";
import { PALETTE as P, outline, mirror, writeSheet } from "./cut_shared.mjs";

const HOOF = [58, 40, 34, 255];
const EYE = [24, 18, 20, 255];
const NOSE = [70, 36, 34, 255];
const ROPE = P.halter;
const ROPE_D = P.halterShade;

/** Trazo grueso: elipses pequenas a lo largo de una recta. */
function thick(f, x0, y0, x1, y1, r, c) {
  const n = Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0), 1);
  for (let i = 0; i <= n; i++) f.ellipse(x0 + ((x1 - x0) * i) / n, y0 + ((y1 - y0) * i) / n, r, r, c);
}

/** Cabeza: craneo, hocico (hacia donde apunta `dir`), oreja, ojo, ollar. Devuelve anclas para el halter. */
function head(f, S, h) {
  const { x, y } = h;
  const k = S.head;
  const off = { fwd: [-3.2 * k, 2.6 * k], down: [-1.6 * k, 4.2 * k], up: [-4.6 * k, 0.8 * k], flat: [-4.4 * k, 1.6 * k] }[h.dir];
  const mx = Math.round(x + off[0]), my = Math.round(y + off[1]);
  const c = S.col;
  const face = S.faceCol || c.body;
  f.ellipse(x, y, 2.9 * k, 2.5 * k, face);
  thick(f, x, y, mx, my, 1.5 * k, face);
  f.ellipse(mx, my, 1.8 * k, 1.5 * k, S.muzzleCol || c.light);
  f.px(mx - 1, my, NOSE);
  f.px(Math.round(x - 0.5 * k), Math.round(y - 0.6 * k), EYE);
  // oreja
  const e = h.earBack ? 1 : 0;
  f.rect(Math.round(x + 1 * k), Math.round(y - 3 * k) + e, 2, 2, c.shade);
  f.px(Math.round(x + 1 * k), Math.round(y - 3 * k) + e, c.body);
  return { x, y, mx, my };
}

/** Cuello: del hombro a la nuca, y crin encima. */
function neck(f, S, from, h) {
  const c = S.col;
  thick(f, from[0], from[1], h.x + 1, h.y + 1, S.neckW, c.body);
  // sombra bajo el cuello
  thick(f, from[0] + 1, from[1] + 2, h.x + 2, h.y + 2, S.neckW * 0.55, c.shade);
}
function mane(f, S, from, h) {
  const c = S.col;
  if (S.brush) {
    // crin de cepillo: pelitos parados a lo largo de la cresta
    const n = 6;
    for (let i = 0; i <= n; i++) {
      const x = Math.round(h.x + 1 + ((from[0] - h.x - 1) * i) / n), y = Math.round(h.y - 1 + ((from[1] - h.y - 1) * i) / n);
      f.px(x + 1, y - 2, c.mane);
      f.px(x, y - 1, c.mane);
      f.px(x + 1, y - 1, c.mane);
    }
  } else {
    thick(f, h.x + 1, h.y - 2, from[0] + 1, from[1] - 2, 0.6, c.mane);
        f.px(h.x - 1, h.y - 2, c.mane); // flequillo
    f.px(h.x, h.y - 3, c.mane);
  }
}

/** Cola: cuelga desde la grupa; `sw` la balancea. */
function tail(f, S, a, sw) {
  const c = S.col;
  const [x0, y0] = a;
  const L = S.tailLen;
  const ex = x0 + 2 + sw, ey = y0 + L;
  thick(f, x0, y0, ex, ey, 0.9, c.mane);
  thick(f, x0, y0 + 1, ex + 1, ey - 1, 0.6, c.mane);
  f.px(ex, ey + 1, c.mane);
}

/** Pata: muslo, caña y casco. `bend` dobla la rodilla hacia adelante (izquierda). */
function leg(f, S, x, top, bottom, far, bend = 0) {
  const c = S.col;
  const body = far ? c.shade : c.body;
  const w = S.legW;
  const mid = Math.round((top + bottom) / 2);
  f.rect(x, top, w + 1, mid - top + 1, body);
  f.rect(x + (bend ? -bend : 0) + (bend ? 0 : 0), mid, w, bottom - mid - 1, body);
  f.rect(x - (bend ? bend : 0), bottom - 1, w + 1, 1, far ? shade(HOOF, 0.9) : HOOF);
  if (!far) f.px(x, top + 1, c.light);
}

function foldedLeg(f, S, x, y, len, far) {
  const c = S.col;
  f.rect(x, y, len, S.legW, far ? c.shade : c.body);
  f.rect(x - 1, y, 1, S.legW, HOOF);
}

/**
 * Cuadrupedo completo. P:
 *  head {x,y,dir,earBack}, neckFrom [x,y], breath (+-1), tailSw, lying (0 parado, 1 rodillas, 2 echado), dy (baja el cuerpo), lean (desplaza el cuerpo)
 */
function quad(S, p0) {
  const ox = S.ox || 0, oy = S.oy || 0;
  const p = { ...p0, head: { ...p0.head, x: p0.head.x + ox, y: p0.head.y + oy }, neckFrom: [p0.neckFrom[0] + ox, p0.neckFrom[1] + oy] };
  const f = new Frame(S.w, S.h);
  const c = S.col;
  const lying = p.lying || 0;
  const dy = p.dy || 0;
  const cx = S.cx + (p.lean || 0);
  const by = S.cy + dy + (lying === 2 ? S.liePad : lying === 1 ? S.liePad * 0.5 : 0);
  const ry = S.ry + (p.breath || 0) * 0.6;
  const gnd = S.ground;
  const legTop = Math.round(by + ry - 2);
  const [fN, fF, rN, rF] = S.legs.map((x) => x + (p.lean || 0));

  // patas lejanas
  if (lying === 0) {
    leg(f, S, fF, legTop, gnd, true, p.fBend || 0);
    leg(f, S, rF, legTop, gnd, true);
  } else if (lying === 1) {
    leg(f, S, rF, legTop, gnd, true);
  }
  tail(f, S, [cx + S.rx - 1, Math.round(by - ry + 2)], lying === 2 ? 0 : p.tailSw || 0);
  // cuerpo
  f.ellipse(cx, by, S.rx, ry, c.body);
  f.ellipse(cx + 1, by + ry * 0.55, S.rx - 1.5, ry * 0.5, c.shade);
  f.ellipse(cx - 1, by - ry * 0.5, S.rx - 2.5, ry * 0.4, c.light);
  f.ellipse(cx + S.rx - 3, by, 2.6, ry - 0.5, c.body); // grupa
  f.ellipse(cx + S.rx - 3.5, by - 1, 1.8, ry * 0.5, c.light);
  // patas cercanas
  if (lying === 0) {
    leg(f, S, fN, legTop, gnd, false, p.fBend || 0);
    leg(f, S, rN, legTop, gnd, false);
  } else if (lying === 1) {
    leg(f, S, fN, legTop, gnd, false);
    leg(f, S, rN, legTop, gnd, false);
  } else {
    foldedLeg(f, S, fN - 3, gnd - S.legW, 7, false);
    f.ellipse(cx + S.rx - 4, gnd - 2, 3.4, 2, c.body); // anca doblada
    f.rect(cx + S.rx - 8, gnd - 1, 6, 1, c.shade);
    f.px(cx + S.rx - 9, gnd - 1, HOOF);
  }
  // cuello, cabeza, crin
  neck(f, S, p.neckFrom, p.head);
  const anc = head(f, S, p.head);
  mane(f, S, p.neckFrom, p.head);
  return { f, anc, by, cx };
}

/** Halter: nariguera, cabezada y cuerda (gamarron). `rope` define como cae la cuerda. */
function halterOverlay(S, anc, rope) {
  const f = new Frame(S.w, S.h);
  const { x, y, mx, my } = anc;
  // nariguera
  f.rect(mx - 1, my - 1, 3, 1, ROPE);
  f.rect(mx - 1, my + 1, 3, 1, ROPE_D);
  f.px(mx + 1, my, ROPE);
  // cabezada: mejilla a la nuca
  f.line(mx + 1, my - 1, x + 1, y - 2, ROPE);
  f.px(x, y + 1, ROPE_D);
  f.line(mx + 1, my + 1, x + 1, y + 1, ROPE_D);
  // cuerda
  let [rx, ry] = [mx, my + 2];
  for (const [dx, dy] of rope) {
    f.line(rx, ry, rx + dx, ry + dy, ROPE);
    rx += dx;
    ry += dy;
    f.px(rx, ry, ROPE_D);
  }
  return f;
}

function compose(base, overlay) {
  const f = new Frame(base.f.w, base.f.h);
  f.blit(base.f, 0, 0);
  if (overlay) f.blit(overlay, 0, 0);
  return outline(f);
}

/* ------------------------------------------------------------------ yegua */
const MARE = {
  w: 40, h: 28, cx: 25, cy: 11, rx: 10, ry: 4.5, ground: 26, liePad: 8, head: 1.3, neckW: 2.7, legW: 2, tailLen: 11, ox: 3, oy: 0,
  legs: [15, 18, 33, 30],
  col: { body: P.mare, shade: P.mareShade, light: P.mareLight, mane: P.mane },
  muzzleCol: P.mareLight,
};

function mare(pose) {
  const standNeck = [14, 9];
  const poses = {
    stand0: { head: { x: 7, y: 7, dir: "fwd" }, neckFrom: standNeck, tailSw: 0 },
    stand1: { head: { x: 7, y: 8, dir: "fwd", earBack: 1 }, neckFrom: standNeck, tailSw: 1, breath: 1 },
    drink0: { head: { x: 6, y: 20, dir: "down" }, neckFrom: [13, 11], tailSw: 0, fBend: 0 },
    drink1: { head: { x: 6, y: 21, dir: "down" }, neckFrom: [13, 11], tailSw: 1 },
    drink2: { head: { x: 6, y: 21, dir: "down" }, neckFrom: [13, 11], tailSw: 2, breath: 1 },
    drink3: { head: { x: 6, y: 20, dir: "down", earBack: 1 }, neckFrom: [13, 11], tailSw: 1 },
    up0: { head: { x: 6, y: 3, dir: "up" }, neckFrom: [13, 9], tailSw: 0, breath: 1 },
    up1: { head: { x: 5, y: 4, dir: "up", earBack: 1 }, neckFrom: [13, 9], tailSw: 1 },
    lie0: { head: { x: 7, y: 8, dir: "fwd" }, neckFrom: [13, 11], lying: 1, tailSw: 1 },
    lie1: { head: { x: 7, y: 12, dir: "fwd" }, neckFrom: [13, 17], lying: 2, tailSw: 0 },
    lie2: { head: { x: 7, y: 17, dir: "flat" }, neckFrom: [13, 18], lying: 2 },
    sleep0: { head: { x: 8, y: 21, dir: "down", earBack: 1 }, neckFrom: [13, 18], lying: 2 },
    sleep1: { head: { x: 8, y: 21, dir: "down", earBack: 1 }, neckFrom: [13, 18], lying: 2, breath: 1 },
  };
  return quad(MARE, poses[pose]);
}
const noRope = [[-1, 4], [-3, 1]];
const mareFrames = [];
const mk = (pose, rope) => {
  const b = mare(pose);
  mareFrames.push(compose(b, rope ? halterOverlay(MARE, b.anc, rope) : null));
};
// 0-1 stand, 2-5 drink, 6-7 head_up
["stand0", "stand1", "drink0", "drink1", "drink2", "drink3", "up0", "up1"].forEach((p) => mk(p));
// 8-9 stand_halter, 10-11 head_up_halter
mk("stand0", [[0, 4], [-1, 2], [-1, 1]]);
mk("stand1", [[0, 4], [-1, 2], [-1, 1]]);
mk("up0", [[-1, 5], [-1, 4], [-3, 1]]);
mk("up1", [[-1, 5], [-1, 4], [-3, 1]]);
// 12-14 lie_down, 15-16 sleep
["lie0", "lie1", "lie2", "sleep0", "sleep1"].forEach((p) => mk(p));
// 17-18 sleep_halter
mk("sleep0", [[-1, 2], [-2, 1], [-3, 0]]);
mk("sleep1", [[-1, 2], [-2, 1], [-3, 0]]);
void noRope;

writeSheet("cut_yegua", 40, 28, mareFrames, [
  { name: "stand", from: 0, to: 1, direction: "pingpong", ms: 500 },
  { name: "drink", from: 2, to: 5, direction: "pingpong", ms: 350 },
  { name: "head_up", from: 6, to: 7, direction: "forward", ms: 400 },
  { name: "stand_halter", from: 8, to: 9, direction: "forward", ms: 500 },
  { name: "head_up_halter", from: 10, to: 11, direction: "forward", ms: 400 },
  { name: "lie_down", from: 12, to: 14, direction: "oneshot", ms: 250 },
  { name: "sleep", from: 15, to: 16, direction: "pingpong", ms: 700 },
  { name: "sleep_halter", from: 17, to: 18, direction: "forward", ms: 700 },
]);

/* --------------------------------------------------------------- potranca */
const FOAL = {
  w: 28, h: 22, cx: 16, cy: 8, rx: 5.5, ry: 2.9, ground: 20, liePad: 7, head: 0.9, neckW: 1.5, legW: 1, tailLen: 7, brush: true,
  legs: [11, 13, 19, 21],
  col: { body: P.foal, shade: shade(P.foal, 0.74), light: shade(P.foal, 1.18), mane: shade(P.mane, 1.5) },
  muzzleCol: shade(P.foal, 1.25),
};
function foal(pose) {
  const poses = {
    stand0: { head: { x: 6, y: 4, dir: "fwd" }, neckFrom: [11, 6], tailSw: 0 },
    stand1: { head: { x: 6, y: 5, dir: "fwd", earBack: 1 }, neckFrom: [11, 6], tailSw: 1, breath: 1 },
    nuz0: { head: { x: 5, y: 7, dir: "fwd" }, neckFrom: [11, 7], tailSw: 0 },
    nuz1: { head: { x: 4, y: 6, dir: "up", earBack: 1 }, neckFrom: [11, 7], tailSw: 1 },
    lie0: { head: { x: 6, y: 8, dir: "fwd" }, neckFrom: [11, 10], lying: 1, tailSw: 0 },
    lie1: { head: { x: 6, y: 11, dir: "fwd" }, neckFrom: [11, 14], lying: 2 },
    sleep0: { head: { x: 7, y: 16, dir: "down", earBack: 1 }, neckFrom: [11, 14], lying: 2 },
    sleep1: { head: { x: 7, y: 16, dir: "down", earBack: 1 }, neckFrom: [11, 14], lying: 2, breath: 1 },
  };
  return quad(FOAL, poses[pose]);
}
const foalFrames = ["stand0", "stand1", "nuz0", "nuz1", "lie0", "lie1", "sleep0", "sleep1"].map((p) => compose(foal(p)));
writeSheet("cut_potranca", 28, 22, foalFrames, [
  { name: "stand", from: 0, to: 1, direction: "forward", ms: 500 },
  { name: "nuzzle", from: 2, to: 3, direction: "forward", ms: 400 },
  { name: "lie_down", from: 4, to: 5, direction: "oneshot", ms: 300 },
  { name: "sleep", from: 6, to: 7, direction: "forward", ms: 700 },
]);

/* ---------------------------------------------------------------- ternera */
// Dibujada mirando a la izquierda; al final se voltea. La cuerda sale por la derecha (queda a la izquierda).
const CALF = {
  w: 24, h: 16, cx: 13, cy: 6.5, rx: 5.5, ry: 3, ground: 14, liePad: 0, head: 0.8, neckW: 1.5, legW: 1, tailLen: 5,
  legs: [7, 9, 17, 19],
  col: { body: P.calfSpot, shade: shade(P.calfSpot, 0.72), light: shade(P.calfSpot, 1.25), mane: shade(P.calfSpot, 0.5) },
  faceCol: P.calf,
  muzzleCol: [226, 186, 176, 255],
};
function calfBase(pose) {
  const poses = {
    idle0: { head: { x: 5, y: 5, dir: "fwd" }, neckFrom: [8, 6], tailSw: 0 },
    idle1: { head: { x: 5, y: 6, dir: "fwd", earBack: 1 }, neckFrom: [8, 6], tailSw: 1, breath: 1 },
    graze0: { head: { x: 4, y: 11, dir: "down" }, neckFrom: [8, 7], tailSw: 0 },
    graze1: { head: { x: 4, y: 11, dir: "down", earBack: 1 }, neckFrom: [8, 7], tailSw: 1 },
    pull0: { head: { x: 4, y: 5, dir: "up" }, neckFrom: [8, 6], lean: 1, tailSw: 1 },
    pull1: { head: { x: 4, y: 6, dir: "up", earBack: 1 }, neckFrom: [8, 6], lean: 2, tailSw: 2, breath: 1 },
    tied0: { head: { x: 5, y: 6, dir: "fwd" }, neckFrom: [8, 6], tailSw: 0 },
    tied1: { head: { x: 5, y: 7, dir: "fwd", earBack: 1 }, neckFrom: [8, 6], tailSw: 1, breath: 1 },
    moo0: { head: { x: 4, y: 3, dir: "up" }, neckFrom: [8, 6], tailSw: 1, breath: 1 },
    moo1: { head: { x: 4, y: 4, dir: "up", earBack: 1 }, neckFrom: [8, 6], tailSw: 0 },
  };
  return quad(CALF, poses[pose]);
}
/** Cuerda que sale del hocico por encima del lomo hacia el borde derecho (izquierdo tras voltear). */
function calfRope(b, kind) {
  const f = new Frame(CALF.w, CALF.h);
  const { x, y, mx, my } = b.anc;
  f.rect(mx - 1, my, 3, 1, ROPE);
  f.line(mx + 1, my - 1, x + 1, y - 1, ROPE_D);
  const sx = x + 1, sy = y - 2;
  if (kind === "taut") {
    f.line(sx, sy, CALF.w - 1, 1, ROPE);
  } else {
    // floja: cuelga con una panza
    f.line(sx, sy, 12, 3, ROPE);
    f.line(12, 3, 17, 6, ROPE);
    f.line(17, 6, CALF.w - 1, 4, ROPE);
  }
  return f;
}
const calfPoses = [["idle0"], ["idle1"], ["graze0"], ["graze1"], ["pull0", "taut"], ["pull1", "taut"], ["tied0", "slack"], ["tied1", "slack"], ["moo0"], ["moo1"]];
const calfFrames = calfPoses.map(([p, rope]) => {
  const b = calfBase(p);
  return mirror(compose(b, rope ? calfRope(b, rope) : null));
});
writeSheet("cut_ternera", 24, 16, calfFrames, [
  { name: "idle", from: 0, to: 1, direction: "forward", ms: 500 },
  { name: "graze", from: 2, to: 3, direction: "forward", ms: 450 },
  { name: "pull", from: 4, to: 5, direction: "forward", ms: 250 },
  { name: "tied", from: 6, to: 7, direction: "forward", ms: 600 },
  { name: "moo", from: 8, to: 9, direction: "oneshot", ms: 300 },
]);

// Preview opcional: rejilla de frames a x6 (GRID_DIR=d), solo para revisar a ojo.
if (process.env.GRID_DIR) {
  const { writeFileSync, mkdirSync } = await import("node:fs");
  const { encodePng } = await import("./png.mjs");
  mkdirSync(process.env.GRID_DIR, { recursive: true });
  const grid = (name, frames, cols) => {
    const fw = frames[0].w, fh = frames[0].h, rows = Math.ceil(frames.length / cols);
    const g = new Frame(fw * cols, fh * rows);
    g.rect(0, 0, g.w, g.h, P.grass);
    frames.forEach((fr, i) => g.blit(fr, (i % cols) * fw, Math.floor(i / cols) * fh));
    const s = g.scaled(6);
    writeFileSync(`${process.env.GRID_DIR}/${name}.png`, encodePng(s.w, s.h, s.data));
  };
  grid("yegua", mareFrames, 4);
  grid("potranca", foalFrames, 4);
  grid("ternera", calfFrames, 4);
}

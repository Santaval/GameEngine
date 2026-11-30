// Mapa del mundo para la pantalla de mapa (scripts/worldmap.lua).
//   node tools/tilegen/map_zona1.mjs   escribe sprites/map_zona1.png
// Renderiza la zona 1 completa (de dia, con techos) y la reduce 8x por promedio de cajas:
// 9280x2992 px de mundo -> 1160x374 px (1 px de mapa = 8 px de mundo = 1/2 tile). Atenua un poco
// los colores para que los marcadores resalten. Se regenera tras cambiar el mapa (make tiles).
import { writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { encodePng } from "./png.mjs";
import { Frame } from "./draw.mjs";
import { renderZona1 } from "./zona1_map.mjs";

const HERE = dirname(fileURLToPath(import.meta.url));
const K = 8;

const src = renderZona1({ night: false, roofs: true });
const w = Math.floor(src.w / K), h = Math.floor(src.h / K);
const out = new Frame(w, h);
for (let y = 0; y < h; y++) {
  for (let x = 0; x < w; x++) {
    let r = 0, g = 0, b = 0;
    for (let j = 0; j < K; j++) for (let i = 0; i < K; i++) {
      const c = src.get(x * K + i, y * K + j);
      r += c[0]; g += c[1]; b += c[2];
    }
    const n = K * K, f = 0.85;
    out.set(x, y, [Math.round(r / n * f), Math.round(g / n * f), Math.round(b / n * f), 255]);
  }
}
const file = join(HERE, "..", "..", "sprites", "map_zona1.png");
writeFileSync(file, encodePng(out.w, out.h, out.data));
console.log(`map_zona1.png ${w}x${h} (mundo ${src.w}x${src.h})`);

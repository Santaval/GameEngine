#!/bin/sh
# Codifica los frames grabados por `make record` (recordings/<leyenda>/) a mp4 con ffmpeg.
# Uso: games/quebrada/tools/export_story_mp4.sh <leyenda> [salida.mp4]
# Corre desde la raiz del repo. Necesita ffmpeg en el PATH (no se instala solo).
set -eu

legend="${1:?uso: $0 <leyenda> [salida.mp4]}"
dir="recordings/$legend"
out="${2:-$dir/$legend.mp4}"

[ -f "$dir/meta.txt" ] || { echo "No hay grabacion en $dir (corre: make record LEGEND=$legend)"; exit 1; }
command -v ffmpeg >/dev/null 2>&1 || { echo "ffmpeg no esta instalado (brew install ffmpeg)"; exit 1; }

fps=$(sed -n 's/^fps=//p' "$dir/meta.txt")
audio=$(sed -n 's/^audio=//p' "$dir/meta.txt")
[ -f "$audio" ] || { echo "No se encuentra el audio: $audio"; exit 1; }

# yuv420p + dimensiones pares para que lo abra cualquier reproductor; -shortest corta al mas corto
ffmpeg -y -framerate "$fps" -i "$dir/frames/frame_%06d.png" -i "$audio" \
  -c:v libx264 -preset slow -crf 18 -pix_fmt yuv420p \
  -c:a aac -b:a 192k -shortest -movflags +faststart "$out"
echo "Listo: $out"

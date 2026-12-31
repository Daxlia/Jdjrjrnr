#!/bin/sh
# Ricompila la versione web in public/game/ziveta (uso: GODOT=/percorso/godot tools/build_web.sh)
set -e
cd "$(dirname "$0")/.."
OUT=public/game/ziveta
rm -rf $OUT && mkdir -p $OUT
${GODOT:-godot} --headless --import
${GODOT:-godot} --headless --export-release Web $OUT/index.html
gzip -9 -n -c $OUT/index.wasm > $OUT/index.wasm.bin && rm $OUT/index.wasm
cp web/manifest.json web/sw.js $OUT/
printf '/ /game/ziveta/ 302\n' > public/_redirects

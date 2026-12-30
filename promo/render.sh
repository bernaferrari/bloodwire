#!/bin/bash
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"
bash promo/capture.sh
bash macos/build-icon.sh
cp out/Bloodwire.png out/film/shots/icon.png
(cd promo/film && blood build -o "$root/out/film/movie")
cd out/film
mkdir -p frames
npm install --prefix raster @resvg/resvg-js@2.6.2 --no-audit --no-fund
./movie frames
node "$root/promo/raster.cjs" 60
bash "$root/promo/encode.sh" ${SCORE:+"$SCORE"}

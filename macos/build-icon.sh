#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p out/Bloodwire.iconset
(cd macos/icon && blood run --release)
mv macos/icon/Bloodwire.png out/Bloodwire.png
for size in 16 32 128 256 512; do
  for scale in 1 2; do
    pixels=$((size * scale))
    suffix=""
    if [[ $scale == 2 ]]; then suffix="@2x"; fi
    sips -z "$pixels" "$pixels" out/Bloodwire.png --out "out/Bloodwire.iconset/icon_${size}x${size}${suffix}.png" >/dev/null
  done
done
iconutil --convert icns out/Bloodwire.iconset -o out/Bloodwire.icns

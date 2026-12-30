#!/bin/bash
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"
mkdir -p out/film/shots
work=$(mktemp -d "$root/out/film/capture.XXXXXX")
trap 'rm -rf "$work"' EXIT
cp -R package.blood package.lock src "$work/"
# Advance the unmodified simulator in a disposable copy of the native editor.
python3 - "$work/src/main.blood" <<'PY'
from pathlib import Path
import sys
main = Path(sys.argv[1])
source = main.read_text()
marker = 'if mode=="Trace" || mode=="Cursors" {'
assert source.count(marker) == 1
main.write_text(source.replace(marker, '''if mode.starts_with("Tick") {
            a.pane=1
            for _ in 0..(std.num.parse_u64(mode[4..mode.len()]) ?? 0) { a.advance() }
        } else ''' + marker))
PY
(cd "$work" && blood build -o capture)
for id in 5 8 4; do
  for tick in {0..16}; do
    "$work/capture" --mac-layout --theme Blood --example "$id" --view "Tick$tick" --render "out/film/shots/$id-$tick.png"
  done
done

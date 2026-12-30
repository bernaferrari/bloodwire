#!/bin/bash
# Regenerate the README and gallery using the editor's native headless renderer.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p docs/images
capture() {
  local name="$1" example="$2" theme="$3" view="$4"
  shift 4
  ./out/Bloodwire --example "$example" --theme "$theme" --view "$view" \
    --render "docs/images/$name.png" "$@"
}

capture editor      0  Blood  ""
capture examples    5  Blood  Examples --compact
capture themes      0  Violet "Color theme" --compact
capture quick       0  Blood  "Quick add" --compact
capture network     0  Ocean  Signal --compact
capture tunnels     14 Blood  ""
capture explain     0  Ocean  "Explain signal" --compact
capture bus         2  Mint   Part
capture replacement 0  Copper "Replace component" --compact
capture bench       0  Blood  "Test failure" --compact
capture live        1  Violet Live
capture builder     1  Mint   "Build from table" --compact
capture chip        1  Violet "Chip appearance" --compact
capture map         1  Mint   Map
capture trace       8  Blood  Trace
capture overview    8  Ocean  Overview
capture replay      8  Blood  Replay
capture memory      7  Copper "Memory viewer" --compact
capture timing      0  Copper "Gate timing" --compact
capture fpga        1  Ocean  "FPGA export" --compact
capture puzzle      0  Violet Puzzle
capture terminal    0  Mint   Terminal --compact
capture vhdl        0  Ocean  VHDL --compact

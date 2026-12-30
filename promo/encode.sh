#!/bin/bash
set -euo pipefail
film=$(cd "$(dirname "$0")" && pwd)
source=(-f lavfi -i anullsrc=r=48000:cl=stereo)
audio=(-c:a aac -b:a 256k -ar 48000 -t 32)
if [[ $# -gt 0 ]]; then
  source=(-i "$1")
  audio+=(-af "volume=1dB,afade=t=out:st=31.6:d=0.4")
fi
node "$film/raster.cjs" | ffmpeg -hide_banner -loglevel warning -stats -y \
  -f rawvideo -pixel_format rgba -video_size 1920x1080 -framerate 30 -i - "${source[@]}" -map 0:v -map 1:a \
  -vf "scale=out_color_matrix=bt709:out_range=tv,format=yuv420p" \
  -c:v libx264 -threads 5 -preset fast -crf 15 -colorspace bt709 -color_trc bt709 -color_primaries bt709 \
  "${audio[@]}" \
  -metadata title="Bloodwire vs Logisim-evolution | Native circuit simulation in Blood" \
  -movflags +faststart bloodwire.mp4
test "$(ffprobe -v error -select_streams v:0 -show_entries stream=nb_frames -of csv=p=0 bloodwire.mp4)" = 960

# Bloodwire benchmark film

[The 32-second edit](film/cut.blood) shows three clocked circuits. The Tiny CPU shot at 0:18 follows the Run clock to the program counter and accumulator. Blue arrows follow the clock wire along the bottom of the board. Red arrows follow the feedback wire across the top. The four-bit accumulator feeds both the hexadecimal display and the next calculation.

## What was measured

The [raw data](measurements.json) comes from the native engine at [1af97ae](https://github.com/bernaferrari/bloodwire/commit/1af97ae94adc36c989cdb9b27d20f52725be44ae), before the rename. The original project name appears in the revision field. The app on screen uses the current Bloodwire interface. The timings are historical and cover the simulation loop only.

| Circuit | Output pins | Native Blood | Logisim-evolution 4.1.0 | Speedup | Trial range |
| --- | ---: | ---: | ---: | ---: | ---: |
| Pixel Heart | 64 | 19.22 ms | 332.32 ms | 17.3× | 17.3–23.5× |
| Tiny CPU | 1 | 1.86 ms | 78.17 ms | 42.1× | 41.2–44.2× |
| Light Chaser | 4 | 2.12 ms | 30.34 ms | 14.3× | 11.2–27.0× |

Both engines ran the same three exported circuits with the displays replaced by output pins. A separate pass compared the 69 outputs at reset and after each of 16,384 edges. All 1,130,565 values matched in each trial. The hashes identify the files and traces used.

Each process ran five warmups and seven measured repetitions. Each reported time is the median of three process medians. The speedups use the unrounded times. The animated bars replay those medians in slow motion. Loading, reset, rendering, tracing, startup and compilation were outside the timer.

These runs shared a busy Apple M2 Max with other jobs. The trial ranges show the variation, especially on the shorter workloads. Results apply to these circuits and versions only. The raw data includes the Blood and Java versions.

## Render locally

Use Apple silicon macOS, Blood 0.0.26 with the package dependencies fetched, Python 3, Node.js, npm, FFmpeg and ffprobe. Install SF Pro Display Bold and JetBrains Mono NL Medium at the paths in [raster.cjs](raster.cjs). Run from the repository root.

```sh
bash promo/render.sh
```

To include a local soundtrack, set `SCORE` to an absolute audio path before rendering. The default is silent. Frames, captures, generated icons and the finished `out/film/bloodwire.mp4` stay in the ignored build folder.

[Capture](capture.sh) builds a temporary copy of the editor with a frame-stepping option. Each capture uses the native simulator. [Blood](film/art.blood) draws and animates the matrix, wiring, captions, camera and chart across 960 SVG frames. The rasterizer resolves the captures and fonts, then [FFmpeg](encode.sh) encodes 1920 × 1080 H.264 at 30 fps with stereo AAC. Rendering the edit leaves the recorded timings unchanged.

After a render, preview a single frame from the repository root.

```sh
(cd out/film && node ../../promo/raster.cjs 540)
```

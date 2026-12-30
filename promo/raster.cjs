// Rasterization only. Blood has already drawn and timed every frame.
const fs = require("node:fs");
const path = require("node:path");
const { once } = require("node:events");
const { renderAsync } = require(path.resolve("raster/node_modules/@resvg/resvg-js"));
const font = {
  loadSystemFonts: false,
  fontFiles: [
    "/Library/Fonts/SF-Pro-Display-Bold.otf",
    path.join(process.env.HOME, "Library/Fonts/JetBrainsMonoNL-Medium.ttf"),
  ],
  defaultFontFamily: "SF Pro Display",
};
const images = new Map();
const preview = process.argv.slice(2);
const frames = preview.length ? preview : Array.from({ length: 960 }, (_, i) => i);
function draw(frame) {
  const svg = fs
    .readFileSync("frames/" + frame + ".svg", "utf8")
    .replace(/xlink:href='(shots\/[\w-]+\.png)'/g, (_, file) => {
      if (!images.has(file)) images.set(file, fs.readFileSync(file).toString("base64"));
      return "xlink:href='data:image/png;base64," + images.get(file) + "'";
    });

  return renderAsync(svg, { font });
}

async function render() {
  for (let i = 0; i < frames.length; i += 4) {
    const batch = frames.slice(i, i + 4);
    const pictures = await Promise.all(batch.map(draw));
    for (const [index, picture] of pictures.entries()) {
      if (preview.length) {
        fs.writeFileSync("still" + batch[index] + ".png", picture.asPng());
      } else if (!process.stdout.write(picture.pixels)) {
        await once(process.stdout, "drain");
      }
    }
  }
}
render().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});

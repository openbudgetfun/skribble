// Draws a spring garden with skribble's own colours, as one web page:
//
//   node example/garden.mjs > garden.html
//   node example/garden.mjs --night > garden-night.html
//
// Every line comes from `sketch()`. The same shapes work in <Sketch> from
// @skribble.dev/react, react-native, vue, and svelte.
import { sketch, toSvgString } from "@skribble.dev/rough";
import { skribbleFontHead, skribbleFontStack } from "@skribble.dev/rough/font";
import { mixColors, skribblePalette, skribbleTheme } from "@skribble.dev/rough/theme";

const night = process.argv.includes("--night");
const theme = skribbleTheme({ appearance: night ? "dark" : "light" });
const [width, height] = [1000, 420];

const paths = [];
let seed = 1;
const draw = (shape, options) => paths.push(...sketch(shape, { seed: seed++, ...options }).paths);

// A hill: washed in down to the bottom edge, then inked along its ridge.
const hill = (points, fill) => {
  const ridge = smooth(points);
  draw(
    { type: "polygon", points: [[-20, height + 20], ...ridge, [width + 20, height + 20]] },
    { fill, fillStyle: "solid", stroke: "none", roughness: 0 },
  );
  draw({ type: "curve", points: ridge }, { stroke: night ? skribblePalette.mint : theme.ink, strokeWidth: 1.6 });
};

// The points a soft line passes through, easing from one height to the next.
const smooth = (points) =>
  points.slice(1).flatMap(([x2, y2], i) => {
    const [x1, y1] = points[i];
    return Array.from({ length: 6 }, (_, step) => {
      const t = step / 5;
      return [x1 + (x2 - x1) * t, y1 + ((y2 - y1) * (1 - Math.cos(Math.PI * t))) / 2];
    });
  });

// The colours of things that stand in the garden have a dark outline, day and
// night, so they stay bright.
const bright = (fill, strokeWidth = 1.5) => ({ fill, fillStyle: "solid", stroke: skribblePalette.ink, strokeWidth });

const leaf = (x, y, length, side) => {
  const edge = [0, 0.3, 0.62, 1].map((t) => [t, Math.sin(Math.PI * t) * 0.24]);
  const points = [...edge, ...edge.slice(1, 3).reverse().map(([t, bulge]) => [t, -bulge])].map(([t, bulge]) => [
    x + side * length * (t * 0.9 - bulge * 0.4),
    y - length * (t * 0.45 + bulge * 0.9),
  ]);
  draw({ type: "polygon", points }, { ...bright(skribblePalette.mint, 1.2), roughness: 0.4 });
};

const flower = (x, y, size, wash, tall = 3.2) => {
  const top = y - size * tall;
  const stem = night ? skribblePalette.mint : theme.ink;
  draw({ type: "curve", points: [[x, y], [x + 4, (y + top) / 2], [x, top]] }, { stroke: stem, strokeWidth: 2 });
  leaf(x + 2, y - size * 0.7, size * 1.1, x % 2 ? 1 : -1);
  for (let petal = 0; petal < 5; petal++) {
    const turn = (petal / 5) * Math.PI * 2 - Math.PI / 2;
    const [px, py] = [x + Math.cos(turn) * size * 0.62, top + Math.sin(turn) * size * 0.62];
    draw({ type: "circle", x: px, y: py, diameter: size * 0.86 }, bright(wash));
  }
  const heart = wash === skribblePalette.sunshine ? skribblePalette.bubblegum : skribblePalette.sunshine;
  draw({ type: "circle", x, y: top, diameter: size * 0.62 }, bright(heart));
};

const chick = (x, y) => {
  const { ink, sunshine, tangerine, bubblegum } = skribblePalette;
  for (const foot of [-10, 10]) {
    draw({ type: "line", x1: x + foot, y1: y - 14, x2: x + foot, y2: y }, { stroke: night ? tangerine : ink, strokeWidth: 2.4 });
  }
  draw({ type: "ellipse", x, y: y - 40, width: 74, height: 66 }, bright(sunshine, 2));
  draw({ type: "curve", points: [[x - 28, y - 42], [x - 18, y - 26], [x - 4, y - 38]] }, { stroke: ink, strokeWidth: 2 });
  draw({ type: "polygon", points: [[x + 33, y - 50], [x + 50, y - 43], [x + 34, y - 36]] }, bright(tangerine));
  draw({ type: "circle", x: x + 18, y: y - 50, diameter: 6 }, { ...bright(ink), stroke: "none" });
  draw({ type: "ellipse", x: x + 12, y: y - 36, width: 13, height: 8 }, { ...bright(bubblegum), stroke: "none" });
};

// The sun, or the moon: the same circle with a bite of night sky.
const sky = theme.tint(theme.accentAt(night ? 4 : 1));
const [sunX, sunY] = [770, 306];
const flat = (fill) => ({ fill, fillStyle: "solid", stroke: "none" });
const halo = [0.3, 0.6].map((amount) => mixColors(night ? skribblePalette.grape : theme.paper, sky, night ? amount / 2 : amount));
halo.forEach((fill, i) => draw({ type: "circle", x: sunX, y: sunY - (night ? 30 : 0), diameter: 230 - i * 70 }, flat(fill)));
if (night) {
  draw({ type: "circle", x: sunX, y: sunY - 30, diameter: 84 }, flat(skribblePalette.sunshine));
  draw({ type: "circle", x: sunX + 24, y: sunY - 40, diameter: 74 }, flat(halo[1]));
} else {
  draw({ type: "circle", x: sunX, y: sunY, diameter: 104 }, theme.action(skribblePalette.sunshine));
  for (let ray = 1; ray < 8; ray++) {
    const turn = Math.PI + (ray / 8) * Math.PI;
    const [x1, x2] = [64, 80].map((reach) => sunX + Math.cos(turn) * reach);
    const [y1, y2] = [64, 80].map((reach) => sunY + Math.sin(turn) * reach);
    draw({ type: "line", x1, y1, x2, y2 }, { stroke: skribblePalette.sunshine, strokeWidth: 5 });
  }
}

const grass = night ? "#007668" : mixColors(skribblePalette.mint, skribblePalette.sunshine, 0.66);
hill([[-20, 300], [240, 268], [520, 312], [800, 288], [1020, 262]], theme.tint(skribblePalette.aqua));
hill([[-20, 322], [280, 344], [600, 318], [1020, 350]], mixColors(grass, theme.tint(skribblePalette.aqua), 0.5));
hill([[-20, 386], [340, 366], [700, 392], [1020, 372]], grass);
for (const [i, [x, y, size, tall]] of [
  [48, 392, 21, 3.6], [232, 372, 15, 3], [335, 398, 20, 3.4], [452, 380, 14, 2.6], [561, 402, 22, 3.7],
  [668, 384, 15, 2.8], [861, 398, 17, 3], [948, 392, 22, 3.8],
].entries()) {
  flower(x, y, size, theme.accentAt(i), tall);
}
chick(136, 400);

// Four cards, one for each way to fill a shape.
const { bubblegum, cobalt, grape, tomato } = skribblePalette;
const labels = [];
for (const [i, [fillStyle, fill]] of Object.entries({
  solid: bubblegum,
  hachure: cobalt,
  "cross-hatch": grape,
  dots: tomato,
}).entries()) {
  const x = 28 + i * 240;
  const card = { type: "roundedRectangle", x, y: 28, width: 224, height: 172, radius: theme.radii.card };
  draw(card, theme.surface());
  draw(
    { type: "roundedRectangle", x: x + 20, y: 48, width: 184, height: 90, radius: theme.radii.box },
    { ...theme.action(fill), fillStyle, sketchWidth: 2.4, hachureGap: fillStyle === "dots" ? 11 : 9, fillWeight: 4 },
  );
  labels.push(`<text x="${x + 20}" y="174">${fillStyle}</text>`);
}

const svg = toSvgString({ paths }, { width, height, label: "Four sketched cards over a garden with a chick" });
process.stdout.write(`<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><title>A sketched garden</title>${skribbleFontHead()}
<style>
  body { margin: 0; background: ${theme.paper}; }
  svg { display: block; border-radius: ${theme.radii.card}px; background: ${sky}; }
  text { font: 700 19px ${skribbleFontStack}; fill: ${theme.ink}; }
</style></head>
<body>${svg.replace("</svg>", `${labels.join("")}</svg>`)}</body>
</html>
`);

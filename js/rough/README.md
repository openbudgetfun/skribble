# @skribble.dev/rough

The hand-drawn rendering engine behind [skribble](https://openbudgetfun.github.io/skribble/), for every JavaScript runtime. It turns ideal geometry into lines that wobble like they were drawn by hand, fills shapes with sketched hachure, dots, dashes, or zig-zags, and lays the result down as pen-shaped ink with tapered ends. It has no dependencies and runs in browsers, Node, Deno, Bun, workers, and React Native.

![Four sketched cards, solid, hachure, cross-hatch, and dots, over a garden with a chick](https://github.com/user-attachments/assets/3ce808e7-c90d-421e-b3db-0f8909aace29)

It is a TypeScript port of the Dart package [`skribble_rough`](https://github.com/openbudgetfun/skribble/tree/main/packages/skribble_rough), so **the same seed draws the same SVG path data as skribble's Flutter widgets and Jaspr components**. It also works as a modern replacement for [rough.js](https://github.com/rough-stuff/rough), with a rough.js-style API for canvas and SVG.

Framework bindings build on it:

| Package                                                                                             | For                                   |
| --------------------------------------------------------------------------------------------------- | ------------------------------------- |
| [`@skribble.dev/react`](https://github.com/openbudgetfun/skribble/tree/main/js/react)               | React and React DOM, including SSR    |
| [`@skribble.dev/react-native`](https://github.com/openbudgetfun/skribble/tree/main/js/react-native) | React Native through react-native-svg |
| [`@skribble.dev/vue`](https://github.com/openbudgetfun/skribble/tree/main/js/vue)                   | Vue 3, including SSR                  |
| [`@skribble.dev/svelte`](https://github.com/openbudgetfun/skribble/tree/main/js/svelte)             | Svelte 5, including SSR               |

## Install

```bash
npm install @skribble.dev/rough
```

The package ships ES modules, a CommonJS build for `require()`, and its TypeScript types.

## Sketch a shape

`sketch()` describes a drawing as data that any renderer can paint: one entry per SVG `<path>`, with its colours and widths.

```js
import { sketch, toSvgString } from "@skribble.dev/rough";
import { skribbleTheme } from "@skribble.dev/rough/theme";

const theme = skribbleTheme();
const card = sketch(
  { type: "roundedRectangle", x: 4, y: 4, width: 192, height: 92, radius: theme.radii.card },
  { seed: 7, ...theme.surface(theme.accentAt(1)) },
);
const sun = sketch({ type: "circle", x: 100, y: 50, diameter: 56 }, { seed: 3, ...theme.action(theme.marker) });

const paths = [...card.paths, ...sun.paths];
document.body.innerHTML = toSvgString({ paths }, { width: 200, height: 100, label: "A sunny card" });
```

Shapes are plain objects:

| `type`             | Fields                                                                  |
| ------------------ | ----------------------------------------------------------------------- |
| `rectangle`        | `x`, `y`, `width`, `height`                                             |
| `roundedRectangle` | `x`, `y`, `width`, `height`, `radius` (one number or four corners)      |
| `ellipse`          | centre `x`, `y`, `width`, `height`                                      |
| `circle`           | centre `x`, `y`, `diameter`                                             |
| `line`             | `x1`, `y1`, `x2`, `y2`, optional `arrowhead`                            |
| `linearPath`       | `points`, optional `closed`                                             |
| `polygon`          | `points`                                                                |
| `arc`              | centre `x`, `y`, `width`, `height`, `start`, `stop` (radians), `closed` |
| `curve`            | `points` (at least two), optional `arrowhead`                           |

Points are `[x, y]` pairs or `{ x, y }` objects. Pass an array of shapes to draw several from one random stream.

Degenerate shapes draw nothing instead of hanging or throwing: an arc whose `stop` is not after its `start` (a progress ring at zero, say) or whose angles are not finite, and a negative `roundedRectangle`, which keeps square corners. A shape with an infinite coordinate finishes too, without ink or fill for it. Only a curve through fewer than two points throws.

## Options

| Option                | Default        | What it does                                                                  |
| --------------------- | -------------- | ----------------------------------------------------------------------------- |
| `seed`                | `1`            | Chooses the wobble. The same seed always draws the same shape.                |
| `roughness`           | `1.1`          | Scales every random displacement.                                             |
| `bowing`              | `1`            | How far straight edges bow away from their chord.                             |
| `lineWobble`          | `0.35`         | Local wandering along long edges; `0` keeps softly bowed lines.               |
| `maxRandomnessOffset` | `1.2`          | Largest endpoint displacement before roughness.                               |
| `curveFitting`        | `0.95`         | How closely ellipses follow their ideal radius.                               |
| `curveTightness`      | `0`            | Catmull-Rom tension for curves.                                               |
| `curveStepCount`      | `9`            | Minimum points used for a full ellipse.                                       |
| `pen`                 | `"ink"`        | `"uniform"`, `"fineliner"`, `"ink"`, `"brush"`, a `RoughPen`, or pen options. |
| `ink`                 | `true`         | Paint pen-shaped ink. `false` strokes plain centrelines, which scale cleanly. |
| `stroke`              | `currentColor` | Ink colour.                                                                   |
| `strokeWidth`         | `1.5`          | Outline width.                                                                |
| `fill`                | `currentColor` | Fill colour. Setting it without `fillStyle` picks `"hachure"`.                |
| `fillStyle`           | `"none"`       | `"hachure"`, `"cross-hatch"`, `"zigzag"`, `"dashed"`, `"dots"`, or `"solid"`. |
| `sketchWidth`         | `1`            | Width of sketched fill lines.                                                 |
| `hachureAngle`        | `320`          | Angle of hachure lines, in degrees.                                           |
| `hachureGap`          | `8`            | Distance between hachure lines.                                               |
| `fillWeight`          | `1`            | Dot diameter, and how far solid fill corners wander.                          |
| `dashOffset`          | `15`           | Dash length in dashed fills.                                                  |
| `dashGap`             | `2`            | Gap between dashes. Under 0.1 with `dashOffset`, lines are drawn undashed.    |
| `zigzagOffset`        | `5`            | Offset of zig-zag turns.                                                      |

## skribble's colours

<!-- {=npmThemeIntro} -->

`skribbleTheme()` gives a drawing the same colours as skribble's Flutter widgets: white paper and indigo ink, or an indigo night with `appearance: "dark"`. Pick one of five colourways with `colorway`: `"sunny"` (the default), `"berry"`, `"ocean"`, `"citrus"`, or the muted `"quiet"`.

<!-- {/npmThemeIntro} -->

```js
import { sketch } from "@skribble.dev/rough";
import { skribbleTheme } from "@skribble.dev/rough/theme";

const night = matchMedia("(prefers-color-scheme: dark)").matches;
const theme = skribbleTheme({ appearance: night ? "dark" : "light" });

document.body.style.background = theme.paper;
const plots = ["Herbs", "Tulips", "Peas"].map((name, i) => ({
  name,
  ink: theme.onColor(theme.accentAt(i)),
  card: sketch(
    { type: "roundedRectangle", x: 4, y: 4, width: 152, height: 92, radius: theme.radii.card },
    { seed: i + 1, ...theme.surface(theme.accentAt(i)) },
  ),
}));
```

<!-- {=npmThemeTable} -->

| From the theme               | Use it for                                                                                |
| ---------------------------- | ----------------------------------------------------------------------------------------- |
| `paper`, `ink`, `mutedInk`   | The page, its text and outlines, and secondary text                                       |
| `accentAt(i)`                | A colour each for cards, chips, tags, and chart series                                    |
| `tintAt(i)`, `tint(colour)`  | A soft wash behind a page section, a panel, or a banner                                   |
| `marker`, `accent`, `active` | What is selected, the one loud action, and what is switched on                            |
| `onColor(colour)`            | The label or icon that reads on a colour                                                  |
| `surface(wash)`, `control()` | Sketch options for a card, and for an idle field or secondary button                      |
| `action(wash)`               | Sketch options for the loud button, in `accent` unless you pass a colour such as `active` |
| `radii`                      | Corner radii: `button`, `card`, `input`, `checkbox`, and `box`                            |

<!-- {/npmThemeTable} -->

`skribblePalette` has the named swatches, such as `skribblePalette.aqua`, and `mixColors(color, base, amount)` mixes two colours in OKLab, as CSS `color-mix(in oklab, …)` does. The theme is a separate entry point, so a bundle that brings its own colours doesn't carry it.

[`example/garden.mjs`](https://github.com/openbudgetfun/skribble/blob/main/js/rough/example/garden.mjs) draws a whole spring garden with these colours, by day and with `--night`.

## Coming from rough.js

`rough.canvas()`, `rough.svg()`, and `rough.generator()` work the way they do in rough.js:

```js
import rough from "@skribble.dev/rough";
import { skribblePalette } from "@skribble.dev/rough/theme";

const { ink, tangerine, cobalt } = skribblePalette;
const rc = rough.canvas(document.querySelector("canvas"), { options: { stroke: ink } });
rc.rectangle(10, 10, 200, 100, { fill: tangerine, fillStyle: "solid" });
rc.circle(80, 170, 90, { fill: cobalt, fillStyle: "cross-hatch", sketchWidth: 2 });

const rs = rough.svg(svgElement);
svgElement.appendChild(rs.line(10, 10, 200, 60, { stroke: ink, pen: "brush", strokeWidth: 3 }));
```

What is different:

- **Deterministic by default.** Shapes without a `seed` take consecutive seeds (1, 2, 3, ...) instead of random ones, so a page draws the same way on every load and on the server.
- **Ink, not strokes.** Outlines are drawn as filled pen shapes with tapered ends and a lighter second pass. Pass `pen: "uniform"` (or `ink: false`) for rough.js-style constant-width strokes.
- **Fill options.** The width of hachure lines is `sketchWidth`; `fillWeight` sizes dots and solid-fill wander instead. `zigzag-line` fills and `path()` from SVG path data are not available yet.
- **Defaults** follow skribble: `roughness` 1.1, `hachureAngle` 320, `hachureGap` 8, `strokeWidth` 1.5, and `currentColor` for every colour. Canvas resolves `currentColor` from the canvas element's CSS `color`.
- **`linearPath`** is open, as in rough.js. The low-level `Generator.linearPath` closes the path by default to match the Dart engine.

## Paint anywhere

- **SVG strings:** `toSvgString(sketch, { width, height })` — with optional `label`, `title`, `description` (rendered as `aria-label`, `<title>`, and `<desc>`), and `className` — or `pathsToSvgElements(paths)` for just the `<path>` elements.
- **DOM:** `createSvgGroup(paths, document)` returns an SVG `<g>`.
- **Canvas:** `drawOnCanvas(ctx, drawable, style)` paints on any 2D context, including `OffscreenCanvas` and Node canvas libraries.
- **Your own renderer:** every `SketchPath` has `d`, `fill`, `stroke`, and `strokeWidth`, so a framework only maps it to its own path element. That is all the React, React Native, Vue, and Svelte packages do.
- **Framework helpers:** `splitSketchOptions(props)` separates sketch options from passthrough props, `pickSketchOptions(props)` reads **only** the option keys — so reactive frameworks (Vue, Svelte) track nothing else — and `sketchKey(shape, options)` is a value key for memoising `sketch`.

Path data is validated before it is interpolated into an SVG string: `assertSafePathData` (called by `pathsToSvgElements`, `toPathElements`, and `toSvgString`) rejects anything beyond SVG commands and numbers, so hand-assembled path data can never smuggle markup into a document.

## Letter the first frame

`@skribble.dev/rough/font` puts skribble's lettering in a page's `<head>`, so a server-rendered page never shows missing text or a system font first, and nothing moves:

```js
import { skribbleFontHead, skribbleFontStack } from "@skribble.dev/rough/font";

const page = `<!doctype html><html lang="en">
<head>${skribbleFontHead({ fontUrl: "/fonts/SkribbleNoto-Regular.ttf" })}</head>
<body style='font-family:${skribbleFontStack}'>Draw it differently</body></html>`;
```

It embeds the font's Latin core (14 KB) and a fallback of the same size. `fontUrl` names the full font on your own server, for characters outside the core. It is a separate entry point, so a bundle that only sketches doesn't carry the font. See [No flash on first load](https://openbudgetfun.github.io/skribble/guides/first-paint).

## The low-level engine

The Dart engine's classes are exported unchanged in spirit: `DrawConfig`, `Generator`, `FillerConfig` and the fillers, `RoughPen`, `InkStroke`, `DrawableInk`, `opSetToSvgPath`, and `toSvgPaths`/`toPathElements` (Dart's `RoughSvg`).

```js
import { DrawConfig, FillerConfig, Generator, createFiller, toPathElements, toSvgPaths } from "@skribble.dev/rough";

const config = () => DrawConfig.build({ seed: 7, roughness: 1.2 });
const generator = new Generator(config(), createFiller("hachure", FillerConfig.build({ drawConfig: config() })));
const svg = toSvgPaths(generator.rectangle(4, 4, 192, 92));
console.log(toPathElements(svg, { stroke: "#2a1a40", fill: "#fadb2c" }));
```

Build a fresh `DrawConfig` for every shape and for its filler: each owns a random stream, and sharing one advances it across shapes. A filler constructed without a configuration gets a fresh default stream of its own, so identical calls draw identically regardless of order.

`InkStroke.writeOutline(sink, distance)` draws only the first `distance` of a stroke, which is how skribble animates ink being drawn on. `canvasInkSink(ctx)` adapts a canvas context or `Path2D` as the sink.

## Determinism and parity with Dart

The random stream reproduces the Dart VM's `Random(seed)` bit for bit, and the engine follows the Dart code operation for operation, including Dart's rounding and sort order. The test suite replays fixtures generated by `packages/skribble_rough/tool/js_parity_fixtures.dart` and expects byte-identical SVG for every shape, fill style, and pen. Coordinates are written with two decimals (three for ink outlines), so server-rendered markup is stable between builds.

`sin` and `cos` can differ in their last bit between JavaScript engines and C libraries. That never showed up in the rounded output the fixtures cover, but a coordinate that lands exactly on a rounding boundary could print one hundredth differently on another platform.

## License

MIT

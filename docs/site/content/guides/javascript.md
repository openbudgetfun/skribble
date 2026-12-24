---
title: Using skribble from JavaScript
description: Draw skribble's hand-drawn shapes in browsers, Node, React, React Native, Vue, and Svelte with the @skribble.dev npm packages, a modern replacement for rough.js.
---

# Using skribble from JavaScript

The `@skribble.dev` npm packages bring skribble's rough engine to the JavaScript ecosystem. [`@skribble.dev/rough`](https://github.com/openbudgetfun/skribble/tree/main/js/rough) is a TypeScript port of the pure-Dart [rough engine](../core/rough-engine), with no dependencies. The same seed draws the same SVG path data as the Flutter widgets and the [Jaspr components](jaspr), so a design reads the same on every platform.

It also replaces [rough.js](https://github.com/rough-stuff/rough), whose last release was in 2023. The API keeps rough.js's `rough.canvas()`, `rough.svg()`, and `rough.generator()` entry points, and adds pen-shaped ink, rounded rectangles, arrowheads, and deterministic output.

| Package                      | Use it for                                         |
| ---------------------------- | -------------------------------------------------- |
| `@skribble.dev/rough`        | Plain browsers, Node, workers, canvas, SVG strings |
| `@skribble.dev/react`        | React and React DOM, including server rendering    |
| `@skribble.dev/react-native` | React Native, painted with `react-native-svg`      |
| `@skribble.dev/vue`          | Vue 3, including server rendering                  |
| `@skribble.dev/svelte`       | Svelte 5, including server rendering               |

The packages live in the repository's `js/` folder. They share one version and are released together with monochange under a `js/v<version>` tag.

## Draw in a plain browser

`sketch()` returns the paths that paint a shape. `toSvgString()` wraps them in an `<svg>`:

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
document.querySelector("#hero").innerHTML = toSvgString({ paths }, { width: 200, height: 100 });
```

Shapes are plain objects: `rectangle`, `roundedRectangle`, `ellipse`, `circle`, `line`, `linearPath`, `polygon`, `arc`, and `curve`. Lines and curves take `arrowhead: true`. Pass an array to draw several shapes from one random stream.

An arc whose `stop` is not after its `start`, such as a progress ring at zero, draws nothing, as does an arc with angles that are not finite; a negative `roundedRectangle` keeps square corners. A shape with an infinite coordinate finishes too, without ink or fill for it. A `"dashed"` fill whose `dashOffset` and `dashGap` add up to less than 0.1 draws undashed hachure lines.

Every option from the [rough engine](../core/rough-engine) is available: `seed`, `roughness`, `bowing`, `lineWobble`, `pen`, `fillStyle`, `hachureGap`, `hachureAngle`, and the rest. Colours default to `currentColor`, so CSS `color` themes the ink.

## Use skribble's colours

<!-- {=npmThemeIntro} -->

`skribbleTheme()` gives a drawing the same colours as skribble's Flutter widgets: white paper and indigo ink, or an indigo night with `appearance: "dark"`. Pick one of five colourways with `colorway`: `"sunny"` (the default), `"berry"`, `"ocean"`, `"citrus"`, or the muted `"quiet"`.

<!-- {/npmThemeIntro} -->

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

The React, React Native, Vue, and Svelte packages export `skribbleTheme` too, so a card is one spread away:

```jsx
import { Sketch, skribbleTheme } from "@skribble.dev/react";

const theme = skribbleTheme({ colorway: "ocean" });

<Sketch
  width={160}
  height={100}
  shape={{ type: "roundedRectangle", x: 4, y: 4, width: 152, height: 92, radius: theme.radii.card }}
  {...theme.surface(theme.accentAt(2))}
/>;
```

To follow the reader's setting, pass `appearance: "dark"` when `matchMedia("(prefers-color-scheme: dark)")` matches, or when React Native's `useColorScheme()` returns `"dark"`. The colours are generated from the same `design/tokens.json` as every other platform's, and tested against what Flutter's widgets draw. [`example/garden.mjs`](https://github.com/openbudgetfun/skribble/blob/main/js/rough/example/garden.mjs) in `@skribble.dev/rough` draws a whole spring garden with them.

## Draw on a canvas or migrate from rough.js

```js
import rough from "@skribble.dev/rough";
import { skribblePalette } from "@skribble.dev/rough/theme";

const { ink, tangerine, cobalt } = skribblePalette;
const rc = rough.canvas(document.querySelector("canvas"), { options: { stroke: ink } });
rc.rectangle(10, 10, 200, 100, { fill: tangerine, fillStyle: "solid" });
rc.ellipse(120, 170, 160, 80, { fill: cobalt, fillStyle: "dots", fillWeight: 3 });
```

Existing rough.js calls mostly work unchanged. The differences:

- Shapes without a `seed` take consecutive seeds instead of random ones, so pages draw the same way on every load.
- Outlines are pen-shaped ink with tapered ends. Use `pen: "uniform"` for constant-width strokes.
- `sketchWidth` sets the width of hachure lines; `fillWeight` sizes dots.
- `path()` from SVG path data and `zigzag-line` fills are not available yet.

## Use a framework component

Each framework package exports a `<Sketch>` component that takes a `shape`, an intrinsic `width` and `height`, and any option as a prop. Without a `label` a sketch is decorative and hidden from assistive technology; with one it is an image with that name.

```jsx
import { Sketch } from "@skribble.dev/react";

<Sketch
  width={120}
  height={60}
  shape={{ type: "curve", points: [[4, 50], [40, 10], [80, 40], [116, 12]], arrowhead: true }}
  label="Points to the sign-up form"
/>;
```

The React Native component has the same props and paints with `react-native-svg`; set its `color` prop to theme `currentColor`. The Vue and Svelte components take the same props in their own syntax. React and React Native also export a `useSketch` hook, and Vue a `useSketch` composable, for painting the paths yourself. Every package exports a `SketchProps` type for wrapper components.

All four memoise on what a sketch draws, not on object identity: an inline `shape` or option object that is rebuilt on every render does not redraw, and neither does a change to `class`, `style`, or a label. Vue needs 3.4 or newer for this.

## Letter the first frame

Sketches are in the server's HTML, so the ink never flashes. For the same with skribble's lettering, render `SkribbleFonts` in the document head (React and Svelte), or pass `skribbleFontHeadTags()` to `useHead` (Vue), and set `font-family` to `skribbleFontStack`. `skribbleFontHead()` from `@skribble.dev/rough/font` returns the same head content as HTML for anything else. See [No flash on first load](first-paint).

## Pens and ink

By default outlines and sketched fills are drawn as filled pen shapes: a light touchdown, gentle pressure swells, a lift that thins out, and a lighter second pass. Choose a preset with `pen: "fineliner"`, `"ink"`, `"brush"`, or `"uniform"`, or pass your own pen values.

Ink is drawn at a fixed size. For drawings that stretch with their container, pass `ink: false` to paint plain centrelines, and add `vector-effect="non-scaling-stroke"` to keep strokes even. [Frames that fit their content](first-paint#frames-that-fit-their-content) has the full recipe.

## Parity with Dart

`@skribble.dev/rough` reproduces the Dart VM's seeded random stream bit for bit and follows the Dart engine operation for operation. Its tests replay fixtures written by `packages/skribble_rough/tool/js_parity_fixtures.dart` and expect byte-identical SVG for every shape, fill style, and pen. When the Dart engine changes, regenerate the fixtures:

```bash
dart run packages/skribble_rough/tool/js_parity_fixtures.dart > js/rough/test/fixtures/dart-parity.json
pnpm install && pnpm run check
```

The TypeScript port must then match the new output before CI passes.

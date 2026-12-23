# skribble_jaspr

Hand-drawn [Jaspr](https://jaspr.site) components from the [skribble](https://openbudgetfun.github.io/skribble/) design system. Rough borders, sketched fills, scribbled highlights, and doodles render on the server into inline SVG, so a static site gets the hand-drawn look with **zero client JavaScript**.

## Why it exists

skribble's Flutter widgets draw every line with a seeded rough engine. This package runs the same engine ([`skribble_rough`](../skribble_rough)) while Jaspr renders HTML, then lets CSS do the rest:

- **Static and server-rendered sites.** Ink is generated at build time. Nothing measures the DOM or redraws in the browser.
- **Stable builds.** The same `seed` always produces the same markup, so static output does not churn between deploys.
- **Pure CSS theming.** Colours, stroke width, and font come from CSS custom properties, including dark mode.

Use it for landing pages, documentation sites, and marketing pages that should feel sketched rather than templated.

## Install

Until the package is published to pub.dev, depend on it from Git. `skribble_jaspr` depends on `skribble_rough` from the same repository, so point both at the same ref:

```yaml
dependencies:
  jaspr: ^0.23.4
  skribble_jaspr:
    git:
      url: https://github.com/openbudgetfun/skribble.git
      path: packages/skribble_jaspr
      ref: main

dependency_overrides:
  skribble_rough:
    git:
      url: https://github.com/openbudgetfun/skribble.git
      path: packages/skribble_rough
      ref: main
```

Pin `ref` to a commit SHA for reproducible builds.

## Add the stylesheet and the lettering

`SkribbleHead` holds everything a page needs before its first frame: `skribbleCss`, which positions the ink and maps it to the theme, and the letters skribble Noto needs for English text. Include it once per page:

```dart
import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';
import 'package:skribble_jaspr/skribble_jaspr.dart';

Document(
  title: 'Sketchbook',
  head: [const SkribbleHead()],
  body: App(),
)
```

Add `class="skribble-page"` to `<body>` for the paper background and casual font. The first frame is already inked and lettered, with no flash and no layout shift; [No flash on first load](https://openbudgetfun.github.io/skribble/guides/first-paint) explains how, and how to serve the font's other characters.

## Components

```dart
WiredCard(
  seed: 3,
  child: Component.fragment([
    Component.element(tag: 'h2', children: [
      Component.text('Draw it '),
      WiredHighlight(
        kind: WiredHighlightKind.circle,
        child: Component.text('differently'),
      ),
    ]),
    WiredButton(href: '/start', child: Component.text('Start sketching')),
  ]),
)
```

| Component        | Renders                                                                                                                                                           |
| ---------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `WiredBox`       | Any element (`tag`) with a rough rectangle behind it, optionally filled with a `RoughFillStyle`                                                                   |
| `WiredCard`      | A padded `WiredBox` for grouped content                                                                                                                           |
| `WiredCircle`    | A rough ellipse around content, for badges and step numbers                                                                                                       |
| `WiredButton`    | `<a>` with `href`, otherwise `<button type="button">`; `primary` (accent fill) or `secondary` (outline)                                                           |
| `WiredHighlight` | An inline `underline` (accent ink by default), `circle`, `marker`, `strikethrough`, or `box` around text                                                          |
| `WiredMeadow`    | Rolling hills with flowers behind a page's header, or `.hills` for its foot; a moon and fireflies by night                                                        |
| `WiredDivider`   | A rough horizontal rule (`role="separator"`)                                                                                                                      |
| `WiredGuide`     | A butterfly beside the current task or a downward trail between related steps                                                                                     |
| `WiredSketch`    | A standalone doodle: `.rectangle`, `.ellipse`, `.line`, `.polygon`, or `.curve`, with optional arrowheads; `.layers` with `SketchLayer`s for a multi-colour scene |

A `WiredMeadow` gives a page its one focal place. Its child stands in the sky, clear of the hills, and `rabbit`, `rainbow`, and `trees` add more to find:

```dart
WiredMeadow(
  seed: 6,
  rabbit: true,
  trees: 2,
  child: Component.element(
    tag: 'h1',
    children: [Component.text('Good morning')],
  ),
)
```

Give neighbouring components different seeds so their wobbles differ. Shapes default to Flutter's playful roughness (1.1), and a `WiredCard` has the Flutter card radius of 16. Button labels are 16px, weighted 600 on primary actions and 500 on secondary ones, over a 44px minimum tap target.

## Help people find the next step

Notebook is the default. Cards and dividers use half the pen width, secondary buttons use three quarters and primary actions use full ink. Underline highlights use twice the base pen (4px at the default 2px) and a slightly rising, bowed cubic, scaling with `--skribble-stroke-width`; the other pen marks keep the base pen. A washed card softens its outline into its own wash, mixing 46% of the contrasting ink like Flutter's `surfaceBorderColor(wash)`. Under the mouse a button colours in half way to its pressed colour, as in Flutter. Keyboard focus adds a solid 2px ring, 4px outside the button, with a band of `--skribble-active` inside it and a sliver of paper between the two. Disabled buttons swap colours like Flutter instead of fading the whole control: a button gives up its wash or its paper, softens its outline to the 46% disabled tone, and writes its label in the muted ink. Under `forced-colors: active` a disabled button uses `GrayText`. Place a `WiredGuide.butterfly()` beside a current step or use `WiredGuide.trail()` between related steps. Include `skribbleGuideScript` once to call `moveSkribbleGuide(svg, target)` when the current step changes. It moves the same SVG and respects reduced motion.

Place `const WiredGuide.butterfly()` beside the visible next task and `const WiredGuide.trail()` in the gap leading to the next step. The app supplies the order and labels. The guides are decorative, ignore pointer events and settle immediately with reduced motion. See [the guide and layout example](https://openbudgetfun.github.io/skribble/guides/jaspr#guide-the-next-step).

## Theming

| Property                       | Default (light / dark)                           | Used for                                     |
| ------------------------------ | ------------------------------------------------ | -------------------------------------------- |
| `--skribble-ink`               | `#2a1a40` / `#ffffff`                            | Outlines, pen highlights, button labels      |
| `--skribble-muted-ink`         | `#6c5984` / `#bcb1d3`                            | Disabled button labels                       |
| `--skribble-paper`             | `#ffffff` / `#181232`                            | The `.skribble-page` background              |
| `--skribble-accent`            | `#fb6a50`                                        | Default fills and primary buttons            |
| `--skribble-on-accent`         | `#2a1a40` / `#181232`                            | Text on accent fills                         |
| `--skribble-marker`            | `#fadb2c`                                        | Marker highlights                            |
| `--skribble-active`            | `#60ccfc`                                        | Switched-on and filled controls              |
| `--skribble-wash-1` … `6`      | bubblegum, sky, sunshine, mint, grape, tangerine | Colour-coding, with `skribble-wash-N`        |
| `--skribble-on-wash`           | `#2a1a40` / `#181232`                            | Text on a solid wash                         |
| `--skribble-wash-paper`        | `#ffffff`                                        | Paper under a button on a solid wash         |
| `--skribble-tint-amount`       | `38%`                                            | How much wash `skribble-tint-N` mixes by day |
| `--skribble-night-tint-amount` | `24%`                                            | How much wash it mixes into night paper      |
| `--skribble-night-tint-lift`   | `1.8`                                            | How much a night tint lifts its chroma       |
| `--skribble-stroke-width`      | `2px`                                            | Outline width; underlines draw at twice this |
| `--skribble-font`              | `"SkribbleNoto"`, then system faces              | Button labels and `.skribble-page`           |

The vivid colours are sRGB hex values that upgrade to wider-gamut `oklch()` on Display P3 screens. Light and dark pairs use `light-dark()`, so `color-scheme: dark` on any element pins its subtree to night paper. The `skribble-tint-1` to `skribble-tint-6` classes mix 38% of a wash into the paper by day with `color-mix(in oklab, …)`. On night paper they match Flutter's `WiredPalette.nightTint`: 24% of the wash into night paper, chroma lifted 1.8 times, and warm washes turned to the evening sky: a deep indigo for sunshine and a berry red for tangerine. Browsers without `light-dark()` follow `prefers-color-scheme`, and browsers without relative colour syntax use the precomputed `--skribble-night-tint-1` to `--skribble-night-tint-6` values.

What stands on a solid wash swaps ink and paper by night, like Flutter's `inkOn`: a sketch, a button, or a divider inside a washed card keeps dark lines and white paper. A tinted `WiredCard` or `WiredBox` is coloured up to its drawn line, round corners and all. A meadow mixes its scene from the washes; set `--skribble-meadow-height` for taller hills, or `--skribble-meadow-grass`, `-blue`, `-violet`, and `-sun` when those colours stand elsewhere in your list of washes.

Defaults use `:where(:root)`, so any rule of yours wins. The `fill` and `color` arguments set `--skribble-fill` and `--skribble-highlight` on the element.

## How it works

The server cannot know an element's size. The frame of a `WiredBox`, `WiredCard`, `WiredButton`, or `WiredMeadow` measures its corners in pixels and only its edges in percentages, so its corners stay round and its line stays 3px inside the element at any size. Every other shape, and a frame's hatching, draws into a nominal `viewBox` and stretches to fit with `preserveAspectRatio="none"`, while `vector-effect="non-scaling-stroke"` keeps strokes at their CSS width.

The ink is decorative (`aria-hidden="true"`): accessible names come from the content. Buttons and links keep native semantics, and a focused button wears a ring of ink round a band of colour. Hover tilts the ink, and buttons flip between two drawings (the "line boil" of hand-drawn animation); both stop under `prefers-reduced-motion`. Outline draw-on runs in 650ms and highlights swipe in 560ms, matching Flutter. Disabled buttons keep their shape and switch to Flutter's disabled colours instead of reducing opacity.

## Example

[`example/main.dart`](example/main.dart) is a garden journal that uses every component. `dart run example/main.dart journal.html` writes it to a file to open in a browser.

## Documentation

See [Using skribble on Jaspr](https://openbudgetfun.github.io/skribble/guides/jaspr) for the full guide, including fonts and drawing with `skribble_rough` directly.

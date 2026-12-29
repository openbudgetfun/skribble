---
title: Using skribble on Jaspr (web)
description: Server-rendered hand-drawn components for Jaspr sites with skribble_jaspr — zero client JavaScript, seeded ink, and CSS theming.
---

# Using skribble on Jaspr (web)

[`skribble_jaspr`](https://github.com/openbudgetfun/skribble/tree/main/packages/skribble_jaspr) brings skribble's hand-drawn look to [Jaspr](https://jaspr.site) sites. Its components draw rough borders, sketched fills, highlights, and doodles while Jaspr renders HTML, so static and server-rendered pages ship plain SVG and need **no client JavaScript**.

The ink comes from [`skribble_rough`](https://github.com/openbudgetfun/skribble/tree/main/packages/skribble_rough), the same pure-Dart [rough engine](../core/rough-engine) the Flutter widgets paint with. The same seed always draws the same shape, so a static build produces identical markup every time.

## 1. Install

Until the packages are published to pub.dev, depend on them from Git. `skribble_jaspr` depends on `skribble_rough` from the same repository, so override it to the same ref:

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

Pin both `ref` values to one commit SHA for reproducible builds.

## 2. Add the stylesheet

Put `SkribbleHead` in the document head:

```dart
// Static example: setup
import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';
import 'package:skribble_jaspr/skribble_jaspr.dart';

Document(
  title: 'Sketchbook',
  head: [const SkribbleHead()],
  body: App(),
)
```

It inlines `skribbleCss`, which positions every ink overlay, maps the ink to theme custom properties, and adds hover, focus, and reduced-motion behaviour. It also carries the letters skribble Noto needs for English text, so the first frame is already sketched and lettered: nothing waits for a stylesheet or a font, and nothing moves when they arrive. See [No flash on first load](first-paint).

`skribbleCss` is a `String` constant, so you can also write it to a file in `web/` during your build and link it. Keep `SkribbleFonts()` in the head when you do. If your Content Security Policy asks for nonces, pass `nonce` to either component.

Add `class="skribble-page"` to `<body>` for the paper background, ink colour, and hand-drawn font. From a component, `const Document.body(attributes: {'class': 'skribble-page'})` sets it.

## 3. Use the components

```dart
// Static example: api
Component.fragment([
  Component.element(tag: 'h1', children: [
    Component.text('Draw it '),
    WiredHighlight(
      kind: WiredHighlightKind.circle,
      seed: 3,
      child: Component.text('differently'),
    ),
  ]),
  WiredButton(href: '/start', child: Component.text('Start sketching')),
  WiredButton(
    variant: WiredButtonVariant.secondary,
    seed: 4,
    child: Component.text('Read the docs'),
  ),
  const WiredDivider(seed: 2),
  WiredCard(
    seed: 5,
    fillStyle: RoughFillStyle.solid,
    classes: 'skribble-wash-2',
    child: Component.text('A sky-blue card'),
  ),
])
```

| Component        | Renders                                                                                                                                          |
| ---------------- | ------------------------------------------------------------------------------------------------------------------------------------------------ |
| `WiredBox`       | Any element (`tag`, `classes`, `attributes`) with a rough rectangle behind its child                                                             |
| `WiredCard`      | A padded `WiredBox` for grouped content                                                                                                          |
| `WiredCircle`    | A rough ellipse around its child, for badges and step numbers                                                                                    |
| `WiredButton`    | `<a>` when `href` is set, otherwise `<button type="button">`; `primary` (accent fill) or `secondary`                                             |
| `WiredHighlight` | An inline `underline`, `circle`, `marker`, `strikethrough`, or `box` around text, coloured by `color`                                            |
| `WiredMeadow`    | Rolling hills with flowers behind a page's header, or `.hills` for its foot                                                                      |
| `WiredDivider`   | A rough horizontal rule with `role="separator"`                                                                                                  |
| `WiredSketch`    | A doodle at an explicit size: `.rectangle`, `.ellipse`, `.polygon`, and `.line` or `.curve` with `arrowhead`; `.layers` for a multi-colour scene |

Closed shapes accept a `RoughFillStyle`: `none`, `hachure`, `crossHatch`, `zigzag`, `dashed`, `dots`, or `solid`. Use `solid` or a tint behind words, and keep the patterns for shapes without any: hatching makes text hard to read. Give neighbouring components different seeds so their wobbles differ.

By default an underline draws in the accent colour, the marker in the marker colour, and `circle`, `strikethrough`, and `box` in ink. Pass `color` to any highlight to choose its ink.

`WiredButton.attributes`, `WiredBox.attributes`, and `WiredCircle.attributes` pass through extras such as `id`, `type="submit"`, `target`, or `aria-label`. A `class` entry is added to the component's own classes and a `style` entry follows its `--skribble-fill`, so the element never repeats either attribute. The `fill` and `color` arguments take one CSS value, such as `#ffe08a` or `var(--brand)`; a value containing `;`, `{`, or `}` fails the build (Jaspr answers with status 500 and logs an `ArgumentError`) rather than injecting other declarations.

### Open on a spring day

`WiredMeadow` gives a page its one focal place, as [Flutter's does](/guides/vivid-design): rolling hills with flowers, clouds, a sun, and a butterfly. On night paper the same hills have a moon, stars, and fireflies. The words stand in the sky, always clear of the hills:

```dart
// Static example: api
Component.fragment([
  WiredMeadow(
    seed: 6,
    rabbit: true,
    trees: 2,
    child: Component.element(
      tag: 'h1',
      children: [Component.text('Everything is in bloom')],
    ),
  ),
  // … the page …
  const WiredMeadow.hills(seed: 498, rainbow: true),
])
```

`WiredMeadow.hills` draws only the hills, without a sky or a frame, for the foot of a page. Another `seed` grows another meadow. `rabbit`, `rainbow`, and `trees` (up to three) add more to find, `sun: false` leaves the sun out, and `clearing: (.2, .5)` keeps that part of the width free of flowers.

The scene is mixed from the page's washes, so another palette paints another meadow. Set `--skribble-meadow-height` for taller or lower hills. If your green, blue, violet, or yellow stands at another place in your list of washes, name it with `--skribble-meadow-grass`, `--skribble-meadow-blue`, `--skribble-meadow-violet`, or `--skribble-meadow-sun`.

A narrow page crops the sides of the scene, so nothing in it is squashed. The flowers lean when a mouse comes over the meadow, and the clouds drift, unless the reader asks for less motion. Assistive technology hears only the words. One meadow weighs about 45 KB, or 11 KB compressed, so keep it to one or two on a page.

### Room around the content

Content keeps at least 8px above and below and 12px at the sides from the drawn line, the same rule the Flutter widgets follow with `kWiredInkPadding`. `WiredBox` pads `0.8rem 1.25rem` through a zero-specificity `:where(.skribble-box)` rule, so any class of yours replaces it. `WiredCard` pads `1.25rem 1.5rem`, `WiredCircle` `1em 1.25em`, and `WiredButton` `0.75em 1.3em` with a `2.75rem` (44px) minimum height that grows with the label and text scaling. Button labels are 16px, weighted 600 on primary actions and 500 on secondary ones.

Shapes default to Flutter's playful roughness (1.1); pass `roughness` to `WiredBox`, `WiredCircle`, `WiredSketch`, or a `SketchLayer` to vary it. `WiredButton`, `WiredBox`, and `WiredCard` draw rounded rectangles (radii 10, 12, and 16), like the Flutter widgets. In your own `InkCanvas`, pass `shape: InkShape.roundedRectangle` with a `radius`.

### Doodles

`WiredSketch` draws standalone annotations. Points are `(x, y)` records in the sketch's own coordinates:

```dart
// Static example: api
WiredSketch.curve(
  width: 160,
  height: 80,
  points: [(6, 70), (50, 20), (110, 60), (154, 14)],
  arrowhead: true,
  label: 'Points to the sign-up form',
)
```

A sketch without a `label` is decorative and hidden from assistive technology; with one it becomes `role="img"`.

`WiredSketch.layers` draws a small scene in one `<svg>`: each `SketchLayer` is a shape with its own ink, fill, and wobble, drawn bottom first. Use it for a multi-colour illustration instead of stacking positioned sketches or hand-writing SVG paths:

```dart
// Static example: api
WiredSketch.layers(
  width: 160,
  height: 100,
  label: 'A sun over a hill',
  layers: [
    SketchLayer.curve(points: [(4, 90), (80, 50), (156, 90)]),
    SketchLayer.ellipse(
      center: (120, 30),
      width: 36,
      height: 36,
      fillStyle: RoughFillStyle.solid,
      classes: 'skribble-wash-1',
    ),
    SketchLayer.line(
      from: (20, 20),
      to: (90, 40),
      arrowhead: true,
      color: 'var(--skribble-accent)',
    ),
  ],
)
```

Each layer is a `<g class="skribble-sketch-layer">`. Its `color` and `fill` set `--skribble-ink` and `--skribble-fill` on that group only, and `classes` such as `skribble-wash-2` colour-code it from the stylesheet. Layers wobble with the sketch's seed plus their index, so two identical shapes still differ; give a layer its own `seed` or `roughness` to pin it.

## 4. Theme with CSS

Every colour and width is a custom property, so theming needs no Dart:

```css
:root {
  --skribble-ink: #2b2a33;
  --skribble-accent: #9ad1d4;
  --skribble-stroke-width: 2.5px;
}

.pricing .skribble-card {
  --skribble-ink: #c92a2a;
}
```

| Property                       | Used for                                             |
| ------------------------------ | ---------------------------------------------------- |
| `--skribble-ink`               | Outlines, pen highlights, button labels              |
| `--skribble-muted-ink`         | Disabled button labels                               |
| `--skribble-paper`             | The `.skribble-page` background                      |
| `--skribble-accent`            | Default fills and primary buttons                    |
| `--skribble-on-accent`         | Text on accent fills                                 |
| `--skribble-marker`            | Marker highlights                                    |
| `--skribble-on-marker`         | Text on a marker highlight                           |
| `--skribble-active`            | Switched-on and filled controls                      |
| `--skribble-wash-1` … `6`      | Vivid washes for colour-coding content               |
| `--skribble-on-wash`           | Text on a solid wash                                 |
| `--skribble-wash-paper`        | Paper under a button on a solid wash                 |
| `--skribble-tint-amount`       | How much wash a `skribble-tint-*` mixes by day (38%) |
| `--skribble-night-tint-amount` | How much wash it mixes into night paper (24%)        |
| `--skribble-night-tint-lift`   | How much a night tint lifts its chroma (1.8)         |
| `--skribble-stroke-width`      | Outline width; underlines draw at twice this         |
| `--skribble-font`              | Button labels and `.skribble-page`                   |
| `--skribble-fill`              | Set by a component's `fill` argument                 |
| `--skribble-highlight`         | Set by `WiredHighlight.color`                        |

The defaults are skribble's sunny colourway, the same colours as `WiredColorway.sunny` in Flutter: deep indigo ink on clean paper, a tomato accent, a highlighter-yellow marker, a sky-blue active colour, and bubblegum, sky, sunshine, mint, grape, and tangerine washes. Every wash reads with indigo text in light mode and night text on the deep indigo night of dark mode. Defaults are declared with `:where(:root)`, so any rule of yours overrides them.

The stylesheet is written in modern CSS colour:

- Every colour is an sRGB hex value that every browser understands. On Display P3 screens (`@media (color-gamut: p3)`) the vivid colours upgrade to [`oklch()`](https://developer.mozilla.org/en-US/docs/Web/CSS/color_value/oklch) values with the same lightness and hue and more chroma, so the washes glow as brightly as the screen allows.
- Light and dark values are paired with [`light-dark()`](https://developer.mozilla.org/en-US/docs/Web/CSS/color_value/light-dark), which follows `color-scheme`. Set `color-scheme: dark` on any element to pin its subtree to night paper, or `color-scheme: light` to keep a panel on day paper. Browsers without `light-dark()` follow `prefers-color-scheme` instead.
- The `skribble-tint-1` to `skribble-tint-6` classes give a section or panel a soft tint with [`color-mix(in oklab, …)`](https://developer.mozilla.org/en-US/docs/Web/CSS/color_value/color-mix): by day, 38% of the wash mixed into the paper, or `--skribble-tint-amount`, the same mix as Flutter's `theme.tintAt(i)`. On night paper a plain mix greys out and warm washes turn olive, so they match Flutter's `WiredPalette.nightTint`: 24% of the wash mixed into night paper, chroma lifted 1.8 times, and warm washes turned to the evening sky (sunshine to a deep indigo, tangerine to a berry red). Modern browsers compute the night value from the live `--skribble-wash-*` properties; others fall back to the precomputed `--skribble-night-tint-1` to `--skribble-night-tint-6` values. Add the `skribble-wobble` class to a `WiredBox` or `WiredCard` to give it the button's hover tilt.

### Guide the next step

Notebook weights are built in. At the default 2px, a `WiredCard` or `WiredDivider` gets 1px of softened ink, a secondary `WiredButton` gets 1.5px and a primary button keeps 2px. Those weights scale with `--skribble-stroke-width`. Each outline is two passes, as in Flutter: `skribble-ink-outline`, and a second at half its width that also has the class `skribble-ink-repeat`. A washed card mixes 46% of the contrasting ink into its own `--skribble-fill` wash; a bare card mixes ink into the paper, like Flutter's `surfaceBorderColor(wash)`. A hatched `WiredCard` is coloured in as Flutter's is: with the full pen, under its lighter outline, in lines 7 units apart on its 320 by 200 nominal canvas (`kSkribbleHachureGapCard`). Every other hatching keeps three quarters of the pen. A pressed toggle with `aria-pressed="true"` gets full ink. Under the mouse a button colours in half way to its pressed colour, as in Flutter. Keyboard focus adds a solid 2px ring, 4px outside the button, with a band of `--skribble-active` inside it and a sliver of paper between the two. Underline highlights draw at twice the base pen (4px by default) in the accent colour as a slightly rising, bowed cubic, scaling with `--skribble-stroke-width`; the other highlight kinds keep the base pen. Disabled buttons swap colours rather than fading the control: a disabled button gives up its fill, keeps a 46% outline, and writes its label in the muted ink. Under `forced-colors: active` a disabled button uses `GrayText`. The button's hover redraw runs once. Ordinary `WiredBox` outlines, hatching and lettering keep their existing styles.

```dart
// Static example: api
const Component.element(
  tag: 'section',
  children: [
    WiredCard(child: Component.text('Map downloaded')),
    WiredGuide.trail(),
    Component.element(
      tag: 'div',
      classes: 'next-stop',
      children: [
        WiredGuide.butterfly(),
        WiredButton(href: '/route', child: Component.text('Next: choose a route')),
      ],
    ),
  ],
)
```

```css
.next-stop {
  display: flex;
  align-items: center;
  gap: 0.75rem;
}
```

The butterfly flaps three times on arrival, then rests. Render it beside the first unfinished task when the order matters. If the user picks an order, let them choose the next task. When updating a list, move the guide and keep the focused control mounted. Your app owns that state. A guide never moves focus, scrolls the page or handles input.

To move the butterfly between steps, include `skribbleGuideScript` once in a script element. Give each target `position: relative` and the butterfly an absolute position in its margin. On a change, call `moveSkribbleGuide(svg, nextRow)` with the existing SVG element. The helper follows the new destination from the current screen position, even mid-flight. It draws a temporary dotted path and leaves the input focused. With reduced motion, or a third argument of `false`, it lands immediately. The static guide and the scroll trail work without JavaScript.

The trail is a downward arrow. Give it a clear gutter between related items. Its default size is 2rem by 6rem. Set a different height with a class passed to `WiredGuide.trail(classes: 'route-gap')`. The line draws as it enters the nearest scrollport, then the arrowhead appears. Unsupported browsers get the full arrow. Both guides stay still with reduced motion and are hidden from assistive technology. Keep the next action in text and preserve native links, buttons and labels.

### Colour and motion classes

Colour-code a set of boxes with `skribble-wash-1` to `skribble-wash-6`, which set `--skribble-fill` to one of the washes. Text inside a box with a solid wash turns to `--skribble-on-wash`, so it stays readable in both appearances. A sketch, a button, or a divider inside it swaps ink and paper by night, like Flutter's `inkOn`, and keeps dark lines on white paper. Three motion classes bring a page to life:

| Class           | Effect                                                                                    |
| --------------- | ----------------------------------------------------------------------------------------- |
| `skribble-draw` | Outlines and hatching inside draw on with the pen, fills fade in, and highlights swipe in |
| `skribble-pop`  | Springs up into place, small and tilted, like a sticker                                   |
| `skribble-lift` | Lifts and tilts on hover with a spring                                                    |

Stagger `skribble-draw` and `skribble-pop` with an inline `--i` (the item's index, 70ms apart) or `--skribble-delay`, and add the classes when an element scrolls into view to play them there. Outlines draw on in 650ms and highlight swipes run 560ms, matching Flutter's `WiredDraw` and `WiredHighlight` defaults. All three stay still under `prefers-reduced-motion: reduce`, and `skribble-lift` skips disabled elements.

```dart
// Static example: api
Component.element(
  tag: 'div',
  classes: 'features',
  children: [
    for (final (i, feature) in features.indexed)
      WiredBox(
        seed: i + 1,
        fillStyle: RoughFillStyle.solid,
        classes:
            'skribble-wash-${i % 6 + 1} skribble-pop skribble-draw skribble-lift',
        attributes: {'style': '--i: $i'},
        child: Component.text(feature),
      ),
  ],
)
```

See [Vivid and alive](/guides/vivid-design) for the design rules behind these classes.

Under `forced-colors: active` (Windows High Contrast, for example) the stylesheet draws outlines in `CanvasText` (`ButtonText` on buttons, `GrayText` on disabled ones), disabled button labels in `GrayText`, hatching in `GrayText`, and the marker in `Highlight` with `HighlightText` text, and drops solid fills so forced text never lands on the accent colour.

## 5. The skribble webfont

The default lettering is skribble Noto. `SkribbleHead` and `SkribbleFonts` embed its Latin core (ASCII, curly quotes, dashes, and a few symbols, 14 KB) in the page. For any other character, such as ü or ł, serve the full [`SkribbleNoto-Regular.ttf`](https://github.com/openbudgetfun/skribble/tree/main/packages/skribble_font_noto/assets/fonts) (OFL license) from your own site and name it. The browser downloads it only when a page needs it:

```dart
// Static example: setup
const SkribbleHead(fontUrl: '/fonts/SkribbleNoto-Regular.ttf')
```

`--skribble-font` lists `SkribbleNoto` first and then `SkribbleNoto Fallback`, a system font scaled to the same size. Keep the fallback in the list if you set the property yourself. The font has one Regular face; browsers synthesise bold and italic.

For other scripts, add files from the skribble Noto font kit on the [GitHub release](https://github.com/openbudgetfun/skribble/releases/latest) and list them after it, for example `--skribble-font: "SkribbleNoto", "SkribbleNotoJP", "SkribbleNoto Fallback", system-ui, sans-serif;`. Opt into Recursive Mono for code by setting `--skribble-font` on that element only.

## A complete example

[`example/main.dart`](https://github.com/openbudgetfun/skribble/blob/main/packages/skribble_jaspr/example/main.dart) is a garden journal that uses every component on one page. `dart run example/main.dart journal.html` writes it to a file to open in a browser.

The skribble.dev landing page is built this way. Its source in [`apps/skribble_site`](https://github.com/openbudgetfun/skribble/tree/main/apps/skribble_site) renders pages with Jaspr's `renderComponent` from a plain Dart build script, mixes `skribble_jaspr` components with doodles drawn straight from `skribble_rough`, and turns native checkboxes, radios, and range inputs into hand-drawn controls with CSS alone.

## How it works

A server cannot measure an element before the browser lays it out. The frame of a `WiredBox`, `WiredCard`, `WiredButton`, or `WiredMeadow` therefore measures its corners in pixels, from the corner of the element they belong to, and only its edges in percentages. The browser lays it out at any size, and the corners stay as round as they were drawn.

Every other shape, and the hatching inside a frame, draws into a nominal `viewBox` sized near its usual proportions and stretches to the element with `preserveAspectRatio="none"`. `vector-effect="non-scaling-stroke"` keeps every stroke at its CSS width at any size. The SVG sits behind the content (`z-index: -1` inside an isolated stacking context), so it never intercepts clicks or covers text.

Paths carry `currentColor` presentation attributes, so the shapes still draw without the stylesheet. The stylesheet then maps them to the custom properties.

Accessibility comes from the HTML, not the ink:

- Ink overlays are `aria-hidden="true"` and `focusable="false"`.
- `WiredButton` renders a native `<a>` or `<button>`, labelled by its child, with a solid `:focus-visible` ring outside the ink. Give an icon-only button `attributes: {'aria-label': '…'}`. `disabled` or `aria-disabled="true"` switches it to the disabled colours and stops its hover and press motion.
- `WiredDivider` is `role="separator"`. `WiredHighlight` is visual only: wrap its child in `<em>`, `<strong>`, `<mark>`, or `<del>` when the emphasis carries meaning.
- Hover tilts the ink, and buttons flip between two drawings from neighbouring seeds, the "line boil" of hand-drawn animation. Both effects are pure CSS, only apply to hover-capable pointers, and live behind `prefers-reduced-motion: no-preference`, so they never run when the reader asks for reduced motion.

### Limits

- The ink is generated once on the server. Components register no event handlers; add your own behaviour around them if you hydrate on the client.
- A `WiredCircle` or a hatched fill much wider or taller than its nominal canvas stretches its wobble with it. Prefer `WiredSketch` at an explicit size when the proportions matter. A hatched card's lines are 7px apart at 320 by 200, as in Flutter, but about 10px apart and flatter on a 960 by 200 card, and about 9px apart on a 320 by 560 one; Flutter keeps them 7px apart at any size. The frame of a box, a card, or a button does not stretch: its line stays 3px inside the element, so the default padding clears it at any size.
- Output is byte-stable for a given seed on the same Dart SDK. The engine's random stream comes from `dart:math`, which the SDK does not promise to keep identical across releases.

## Drawing with the engine directly

For shapes the components do not cover, use `skribble_rough` and write the SVG yourself:

```dart
// Static example: api
import 'package:skribble_rough/skribble_rough.dart';

final drawable = Generator(
  DrawConfig.build(seed: 7),
  RoughFillStyle.dots.filler(
    FillerConfig.build(drawConfig: DrawConfig.build(seed: 7)),
  ),
).circle(50, 50, 80);
final paths = RoughSvg.fromDrawable(drawable).compact().toPathElements(
  stroke: 'currentColor',
  fill: 'var(--skribble-accent)',
);
```

`compact()` writes the same shape in about a fifth fewer bytes. The components already do this: every ink overlay ships compact path data.

See [Rough engine](../core/rough-engine#scalable-svg-centrelines) for the serializer and [Beyond Flutter](../reference/beyond-flutter) for the design kit and icon exports.

# Changelog

All notable changes to this project will be documented in this file.

This changelog is managed by [monochange](https://github.com/monochange/monochange).

## js [0.1.2](https://github.com/openbudgetfun/skribble/releases/tag/js/v0.1.2) (2026-12-25)

### Features

#### Draw in skribble's own colours

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #362](https://github.com/openbudgetfun/skribble/pull/362)

`skribbleTheme()` gives JavaScript the colours and pens that skribble's Flutter widgets draw with: five colourways, on white paper or an indigo night. Spread its pens over any sketch to make a card, a field, or a button:

```jsx
const theme = skribbleTheme({ colorway: "ocean", appearance: "dark" });

<Sketch width={160} height={100} shape={card} {...theme.surface(theme.accentAt(0))} />;
```

- `accentAt(i)` tells cards, chips, and series apart, `tintAt(i)` washes a whole section, and `onColor(colour)` picks the text colour that reads on it.
- `skribblePalette` has the named swatches, and `mixColors` mixes two colours as CSS `color-mix(in oklab, …)` does.
- Import them from the React, React Native, Vue, or Svelte package, or from `@skribble.dev/rough/theme`. A bundle that doesn't use them doesn't grow.
- `example/garden.mjs` in `@skribble.dev/rough` draws a spring garden with them.

### Fixes

#### Match Flutter Notebook roughness, radii, and night tints

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #335](https://github.com/openbudgetfun/skribble/pull/335)

Draw Jaspr shapes at Flutter's playful 1.1 roughness and round cards at radius 16. Night tints now follow `WiredPalette.nightTint`, mixing 24% of a wash into night paper, lifting their chroma, and turning warm washes to deep indigo and berry red; washed cards soften their outlines into their own fill.

Button labels are 16px at weight 600 primary and 500 secondary with the 44px tap target, underline highlights default to the accent colour, and draw and highlight swipe timings match Flutter at 650ms and 560ms. Correct the React Native `Sketch` examples to Notebook ink and sunshine colours and the stale roughness and focus-ring docs.

## js [0.1.1](https://github.com/openbudgetfun/skribble/releases/tag/js/v0.1.1) (2026-11-29)

### Fixes

- **Declare public npm access in the package manifests.** The five `@skribble.dev/*` package manifests now set `publishConfig.access` to `"public"`, so scoped publishing defaults to public access explicitly instead of depending on a publish flag. With the access recorded in each manifest, the automated trusted-publishing workflow ships the `js` group cleanly as `0.1.1`. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #293](https://github.com/openbudgetfun/skribble/pull/293)

## js [0.1.0](https://github.com/openbudgetfun/skribble/releases/tag/js/v0.1.0) (2026-11-07)

### Features

#### Faster, safer sketches with a custom viewport and richer accessibility

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #269](https://github.com/openbudgetfun/skribble/pull/269)

##### Faster

`<Sketch>` now re-sketches only when the drawing itself changes. React and React Native memoise the component on a value key, so inline shape and option objects work without caller-side `useMemo`; Vue and Svelte derive options by reading only the option keys, so toggling a `class` or changing a label stops re-running the rough pipeline. Call-count regression tests in every package pin this behaviour, and `@skribble.dev/rough` gains a benchmark suite (`pnpm run bench`) wired into CI as a visible record.

```ts
import { pickSketchOptions } from "@skribble.dev/rough";
```

`pickSketchOptions(props)` joins `splitSketchOptions` for reactive frameworks: it reads nothing but the sketch-option keys.

##### New props

- `viewBox` overrides the default `"0 0 width height"` viewport on every `<Sketch>`, so shapes can crop, zoom, or use coordinates outside the positive quadrant.
- `title` and `description` render SVG `<title>` (also the browser's hover tooltip and a fallback accessible name) and `<desc>` elements on the web packages, and `toSvgString` accepts them too.
- The Vue package exports its `SketchProps` interface for wrapper components.

##### Compatibility and safety

React packages now require React 19 or newer (React Native 0.76+); `ref` behaves as a normal prop. All four buildable packages ship dual ESM/CJS bundles so Jest and other CommonJS tooling can `require()` them; the Svelte package stays compiled ESM source, the distribution Svelte bundlers consume. A filler constructed without a configuration now owns a fresh default random stream instead of advancing one shared stream, so identical calls draw identically regardless of order. Path data is validated before it is interpolated into SVG strings, so hand-assembled paths can never smuggle markup into a document.

### Fixes

#### Vue skips redraws for equal inline shapes, and Svelte exports SketchProps

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

Vue's `useSketch`, and so `<Sketch>`, now keys the drawing on what it draws, as the React packages do. A template that passes an inline `:shape` or option literal builds a fresh object on every render, which re-ran the whole rough pipeline whenever the parent re-rendered, for example on a `class` change. With Vue 3.4 or newer an equal shape no longer redraws; Vue 3.3 keeps the old behaviour.

`@skribble.dev/svelte` exports a `SketchProps` type, as the React, React Native, and Vue packages already did, for typing wrapper components.

Each buildable package's `main` field now points at the CommonJS build, with a `module` field for the ES modules, so tools that read `main` instead of the `exports` map can `require()` them. The `label` prop's documentation now calls it what it is, the sketch's accessible name, and the `@skribble.dev/rough` README no longer claims the package is ESM-only.

### Changed

#### Draw skribble's hand-drawn shapes from JavaScript

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #254](https://github.com/openbudgetfun/skribble/pull/254)

`@skribble.dev/rough` is a dependency-free TypeScript port of `skribble_rough` that draws the same SVG as the Dart engine for the same seed, with a rough.js-style `rough.canvas()`, `rough.svg()`, and `rough.generator()` API and a framework-neutral `sketch()` that returns path data.

`@skribble.dev/react`, `@skribble.dev/react-native`, `@skribble.dev/vue`, and `@skribble.dev/svelte` add a `<Sketch>` component to each framework:

```tsx
import { Sketch } from "@skribble.dev/react";

<Sketch width={160} height={80} shape={{ type: "rectangle", x: 4, y: 4, width: 152, height: 72 }} fill="#ffd54f" seed={7} />;
```

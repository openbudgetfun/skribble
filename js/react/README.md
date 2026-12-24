# @skribble.dev/react

Hand-drawn SVG sketches for React 19 and newer, drawn by [`@skribble.dev/rough`](https://github.com/openbudgetfun/skribble/tree/main/js/rough), skribble's rough engine. Sketches are drawn during render from a fixed seed, so server rendering and hydration produce the same markup, and `<Sketch>` is memoised on what it draws: re-rendering a parent costs nothing until the shape, an option, or an SVG attribute changes. Inline shape and option objects are compared by value, so props do not need to be memoised.

```bash
npm install @skribble.dev/react
```

## `<Sketch>`

```jsx
import { Sketch, skribbleTheme } from "@skribble.dev/react";

const theme = skribbleTheme();

export function Callout() {
  return (
    <Sketch
      width={120}
      height={60}
      shape={{ type: "curve", points: [[4, 50], [40, 10], [80, 40], [116, 12]], arrowhead: true }}
      label="Points to the sign-up form"
      style={{ color: theme.accent }}
    />
  );
}
```

- `shape` is any [`@skribble.dev/rough` shape](https://github.com/openbudgetfun/skribble/tree/main/js/rough#sketch-a-shape), or an array of them, in the sketch's own coordinates.
- `width` and `height` set the intrinsic size, so CSS can resize the sketch.
- `viewBox` overrides the default `"0 0 width height"` viewport, to crop, zoom, or draw shapes with coordinates outside the positive quadrant.
- Every [sketch option](https://github.com/openbudgetfun/skribble/tree/main/js/rough#options) is a prop: `seed`, `roughness`, `pen`, `fill`, `fillStyle`, `stroke`, `strokeWidth`, and the rest.
- Colours default to `currentColor`, so CSS `color` themes the ink.
- Without a `label`, `title`, or `description` the sketch is decorative (`aria-hidden`). With `label` it becomes `role="img"` with that `aria-label`; `title` renders a `<title>` element (the browser's hover tooltip and a fallback accessible name) and `description` renders a `<desc>`.
- Any other SVG attribute (`className`, `style`, `data-*`) passes through to the `<svg>`.

Requires React 19 or newer; `ref` behaves as a normal prop.

## skribble's colours

<!-- {=npmThemeIntro} -->

`skribbleTheme()` gives a drawing the same colours as skribble's Flutter widgets: white paper and indigo ink, or an indigo night with `appearance: "dark"`. Pick one of five colourways with `colorway`: `"sunny"` (the default), `"berry"`, `"ocean"`, `"citrus"`, or the muted `"quiet"`.

<!-- {/npmThemeIntro} -->

```jsx
import { Sketch, skribbleTheme } from "@skribble.dev/react";

const theme = skribbleTheme({ appearance: "light" });

export function Plots({ names }) {
  return names.map((name, i) => (
    <div key={name} style={{ position: "relative", width: 160, height: 100, color: theme.onColor(theme.accentAt(i)) }}>
      <Sketch
        width={160}
        height={100}
        seed={i + 1}
        shape={{ type: "roundedRectangle", x: 4, y: 4, width: 152, height: 92, radius: theme.radii.card }}
        {...theme.surface(theme.accentAt(i))}
        style={{ position: "absolute" }}
      />
      <h3 style={{ position: "relative", margin: 0, padding: "16px 20px" }}>{name}</h3>
    </div>
  ));
}
```

<!-- {=npmThemeComponents} -->

Spread `theme.surface(wash)`, `theme.control()`, or `theme.action()` over a sketch to ink and fill it as skribble does a card, a field, or its one loud button. The table of colours is in the [`@skribble.dev/rough` README](https://github.com/openbudgetfun/skribble/tree/main/js/rough#skribbles-colours).

<!-- {/npmThemeComponents} -->

## `useSketch`

`useSketch(shape, options)` returns the drawing (`paths`, `drawable`, `style`) and recomputes only when the shape or options would draw something different. Use it to paint the paths yourself, for example inside a larger SVG.

```jsx
const { paths } = useSketch({ type: "circle", x: 50, y: 50, diameter: 80 }, { seed: 3, ...theme.action(theme.active) });
```

## `<SkribbleFonts>`

Render it inside `<head>` to letter the first frame in skribble Noto, with no flash and no layout shift:

```jsx
import { SkribbleFonts, skribbleFontStack } from "@skribble.dev/react";

<html lang="en">
  <head>
    <SkribbleFonts fontUrl="/fonts/SkribbleNoto-Regular.ttf" />
  </head>
  <body style={{ fontFamily: skribbleFontStack }}>{children}</body>
</html>;
```

`fontUrl` is optional: the full font on your own server, for characters outside the embedded Latin core. Pass `nonce` if your Content Security Policy asks for one. React doesn't run scripts it creates in the browser, so an app without server rendering puts `skribbleFontHead()` from `@skribble.dev/rough/font` in its `index.html` instead. See [No flash on first load](https://openbudgetfun.github.io/skribble/guides/first-paint).

## License

MIT

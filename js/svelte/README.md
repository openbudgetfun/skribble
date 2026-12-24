# @skribble.dev/svelte

Hand-drawn SVG sketches for Svelte 5, drawn by [`@skribble.dev/rough`](https://github.com/openbudgetfun/skribble/tree/main/js/rough), skribble's rough engine. Sketches use a fixed seed, so server rendering and hydration agree.

```bash
npm install @skribble.dev/svelte
```

## `<Sketch>`

```html
<script>
  import { Sketch, skribbleTheme } from "@skribble.dev/svelte";

  const theme = skribbleTheme();
</script>

<Sketch
  width={120}
  height={60}
  shape={{ type: "curve", points: [[4, 50], [40, 10], [80, 40], [116, 12]], arrowhead: true }}
  label="Points to the sign-up form"
  style="color: {theme.accent}"
/>
```

- `shape` is any [`@skribble.dev/rough` shape](https://github.com/openbudgetfun/skribble/tree/main/js/rough#sketch-a-shape), or an array of them.
- `width` and `height` set the intrinsic size; `viewBox` overrides the default `"0 0 width height"` viewport, to crop, zoom, or draw shapes with coordinates outside the positive quadrant.
- Every [sketch option](https://github.com/openbudgetfun/skribble/tree/main/js/rough#options) is a prop. Props are reactive: change `seed` or `shape` and the sketch redraws — while changes to presentational attributes such as `class` and `style` pass through without redrawing.
- Colours default to `currentColor`. Without a `label`, `title`, or `description` the sketch is decorative; otherwise it is `role="img"` — `label` sets `aria-label`, `title` renders a `<title>` element (the browser's hover tooltip), and `description` renders a `<desc>`.
- Other attributes pass through to the `<svg>`.
- The `SketchProps` type is exported for wrapper components.

The package also re-exports `sketch()` for drawing paths yourself.

Requires Svelte 5 (the component uses runes) and ships as compiled ESM source, the distribution every Svelte bundler consumes.

## skribble's colours

<!-- {=npmThemeIntro} -->

`skribbleTheme()` gives a drawing the same colours as skribble's Flutter widgets: white paper and indigo ink, or an indigo night with `appearance: "dark"`. Pick one of five colourways with `colorway`: `"sunny"` (the default), `"berry"`, `"ocean"`, `"citrus"`, or the muted `"quiet"`.

<!-- {/npmThemeIntro} -->

```svelte
<script>
  import { Sketch, skribbleTheme } from "@skribble.dev/svelte";

  const theme = skribbleTheme();
  const plots = ["Herbs", "Tulips", "Peas"];
</script>

{#each plots as name, i (name)}
  <div class="plot" style:color={theme.onColor(theme.accentAt(i))}>
    <Sketch
      width={160}
      height={100}
      seed={i + 1}
      shape={{ type: "roundedRectangle", x: 4, y: 4, width: 152, height: 92, radius: theme.radii.card }}
      {...theme.surface(theme.accentAt(i))}
    />
    <h3>{name}</h3>
  </div>
{/each}

<style>
  .plot { position: relative; width: 160px; height: 100px; }
  .plot :global(svg) { position: absolute; }
  .plot h3 { position: relative; margin: 0; padding: 16px 20px; }
</style>
```

<!-- {=npmThemeComponents} -->

Spread `theme.surface(wash)`, `theme.control()`, or `theme.action()` over a sketch to ink and fill it as skribble does a card, a field, or its one loud button. The table of colours is in the [`@skribble.dev/rough` README](https://github.com/openbudgetfun/skribble/tree/main/js/rough#skribbles-colours).

<!-- {/npmThemeComponents} -->

## `<SkribbleFonts>`

Place it once, in the root layout, to letter the first frame in skribble Noto, with no flash and no layout shift:

```svelte
<script>
  import { SkribbleFonts, skribbleFontStack } from "@skribble.dev/svelte";
</script>

<SkribbleFonts fontUrl="/fonts/SkribbleNoto-Regular.ttf" />
<main style:font-family={skribbleFontStack}>Draw it differently</main>
```

`fontUrl` is optional: the full font on your own server, for characters outside the embedded Latin core. See [No flash on first load](https://openbudgetfun.github.io/skribble/guides/first-paint).

## License

MIT

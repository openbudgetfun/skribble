# @skribble.dev/vue

Hand-drawn SVG sketches for Vue 3, drawn by [`@skribble.dev/rough`](https://github.com/openbudgetfun/skribble/tree/main/js/rough), skribble's rough engine. Sketches use a fixed seed, so server rendering and hydration agree.

```bash
npm install @skribble.dev/vue
```

## `<Sketch>`

```html
<script setup>
import { Sketch } from "@skribble.dev/vue";
</script>

<template>
  <Sketch
    :width="120"
    :height="60"
    :shape="{ type: 'curve', points: [[4, 50], [40, 10], [80, 40], [116, 12]], arrowhead: true }"
    label="Points to the sign-up form"
    style="color: tomato"
  />
</template>
```

- `shape` is any [`@skribble.dev/rough` shape](https://github.com/openbudgetfun/skribble/tree/main/js/rough#sketch-a-shape), or an array of them.
- `width` and `height` set the intrinsic size; `viewBox` overrides the default `"0 0 width height"` viewport, to crop, zoom, or draw shapes with coordinates outside the positive quadrant.
- Every [sketch option](https://github.com/openbudgetfun/skribble/tree/main/js/rough#options) is a prop (`seed`, `pen`, `fill`, `fill-style`, ...). The sketch recomputes only when the shape or an option changes; presentational attributes like `class` and `style` fall through without redrawing.
- Colours default to `currentColor`. Without a `label`, `title`, or `description` the sketch is decorative; otherwise it is `role="img"` — `label` sets `aria-label`, `title` renders a `<title>` element (the browser's hover tooltip), and `description` renders a `<desc>`.
- Other attributes fall through to the `<svg>`.
- The `SketchProps` interface is exported for wrapper components.

## `useSketch`

`useSketch(shape, options)` takes values, refs, or getters and returns a computed ref of the drawing. It redraws only when what the inputs draw changes, so a getter that returns a fresh but equal object, such as an inline `:shape` literal, does not redraw on every render. That needs Vue 3.4 or newer; on 3.3 it redraws whenever an input is replaced.

```js
const seed = ref(1);
const drawing = useSketch({ type: "circle", x: 50, y: 50, diameter: 80 }, () => ({ seed: seed.value }));
```

## Letter the first frame

Pass `skribbleFontHeadTags()` to `useHead` (Nuxt, or [unhead](https://unhead.unjs.io)) to draw the first frame in skribble Noto, with no flash and no layout shift, and letter text with `skribbleFontStack`:

```js
import { skribbleFontHeadTags } from "@skribble.dev/vue";

useHead(skribbleFontHeadTags({ fontUrl: "/fonts/SkribbleNoto-Regular.ttf" }));
```

`skribbleFontHead()` returns the same content as HTML, for an `index.html`. See [No flash on first load](https://openbudgetfun.github.io/skribble/guides/first-paint).

## License

MIT

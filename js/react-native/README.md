# @skribble.dev/react-native

Hand-drawn sketches for React Native, drawn by [`@skribble.dev/rough`](https://github.com/openbudgetfun/skribble/tree/main/js/rough) and painted with [react-native-svg](https://github.com/software-mansion/react-native-svg). The same seed draws the same ink as skribble on the web and in Flutter.

```bash
npm install @skribble.dev/react-native react-native-svg
```

## `<Sketch>`

```jsx
import { Sketch } from "@skribble.dev/react-native";

export function Badge() {
  return (
    <Sketch
      width={120}
      height={60}
      color="#2a1a40"
      shape={{ type: "roundedRectangle", x: 4, y: 4, width: 112, height: 52, radius: 12 }}
      fill="#fadb2c"
      fillStyle="hachure"
      label="New"
    />
  );
}
```

- `shape`, `width`, `height`, and every [sketch option](https://github.com/openbudgetfun/skribble/tree/main/js/rough#options) work as in [`@skribble.dev/react`](https://github.com/openbudgetfun/skribble/tree/main/js/react), including the memoisation: re-rendering a parent costs nothing until the drawing or the `<Svg>` props change.
- `viewBox` overrides the default `"0 0 width height"` viewport, to crop, zoom, or draw shapes with coordinates outside the positive quadrant.
- Ink and fill default to `currentColor`. Set the `color` prop to theme them, or pass `stroke` and `fill`.
- Without a `label` the sketch is hidden from screen readers. With one it is an accessible image with that label. (`react-native-svg` has no `<title>` element, so keep the description inside `label`.)
- Other `react-native-svg` props (`style`, `testID`, `onPress`) pass through to the `<Svg>`.

Requires React 19 or newer on React Native 0.76 or newer.

- `useSketch(shape, options)` returns the drawing if you want to paint the paths yourself.

## The first frame

`<Sketch>` draws on its first render: it takes its size from props and measures nothing, so ink never pops in. Text in a custom font can, so keep the splash screen up until the font has loaded, for example with [`expo-splash-screen`](https://docs.expo.dev/versions/latest/sdk/splash-screen/), or embed the font in the app. See [No flash on first load](https://openbudgetfun.github.io/skribble/guides/first-paint).

## License

MIT

# @skribble.dev/react-native

Hand-drawn sketches for React Native, drawn by [`@skribble.dev/rough`](https://github.com/openbudgetfun/skribble/tree/main/js/rough) and painted with [react-native-svg](https://github.com/software-mansion/react-native-svg). The same seed draws the same ink as skribble on the web and in Flutter.

```bash
npm install @skribble.dev/react-native react-native-svg
```

## `<Sketch>`

```jsx
import { Sketch, skribbleTheme } from "@skribble.dev/react-native";
import { useColorScheme } from "react-native";

export function Sun() {
  const theme = skribbleTheme({ appearance: useColorScheme() === "dark" ? "dark" : "light" });
  return (
    <Sketch
      width={80}
      height={80}
      shape={{ type: "circle", x: 40, y: 40, diameter: 68 }}
      {...theme.action(theme.accentAt(0))}
      label="Sunny"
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

## skribble's colours

<!-- {=npmThemeIntro} -->

`skribbleTheme()` gives a drawing the same colours as skribble's Flutter widgets: white paper and indigo ink, or an indigo night with `appearance: "dark"`. Pick one of five colourways with `colorway`: `"sunny"` (the default), `"berry"`, `"ocean"`, `"citrus"`, or the muted `"quiet"`.

<!-- {/npmThemeIntro} -->

```jsx
import { Sketch, skribbleTheme } from "@skribble.dev/react-native";
import { StyleSheet, Text, View } from "react-native";

const theme = skribbleTheme();

export function Plot({ name, index }) {
  const wash = theme.accentAt(index);
  return (
    <View style={{ width: 160, height: 100, padding: 20 }}>
      <Sketch
        width={160}
        height={100}
        seed={index + 1}
        shape={{ type: "roundedRectangle", x: 4, y: 4, width: 152, height: 92, radius: theme.radii.card }}
        {...theme.surface(wash)}
        style={StyleSheet.absoluteFill}
      />
      <Text style={{ color: theme.onColor(wash), fontWeight: "700" }}>{name}</Text>
    </View>
  );
}
```

<!-- {=npmThemeComponents} -->

Spread `theme.surface(wash)`, `theme.control()`, or `theme.action()` over a sketch to ink and fill it as skribble does a card, a field, or its one loud button. The table of colours is in the [`@skribble.dev/rough` README](https://github.com/openbudgetfun/skribble/tree/main/js/rough#skribbles-colours).

<!-- {/npmThemeComponents} -->

## The first frame

`<Sketch>` draws on its first render: it takes its size from props and measures nothing, so ink never pops in. Text in a custom font can, so keep the splash screen up until the font has loaded, for example with [`expo-splash-screen`](https://docs.expo.dev/versions/latest/sdk/splash-screen/), or embed the font in the app. See [No flash on first load](https://openbudgetfun.github.io/skribble/guides/first-paint).

## License

MIT

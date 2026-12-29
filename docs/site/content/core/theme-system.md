---
title: Theme system
description: Deep dive into WiredThemeData, the WiredTheme scope, Material color scheme generation, theme cascading, and dynamic theming.
---

# Theme system

Every Wired widget reads its colors, stroke width, and roughness from a shared theme. The theme system has four parts: `WiredThemeData` (the data), `WiredThemeScope` (the Material-free inherited scope), `WiredTheme` (the same scope plus Material text-style sync), and the app shell (`SkribbleApp`, or `WiredMaterialApp` for apps that still need `MaterialApp`).

## Design tokens

<!-- {=docsDesignTokens} -->

Platform design constants come from one authored file, `design/tokens.json`: the named sRGB swatches (with the Display P3 `oklch()` upgrades Jaspr uses), the five colourways and their light and dark roles, the base stroke width and pen role factors, outline softening weights, tint amounts and night-tint parameters, roughness presets, the default font family name, shared corner radii, the card hachure gap, the edge contrast and tick size of checkboxes and radios, Flutter's ink and button padding, and the shared motion durations. Generated constants live in `packages/skribble/lib/src/design_tokens.g.dart`, `packages/skribble_jaspr/lib/src/design_tokens.g.dart`, `rust/core/src/tokens.rs`, and `js/rough/src/tokens.ts`.

Run `dart run tool/sync_design_tokens.dart` (or `fix:tokens`) to regenerate them, and `--check` (or `lint:tokens`, part of `lint:all` and `fix:all`) to verify they are current. A look change starts in `design/tokens.json`: change the value there, regenerate, and commit the generated files. Never edit a generated constants file by hand. Where a platform deliberately differs from Flutter, such as Jaspr's CSS spacing units, the value stays hand-written beside that platform's code. A swatch with a `p3` value needs both its `hex` and `p3` changed together; the generator rejects a `p3` lightness, hue, or chroma that no longer matches its `hex`.

The lettering web pages embed is generated too. `dart run tool/sync_web_font.dart` (also part of `fix:tokens` and `lint:tokens`) reads `SkribbleNoto-Regular.ttf` and `design/fonts/SkribbleNoto-core.woff2`, and writes the font constants for Jaspr, Rust, and JavaScript and the block in the documentation's and the storybook's `web/index.html`. The same command copies the loading screen that visitors see before Flutter's first frame from `docs/site/web/index.html` to the storybook's page, so change it in the documentation's page only. When the TTF changes, run it with `--subset` inside `devenv shell` to rebuild the WOFF2 first; the check fails until you do.

<!-- {/docsDesignTokens} -->

## WiredThemeData

`WiredThemeData` holds all visual properties that Wired widgets consume.

### Fields

| Field                 | Type              | Default                                | Description                                                                                                           |
| --------------------- | ----------------- | -------------------------------------- | --------------------------------------------------------------------------------------------------------------------- |
| `borderColor`         | `Color`           | `WiredPalette.ink`                     | Full-strength ink for focus rings and selection                                                                       |
| `softenBorders`       | `bool`            | `true` for built-in themes             | Soften surface, idle and disabled outlines                                                                            |
| `textColor`           | `Color`           | `WiredPalette.ink`                     | Primary text color                                                                                                    |
| `disabledTextColor`   | `Color`           | `WiredPalette.mutedInk`                | Text color for disabled states                                                                                        |
| `fillColor`           | `Color`           | `WiredPalette.paper`                   | Interior fill color for shapes                                                                                        |
| `washInkColor`        | `Color?`          | `null` (uses `fillColor`)              | The other ink `onColor` can choose for words on a wash; `inkOn` sets it                                               |
| `markerColor`         | `Color`           | `WiredPalette.sunshine`                | Highlighter wash under selected things, with ink on top                                                               |
| `accentColor`         | `Color`           | `WiredPalette.tomato`                  | Fill of primary actions: filled buttons and the FAB                                                                   |
| `activeColor`         | `Color`           | `WiredPalette.sky`                     | Fill of switched-on controls: switches, checkboxes, radios, sliders, progress                                         |
| `choiceEdge`          | `WiredChoiceEdge` | `shaded`                               | The line round checkboxes and radios: `shaded`, `solid`, or `ink` ([compare them](../widgets/inputs#edges-and-ticks)) |
| `tickSize`            | `WiredTickSize`   | `small`                                | How big the tick in a checkbox is: `small` or `full`                                                                  |
| `accents`             | `List<Color>`     | The `WiredColorway.sunny` washes       | Vivid washes for colour-coding content; read one with `accentAt(index)`                                               |
| `errorColor`          | `Color`           | `WiredPalette.cherry`                  | Ink for errors, 5.3:1 on paper                                                                                        |
| `strokeWidth`         | `double`          | `2` (`kWiredStrokeWidth`)              | Default border stroke width                                                                                           |
| `roughnessLevel`      | `WiredRoughness`  | `playful`                              | Coordinated defaults for borders, icons, pens, and lettering                                                          |
| `pen`                 | `RoughPen`        | Level pen (`RoughPen.ink` for playful) | How lines are inked; an explicit constructor value overrides the preset                                               |
| `roughness`           | `double`          | Level value (`1.1` for playful)        | Resolved amplitude; an explicit constructor value overrides the preset                                                |
| `fontFamily`          | `String`          | `SkribbleNoto` (`font` default)        | Resolved bundled or custom family                                                                                     |
| `fontPackage`         | `String?`         | Font package for bundled families      | Asset package (`WiredFont.packageFor`); null for custom app fonts                                                     |
| `qualifiedFontFamily` | `String`          | `packages/<fontPackage>/<fontFamily>`  | Full asset name the theme applies, with no `package:` on its text styles                                              |
| `fontFamilyFallback`  | `List<String>?`   | `null`                                 | App font families tried after the main family, used as written                                                        |
| `drawConfig`          | `DrawConfig`      | Derived from the level and amplitude   | Resolved drawing configuration; an explicit constructor config takes precedence                                       |

### Outline colours

Notebook is the default across colourways. In light mode, white paper makes a small mark of colour easy to spot. Night mode keeps indigo paper. Use the three pen widths to show what belongs together and where to act.

| Role                                               | Theme value          | Default |
| -------------------------------------------------- | -------------------- | ------- |
| Card, divider, table rule, app bar                 | `surfaceStrokeWidth` | 1px     |
| Idle field, chip, secondary button, floating paper | `controlStrokeWidth` | 1.5px   |
| Primary action, selected chip, focus ring          | `strokeWidth`        | 2px     |

The first two are half and three quarters of the full pen. A custom `borderColor` or `softenBorders: false` keeps a uniform width. Set `softenBorders: true` to use the hierarchy with custom ink.

Built-in themes use four strengths of ink on light and dark paper.

- Use `theme.surfaceBorderColor()` for dividers and app bar lines. Pass a card's wash to `theme.surfaceBorderColor(wash)` so the outline picks up its colour.
- Use `theme.controlBorderColor` for basic buttons, chips and text fields. For disabled outlines, `theme.disabledBorderColor` uses the same quiet ink as dividers.
- Use `theme.outlinedButtonBorderColor` for enabled outlined buttons. Its 85% ink mix stands out against the 70% used for ordinary controls.
- Use `theme.borderColor` for focus rings, focused fields and selected chips.

To restore uniform outlines, pass `softenBorders: false` to `WiredThemeData` or call `theme.copyWith(softenBorders: false)`. All four strengths then use `borderColor`. Setting `borderColor` explicitly also turns softening off by default. Pass `softenBorders: true` alongside it to soften custom ink.

### Creating a Theme

```dart
// Static example: configuration
// Default theme
final theme = WiredThemeData();

// Custom palette
final theme = WiredThemeData(
  borderColor: Color(0xFF2D3436),
  fillColor: Color(0xFFF5F0E1),
  textColor: Color(0xFF2D3436),
  strokeWidth: 2.5,
  roughness: 1.3,
);
```

### Colourways

skribble's colour lives in its colourways. Each keeps deep indigo ink on clean paper, or paper ink on a deep indigo night, and gives every colour role its own colour: a marker for selection, an accent for primary actions, an active colour for switched-on controls, and a run of washes for colour-coding content. A screen with a primary button, a switch, and a selected chip shows three colours, not one.

| Colourway | Marker      | Accent      | Active    | Washes                                           | Mood                         |
| --------- | ----------- | ----------- | --------- | ------------------------------------------------ | ---------------------------- |
| `sunny`   | `sunshine`  | `tomato`    | `sky`     | bubblegum, sky, sunshine, mint, grape, tangerine | The default: bright and warm |
| `berry`   | `bubblegum` | `grape`     | `aqua`    | magenta, tangerine, aqua, sunshine, mint, grape  | Sweet and playful            |
| `ocean`   | `aqua`      | `cobalt`    | `mint`    | aqua, mint, tangerine, sunshine, grape, cobalt   | Fresh and cool               |
| `citrus`  | `lime`      | `tangerine` | `magenta` | lime, bubblegum, sunshine, sky, mint, tangerine  | Loud and zesty               |
| `quiet`   | `lilac`     | `peach`     | `sage`    | lilac, sage, butter, peach                       | Calm: for briefs that ask    |

The accent is the last of the washes, or none of them, so the first few cards you colour with `theme.accentAt(i)` never match the primary button beside them.

```dart
// Static example: configuration
final day = WiredThemeData.colorway(WiredColorway.ocean);
final night = WiredThemeData.colorway(
  WiredColorway.ocean,
  brightness: Brightness.dark,
  roughnessLevel: WiredRoughness.gentle,
);
```

To see them side by side, open the [storybook](https://openbudgetfun.github.io/skribble/storybook/) and pick your colours on its home page.

Every wash reads with indigo or night lettering at 4.5:1 or better, so the same colours glow on night paper. Widgets put their labels in `theme.onColor(wash)`: indigo on a wash in a light theme, night on a wash in a dark one. `theme.onMarkerColor`, `theme.onAccentColor`, and `theme.onActiveColor` are the shortcuts, and `theme.inkOn(wash)` returns a whole theme for content on a coloured surface, which `WiredCard(color: ...)` and `WiredHighlight` apply for you. It darkens the quieter inks too, so a caption keeps 5:1 on a deep wash wherever the ink itself can, and it keeps `errorColor` red while making it dark or bright enough to read. A mark in the same colour as the wash deepens: on a sky-blue card, a ticked box takes `theme.pressedColor(theme.activeColor)`, so it is still blue and still shows.

On a dark panel, such as one coloured with `WiredPalette.nightTint`, `inkOn` keeps the light ink and mixes 30% of the panel into the paper, so the fields and buttons inside sit on the panel instead of looking cut out of it. Labels on a marker or an accent there still take the page's darkest ink, through `washInkColor`.

`WiredThemeData.cuddly(brightness: ...)` is the sunny colourway at either brightness. `WiredPalette` exposes every colour by name: the paper, night, ink, and muted inks, the vivid sunshine, tomato, tangerine, sky, aqua, mint, lime, bubblegum, magenta, grape, cobalt, and cherry, the quiet lilac, peach, sage, and butter, and a deep dusk for a wash that keeps paper ink on night paper. See [Vivid and alive](/guides/vivid-design) for how to use them.

### Modern colour: OKLCH, Display P3, and tints

Every vivid colour is defined in OKLCH, the perceptual colour space of modern CSS (`oklch(L C h)`). Most sit at the edge of the sRGB gamut for their lightness: the most saturated colour a screen can show there. Aqua, lime, and magenta stop a little short of it, because at full strength they glare beside the others. Each constant's dartdoc gives its `oklch()` value, and the `skribble_jaspr` stylesheet pushes the same lightness and hue further into the Display P3 gamut on screens that can show it.

For big surfaces such as page sections, panels, and banners, a full wash shouts. `theme.tintAt(index)` mixes the wash into the paper instead: 38% of it by day, and a night tint (below) on night paper:

```dart
// Static example: configuration
final theme = WiredTheme.of(context);
WiredCard(
  height: null,
  color: theme.tintAt(2), // a soft sunshine tint in sunny, by day and night
  child: const Text('This week'),
);
final custom = WiredPalette.mix(WiredPalette.grape, theme.fillColor, 0.15);
```

`WiredPalette.mix` blends in the OKLab colour space, the same as CSS `color-mix(in oklab, grape 15%, paper)`, so a tint keeps its hue instead of greying out the way an sRGB blend does. Indigo ink reads on every tint in light and dark themes.

On night paper a plain mix greys out, and warm washes turn olive. There `tintAt` uses `WiredPalette.nightTint(wash, theme.fillColor)`, which mixes 24% of the wash into the night in OKLab, like `mix`, then lifts the result's colourfulness 1.8 times, so a dark panel glows faintly in the wash's own hue while paper ink keeps more than 7:1 on it. Warm washes (OKLCH hue 20° to 140°) cancel the night's blue and would go grey-mauve or brown, so they take a colour from the evening sky instead: sunshine a deep indigo and tangerine a berry red. A pastel gets a gentler share of the same colours. Draw the panel's outline in the full wash, so a sunshine panel still reads as the yellow one. The Rust, Jaspr, and JavaScript themes tint night paper the same way.

The paper counts as night when the theme's `textColor` is lighter than its `fillColor`, as it is in `WiredThemeData.colorway(..., brightness: Brightness.dark)` and in a custom theme with light ink on dark paper. Inside a card, `inkOn` decides: on a bright wash at night the ink and paper swap, so tints there are day tints, and on a dark panel the ink stays light, so tints there glow against the panel's paper.

Pass `amount` for a plain mix of exactly that much of the wash on either paper. `theme.tintAt(i, amount: .5)` is half the wash by day and by night, and `amount: 0` and `amount: 1` give the paper and the wash. Before night tints became the default, `tintAt` mixed 38% into night paper too; `theme.tintAt(i, amount: .38)` gives those colours back. Call `WiredPalette.nightTint` yourself for a night tint of a colour that is not one of the theme's washes, or for a different amount:

```dart
// Static example: configuration
final theme = WiredTheme.of(context);
final panel = theme.tintAt(2); // nightTint on night paper, a 38% mix by day
final plain = theme.tintAt(2, amount: .38); // a 38% mix on either paper
final brand = WiredPalette.nightTint(WiredPalette.cobalt, theme.fillColor);
```

### Paint by hue

`accentAt` counts through the washes, so `accentAt(2)` is yellow in sunny and orange in berry. That suits a list. A picture needs its sun to be yellow and its leaves to be green, so ask for a colour by name with `accentLike`. It returns the theme's own colour that is nearest in hue:

```dart
// Static example: configuration
final theme = WiredTheme.of(context);
final sun = theme.accentLike(WiredPalette.sunshine);
final leaf = theme.accentLike(WiredPalette.mint);
```

It looks through the washes, the marker, the accent, and the active colour. `WiredMeadow`, the animals in it, and the sun beside `WiredTimePicker` are painted this way, so a chick is yellow in every vivid colourway and butter in quiet.

`paperBackgroundColor` lifts light paper softly toward white and leaves dark paper as it is: mixing white into the night would grey it out.

### Quieter inks

These inks write everything on the page:

| Ink                  | Use it for                                                                                                                       |
| -------------------- | -------------------------------------------------------------------------------------------------------------------------------- |
| `textColor`          | Titles, running text, labels, and icons.                                                                                         |
| `secondaryTextColor` | Captions, subtitles, and the label of a tab that is not selected. It sits halfway between the other two.                         |
| `disabledTextColor`  | Placeholders and controls that are switched off. Don't use it for text people need to read.                                      |
| `idleLabelColor`     | The label of a chip or segment that is not picked: `textColor` by day, and `secondaryTextColor` at night, where white ink glows. |

`secondaryTextColor` and `idleLabelColor` are worked out from the other two, so they follow `copyWith` and `inkOn`.

### How controls answer

Every control says the same things the same way, so a reader who has learned one has learned them all.

| When a control is   | It                                                                                                                                                                                                                                                                                                              |
| ------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Under the mouse     | Colours in, half way to `theme.pressedColor(fill)`: a pale splash of the `activeColor` on bare paper, and a deeper shade of its own colour on a wash.                                                                                                                                                           |
| Held down           | Colours in all the way to `theme.pressedColor(fill)`.                                                                                                                                                                                                                                                           |
| Reached by keyboard | Wears a ring: a line in the full pen, 4 pixels outside its box, with a band of the `activeColor` inside the line and a sliver of paper between the two. The ring follows the control's shape, takes up no room, and moves nothing.                                                                              |
| Holding a mistake   | Blushes: a field with an error sits on `theme.errorPaper`, inside a line of `theme.errorColor`, over a message with an icon.                                                                                                                                                                                    |
| Switched off        | Gives up its colour. Its outline fades to `theme.disabledBorderColor` and its words to `theme.disabledTextColor`. One that was chosen keeps a heavier line in `theme.disabledTextColor`, with its tick, its dot, or a faint wash of ink, so the choice still shows. It ignores taps and leaves focus traversal. |

A finger leaves no ring behind it: the ring shows when the keyboard moves the focus, and round a text field for as long as you write in it.

With [motion](motion#turn-motion-off) off, the colours change at once.

Use the same colours for a control of your own. `pressedColor()` on its own is the splash for bare paper. The theme's `secondaryTextColor` keeps a contrast of 4.5:1 on it in every colourway, by day and by night.

```dart
// Static example: api
final theme = WiredTheme.of(context);
final wash = theme.accentAt(2);
final held = theme.pressedColor(wash);
final hovered = Color.lerp(wash, held, .5);
```

Controls grow with the reader's text, too. The icons beside words grow up to 1.6 times, and checkboxes, radios, switches, slider thumbs, and navigation pills up to 1.4 times, so none of them looks lost beside large words.

### copyWith

Derive a new theme from an existing one, overriding specific fields:

```dart
// Static example: configuration
final baseTheme = WiredThemeData();
final boldTheme = baseTheme.copyWith(
  strokeWidth: 4,
  roughness: 2,
);
```

### Choosing a pen

Each roughness level brings its own pen: gentle draws with a fineliner, playful with ink, and expressive with a brush. Pass `pen` to keep a level's geometry and lettering but change how its lines are inked. `RoughPen.uniform` gives constant-width lines. See [Pens](/core/rough-engine#pens).

```dart
// Static example: configuration
final theme = WiredThemeData(
  roughnessLevel: WiredRoughness.expressive,
  pen: RoughPen.fineliner,
);
```

### drawConfig Getter

When no `DrawConfig` is passed to the constructor, the getter derives a `DrawConfig` using the theme’s `roughness`. When a custom config is provided, that value is used instead:

```dart
// Static example: configuration
final theme = WiredThemeData(
  drawConfig: DrawConfig.build(roughness: 0.5, seed: 99),
);
print(theme.drawConfig.roughness); // 0.5
```

### defaultTheme

A static singleton that holds the default theme:

```dart
// Static example: api
final fallback = WiredThemeData.defaultTheme;
```

This is the value returned by `WiredTheme.of(context)` when no ancestor `WiredTheme` exists in the tree.

## WiredTheme scope

`WiredTheme` is a `HookWidget` backed by an internal `InheritedTheme`. It provides drawing data and matching typography to descendant Wired widgets. Its constructor and `WiredTheme.of(context)` lookup retain their existing API.

### of(context)

The standard lookup method:

<!-- {=docsThemeReadPattern} -->

```dart
// Static example: custom-class
@override
Widget build(BuildContext context) {
  final theme = WiredTheme.of(context);

  // Use theme values for all visual properties
  final borderColor = theme.borderColor;
  final fillColor = theme.fillColor;
  final textColor = theme.textColor;
  final strokeWidth = theme.strokeWidth;
  final roughness = theme.roughness;
  final drawConfig = theme.drawConfig;
  final inkExtent = theme.inkExtent;
  // ...
}
```

<!-- {/docsThemeReadPattern} -->

If no `WiredTheme` ancestor exists, `of` returns `WiredThemeData.defaultTheme` rather than throwing. This means Wired widgets work without any explicit theme setup -- they just use default colors.

### Placing WiredTheme in the Tree

```dart
// Static example: setup
WiredTheme(
  data: WiredThemeData(
    borderColor: Colors.indigo,
    fillColor: Color(0xFFF0EDE5),
  ),
  child: MaterialApp(
    home: Scaffold(
      body: WiredButton(
        onPressed: () {},
        child: Text('Themed button'),
      ),
    ),
  ),
)
```

### updateShouldNotify

`WiredTheme` compares the `data` reference. When you pass a new `WiredThemeData` instance, all dependent widgets rebuild:

```dart
// Static example: api
@override
bool updateShouldNotify(WiredTheme oldWidget) {
  return data != oldWidget.data;
}
```

## toColorScheme()

`WiredThemeData` can generate a Material `ColorScheme` from its colors:

```dart
// Static example: api
ColorScheme toColorScheme({Brightness? brightness})
```

```dart
// Static example: api
final scheme = theme.toColorScheme();
print(scheme.primary); // same as theme.borderColor
```

The method starts from `ColorScheme.fromSeed` with `borderColor` as the seed, then puts skribble's own colors in every slot Material draws with: ink in `primary`, the marker in `primaryContainer`, the accent in `tertiary`, and paper in every `surface`. [Material bridge](/core/material-bridge#colorscheme-generation) lists them all.

The brightness follows the paper, so a theme on dark paper makes a dark scheme. Pass `brightness` to choose it yourself.

## toThemeData()

Converts the Wired theme into a complete Material `ThemeData`:

```dart
// Static example: api
ThemeData toThemeData({
  Brightness? brightness,
  bool useMaterial3 = true,
  TextTheme? textTheme,
})
```

Material's own buttons, fields, chips, cards, menus, dialogs, and pickers take skribble's outlines, washes, and lettering from it. `WiredMaterialApp` and `WiredMaterialTheme` install it for you.

| Material property         | Wired theme mapping                        |
| ------------------------- | ------------------------------------------ |
| `colorScheme`             | `toColorScheme()`                          |
| `scaffoldBackgroundColor` | `paperBackgroundColor`                     |
| `canvasColor`             | `fillColor`                                |
| `dividerColor`            | `surfaceBorderColor()`                     |
| `textTheme`               | Body and display colors set to `textColor` |
| `iconTheme`               | Color set to `textColor`                   |
| `primaryIconTheme`        | Color set to `colorScheme.onPrimary`       |
| Every component theme     | [Skribble's recipe for that component][m]  |

[m]: /core/material-bridge#theme-component-mapping

`toColorScheme()` and `toThemeData()` belong to the [Material bridge](/core/material-bridge). They are an extension that `package:skribble/skribble.dart` exports, so skribble's core theme does not depend on Material.

## paperBackgroundColor

A computed getter that produces a soft, paper-like background tone by alpha-blending `fillColor` over white:

```dart
// Static example: api
Color get paperBackgroundColor =>
    Color.alphaBlend(fillColor.withValues(alpha: 0.92), Colors.white);
```

This is used as the `scaffoldBackgroundColor` in `toThemeData()`, giving Material pages a subtle off-white that matches the Wired aesthetic.

## Theme Cascading

Theme data flows through three levels:

```
SkribbleApp(wiredTheme: ...)     <- or WiredMaterialApp / WiredTheme directly
    |
    v
WiredThemeScope(data: ...)       <- injected automatically
    |
    v
WiredTheme.of(context)           <- individual widgets read here
```

### Level 1: The app shell

`SkribbleApp` accepts a `wiredTheme` parameter and installs a `WiredThemeScope` above its `WidgetsApp`. The scope also sets the default text style (the theme's font and `textColor`), the icon colour (`textColor`), and the caret and text-selection colours for its subtree, so plain `Text` and `Icon` widgets follow the ink. `WiredTheme` is the Material-syncing variant of that boundary: it installs the same scope and also rewrites the surrounding Material text theme, which is what `WiredMaterialApp` uses. See [App shell](../core/app-shell).

What opens over the page, such as a menu, a dialog or a sheet, is written on fresh paper even when its button sits on a coloured card. Those widgets read `WiredThemeScope.paperOf(context)`, which skips the themes that `inkOn` makes for a wash and returns the nearest one on plain paper. Use it in overlays of your own, and dim the page behind them with `theme.scrimColor`: a thin veil of the theme's ink by day, and a deeper shade of its paper at night.

### Level 2: Nested WiredTheme

You can insert additional `WiredTheme` ancestors to override the theme for a subtree:

```dart
// Static example: pseudocode
WiredMaterialApp(
  wiredTheme: globalTheme,
  home: Column(
    children: [
      WiredButton(...), // uses globalTheme

      WiredTheme(
        data: globalTheme.copyWith(borderColor: Colors.red),
        child: WiredButton(...), // uses red borders
      ),
    ],
  ),
)
```

### Level 3: Per-Widget Overrides

Some widgets accept color parameters directly. These take precedence over the theme:

```dart
// Static example: configuration
WiredRectangleBase(
  borderColor: Colors.blue, // overrides theme.borderColor
  fillColor: Colors.yellow, // overrides theme.fillColor
)
```

## Dark Mode and High-Contrast Support

Both app shells accept four theme variants:

```dart
// Static example: setup
SkribbleApp(
  wiredTheme: lightTheme,
  darkWiredTheme: darkTheme,
  highContrastWiredTheme: highContrastLight,
  highContrastDarkWiredTheme: highContrastDark,
  themeMode: SkribbleThemeMode.system,
  home: MyHomePage(),
)
```

The app resolves which `WiredThemeData` to use based on the theme mode and the platform's accessibility settings. `WiredMaterialApp` uses Material's `ThemeMode` and maps it onto `SkribbleThemeMode`:

| SkribbleThemeMode | High Contrast Off                                                        | High Contrast On             |
| ----------------- | ------------------------------------------------------------------------ | ---------------------------- |
| `light`           | `wiredTheme`                                                             | `highContrastWiredTheme`     |
| `dark`            | `darkWiredTheme`                                                         | `highContrastDarkWiredTheme` |
| `system`          | Platform brightness selects light or dark, then high-contrast is checked |                              |

Fallback behavior: if `darkWiredTheme` is not provided, `wiredTheme` is used for dark mode. Similarly, the high-contrast variants fall back to their non-high-contrast equivalents.

### Example: Dark Theme

```dart
// Static example: configuration
final lightTheme = WiredThemeData(
  borderColor: WiredPalette.ink,
  fillColor: WiredPalette.paper,
  textColor: WiredPalette.ink,
);

final darkTheme = WiredThemeData(
  borderColor: Color(0xFFB0BEC5),
  fillColor: Color(0xFF263238),
  textColor: Color(0xFFECEFF1),
);

WiredMaterialApp(
  wiredTheme: lightTheme,
  darkWiredTheme: darkTheme,
  themeMode: ThemeMode.system,
  home: MyHomePage(),
)
```

## Dynamic Theming with Hooks

Because every widget uses `HookWidget`, you can build dynamic theme switchers with `useState`:

```dart
// Static example: setup
class ThemeSwitcherApp extends HookWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = useState(false);

    final lightTheme = WiredThemeData(
      borderColor: WiredPalette.ink,
      fillColor: WiredPalette.paper,
    );
    final darkTheme = WiredThemeData(
      borderColor: Color(0xFFB0BEC5),
      fillColor: Color(0xFF263238),
      textColor: Color(0xFFECEFF1),
    );

    return WiredMaterialApp(
      wiredTheme: lightTheme,
      darkWiredTheme: darkTheme,
      themeMode: isDark.value ? ThemeMode.dark : ThemeMode.light,
      home: Scaffold(
        body: Center(
          child: WiredButton(
            onPressed: () => isDark.value = !isDark.value,
            child: Text(isDark.value ? 'Light Mode' : 'Dark Mode'),
          ),
        ),
      ),
    );
  }
}
```

## Advanced: Custom DrawConfig Per Widget

While most widgets inherit `DrawConfig` from the theme, you can override it at the widget level for isolated effects -- for example, making a single card extra rough while the rest of the UI stays smooth.

Pass a custom `DrawConfig` directly to `WiredCanvas`:

```dart
// Live example: theme-drawing-1
Builder(
  builder: (context) {
    final theme = WiredTheme.of(context);
    return SizedBox(
      width: 240,
      height: 140,
      child: WiredCanvas(
        painter: WiredRectangleBase(
          fillColor: theme.accentAt(4),
          borderColor: theme.borderColor,
        ),
        fillerType: RoughFilter.hachureFiller,
        drawConfig: DrawConfig.build(roughness: 4, bowing: 3, seed: 42),
      ),
    );
  },
)
```

Or use `RoughBoxDecoration` with a custom config:

```dart
// Live example: theme-drawing-2
Builder(
  builder: (context) {
    final theme = WiredTheme.of(context);
    return Container(
      padding: kWiredInkPadding,
      decoration: RoughBoxDecoration(
        borderStyle: RoughDrawingStyle(width: 2, color: theme.borderColor),
        drawConfig: DrawConfig.build(roughness: 0.3), // very smooth
      ),
      child: const Text('Barely rough'),
    );
  },
)
```

You can also set a custom `DrawConfig` on the theme itself to affect all widgets:

```dart
// Static example: configuration
final theme = WiredThemeData(
  drawConfig: DrawConfig.build(
    roughness: 2.5,
    bowing: 2,
    seed: 7,
  ),
);
```

## App-wide roughness levels

Choose a level once at the app root. The theme coordinates borders, rough icons, and all four lettering styles:

```dart
// Static example: setup
WiredMaterialApp(
  wiredTheme: WiredThemeData(
    roughnessLevel: WiredRoughness.gentle,
    borderColor: const Color(0xFF624079),
    fillColor: const Color(0xFFFFFBEF),
  ),
  home: const MyHomePage(),
)
```

<!-- {=docsRoughnessLevelTable} -->

Playful is the default. The docs toolbar switches the ink between Gentle, Playful, and Expressive without resetting the current page; the default Noto lettering stays the same at every level. [Compare the original and roughened Casual, Linear, and Mono fonts](/core/font-comparison).

| Level        | Appearance                                   | Border amplitude | Font deformation | Casual family     |
| ------------ | -------------------------------------------- | ---------------- | ---------------- | ----------------- |
| `gentle`     | Softer handwriting and gently bowed edges    | 0.9              | 12               | `SkribbleGentle`  |
| `playful`    | Neat, lightly wavering notebook ink          | 1.1              | 20               | `SkribblePlayful` |
| `expressive` | Strong lettering and locally wandering edges | 1.8              | 28               | `Skribble`        |

The default typeface is `WiredFont.noto`. Its round pen and subtle wobble keep numbers, short labels and longer paragraphs easy to read. The optional `WiredFont.notoSketch` and `WiredFont.notoLively` add more variation for short notes. See [Compare the lettering](/core/font-comparison#skribble-noto). Reserve Recursive for accents or code. Those faces follow the roughness level and need explicit registration in your app. See [Recursive faces](/getting-started/installation#recursive-faces).

Notebook uses a 2px pen (`kWiredStrokeWidth`) for primary actions and selection, 1.5px for idle controls and 1px for card outlines and dividers. These widths scale with `strokeWidth`. Every Recursive face, in all seven weights and their italics, retains the source character coverage, advance widths, and shaping tables, so level changes do not intentionally reflow text. The fonts ship in the packages and work offline. Each of the three Recursive typefaces has 42 static faces: seven weights, upright and italic, at each of the three levels. Font deformation is the roughening strength per 1,000 units per em. skribble Noto ships one Regular face per level, and Flutter synthesizes bold and italic from it. The three levels are separate font families. Plain Noto keeps letter shapes consistent. Sketch varies repeated Latin letters.

<!-- {/docsRoughnessLevelTable} -->

For a section with quieter ink, inherit the palette and override only its level:

```dart
// Static example: setup
WiredTheme(
  data: WiredTheme.of(context).copyWith(
    roughnessLevel: WiredRoughness.gentle,
  ),
  child: const MyQuietSection(),
)
```

<!-- {=docsRoughnessLevelBehavior} -->

`WiredTheme` updates plain `Text`, the Material compatibility text theme, and the inherited drawing settings. Its internal `InheritedTheme` also supports captured theme scopes for overlays. Changing a level does not reset control state. Widgets without their own text style inherit the selected family; explicitly styled text, custom fonts, explicit `DrawConfig` values, and artwork with a fixed drawing configuration remain deliberate overrides.

`copyWith` preserves explicit overrides, even when the level changes. For example, a custom `fontFamily` remains custom; a manually supplied `roughness` remains the geometry amplitude. Create fresh `WiredThemeData(roughnessLevel: ...)` to return all those controls to preset defaults. Explicit widget drawing configurations take precedence over the theme.

For custom tuning, `roughness` and `DrawConfig` continue to accept numeric settings. `DrawConfig.lineWobble` controls local wandering: zero restores the earlier bowed-edge renderer; values through one increase the local wavering. Geometry controls do not deform a font at runtime. To generate a custom font between the bundled levels, run:

```bash
dart run packages/skribble_font_roughen/bin/skribble_font_roughen.dart \
  input.ttf MyInk-Regular.ttf --jitter 23.5 --family MyInk
```

Repeat with the matching source and `--variant` for each desired weight/style. Register the resulting files in your app's `pubspec.yaml`, then set `fontFamily: 'MyInk'`. Family names use 1–48 ASCII letters, digits, or hyphens and begin with a letter, so their generated PostScript names remain valid. `--jitter` accepts finite values from 0 through 50.

Rebuild every bundled level with `dart run packages/skribble_font_roughen/bin/roughen_fonts.dart`; add `--check` to verify generated artifacts. The storybook's persistent **Ink style** picker changes the app-level theme and follows navigation to every category.

<!-- {/docsRoughnessLevelBehavior} -->

## Decorative motion

`motionEnabled` defaults to `true` and is preserved by `copyWith`. Set it to `false` at the app root to settle decorative ink throughout the app. Nested motion boundaries cannot override a disabled ancestor, and platform reduced motion always wins. See [Ink motion](motion) for opt-in drawing transitions.

## Designer reference

The [design kit](../reference/design-kit) collects pen width, stable seeds, roughness presets, reserved bleed, and the names of all bundled font families in one reference. Its exporter reuses the rough engine and copies the shipped fonts for use in design tools.

## Storybook lettering and borders

The storybook bundles `skribble_font_noto` and the other skribble Noto levels, and declares every `skribble_font_recursive` face in its pubspec. Its toolbar starts on Noto and selects any bundled typeface alongside Gentle, Playful, or Expressive ink. The font specimen covers weights 300 through 900 and italics; the variable-font page lets you change weight, casualness, monospace, slant, and cursive letterforms.

Rounded borders retain smooth corner joins while long edges wander locally. Gentle keeps the softer bowed treatment. Playful and Expressive introduce several small changes of direction along wide cards, without increasing their layout size.

Rounded border variation shares the widget's reserved ink bleed with the offset of each pen pass. Even expressive strokes and their Bézier control points stay inside that allowance, so stronger local variation does not clip at the widget edge.

Icons use the same three levels across all six catalogs. Gentle adds subtle wavering, Playful increases contour variation, and Expressive makes it stronger. Filled silhouettes and SVG outline strokes both respond. `WiredIcon`, `WiredSvgIcon`, and `SkribbleIcon` share this treatment; an explicit icon `drawConfig` takes precedence. Open an icon in the storybook to compare all three levels at 24, 48, and 96 pixels.

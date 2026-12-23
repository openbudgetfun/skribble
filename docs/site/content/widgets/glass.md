---
title: Glass
description: Hand-drawn glass for bars, sidebars, and floating controls, inspired by Apple's Liquid Glass.
---

# Glass

`WiredGlass` is a pane of hand-drawn glass. It blurs and brightens whatever is behind it, then skribble inks a rough rim and a glint on top: two quick white pen strokes where the light catches the glass. Labels stay crisp ink above it.

```dart
// Live example: glass
SizedBox(
  height: 140,
  child: Stack(
    alignment: Alignment.center,
    children: [
      Positioned.fill(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final wash in WiredColorway.sunny.accents)
              Expanded(child: ColoredBox(color: wash)),
          ],
        ),
      ),
      WiredGlassGroup(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: WiredGlass(
                padding: kWiredButtonPadding,
                child: Text('Make something lovely'),
              ),
            ),
            const SizedBox(width: 12),
            WiredGlass(
              variant: WiredGlassVariant.prominent,
              tint: const Color(0xffff6b4a),
              padding: kWiredButtonPadding,
              child: const Text('Go'),
            ),
          ],
        ),
      ),
    ],
  ),
)
```

## Where glass goes

Glass is the navigation layer that floats over content, as Apple describes in [Adopting Liquid Glass](https://developer.apple.com/documentation/technologyoverviews/adopting-liquid-glass). Content stays the opaque, colour-coded stickers skribble already draws.

- Use glass for sidebars, toolbars, tab bars, inspectors, floating action bars, and sheets.
- Keep cards, list rows, charts, and running text off glass.
- Never put a pane on another pane. Mark a selected row or segment inside a pane with a `markerColor` wash, such as `WiredCard(color: theme.markerColor, ...)`.
- Keep one loud action per screen: the `prominent` pane fills with the theme's `accentColor`.
- Glass needs something to show through. Put a sketched hero, doodles, or content that scrolls beneath it behind the panes.

## How a pane is made

From the bottom up:

1. **Backdrop**: what is behind the pane, blurred by `blurSigma` and saturated by `saturation` so colour stays vivid through the glass.
2. **Frost**: paper mixed into the glass (`frost`), enough for a label to read over anything. `clear` glass takes far less and blurs less, so shapes behind it stay shapes. At night the frost is moonlit, a little lighter than the paper, so regular glass still looks frosted over a dark sky.
3. **Wash**: for `tinted` glass, a clean tint of the wash, mixed as pigment before the page shows through, so it never turns muddy.
4. **Rim**: a rough outline at `rimStrength` of the theme's ink, lighter than a card's outline so the pane reads as glass. `prominent` glass is a primary action, so its rim is full ink.
5. **Glint**: two white brush strokes, top left and bottom right, that run just inside the rim and turn with its corners.
6. **Label**: the child, with a soft paper halo behind text (`labelHalo`).

The drop shadow is drawn only outside the pane, so it never greys the backdrop.

## WiredGlass

```dart
// Static example: api
WiredGlass(
  variant: WiredGlassVariant.tinted,
  tint: WiredTheme.of(context).accentAt(2),
  borderRadius: const BorderRadius.all(Radius.circular(24)),
  padding: kWiredInkPadding,
  child: const Text('Weekend'),
)
```

### Constructor parameters

| Parameter      | Type                 | Default            | Description                                                                                                  |
| -------------- | -------------------- | ------------------ | ------------------------------------------------------------------------------------------------------------ |
| `child`        | `Widget?`            | `null`             | The pane's content, drawn crisp above the glass.                                                             |
| `variant`      | `WiredGlassVariant`  | `regular`          | `regular`, `clear`, `tinted`, or `prominent`.                                                                |
| `tint`         | `Color?`             | `null`             | The wash of `tinted` glass (default `markerColor`) or the fill of `prominent` glass (default `accentColor`). |
| `borderRadius` | `BorderRadius?`      | `null`             | The pane's corners. Null draws a capsule; use `BorderRadius.circular(24)` for a sidebar or a sheet.          |
| `padding`      | `EdgeInsetsGeometry` | `kWiredInkPadding` | Space between the rim and the child. Use `kWiredButtonPadding` for a capsule that holds a label.             |
| `seed`         | `int?`               | `null`             | Varies the hand behind the rim and glint, so neighbouring panes do not look stamped out.                     |

The pane grows with its content and takes the constraints its parent gives it, so `Positioned(top: 10, bottom: 10, width: 240, child: WiredGlass(...))` makes a full-height sidebar.

### Variants

| Variant     | Use it for                                                                       | Apple's equivalent              |
| ----------- | -------------------------------------------------------------------------------- | ------------------------------- |
| `regular`   | Bars, sidebars, and floating controls.                                           | `Glass.regular`                 |
| `clear`     | Panes over photos, maps, and other bold media. Dim what is behind bright labels. | `Glass.clear`                   |
| `tinted`    | Colour-coded panes, with `tint: theme.accentAt(i)`.                              | `Glass.regular.tint(_:)`        |
| `prominent` | The one loud action on a screen. Its label is inked with `theme.inkOn`.          | `.buttonStyle(.glassProminent)` |

## WiredGlassGroup

Every pane reads the screen behind it. Wrap the panes of one toolbar or sidebar in a `WiredGlassGroup` so they share a single read, the way Apple's [`GlassEffectContainer`](https://developer.apple.com/documentation/swiftui/glasseffectcontainer) groups Liquid Glass. It uses Flutter's [`BackdropGroup`](https://api.flutter.dev/flutter/widgets/BackdropGroup-class.html) and draws nothing itself.

```dart
// Static example: api
WiredGlassGroup(
  child: Row(
    children: [
      const WiredGlass(child: Text('Back')),
      const Spacer(),
      const WiredGlass(
        variant: WiredGlassVariant.prominent,
        padding: kWiredButtonPadding,
        child: Text('New plan'),
      ),
    ],
  ),
)
```

## WiredGlassStyle and WiredGlassTheme

`WiredGlassStyle` holds the glass tokens. Install one with `WiredGlassTheme` to change every pane below it; without one, `WiredGlassStyle.of(context)` returns the defaults.

```dart
// Static example: configuration
WiredGlassTheme(
  data: const WiredGlassStyle(blurSigma: 6, glint: false),
  child: child,
)
```

| Field                | Type      | Default | Description                                                                    |
| -------------------- | --------- | ------- | ------------------------------------------------------------------------------ |
| `blurSigma`          | `double`  | `3.2`   | How far the backdrop is blurred. Zero keeps it sharp.                          |
| `saturation`         | `double`  | `1.7`   | How much the backdrop's colour is boosted. One leaves it as it is.             |
| `frost`              | `double?` | `null`  | Paper mixed into the glass, 0 to 1. Null picks 0.58 on light and 0.55 on dark. |
| `rimStrength`        | `double`  | `0.62`  | The rim's opacity relative to a card's outline.                                |
| `glint`              | `bool`    | `true`  | Whether to draw the two white glint strokes.                                   |
| `labelHalo`          | `bool`    | `true`  | Whether text gets a soft paper halo so it reads over any colour.               |
| `reduceTransparency` | `bool`    | `false` | Swaps the glass for frosted paper with the same rim, and no blur or glint.     |

## Accessibility

- **Reduce transparency.** Flutter's `MediaQuery` has no reduce-transparency setting yet, so pass it yourself: read macOS's [`accessibilityDisplayShouldReduceTransparency`](https://developer.apple.com/documentation/appkit/nsworkspace/accessibilitydisplayshouldreducetransparency) or the web's [`prefers-reduced-transparency`](https://developer.mozilla.org/en-US/docs/Web/CSS/@media/prefers-reduced-transparency), and install `WiredGlassStyle(reduceTransparency: true)`.
- **High contrast.** When `MediaQuery.highContrastOf(context)` is true, the rim is drawn solid and wider, and the frost doubles its blur.
- **Label contrast.** Each variant picks its label ink for what shows through it: `prominent` reads against its solid surface, `tinted` against its wash, and `clear` keeps the page's own ink inside a denser paper halo, because a busy backdrop shows through. The halo is always the opposite of the label ink.
- **Semantics.** The rim and glint are excluded from semantics and ignore pointers; the child's semantics and taps pass straight through.

## Rendering and native Liquid Glass

`WiredGlass` is drawn by Flutter on every platform, using a [`BackdropFilter`](https://api.flutter.dev/flutter/widgets/BackdropFilter-class.html) for the blur and saturation. It does not yet bend the backdrop at the edges the way Apple's material does; a refraction shader through [`ImageFilter.shader`](https://api.flutter.dev/flutter/dart-ui/ImageFilter/ImageFilter.shader.html), which needs Impeller, is planned.

The variants and the group follow Apple's API so a native renderer can take over later: SwiftUI's [`glassEffect(_:in:)`](https://developer.apple.com/documentation/swiftui/view/glasseffect(_:in:)) and AppKit's [`NSGlassEffectView`](https://developer.apple.com/documentation/appkit/nsglasseffectview) on macOS 26. In Rust, leptoskit builds real AppKit views and can use `NSGlassEffectView` directly, with skribble's ink drawn on top.

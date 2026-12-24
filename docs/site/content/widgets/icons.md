---
title: Icons
description: Hand-drawn icon rendering, SVG icon data, animated icons, and the rough icon generation pipeline in skribble.
---

# Icons

skribble draws icons by hand. Strokes are inked with the theme's pen, so they taper and swell like every other line in the interface; silhouettes waver and can be filled solid, hatched, or left as an inked outline. Every icon honours a **weight** from 100 to 700, so you can make icons thinner or bolder without changing sets.

The core package ships 60 of its own drawings, `SkribbleGlyphs`, which Wired widgets use for their checks, chevrons, and close buttons. Larger catalogs (Material, Lucide, Boxicons, and brand sets) live in separate packages.

---

In the storybook, open **Rough icons** to compare an icon's Regular, Outlined, Rounded, and Sharp drawings side by side on one card. Enter words such as `access alarm`, the identifier `access_alarm` or a hexadecimal code point. Select a drawing to see its exact identifier and compare it at 24, 48 and 96 logical pixels.

## WiredIcon

Draws a Flutter `IconData` by hand. Material icons that are line drawings already (arrows, chevrons, a tick, and the outlined home, search, mail, and so on) are drawn with the matching `SkribbleGlyphs`: one stroke of the pen for each line, whichever catalog is registered. Everything else, and any icon given a `fillStyle` or `markerColor` of its own, comes from the registered catalog (see [Activating Material icons](#activating-material-icons)). Without a catalog, the solid versions of those icons take the glyphs too, and anything else falls back to Flutter's `Icon`.

```dart
// Live example: icon
const Wrap(
  spacing: 24,
  children: [
    WiredIcon(
      icon: IconData(0xe318, fontFamily: 'MaterialIcons'),
      semanticLabel: 'Home',
      size: 48,
    ),
    WiredIcon(
      icon: IconData(0xe25b, fontFamily: 'MaterialIcons'),
      semanticLabel: 'Favourite',
      size: 48,
    ),
    WiredIcon(
      icon: IconData(0xe047, fontFamily: 'MaterialIcons'),
      semanticLabel: 'Add',
      size: 48,
    ),
  ],
)
```

### Constructor parameters

| Parameter       | Type                 | Default      | Description                                                                    |
| --------------- | -------------------- | ------------ | ------------------------------------------------------------------------------ |
| `icon`          | `IconData`           | **required** | The icon to render.                                                            |
| `size`          | `double?`            | `null`       | Icon size. Defaults to `IconTheme.of(context).size` or 24.                     |
| `color`         | `Color?`             | `null`       | Icon color. Defaults to `IconTheme.of(context).color` or `theme.textColor`.    |
| `weight`        | `double?`            | `null`       | Pen weight from 100 to 700. Defaults to `IconTheme.of(context).weight` or 400. |
| `semanticLabel` | `String?`            | `null`       | Accessibility label.                                                           |
| `fillStyle`     | `WiredIconFillStyle` | `.marker`    | How ambient silhouettes are filled. Stroke artwork ignores it.                 |
| `drawConfig`    | `DrawConfig?`        | `null`       | Overrides the theme's wavering and pen.                                        |
| `hachureGap`    | `double`             | `2.25`       | Gap between hachure strokes.                                                   |
| `hachureAngle`  | `double`             | `320`        | Angle of hachure strokes in degrees.                                           |

### Weight

`weight` follows Flutter's icon weight scale, so `IconTheme(data: IconThemeData(weight: 300), ...)` lightens every Wired icon below it, the same as it lightens Material Symbols. Normal is 400; 100 halves the pen and 700 draws it 1.75 times as wide.

- **Strokes** (Lucide, `SkribbleGlyphs`) are inked thinner or bolder by the theme pen. A dot, such as the one on the "i" of `LucideIcons.info` or the pips of `LucideIcons.dice5`, is drawn as round as that pen is wide. In your own artwork, write one as a line with no length (`M12 8h.01`) or a circle no wider than the stroke.
- **Silhouettes** (Material, Boxicons, brand marks) grow or shrink evenly along their edges. Shrinking keeps narrow counters open; very bold weights fill the smallest gaps, as a bold typeface does.
- **The theme's ink weight** scales icons too, in proportion to a 2.4 pen: the default 2px pen (`kWiredStrokeWidth`) draws them a little lighter, and `strokeWidth: 3.6` draws them half again as bold as 2.4, so one setting controls borders and icons together.

```dart
// Live example: glyphs
Wrap(
  spacing: 20,
  runSpacing: 20,
  children: [
    for (final glyph in const [
      SkribbleGlyphs.home,
      SkribbleGlyphs.search,
      SkribbleGlyphs.heart,
      SkribbleGlyphs.settings,
      SkribbleGlyphs.mail,
      SkribbleGlyphs.sparkle,
    ])
      SkribbleIcon(data: glyph, size: 48, weight: 400),
  ],
)
```

### Fill styles

The `WiredIconFillStyle` enum controls how ambient silhouettes are filled: filled shapes such as Material, Boxicons and brand marks, including artwork filled with `currentColor`. Stroke artwork and multi-coloured artwork keep their authored paint.

| Style        | Description                                                                                                                 |
| ------------ | --------------------------------------------------------------------------------------------------------------------------- |
| `marker`     | Default. Coloured in with broad, overlapping marker strokes that darken where they cross, then outlined with the theme pen. |
| `none`       | The silhouette's outline only, inked with the theme pen.                                                                    |
| `solid`      | A flat fill, grown or shrunk to the requested weight, for the crispest small icons.                                         |
| `hachure`    | Pen strokes at the configured angle and gap, plus the outline.                                                              |
| `crossHatch` | Two crossing sets of pen strokes, plus the outline.                                                                         |

Filled shapes have no pen stroke to carry the hand, so their edges waver more than stroke artwork does, and every style but `solid` traces them with the pen. That is what keeps a brand mark or a Material silhouette from looking like the stock icon. Choose `solid` when an icon must read at very small sizes, or sits on a wash, where shading turns muddy. Icons that have a matching `SkribbleGlyphs` line drawing use it for `solid` as well as `marker`.

### Notes

- With `fillStyle: WiredIconFillStyle.marker`, pass `markerColor` to colour the silhouette in with a wash such as the theme's `markerColor` or `theme.accentAt(i)`; the outline stays in the icon's ink. Without it the marker strokes use the icon's own ink at 72% opacity. `WiredSvgIcon` takes the same `markerColor`.
- RTL text direction is handled automatically: icons with `matchTextDirection` are flipped horizontally, including built-in glyph fallbacks.
- The `drawConfig` parameter overrides the theme's wavering and pen. `DrawConfig.build(roughness: 0)` keeps the source geometry and still inks it with the pen.
- The pen ends every stroke its own way, so authored square and butt caps are drawn round. Dash patterns are preserved.

---

## WiredSvgIcon

Draws `WiredSvgIconData` by hand. `WiredIcon` and `SkribbleIcon` both render through it. Use it directly for catalog lookups, `SkribbleGlyphs`, or your own generated geometry.

```dart
// Live example: svg-icon
WiredSvgIcon(
  data: exampleIcon('favorite'),
  size: 64,
  color: const Color(0xffff6b4a),
  fillStyle: WiredIconFillStyle.marker,
  semanticLabel: 'Favourite',
)
```

### Constructor parameters

| Parameter          | Type                 | Default      | Description                                                                    |
| ------------------ | -------------------- | ------------ | ------------------------------------------------------------------------------ |
| `data`             | `WiredSvgIconData`   | **required** | Pre-parsed SVG icon data.                                                      |
| `size`             | `double?`            | `null`       | Icon size.                                                                     |
| `color`            | `Color?`             | `null`       | Icon color.                                                                    |
| `weight`           | `double?`            | `null`       | Pen weight from 100 to 700. Defaults to `IconTheme.of(context).weight` or 400. |
| `semanticLabel`    | `String?`            | `null`       | Accessibility label.                                                           |
| `fillStyle`        | `WiredIconFillStyle` | `.marker`    | How ambient silhouettes are filled.                                            |
| `drawConfig`       | `DrawConfig?`        | `null`       | Overrides the theme's wavering and pen.                                        |
| `flipHorizontally` | `bool`               | `false`      | Mirror the icon horizontally.                                                  |
| `hachureGap`       | `double`             | `2.25`       | Hachure stroke gap.                                                            |
| `hachureAngle`     | `double`             | `320`        | Hachure angle in degrees.                                                      |

### Notes

- SVG data is scaled to fit the target size while maintaining aspect ratio. Each primitive's source path is parsed once, however often the icon is prepared at a new size or colour.
- Scaled geometry and the painter are memoized in a two-level bounded cache: colour-independent wavered contours and pen outlines (`WiredSvgIconGeometry`) are shared across `color` and `markerColor` changes, while identical inputs share one painter instance across rebuilds and scrolling lists. Different size, weight, fill style, or `drawConfig` keys prepare their own geometry.
- Supports `flipHorizontally` for RTL icon rendering.
- Like Flutter's `Icon`, the drawing is centred in a box larger than `size`, such as an input decoration slot or a fixed-size badge.
- `semanticLabel` is a plain label, as `Icon` gives. Inside a parent that merges its descendants, such as a card or a button, it joins the parent's label instead of turning the whole parent into an image.

---

## WiredSvgIconData

The data type that represents a pre-parsed SVG icon. Contains the viewport dimensions and a list of drawable primitives.

```dart
// Live example: svg-icon-data
const WiredSvgIcon(
  data: WiredSvgIconData(
    width: 24,
    height: 24,
    primitives: [
      WiredSvgPrimitive.path('M12 2L2 22h20L12 2z'),
      WiredSvgPrimitive.circle(cx: 12, cy: 16, radius: 2),
    ],
  ),
  size: 64,
  semanticLabel: 'Triangle with a circular detail',
)
```

### Structure

```dart
// Static example: type
final class WiredSvgIconData {
  final double width;
  final double height;
  final List<WiredSvgPrimitive> primitives;
}
```

`width` and `height` are the size of the source's `viewBox`, which has to start at `0 0`; the [icon generator](/guides/custom-icons) moves a drawing that starts anywhere else. The pen that outlines and fills a shape is the same at a given icon size, whether the source is drawn on 24 units or 960.

### Primitive types

| Type                       | Factory                              | Description                                |
| -------------------------- | ------------------------------------ | ------------------------------------------ |
| `WiredSvgPathPrimitive`    | `.path(data)`                        | An SVG path string (e.g., `'M0 0L10 10'`). |
| `WiredSvgCirclePrimitive`  | `.circle(cx, cy, radius)`            | A circle primitive.                        |
| `WiredSvgEllipsePrimitive` | `.ellipse(cx, cy, radiusX, radiusY)` | An ellipse primitive.                      |

Each primitive supports an optional `fillRule` parameter (`WiredSvgFillRule.nonZero` or `.evenOdd`).

---

## WiredAnimatedIcon

An icon that morphs between two shapes. The menu-to-close and menu-to-arrow icons are drawn with skribble's own pen, in three uneven strokes; other `AnimatedIcons` keep Material's smooth morph in the theme's text colour.

```dart
// Live example: animated-icon
HookBuilder(
  builder: (context) {
    final controller = useAnimationController(
      duration: const Duration(milliseconds: 350),
    );
    final open = useState(false);
    return WiredButton(
      onPressed: () {
        open.value = !open.value;
        if (MediaQuery.disableAnimationsOf(context)) {
          controller.value = open.value ? 1 : 0;
        } else if (open.value) {
          controller.forward();
        } else {
          controller.reverse();
        }
      },
      child: WiredAnimatedIcon.menuClose(
        progress: controller,
        semanticLabel: open.value ? 'Close' : 'Open menu',
      ),
    );
  },
)
```

### Constructor parameters

| Parameter       | Type                | Default      | Description                                |
| --------------- | ------------------- | ------------ | ------------------------------------------ |
| `icon`          | `AnimatedIconData`  | **required** | The animated icon data.                    |
| `progress`      | `Animation<double>` | **required** | Animation progress (0.0 to 1.0).           |
| `color`         | `Color?`            | `null`       | Icon color. Defaults to `theme.textColor`. |
| `size`          | `double?`           | `null`       | Icon size.                                 |
| `semanticLabel` | `String?`           | `null`       | Accessibility label.                       |
| `textDirection` | `TextDirection?`    | `null`       | Text direction for the icon.               |

### Notes

- Color defaults to `theme.textColor` when not specified.

---

## Rough icon generation pipeline

skribble includes a build-time pipeline that converts Material icons from their standard font/SVG format into the `WiredSvgIconData` catalog used at runtime.

### Overview

The pipeline consists of two tooling packages:

1. **flutter-material kit** -- Extracts SVG path data from the Material Icons font and converts each glyph into `WiredSvgPrimitive` entries.

2. **svg-manifest kit** -- Processes SVG files into the manifest format, generating Dart source files with `WiredSvgIconData` constants.

### Generated files

The build pipeline produces two files in `packages/skribble_icons_material/lib/src/generated/`:

- **`material_rough_icons.g.dart`** -- A `Map<int, WiredSvgIconData>` keyed by icon code point, containing the SVG primitive data for every supported Material icon.

- **`material_rough_icon_font.g.dart`** -- Code point lookup tables, a custom font family constant, and `kMaterialRoughIconsByIdentifier`, a const map of `IconData`. The lookup indexes that map. A runtime `IconData(codePoint, ...)` makes `flutter build web --release` fail icon tree-shaking, including for apps that never draw a rough glyph.

### Using generated icon maps

```dart
// Static example: api
import 'package:skribble/skribble.dart';

// Look up by IconData
final data = lookupMaterialRoughIcon(Icons.home);
if (data != null) {
  // Use with WiredSvgIcon
}

// Look up by string identifier
final data2 = lookupMaterialRoughIconByIdentifier('home');

// Get the rough font family name
final fontFamily = materialRoughFontFamily;

// Get all available icon identifiers
final identifiers = materialRoughIconIdentifiers;

// Get all available code points
final codePoints = materialRoughIconCodePoints;
```

### Icon lookup helpers

| Function                                      | Description                                      |
| --------------------------------------------- | ------------------------------------------------ |
| `lookupMaterialRoughIcon(IconData)`           | Returns `WiredSvgIconData?` for a Material icon. |
| `lookupMaterialRoughIconByIdentifier(String)` | Returns `WiredSvgIconData?` by icon name string. |
| `lookupMaterialRoughFontIcon(String)`         | Returns `IconData?` for the rough icon font.     |
| `materialRoughFontFamily`                     | The font family string for the rough icon font.  |
| `materialRoughFontCodePoints`                 | `Map<String, int>` of icon name to code point.   |
| `materialRoughIconIdentifiers`                | `List<String>` of all available icon names.      |
| `materialRoughIconCodePoints`                 | `List<int>` of all available code points.        |

---

## Icon packages

skribble's own glyphs ship with the core package. Each third-party set ships as its own package so an app only pays for the artwork it renders. `skribble_icons` is the umbrella: it depends on every set, re-exports their catalogs, and adds a cross-set lookup.

| Package                       | Names  | Style                   | License    |
| ----------------------------- | ------ | ----------------------- | ---------- |
| `skribble` (`SkribbleGlyphs`) | 60     | hand-drawn strokes      | MIT        |
| `skribble_icons_simple`       | 3,472  | brand marks             | CC0-1.0    |
| `skribble_icons_material`     | 8,600+ | Flutter's `Icons`       | Apache-2.0 |
| `skribble_icons_lucide`       | 2,056  | 2px open outlines       | ISC        |
| `skribble_icons_bxs`          | 665    | filled silhouettes      | MIT        |
| `skribble_icons_cib`          | 831    | brand and product marks | CC0-1.0    |

### Installation

Install only what you render:

```bash
# Everything
dart pub add skribble_icons

# Or a single set
dart pub add skribble_icons_lucide
```

### skribble's glyphs

`SkribbleGlyphs` are 60 interface icons drawn for skribble as 24-unit strokes: home, search, settings, star, heart, user, menu, close, check, plus, minus, the four arrows and four chevrons, edit, delete, share, copy, mail, phone, camera, image, calendar, clock, lock, unlock, eye, eye off, notification, more (both directions), info, warning, grip, sun, moon, sparkle, filter, download, upload, link, bookmark, flag, pin, send, refresh, archive, compass, drafts, file plus, folder, inbox, save, tree, and umbrella. They have a little personality — the house has a chimney, the magnifier a glint, the menu's last line is short — and because they are strokes, the pen and `weight` apply fully.

```dart
// Static example: api
SkribbleIcon(data: SkribbleGlyphs.sparkle, size: 32, weight: 300);
WiredSvgIcon(data: SkribbleGlyphs.all['arrow_left']!, flipHorizontally: true);
```

Wired widgets draw their own chrome with these glyphs, so checkboxes, chips, steppers, and search bars look hand-drawn without registering any catalog.

**Upgrading from 0.1.x?** Icon catalogs and typefaces moved into their own packages in 0.2, and `WiredIcon` needs a one-time registration. See [Upgrading to 0.2](/getting-started/upgrading-to-0-2).

### Activating Material icons

`WiredIcon` resolves an `IconData` through a registered catalog. Importing an icon package is not enough on its own, so call the registration once during startup. Without it, `WiredIcon` draws the matching `SkribbleGlyphs` for about a hundred common Material icons and falls back to Flutter's plain `Icon` widget for the rest.

```dart
// Static example: api
import 'package:skribble_icons/skribble_icons.dart';

void main() {
  registerSkribbleIcons();
  runApp(const MyApp());
}
```

The Iconify sets and `SkribbleGlyphs` need no registration. They are looked up by identifier, which the umbrella package reads directly:

```dart
// Static example: api
import 'package:skribble/skribble.dart';
import 'package:skribble_icons/skribble_icons.dart';

final data = lookupSkribbleIconByIdentifier('home');
if (data != null) {
  WiredSvgIcon(data: data, size: 32);
}
```

### Ship only the icons you name

Every icon package has a class with one constant per icon: `MaterialRoughIcons`, `LucideIcons`, `BxsIcons`, `CibIcons`, and `SimpleIcons`. Name icons through it and a release build keeps only those icons, because the compiler drops every constant nothing references. A lookup by string or codepoint (`registerSkribbleIcons`, `lookupLucideIconByIdentifier`, `lookupSkribbleIcon`, or the `k*Icons` maps) has to keep every icon in the set, since any name could arrive at runtime.

```dart
// Static example: api
import 'package:skribble/skribble.dart';
import 'package:skribble_icons_lucide/skribble_icons_lucide.dart';
import 'package:skribble_icons_material/skribble_icons_material.dart';
import 'package:skribble_icons_simple/skribble_icons_simple.dart';

const home = WiredSvgIcon(data: LucideIcons.house, size: 32);
const notes = WiredSvgIcon(data: MaterialRoughIcons.notes, size: 24);
const brand = WiredSvgIcon(data: SimpleIcons.github);
```

A web release build that draws one Material icon via `WiredSvgIcon(data: MaterialRoughIcons.notes)` builds to a **1.26 MB** `main.dart.js` (**420 KB** gzipped), compared with **3.74 MB** (**1,186 KB** gzipped) when calling `registerSkribbleMaterialIcons()` and looking it up through `WiredIcon`. Likewise, one Lucide icon by name builds to 1.07 MB vs 2.33 MB by string lookup. You no longer need a script that copies the icons an app uses into its own constants.

Iconify members are the icon's kebab-case name in lowerCamelCase: `a-arrow-down` is `LucideIcons.aArrowDown`. A name that would start with a digit gets a leading `$` (`SimpleIcons.$1password`), a Dart reserved word gets a trailing `_`, as in Flutter's `Icons.class_`, and an `_` keeps two numbers apart (`arrow-down-0-1` is `arrowDown0_1`, `arrow-down-01` is `arrowDown01`). `MaterialRoughIcons` mirrors Flutter's `Icons` member names directly (`MaterialRoughIcons.notes`, `MaterialRoughIcons.trending_neutral`), including legacy aliases, and `SkribbleGlyphs` already ships named constants in the core package.

### Unified lookup API

`lookupSkribbleIcon` searches the sets in a fixed order and reports which one matched. `SkribbleGlyphs` win ties because their names are chosen to match the component library's own vocabulary.

```dart
// Static example: api
final match = lookupSkribbleIcon('a-arrow-down');
print(match?.set); // SkribbleIconSet.lucide
print(match?.data); // WiredSvgIconData
```

| Function                         | Returns              | Description                                           |
| -------------------------------- | -------------------- | ----------------------------------------------------- |
| `lookupSkribbleIconByIdentifier` | `WiredSvgIconData?`  | Geometry for an identifier across every bundled set.  |
| `lookupSkribbleIcon`             | `SkribbleIconMatch?` | Geometry plus the `SkribbleIconSet` that supplied it. |
| `SkribbleGlyphs.all[name]`       | `WiredSvgIconData?`  | skribble's 60 glyphs only.                            |
| `lookupLucideIconByIdentifier`   | `WiredSvgIconData?`  | Lucide only.                                          |
| `lookupBxsIconByIdentifier`      | `WiredSvgIconData?`  | Boxicons Solid only.                                  |
| `lookupCibIconByIdentifier`      | `WiredSvgIconData?`  | CoreUI Brands only.                                   |
| `skribbleIconCount`              | `int`                | Names across the non-Material sets.                   |
| `skribbleMaterialIconCount`      | `int`                | Names in the Material catalog.                        |

### Codepoint bands

Private-use codepoints are allocated per set so a future merged catalog cannot collide. Material keeps its upstream codepoints and resolves through `IconData`.

| Set    | Band              |
| ------ | ----------------- |
| lucide | `0xE000–0xEFFF`   |
| bxs    | `0xF100–0xF3FF`   |
| cib    | `0xF400–0xF7FF`   |
| simple | `0xF0000–0xF0FFF` |

### Material icons

`WiredIcon(icon: Icons.home)` renders a hand-drawn shape once the Material catalog is registered. That catalog lives in `skribble_icons_material`, which keeps the core `skribble` package free of large icon data. If you would rather not carry 8,600 codepoints, skip the registration: common icons are drawn with `SkribbleGlyphs` and the rest use the ordinary font glyph.

---

## Custom icon sets

Use the `svg-manifest` kit in the rough icon CLI to generate a catalog from your own SVG icon set. Stroke-based SVGs (`fill="none" stroke="currentColor"`) work best: the pen inks them and `weight` applies fully. skribble's own glyphs are generated from checked-in SVGs the same way, and the four Iconify packages come from pinned upstream `icons.json` payloads.

### Workflow

1. Place SVG files in a source directory.
2. Configure the icon set in the package's build configuration.
3. Run the generation pipeline to produce a Dart file with `WiredSvgIconData` constants.
4. Use the generated constants with `WiredSvgIcon`.

```dart
// Static example: external-asset
// After generating from your SVG set:
import 'package:my_app/generated/custom_icons.g.dart';

WiredSvgIcon(
  data: kCustomIcons['logo']!,
  size: 48,
  fillStyle: WiredIconFillStyle.hachure,
)
```

### Notes

- Custom icons go through the same SVG-to-primitive conversion as Material icons.
- The generator handles path, circle, and ellipse SVG elements.
- Fill rules (nonZero / evenOdd) are preserved from the source SVG.
- Complex SVG features (gradients, filters, masks) are not supported -- icons should be simple path-based designs.

## Reproducible catalogs and readable counters

The Material catalog contains 8,622 unique icon codepoints (8,825 names including aliases) for the pinned Flutter 3.47.0 SDK. Run `./scripts/check_rough_icons_ci.sh all` to check unresolved symbols and Material catalog drift, and `melos run icons-check` to re-derive every icon catalog and fail on any diff.

`SkribbleGlyphs` regenerate from the SVGs and `glyphs.json` in `packages/skribble/tool/glyphs` with `melos run glyphs`. The Simple Icons, Lucide, Boxicons Solid, and CoreUI Brands catalogs regenerate from their pinned sources with `melos run icons-iconify`; the versions and SHA-256 checksums live in `tool/asset_sources.txt`, so an upstream bump is an explicit edit rather than a silent drift.

Glyph geometry retains its source view box, preventing oversized output. Runtime rough fills preserve separate contours and even-odd fill rules, so rings, search symbols, and other counters stay open. Small icons use a gentler wobble than layout borders. `WiredSvgPrimitive.path` also accepts `clipPaths` in the same coordinate system. Source colors may be `#RGB`, `#RRGGBB`, or `#RRGGBBAA`.

Theme-derived icon outline deformation follows the active geometry amplitude, including `WiredRoughness` presets. Supplying an icon `drawConfig` keeps that explicit configuration when the theme level changes.

## Animated glyph compatibility

`WiredAnimatedIcon.menuClose(progress: animation)` draws a menu whose strokes cross into a close mark, without requiring a Material import. Use `WiredDraw` or `WiredDrawTransition` around Wired components when you want hand-drawn outlines to appear as pen strokes.

## Simple Icons brand marks

GitHub, Dart, Flutter, and Figma are bundled as vector paths. Choose a fill style in the live example, and use the page roughness control to compare the contours. Solid ink keeps a clean interior; hachure makes the drawing strokes visible.

```dart
// Live example: brand-icons
Wrap(
  spacing: 24,
  runSpacing: 20,
  children: [
    for (final brand in WiredBrandIcon.values)
      WiredSvgIcon(
        data: brand.data,
        size: 48,
        color: const Color(0xffff6b4a),
        fillStyle: WiredIconFillStyle.marker,
        semanticLabel: brand.name,
      ),
  ],
)
```

`WiredBrandIcon.github.data` can be passed directly to `WiredSvgIcon`. The curated artwork comes from Simple Icons 16.30.0. See the [source and brand guidelines](https://github.com/simple-icons/simple-icons/tree/16.30.0) before using a brand mark in a product.

### How icon roughness works

A deterministic, smooth displacement moves the icon's contour points. Filled silhouettes and authored SVG strokes both follow the theme. The three levels apply to every catalog through `WiredIcon`, `WiredSvgIcon`, and `SkribbleIcon`:

| Level             | Appearance                                                         |
| ----------------- | ------------------------------------------------------------------ |
| Gentle            | Subtle wavering, close to the original catalog artwork.            |
| Playful (default) | More noticeable bends and uneven contours.                         |
| Expressive        | Stronger local wavering while retaining the artwork's orientation. |

Set `WiredThemeData(roughnessLevel: WiredRoughness.expressive)` to coordinate icons with fonts and borders. No extra icon catalog is needed. An explicit icon `drawConfig` overrides the theme; set its roughness to zero to paint the supplied geometry, including any bends already baked into a catalog.

`SkribbleIcon` now uses the same cached painter as `WiredSvgIcon`, preserving source stroke widths, caps, joins, colors, and clips. It is no longer a separate fixed-roughness renderer. Use `drawConfig: DrawConfig.build(roughness: 0)` when you want source geometry without additional wavering.

Icons remain vector data. No bitmap images or per-resolution assets are generated for these styles. To regenerate the curated brand catalog from the repository root:

```bash
dart run packages/skribble/tool/generate_rough_icons.dart --kit svg-manifest --manifest packages/skribble/tool/brands/manifest.json --output packages/skribble/lib/src/generated/brand_rough_icons.g.dart --map-name kBrandRoughIcons
dart format packages/skribble/lib/src/generated/brand_rough_icons.g.dart
```

## Upright hand-drawn outlines

Hand-drawn icons keep the source artwork's orientation. The generator preserves stroke endpoints and adds small opposing bends between them, so vertical stems stay upright. Deliberately diagonal artwork, such as an arrow, keeps its direction. Runtime rough icons remove the displacement field's overall tilt before painting.

Generated coordinates discard insignificant floating-point drift before decimal rounding, keeping the catalogs identical on ARM and x64 hosts.

The docs and storybook register the Material catalog at startup. Applications using `WiredIcon` must call `registerSkribbleIcons()` before `runApp`; without a registered catalog, the widget uses Flutter's regular icon glyph.

The storybook's **Skribble Icons** page has searchable Glyphs, Material, Lucide, Simple Icons, Boxicons, and CoreUI Brands catalogs. The toolbar's roughness selector updates every catalog. Each icon sits on a tile of its own colour, which the pointer or the keyboard outlines. Tap one to compare all three levels at 24, 48, and 96 pixels in a scrollable preview. The meadow and the filters scroll with the grid, and previews wrap their size samples when text is enlarged. Lookups stay within the selected set even when names overlap.

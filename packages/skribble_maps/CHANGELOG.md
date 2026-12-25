# Changelog

All notable changes to this project will be documented in this file.

This changelog is managed by [monochange](https://github.com/ifiokjr/monochange).

## skribble_maps [0.5.4](https://github.com/openbudgetfun/skribble/releases/tag/skribble_maps/v0.5.4) (2026-12-25)

### Changed

- **No package-specific changes were recorded; `skribble_maps` was updated to 0.5.4.**

## skribble_maps [0.5.3](https://github.com/openbudgetfun/skribble/releases/tag/skribble_maps/v0.5.3) (2026-12-25)

### Features

#### Draw maps in the theme's own colours

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #358](https://github.com/openbudgetfun/skribble/pull/358)

A `WiredMap` with no `style` now draws a town in your theme's colours: mint parks, sky-blue water, painted houses, and streets between two pen lines. In a dark theme the same town lies under a deep indigo night. It works with every colourway and reads OpenFreeMap's vector tiles, which need no API key. On the web the names are lettered in skribble Noto. Call `WiredMapStyle.themed(theme, tiles: …, glyphs: …)` to use your own tiles and fonts.

- `WiredMap.style` is now nullable and used to default to `WiredMapStyle.paper`. Pass `WiredMapStyle.paper` or `WiredMapStyle.night` to keep the quiet grey map.
- Pins wear the theme's bright washes instead of pastels, with a white paper edge.
- Routes use the theme's accent colour, held in by a line of ink and a rim of paper, so they stand off the streets, in Flutter and in Rust. `MapFeature::route` used to default to ink. Areas are hatched in the marker colour over a thin wash of it.
- Zoom buttons and the attribution badge answer like other skribble buttons, with a wash under the mouse and a focus band for the keyboard. In Rust, zoom buttons draw the same focus ring as other controls.
- The heading fan of `WiredMapLocation` is easier to see, and its dot has an ink outline.
- In Rust, each pin now carries a drawing of what it marks. `PinCategory::fill()` is replaced by `PinCategory::wash(theme)`, so pins follow the colourway.

### Fixes

#### Make the first app you build look finished

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #361](https://github.com/openbudgetfun/skribble/pull/361)

The smallest skribble app now reads by day and at night without any setup, and every example you copy from pub.dev or the docs is a small working app: a garden planner, a price chart, a mood diary, an icon search, and a walk on a map.

- `SkribbleApp` lays the theme's paper under every route, so a page without a scaffold is no longer black.
- `WiredScaffold`, `WiredPageScaffold`, `WiredTabScaffold`, and buttons use the theme's lettering in an app without `WiredMaterialTheme`. Their text used to come out in Material's black Roboto, which can't be read on night paper. Inside a Material `Theme` of your own they still follow that theme.
- `WiredPageScaffold` and `WiredTabScaffold` are solid paper, where they used to be 30% of the fill colour over whatever was behind them.
- Dots in line icons are drawn. About 190 Lucide icons, such as `info`, `circleAlert`, `dice5`, and `calendarDays`, had lost theirs, and the dots of the "more" icon are now round.
- Candles and volume bars too narrow for an ink outline keep their mint and pink instead of going pale, in Flutter and in Rust.
- A mark in the same colour as the card it sits on deepens, so a ticked box shows on a sky-blue card. `WiredThemeData.inkOn` does this for `activeColor`, `markerColor`, and `accentColor`.

**Check your colours if you use `berry`, `ocean`, `citrus`, or `quiet`.** Their accent now comes last in `accents` instead of second, on every platform, so cards coloured with `accentAt(i)` don't match the primary button beside them. The other washes move up, and `citrus` swaps two of them to keep lime and sunshine apart. `sunny` is unchanged. Pass your own `accents` to `copyWith` to keep the old order.

## skribble_maps [0.5.2](https://github.com/openbudgetfun/skribble/releases/tag/skribble_maps/v0.5.2) (2026-12-16)

### Changed

- **No package-specific changes were recorded; `skribble_maps` was updated to 0.5.2.**

## skribble_maps [0.5.1](https://github.com/openbudgetfun/skribble/releases/tag/skribble_maps/v0.5.1) (2026-12-12)

### Changed

- **No package-specific changes were recorded; `skribble_maps` was updated to 0.5.1.**

## skribble_maps [0.5.0](https://github.com/openbudgetfun/skribble/releases/tag/skribble_maps/v0.5.0) (2026-12-10)

### Changed

#### No package-specific changes were recorded; `skribble_maps` was updated to 0.5.0.

## skribble_maps [0.4.1](https://github.com/openbudgetfun/skribble/releases/tag/skribble_maps/v0.4.1) (2026-11-25)

### Changed

- **No package-specific changes were recorded; `skribble_maps` was updated to 0.4.1.**

## skribble_maps [0.4.0](https://github.com/openbudgetfun/skribble/releases/tag/skribble_maps/v0.4.0) (2026-11-07)

### Fixes

#### Map zoom buttons and attribution work from a keyboard and a screen reader

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

- **Screen readers can press them.** The zoom buttons and a linked `WiredMapAttribution` excluded their gesture semantics without supplying their own tap action, so assistive technology announced a button it could not activate. Both now expose `onTap` to semantics.
- **Keyboards can reach them.** Both are focusable, activate with Enter or Space, and draw a heavier line while focused. A zoom button at its limit leaves the focus order.
- **Zoom buttons always show a glyph.** Their plus and minus came from the rough Material icon catalog, so an app that had not registered `skribble_icons_material` got two empty boxes. They now draw their own glyphs when no catalog provides them.
- **The attribution badge keeps the ink padding.** Its default padding is now `kWiredInkPadding` (12 at the sides, 8 above and below) instead of 8 by 4, which crowded a two-line credit against its outline. The credit also wraps onto as many lines as it needs instead of being cut to two lines with an ellipsis, since providers require the whole attribution.
- **Release builds skip short features.** A polyline with fewer than two points or a polygon with fewer than three, rejected by an assert in debug, threw from the painter in release builds. They are now skipped.
- Adds a runnable `example/example.dart`, and the maps guide notes that pin category glyphs need a registered icon catalog.
- The committed route golden image is replaced by a geometry check: both roughness levels render identical pixels, every segment centre is route ink, and no ink leaves the stroke.

## skribble_maps [0.1.0](https://github.com/openbudgetfun/skribble/releases/tag/skribble_maps/v0.1.0) (2026-09-11)

### Features

- **Add the hand-drawn maps package on MapLibre.** `skribble_maps` renders crisp global cartography through the MapLibre Flutter plugin with keyless OpenFreeMap presets — MapLibre owns basemap tiles, labels, and gestures while skribble draws in app-owned overlays (an earlier custom vector-tile decoder, schema adapters, label placement, and rough basemap painter were removed in favour of the plugin). Hand-drawn overlays include pins with curved seedable ink contours, pastel category colours, cream sticker edges, and larger typed rough category icons; routes stay geometrically exact with rounded joins and caps; area hatching stays light so map labels remain readable. Markers and pins expose accessible long-press callbacks, decorative feature layers never block pan, pinch, or taps outside actionable features, demos support hold-to-select and reserve mobile map gestures inside scrollable pages, and documentation covers real-data loading. The package releases independently with the `skribble_maps/v<version>` tag namespace, and breaking `skribble` changes propagate as breaking maps changes. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #156](https://github.com/openbudgetfun/skribble/pull/156) · _Related issues:_ [#174](https://github.com/openbudgetfun/skribble/issues/174)

## skribble_maps [0.1.1](https://github.com/openbudgetfun/skribble/releases/tag/skribble_maps/v0.1.1) (2026-09-13)

### Features

- **Add hand-drawn current-location indicators.** Add `WiredMapLocation` and `WiredMapLocationLayer` with a centered blue dot and optional true-north heading. Choose a translucent wash, pencil hatching, or combined fan. The indicators pass touches through and accept app-owned sensor values. Documentation compares all treatments on light and dark backgrounds. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #189](https://github.com/openbudgetfun/skribble/pull/189)

## skribble_maps [0.2.0](https://github.com/openbudgetfun/skribble/releases/tag/skribble_maps/v0.2.0) (2026-09-14)

### Fixes

#### Split the icon catalog into per-set packages

Icon data used to live in two places: the full Material catalog sat inside `skribble` itself, and `skribble_icons` bundled the 30 curated icons together with re-exports of that Material catalog. Every app paid for 8,600 Material codepoints whether or not it rendered one.

Each set now ships as its own package:

| Package                   | Names  | Style                   | License    |
| ------------------------- | ------ | ----------------------- | ---------- |
| `skribble_icons_simple`   | 3,472  | brand marks             | CC0-1.0    |
| `skribble_icons_curated`  | 30     | curated app vocabulary  | Apache-2.0 |
| `skribble_icons_material` | 8,600+ | Flutter's `Icons`       | Apache-2.0 |
| `skribble_icons_lucide`   | 2,056  | 2px open outlines       | ISC        |
| `skribble_icons_bxs`      | 665    | filled silhouettes      | MIT        |
| `skribble_icons_cib`      | 831    | brand and product marks | CC0-1.0    |

`skribble_icons` keeps its name but becomes the umbrella over all of them.

##### Breaking changes

**The Material catalog moved out of `skribble`.** `material_rough_icons.g.dart` and `material_rough_icon_font.g.dart` now live in `skribble_icons_material`, and `skribble` shrank from a ~31 MiB compressed archive to roughly 1.5 MiB. The catalog's identifier accessors (`materialRoughFontFamily`, `materialRoughFontCodePoints`, `materialRoughIconIdentifiers`, `materialRoughIconCodePoints`, `lookupMaterialRoughFontIcon`) moved with it.

**`WiredIcon` needs a one-time registration.** `WiredIcon(icon: Icons.search)` resolves `IconData` through a catalog that the core library no longer owns. An icon-set package registers it:

```dart
import 'package:skribble_icons/skribble_icons.dart';

void main() {
  registerSkribbleIcons(); // or registerSkribbleMaterialIcons() directly
  runApp(const MyApp());
}
```

Without the call, `WiredIcon` falls back to Flutter's plain `Icon` widget, which renders the Material font glyph. Nothing throws, so this degrades quietly rather than crashing.

##### The typefaces moved to `skribble_font_recursive`

`skribble` was 26 MiB compressed, and 25 of those megabytes were font files. All 129 Recursive-derived faces plus `OFL.txt` now ship from `skribble_font_recursive`; and the `ArchitectsDaughter` placeholder font is deleted outright. Core drops from 26 MB compressed to 432 KB and declares no font families.

Unlike the icon catalogs, no code change is needed to keep the look: declare the package and Flutter registers the families from its pubspec.

```yaml
dependencies:
  skribble_font_recursive: ^0.1.1
```

Apps that skip it fall back to the platform font, which is the point — text-only consumers stop downloading 25 MB of outlines. `WiredFont`, `WiredRoughness`, and `WiredTheme` stay in core and still own the family names; `WiredTheme.fontPackage` now resolves bundled families to `skribble_font_recursive`. Any TextStyle that pinned these faces with `package: 'skribble'` must switch to `package: 'skribble_font_recursive'`.

##### Other changes

**The 30 curated icons are generated once, not twice.** They were previously emitted by both the `svg2roughjs` browser pipeline and the pure-Dart warper, with the runtime reading only the Dart output. The duplicate `skribble_icons.g.dart` is gone, along with the `rough-icons-skribble` and `rough-icons-custom` melos scripts.

**Codepoint bands are allocated per set** so a future merged catalog cannot collide: simple `0xF001–0xF0FF`, lucide `0xE000–0xEFFF`, bxs `0xF100–0xF3FF`, cib `0xF400–0xF7FF`. Material keeps its upstream codepoints.

**The generators emit the identifier map too.** It used to be hand-maintained alongside generated geometry, so the two could drift. Both now come from one run, and `melos run icons-check` re-derives every catalog and fails on a diff.

**SVG `currentColor` renders correctly.** `WiredSvgIcon` treated any parsed colour as "this primitive paints itself", so a `currentColor` stroke resolved to no colour at all and the icon drew nothing. It now maps `currentColor` to the ambient icon colour, which is what makes the Lucide outline set themeable.

##### Provenance and determinism

Every icon and font catalog now records exactly what it was built from. Each package README carries a provenance table, and `tool/asset_sources.txt` is the single registry those tables come from — upstream version, SHA-256, license, and codepoint band.

Regeneration is byte-for-byte deterministic, which is what makes the pinning meaningful: without it, a rebuild would shimmer and review would be meaningless. There is no `Random` in the pipeline. Icon and emoji outlines warp through a fixed sum of sine terms evaluated at each coordinate; font glyphs use an integer hash of a seed and a point index; Material icons derive each seed from `1337 + codePoint`; and every generator sorts entries before assigning codepoints. Verified empirically: regenerating all four icon catalogs twice yields identical digests, and `roughen_fonts.dart --check` rebuilds all 130 font files with zero byte differences.

`dart run packages/skribble_emoji_gen/bin/update_assets.dart` now rebuilds the Iconify catalogs too, so one command refreshes every visual asset. See `docs/asset-provenance.md`.

##### Removals

- `skribble_icons_custom` (5-icon example package, zero dependents)
- `packages/skribble_icons/lib/src/skribble_icon_font.dart`, which documented a `SkribbleIcons.ttf` asset that was never shipped, and `wired_cupertino_icons.dart`, which imported a path that no longer resolved
- `packages/skribble_emoji/tool/download_openmoji.sh`, which pinned OpenMoji 15.1.0 while `update_assets.dart` pinned 17.0.0

_Owner:_ Ifiok Jr. · _Introduced in:_ [77bb664](https://github.com/openbudgetfun/skribble/commit/77bb6649c58d5be1876aec0eb1cc3a2389c7dc89)

### Documentation

- **Lowercase the skribble brand word across documentation.** READMEs, docs site pages and titles, package descriptions, and source comments now write the brand word as lowercase skribble. Dart identifiers, bundled font families such as SkribbleGentle, asset names, and runtime strings keep their casing, so no API or behaviour changes. _Owner:_ Ifiok Jr. · _Introduced in:_ [5e3937c](https://github.com/openbudgetfun/skribble/commit/5e3937ccb6db77bc38e9ac95d273e018def98843) · _Last updated in:_ [77bb664](https://github.com/openbudgetfun/skribble/commit/77bb6649c58d5be1876aec0eb1cc3a2389c7dc89)

## skribble_maps [0.2.1](https://github.com/openbudgetfun/skribble/releases/tag/skribble_maps/v0.2.1) (2026-09-22)

### Changed

- **No package-specific changes were recorded; `skribble_maps` was updated to 0.2.1.**

## skribble_maps [0.3.0](https://github.com/openbudgetfun/skribble/releases/tag/skribble_maps/v0.3.0) (2026-10-08)

### Fixes

#### Ink every line with a pressure-sensitive pen

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #228](https://github.com/openbudgetfun/skribble/pull/228)

The rough engine now separates where a line goes from how its ink lands. A new `RoughPen` turns each rough centreline into a variable-width stroke: a light touchdown that swells to full width, slow pressure changes, a thinner lift, lighter and partial repeat passes, and closed loops that overshoot their start and curl inward. Each `WiredRoughness` level brings a pen (`fineliner`, `ink`, `brush`), and `WiredThemeData(pen: RoughPen.uniform)` restores constant-width lines.

`DrawConfig`, `FillerConfig`, `Filler.config`, and `Generator` lost their nullable fields, `Op.move` records the pen pass, and `Canvas.drawRough` paints through `RoughDrawing` so it inks with the drawable's pen:

```dart
// Before
final amplitude = config.roughness! * (config.maxRandomnessOffset ?? 1);

// After
final amplitude = config.roughness * config.maxRandomnessOffset;
final theme = WiredThemeData(pen: RoughPen.brush);
```

The pen is pure Dart: `InkStroke` and `DrawableInk` export the painted ink as SVG path data, and the design kit now hands Figma filled ink outlines. Long-edge bowing is capped at `maxRandomnessOffset` so wide cards stay inside their reserved bleed.

#### Draw icons with the pen and give them a weight

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #229](https://github.com/openbudgetfun/skribble/pull/229) · _Related issues:_ [#130](https://github.com/openbudgetfun/skribble/issues/130)

Icons now honour a `weight` from 100 to 700 on Flutter's icon weight scale, falling back to `IconTheme.weight`, and scale with the theme's `strokeWidth`. Stroke artwork is inked by the theme's `RoughPen`; silhouettes grow or shrink evenly, and `WiredIconFillStyle.none` draws them as inked outlines. `strokeWidth` and `sampleDistance` are removed from `WiredIcon` and `WiredSvgIcon`:

```dart
// Before
WiredIcon(icon: Icons.search, strokeWidth: 1.2);

// After
WiredIcon(icon: Icons.search, weight: 300);
SkribbleIcon(data: SkribbleGlyphs.sparkle, weight: 600);
```

The core package ships `SkribbleGlyphs`, 51 stroke drawings made for skribble, generated from SVGs in `packages/skribble/tool/glyphs` by `generate_glyphs.dart`, which replaces `generate_icons.dart`. They replace `skribble_icons_curated`, which is retired; `SkribbleIconSet.curated` becomes `SkribbleIconSet.glyphs`. Wired widgets draw their own chrome with the glyphs, and without a registered catalog `WiredIcon` draws the matching glyph for about sixty common Material icons instead of the font glyph.

## skribble_maps [0.3.1](https://github.com/openbudgetfun/skribble/releases/tag/skribble_maps/v0.3.1) (2026-10-08)

### Changed

- **No package-specific changes were recorded; `skribble_maps` was updated to 0.3.1.**

## 0.0.1

- Add the initial hand-drawn vector map viewport, renderer, providers, styles, overlays, controls, documentation, and tests.

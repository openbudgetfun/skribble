# Changelog

All notable changes to this project will be documented in this file.

This changelog is managed by [monochange](https://github.com/monochange/monochange).

## rust [0.2.3](https://github.com/openbudgetfun/skribble/releases/tag/rust/v0.2.3) (2026-12-17)

Grouped release for `rust`.

### Features

#### Make Notebook the default and guide readers between steps

_Packages:_ 🟠 _skribble_core_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #327](https://github.com/openbudgetfun/skribble/pull/327)

Use white paper, fine card and divider lines, medium control outlines and full ink on primary actions and selection. Flutter includes plain skribble Noto automatically. To retain Sketch, keep its package and set `font: WiredFont.notoSketch`. Jaspr sites can self-host `SkribbleNoto-Regular.ttf`.

Use `WiredGuide.butterfly` to follow a changing destination in Flutter or Jaspr. On the web, `skribbleGuideScript` moves a single butterfly between elements and `WiredGuide.trail` connects steps on scroll. The guides respect reduced motion.

## rust [0.2.2](https://github.com/openbudgetfun/skribble/releases/tag/rust/v0.2.2) (2026-12-16)

Grouped release for `rust`.

### Fixes

#### Compact Iconify icon catalogs and add tree-shakeable MaterialRoughIcons

_Packages:_ 🟢 _skribble_core_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #323](https://github.com/openbudgetfun/skribble/pull/323)

- **Iconify catalog compaction (`skribble_emoji_gen`, `skribble_icons_{simple,cib,lucide,bxs}`, `skribble_core`)**: Added `minBendLength` to `SvgTransform.path` / `extractShapesFromMarkup` so micro-edges shorter than 2 units stay straight lines instead of inflating into 3-decimal cubics, compacted all generated Iconify SVG paths with `compactSvgPath`, and omitted redundant default `fillRule: WiredSvgFillRule.nonZero`. Compressed pub archive sizes dropped by 1.9–3.3× (`skribble_icons_simple` 3.00 → 1.00 MiB, `skribble_icons_cib` 1.00 → 0.30 MiB, `skribble_icons_lucide` 0.33 → 0.17 MiB, `skribble_icons_bxs` 0.18 → 0.08 MiB), and `rust/core/src/icons/lucide.rs` shrank from 1.8 MB to 1.1 MB.
- **Tree-shakeable `MaterialRoughIcons` (`skribble_icons_material`, `skribble_icons`, `skribble` generator)**: Emitted `abstract final class MaterialRoughIcons` with named `static const WiredSvgIconData` entries (including legacy aliases) mirroring Flutter's `Icons`, backed by `kMaterialRoughIcons`, cutting a single-icon release web build from 3.74 MB (1,186 KB gz) to 1.26 MB (420 KB gz). Removed unused `material.dart`/`cupertino.dart` imports from `skribble_icons_material.dart`.
- **Example app & size budgets**: Migrated `apps/skribble_example` off `registerSkribbleIcons()` to `SkribbleGlyphs` + `MaterialRoughIcons.notes`, and tightened compressed package-size budgets for all icon catalog packages in `scripts/package_size_budgets.txt`.

## rust [0.2.1](https://github.com/openbudgetfun/skribble/releases/tag/rust/v0.2.1) (2026-12-12)

Grouped release for `rust`.

### Changed

- **No package-specific changes were recorded; group `rust` was updated to 0.2.1.**

## rust [0.2.0](https://github.com/openbudgetfun/skribble/releases/tag/rust/v0.2.0) (2026-12-10)

Grouped release for `rust`.

### Features

#### Brighter, more colourful skribble in light and dark

_Packages:_ 🟠 _skribble_core_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #303](https://github.com/openbudgetfun/skribble/pull/303)

skribble looked faded: everything sat on cream paper, every selected or switched-on control was the same sunshine yellow, and dark mode was a grey plum. The palette and how the widgets use it are revamped so a screen is bright and multi-coloured by default.

- **Clean paper and a deep night.** `WiredPalette.paper` is clean white with a whisper of pink (`#fffafe`) instead of cream, `ink` is a deeper indigo (`#2a1a40`), and `night` is a deep indigo (`#181232`) instead of grey plum. `paperBackgroundColor` no longer lifts dark paper toward white, which greyed it out.
- **Vivid colours at the edge of the gamut.** Every vivid swatch is defined in OKLCH and sits at the edge of sRGB for its lightness. `WiredPalette.magenta` is new. Each still reads with indigo or night lettering at 4.5:1 or better.
- **Each role has its own colour.** `WiredThemeData.activeColor` (sky blue in sunny) fills switched-on switches, checked checkboxes, selected radios, slider and progress fills, and completed steps; `markerColor` stays the highlighter for selection, and `accentColor` the primary action. Every `WiredColorway` gains `active` and `activeFor`, and `onActiveColor` gives the ink for marks on it. The sunny washes now start with bubblegum, so the first card is no longer yellow.
- **Tints.** `theme.tintAt(index)` mixes a wash into the paper for big surfaces, and `WiredPalette.mix` blends any two colours in OKLab, the same as CSS `color-mix(in oklab, …)`.

`skribble_jaspr`'s stylesheet uses modern CSS colour: hex values that upgrade to wider-gamut `oklch()` on Display P3 screens, `light-dark()` pairs that follow `color-scheme` (so `color-scheme: dark` pins a subtree to night paper), `--skribble-active` and `--skribble-on-wash`, text on solid washes that stays readable in dark mode, and `skribble-tint-1` to `skribble-tint-6` classes mixed with `color-mix(in oklab, …)`. Highlights draw at full strength instead of 90% opacity, which turned muddy on night paper.

`skribble_core` follows the same values. `Colorway::active`, `Theme::active`, and `Theme::on_active` are new, and switches and progress bars fill with the active colour. `Palette` gains a public `active` field, so code that builds a `Palette` with a struct literal must set it.

Apps that relied on the old values can pin them: pass `fillColor`, `textColor`, `borderColor`, and `activeColor: theme.markerColor` to `WiredThemeData`, or pick `WiredColorway.quiet` for the calm look.

#### Draw Lucide icons from Rust

_Packages:_ 🟠 _skribble_core_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #298](https://github.com/openbudgetfun/skribble/pull/298)

`skribble_core` gains an `icons` module and an `icons-lucide` feature with the 2,056 Lucide outline icons as hand-drawn path data, the same geometry as the Flutter `skribble_icons_lucide` package. Each icon is a constant (`icons::lucide::HOUSE`), so the linker keeps only the icons an app names, and `Icon::drawing(tone)` turns one into an `InkDrawing` any renderer can paint. `lucide::by_name` and `lucide::NAMES` cover names chosen at runtime. Rust apps no longer need to parse the Dart catalog to vendor icon paths.

The module is generated from the Dart catalog by the new `generate_rust_icon_set.dart` in `skribble_emoji_gen`, and `scripts/generate_iconify_sets.sh --check` fails when the two differ.

## rust [0.1.1](https://github.com/openbudgetfun/skribble/releases/tag/rust/v0.1.1) (2026-11-25)

Grouped release for `rust`.

### Features

#### Compact ink for drawings that ship to a browser

_Packages:_ 🟠 _rust:skribble_rough_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #278](https://github.com/openbudgetfun/skribble/pull/278)

`skribble_rough` can write pen-shaped ink compactly: `CompactSvgInkOutline`, `InkStroke::compact_svg_path_data`, `DrawableInk::compact_svg_paths`, and `SketchOptions::tolerance`. The pen samples a stroke about every pen width, which keeps the taper smooth but writes far more points than a screen shows. Compact ink drops the samples within the tolerance of the line through their neighbours, draws through the rest with the same midpoint curves, and writes two decimals. The default output is unchanged, so ink still matches the Dart and TypeScript engines.

`skribble_core`'s `Scribble` draws compact ink within a quarter of a logical pixel. Its paths are about a sixth of the full size: a server-rendered page of sketches dropped from 1.2 MB to 370 KB.

#### skribble_core: skribble's design system for Rust, free of any UI framework

_Packages:_ 🟠 _skribble_core_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #287](https://github.com/openbudgetfun/skribble/pull/287)

The Rust crates no longer build leptoskit components. `skribble_leptoskit`, `skribble_leptoskit_charts`, and `skribble_leptoskit_maps` are gone from this repository, and their framework-free parts now live in one new crate, `skribble_core`, which depends on nothing but `skribble_rough`. leptoskit changes faster than skribble can track, so the leptoskit components move into the leptoskit repository as `leptoskit_skribble`, built on `skribble_core`, where they can follow leptoskit's own API.

`skribble_core` holds:

- **Colours.** The `colorway` module: `Rgba`, the named `swatch`es (Flutter's `WiredPalette` values), `Appearance`, the sunny, berry, ocean, citrus, and quiet `Colorway`s, WCAG contrast, and the default 1.6-pixel pen at playful roughness. `Theme` and `Palette` build on it: `Theme::SKRIBBLE` is the sunny colourway, `Theme::colorway` picks another, and `marker()`, `accent()`, `accent_at(i)`, and `on(wash)` match the Flutter theme.
- **Component ink.** The `components` module has a recipe for every component the leptoskit crate drew: `button`, `boxed`, `card`, `circle`, `badge`, `input`, `divider`, `checkbox`, `radio`, `switch`, `progress`, and `highlight`. Each returns an `Ink` (a shape, its outline, and its fill) whose drawing stretches to the component behind it, plus the tone that reads on its fill.
- **Scribbles.** `Scribble` draws arrows, curves, and annotations at an explicit size with the pen's compact, tapered ink, and returns an error instead of panicking for a bad size or shape.
- **Charts.** `charts::CandlestickChart`, `LineChart`, and `BarChart` draw at an explicit size with exact price geometry, and return an error for a size that is not positive and finite. `ChartTheme`, `indicators`, and `geometry` move unchanged.
- **Maps.** `maps::Camera`, `LatLng`, `LatLngBounds`, `MapFeature`, `MapStyle`, and `PinCategory` move unchanged, with `features_drawing`, `graticule`, `pin_drawing`, `pin_origin`, `zoom_button_drawing`, and `zoom_steps` for the ink the leptoskit map drew.

Every drawing is an `InkDrawing`: SVG path data with a light and a dark `Tone` per path. `runs()` groups paths by tone for renderers that recolour ink through a text colour, and `to_svg(appearance)` writes a standalone SVG document.

The workspace no longer depends on leptoskit or leptos, so it drops its `[patch.crates-io]` pin of leptoskit `main`. The docs replace the three leptoskit guides with [skribble for Rust](https://openbudgetfun.github.io/skribble/docs/guides/rust) and a short note on moving to `leptoskit_skribble`.

## rust [0.1.0](https://github.com/openbudgetfun/skribble/releases/tag/rust/v0.1.0) (2026-11-07)

Grouped release for `rust`.

### Features

#### Draw skribble_leptoskit ink natively on leptoskit 0.3

_Packages:_ 🟠 _rust:skribble_rough_, 🟠 _skribble_leptoskit_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #277](https://github.com/openbudgetfun/skribble/pull/277)

`skribble_leptoskit` now builds on leptoskit 0.3 from crates.io and draws its ink with leptoskit's `Vector` element, which the web renderer shows as inline SVG and every native backend (macOS, iOS, Android, Windows, Linux) draws with its own path API. Native apps get the same rough borders, sketched fills, and ticks as the web, and `Sketch` draws on native too. Ink paints with the element's text colour, so `dark:` classes recolour it on every platform.

The `web` feature is gone: there is nothing to turn on. `skribble_rough` and `skribble_leptoskit` are now published to crates.io and release together under `rust/v<version>` tags.

#### Add hand-drawn charts and maps for leptoskit

_Packages:_ 🟠 _skribble_leptoskit_charts_, 🟠 _skribble_leptoskit_maps_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #277](https://github.com/openbudgetfun/skribble/pull/277)

`skribble_leptoskit_charts` draws financial charts in leptoskit apps: `WiredCandlestickChart` (candles, OHLC bars, line, or area, with volume and SMA, EMA, or Bollinger overlays), `WiredLineChart`, and `WiredBarChart`, with exact price geometry and sketched textures. Its `indicators` module computes SMA, EMA, Bollinger Bands, RSI, and MACD with the same numbers as the Flutter `skribble_charts` package.

`skribble_leptoskit_maps` draws maps itself, with no tiles or network: `WiredMap` projects areas, routes, points, and sticker pins with Web Mercator onto a paper background with a faint hand-drawn graticule, and `WiredMapZoomControls` proposes zoom changes. Pins can be pressable, named buttons.

Both draw with leptoskit `Vector` elements, so they look the same on the web and every native platform, including in dark mode.

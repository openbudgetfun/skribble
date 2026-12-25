# Changelog

All notable changes to this project will be documented in this file.

This changelog is managed by [monochange](https://github.com/monochange/monochange).

## [0.5.4](https://github.com/openbudgetfun/skribble/releases/tag/v0.5.4) (2026-12-25)

### Changed

- **No package-specific changes were recorded; `skribble_icons_simple` was updated to 0.5.4 as part of group `main`.**

## [0.5.3](https://github.com/openbudgetfun/skribble/releases/tag/v0.5.3) (2026-12-25)

### Changed

- **No package-specific changes were recorded; `skribble_icons_simple` was updated to 0.5.3 as part of group `main`.**

## [0.5.2](https://github.com/openbudgetfun/skribble/releases/tag/v0.5.2) (2026-12-16)

### Fixes

#### Compact Iconify icon catalogs and add tree-shakeable MaterialRoughIcons

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #323](https://github.com/openbudgetfun/skribble/pull/323)

- **Iconify catalog compaction (`skribble_emoji_gen`, `skribble_icons_{simple,cib,lucide,bxs}`, `skribble_core`)**: Added `minBendLength` to `SvgTransform.path` / `extractShapesFromMarkup` so micro-edges shorter than 2 units stay straight lines instead of inflating into 3-decimal cubics, compacted all generated Iconify SVG paths with `compactSvgPath`, and omitted redundant default `fillRule: WiredSvgFillRule.nonZero`. Compressed pub archive sizes dropped by 1.9–3.3× (`skribble_icons_simple` 3.00 → 1.00 MiB, `skribble_icons_cib` 1.00 → 0.30 MiB, `skribble_icons_lucide` 0.33 → 0.17 MiB, `skribble_icons_bxs` 0.18 → 0.08 MiB), and `rust/core/src/icons/lucide.rs` shrank from 1.8 MB to 1.1 MB.
- **Tree-shakeable `MaterialRoughIcons` (`skribble_icons_material`, `skribble_icons`, `skribble` generator)**: Emitted `abstract final class MaterialRoughIcons` with named `static const WiredSvgIconData` entries (including legacy aliases) mirroring Flutter's `Icons`, backed by `kMaterialRoughIcons`, cutting a single-icon release web build from 3.74 MB (1,186 KB gz) to 1.26 MB (420 KB gz). Removed unused `material.dart`/`cupertino.dart` imports from `skribble_icons_material.dart`.
- **Example app & size budgets**: Migrated `apps/skribble_example` off `registerSkribbleIcons()` to `SkribbleGlyphs` + `MaterialRoughIcons.notes`, and tightened compressed package-size budgets for all icon catalog packages in `scripts/package_size_budgets.txt`.

## [0.5.1](https://github.com/openbudgetfun/skribble/releases/tag/v0.5.1) (2026-12-12)

### Changed

- **No package-specific changes were recorded; `skribble_icons_simple` was updated to 0.5.1 as part of group `main`.**

## [0.5.0](https://github.com/openbudgetfun/skribble/releases/tag/v0.5.0) (2026-12-10)

### Features

#### Name every icon as a constant so builds ship only the icons they use

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #296](https://github.com/openbudgetfun/skribble/pull/296)

Each Iconify set now has a class with one constant per icon: `LucideIcons`, `BxsIcons`, `CibIcons`, and `SimpleIcons`. Draw `WiredSvgIcon(data: LucideIcons.house)` and a release build keeps only the icons the app names, because the compiler drops every constant nothing references. Before, the only way in was a lookup by string, which kept the whole set: a web app that draws one Lucide icon by name builds to a 1.07 MB `main.dart.js`, and 2.33 MB when it looks the same icon up by string. Apps that copied the icons they use into their own constants with a script can name them here instead.

Members are the icon's name in lowerCamelCase (`a-arrow-down` is `aArrowDown`). A name that would start with a digit gets a leading `$` (`SimpleIcons.$1password`), a Dart reserved word gets a trailing `_`, and `_` keeps two numbers apart (`arrow-down-0-1` is `arrowDown0_1`). The `k…Icons` maps and the `lookup…ByIdentifier` functions are unchanged; the maps now point at the named constants. `skribble_emoji_gen` gains `iconMemberName` and `iconMemberNames`, which fail on a name clash rather than drop an icon.

## [0.4.1](https://github.com/openbudgetfun/skribble/releases/tag/v0.4.1) (2026-11-25)

### Changed

- **No package-specific changes were recorded; `skribble_icons_simple` was updated to 0.4.1 as part of group `main`.**

## [0.4.0](https://github.com/openbudgetfun/skribble/releases/tag/v0.4.0) (2026-11-07)

### Changed

#### No package-specific changes were recorded; `skribble_icons_simple` was updated to 0.4.0 as part of group `main`.

## [0.3.1](https://github.com/openbudgetfun/skribble/releases/tag/v0.3.1) (2026-10-08)

### Changed

- **No package-specific changes were recorded; `skribble_icons_simple` was updated to 0.3.1 as part of group `main`.**

## [0.3.0](https://github.com/openbudgetfun/skribble/releases/tag/v0.3.0) (2026-10-08)

### Fixes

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

## [0.2.1](https://github.com/openbudgetfun/skribble/releases/tag/v0.2.1) (2026-09-22)

### Fixes

#### Keep hand-drawn icons upright and rounded borders visibly irregular

Preserve authored icon endpoints while adding small bends along each stroke. Remove the shared displacement that made unrelated icon sets lean to the right, and regenerate the icon and emoji catalogs. Runtime icon drawing removes overall tilt, while wide rounded borders gain local variation with smooth corner joins.

Normalize insignificant floating-point drift so ARM and x64 generate identical icon and emoji coordinates.

The documentation and storybook activate the rough icon catalog at startup. The storybook bundles the current font package, exposes all six icon catalogs, and adds the missing loading, doodle, fill, typography, and table demonstrations.

_Owner:_ Ifiok Jr. · _Introduced in:_ [26f116a](https://github.com/openbudgetfun/skribble/commit/26f116ae5da5dcdfc1b29b90c341b62ba1fb17f4)

## [0.2.0](https://github.com/openbudgetfun/skribble/releases/tag/v0.2.0) (2026-09-14)

### Changed

#### No package-specific changes were recorded; `skribble_icons_simple` was updated to 0.2.0 as part of group `main`.

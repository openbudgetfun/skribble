# Changelog

Earlier unpublished versions are documented in [the pre-release development history](PRE_RELEASE_HISTORY.md).

## [0.5.4](https://github.com/openbudgetfun/skribble/releases/tag/v0.5.4) (2026-12-25)

### Changed

- **No package-specific changes were recorded; `skribble_emoji_gen` was updated to 0.5.4 as part of group `main`.**

## [0.5.3](https://github.com/openbudgetfun/skribble/releases/tag/v0.5.3) (2026-12-25)

### Changed

- **No package-specific changes were recorded; `skribble_emoji_gen` was updated to 0.5.3 as part of group `main`.**

## [0.5.2](https://github.com/openbudgetfun/skribble/releases/tag/v0.5.2) (2026-12-16)

### Features

#### Compact Iconify icon catalogs and add tree-shakeable MaterialRoughIcons

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #323](https://github.com/openbudgetfun/skribble/pull/323)

- **Iconify catalog compaction (`skribble_emoji_gen`, `skribble_icons_{simple,cib,lucide,bxs}`, `skribble_core`)**: Added `minBendLength` to `SvgTransform.path` / `extractShapesFromMarkup` so micro-edges shorter than 2 units stay straight lines instead of inflating into 3-decimal cubics, compacted all generated Iconify SVG paths with `compactSvgPath`, and omitted redundant default `fillRule: WiredSvgFillRule.nonZero`. Compressed pub archive sizes dropped by 1.9–3.3× (`skribble_icons_simple` 3.00 → 1.00 MiB, `skribble_icons_cib` 1.00 → 0.30 MiB, `skribble_icons_lucide` 0.33 → 0.17 MiB, `skribble_icons_bxs` 0.18 → 0.08 MiB), and `rust/core/src/icons/lucide.rs` shrank from 1.8 MB to 1.1 MB.
- **Tree-shakeable `MaterialRoughIcons` (`skribble_icons_material`, `skribble_icons`, `skribble` generator)**: Emitted `abstract final class MaterialRoughIcons` with named `static const WiredSvgIconData` entries (including legacy aliases) mirroring Flutter's `Icons`, backed by `kMaterialRoughIcons`, cutting a single-icon release web build from 3.74 MB (1,186 KB gz) to 1.26 MB (420 KB gz). Removed unused `material.dart`/`cupertino.dart` imports from `skribble_icons_material.dart`.
- **Example app & size budgets**: Migrated `apps/skribble_example` off `registerSkribbleIcons()` to `SkribbleGlyphs` + `MaterialRoughIcons.notes`, and tightened compressed package-size budgets for all icon catalog packages in `scripts/package_size_budgets.txt`.

#### Speed up icons and emoji, compact emoji art, and add tree-shakeable emoji constants

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #322](https://github.com/openbudgetfun/skribble/pull/322)

- **`skribble_rough`**: Added `InkStroke.fromPoints` to sample polyline contours directly without intermediate `Op`/`PointD` allocations.
- **`skribble`**: Added pure-Dart `waverSvgPath`, `waverOval`, and `WaveredContour.toInkStroke`, bypassing Skia `PathMetric` FFI round-trips; hoisted `_WaverField` boundary trig; cached `WiredSvgIconData.hashCode` and `WiredSvgPathPrimitive.hashCode`; split colour-independent `WiredSvgIconGeometry` from `WiredSvgIconPainter` so ink and marker colour changes reuse prepared geometry; and switched icon hachures to fast rough centrelines.
- **`skribble_emoji` & `skribble_emoji_gen`**: Compacted generated emoji SVG paths with `compactSvgPath`, hoisted repeated path constants, and added tree-shakeable `SkribbleEmojis`, `SkribbleEmojiArt`, `WiredEmoji.entry`, `WiredEmoji.art`, and `emojiDrawingForArt` so apps that name their emoji drop unused catalog entries and artwork in release builds; replaced per-entry `RegExp` calls in `EmojiEntry.identifier` with a single-pass code-unit loop; deduplicated contour wavering and cached per-shape `Paint` objects in `EmojiDrawing`; and tightened the `skribble_emoji` compressed package-size budget.

## [0.5.1](https://github.com/openbudgetfun/skribble/releases/tag/v0.5.1) (2026-12-12)

### Changed

- **No package-specific changes were recorded; `skribble_emoji_gen` was updated to 0.5.1 as part of group `main`.**

## [0.5.0](https://github.com/openbudgetfun/skribble/releases/tag/v0.5.0) (2026-12-10)

### Features

#### Name every icon as a constant so builds ship only the icons they use

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #296](https://github.com/openbudgetfun/skribble/pull/296)

Each Iconify set now has a class with one constant per icon: `LucideIcons`, `BxsIcons`, `CibIcons`, and `SimpleIcons`. Draw `WiredSvgIcon(data: LucideIcons.house)` and a release build keeps only the icons the app names, because the compiler drops every constant nothing references. Before, the only way in was a lookup by string, which kept the whole set: a web app that draws one Lucide icon by name builds to a 1.07 MB `main.dart.js`, and 2.33 MB when it looks the same icon up by string. Apps that copied the icons they use into their own constants with a script can name them here instead.

Members are the icon's name in lowerCamelCase (`a-arrow-down` is `aArrowDown`). A name that would start with a digit gets a leading `$` (`SimpleIcons.$1password`), a Dart reserved word gets a trailing `_`, and `_` keeps two numbers apart (`arrow-down-0-1` is `arrowDown0_1`). The `k…Icons` maps and the `lookup…ByIdentifier` functions are unchanged; the maps now point at the named constants. `skribble_emoji_gen` gains `iconMemberName` and `iconMemberNames`, which fail on a name clash rather than drop an icon.

#### Draw Lucide icons from Rust

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #298](https://github.com/openbudgetfun/skribble/pull/298)

`skribble_core` gains an `icons` module and an `icons-lucide` feature with the 2,056 Lucide outline icons as hand-drawn path data, the same geometry as the Flutter `skribble_icons_lucide` package. Each icon is a constant (`icons::lucide::HOUSE`), so the linker keeps only the icons an app names, and `Icon::drawing(tone)` turns one into an `InkDrawing` any renderer can paint. `lucide::by_name` and `lucide::NAMES` cover names chosen at runtime. Rust apps no longer need to parse the Dart catalog to vendor icon paths.

The module is generated from the Dart catalog by the new `generate_rust_icon_set.dart` in `skribble_emoji_gen`, and `scripts/generate_iconify_sets.sh --check` fails when the two differ.

## [0.4.1](https://github.com/openbudgetfun/skribble/releases/tag/v0.4.1) (2026-11-25)

### Changed

- **No package-specific changes were recorded; `skribble_emoji_gen` was updated to 0.4.1 as part of group `main`.**

## [0.4.0](https://github.com/openbudgetfun/skribble/releases/tag/v0.4.0) (2026-11-07)

### Changed

#### No package-specific changes were recorded; `skribble_emoji_gen` was updated to 0.4.0 as part of group `main`.

## [0.3.1](https://github.com/openbudgetfun/skribble/releases/tag/v0.3.1) (2026-10-08)

### Changed

- **No package-specific changes were recorded; `skribble_emoji_gen` was updated to 0.3.1 as part of group `main`.**

## [0.3.0](https://github.com/openbudgetfun/skribble/releases/tag/v0.3.0) (2026-10-08)

### Breaking changes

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

#### skribble draws its own emoji

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #230](https://github.com/openbudgetfun/skribble/pull/230)

`skribble_emoji` no longer converts OpenMoji. Every fully-qualified emoji in Unicode Emoji 18.0 (3,963, including skin tones, gendered variants, families, keycaps, and flags) is drawn for skribble as SVG art in one style and inked at runtime by the theme pen, so emoji follow the theme's roughness, pen, and `weight`. The art is MIT.

```dart
// Before
WiredEmoji.fromName('grinning_face', size: 32);
PrecomputedEmoji.fromSequence('🇬🇧', size: 32);
lookupSkribbleEmojiByName('red_heart');
EmojiSearch.search('cat');

// After
const WiredEmoji('😀', size: 32);
const WiredEmoji('🇬🇧', size: 32);
SkribbleEmoji.named('red_heart');
SkribbleEmoji.search('cat');
```

`SkribbleEmoji` is the catalog (`all`, `defaults`, `lookup`, `named`, `inGroup`, `search`, `withTone`), and `EmojiEntry` carries each emoji's name, group, subgroup, and art. `WiredEmojiText` draws emoji inside text. `EmojiPalette` restyles every emoji by colour role and compares by value; `EmojiDrawing` prepares an emoji for custom painters with named parts that a pose can move. `PrecomputedEmoji`, `EmojiSearch`, `EmojiSearchResult`, the `kSkribbleEmoji*` maps, the `lookupSkribbleEmojiBy*` functions, and the `WiredSvgIconData` re-exports are removed.

`skribble_emoji_gen` replaces the OpenMoji conversion with `EmojiArtCompiler`, which enforces the authoring rules in `art/STYLE.md`, and `parseEmojiTest` and `planEmoji`, which plan the pinned Unicode list onto art. `generate_emoji.dart` takes `--art`, `--output`, `--unicode`, `--report`, `--allow-missing`, and `--check`, and `update_assets.dart` no longer downloads OpenMoji.

`skribble` exports `waverPath`, `waveredPolygons`, and `WaveredContour`, the smooth wavering that icons and emoji share.

## [0.2.1](https://github.com/openbudgetfun/skribble/releases/tag/v0.2.1) (2026-09-22)

### Fixes

#### Keep hand-drawn icons upright and rounded borders visibly irregular

Preserve authored icon endpoints while adding small bends along each stroke. Remove the shared displacement that made unrelated icon sets lean to the right, and regenerate the icon and emoji catalogs. Runtime icon drawing removes overall tilt, while wide rounded borders gain local variation with smooth corner joins.

Normalize insignificant floating-point drift so ARM and x64 generate identical icon and emoji coordinates.

The documentation and storybook activate the rough icon catalog at startup. The storybook bundles the current font package, exposes all six icon catalogs, and adds the missing loading, doodle, fill, typography, and table demonstrations.

_Owner:_ Ifiok Jr. · _Introduced in:_ [26f116a](https://github.com/openbudgetfun/skribble/commit/26f116ae5da5dcdfc1b29b90c341b62ba1fb17f4)

## [0.2.0](https://github.com/openbudgetfun/skribble/releases/tag/v0.2.0) (2026-09-14)

### Features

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

## [0.1.1](https://github.com/openbudgetfun/skribble/releases/tag/v0.1.1) (2026-09-13)

### Changed

- **No package-specific changes were recorded; `skribble_emoji_gen` was updated to 0.1.1 as part of group `main`.**

## [0.1.0](https://github.com/openbudgetfun/skribble/releases/tag/v0.1.0) (2026-09-11)

### Changed

#### No package-specific changes were recorded; `skribble_emoji_gen` was updated to 0.1.0 as part of group `main`.

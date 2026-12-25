# Changelog

All notable changes to this project will be documented in this file.

This changelog is managed by [monochange](https://github.com/monochange/monochange).

## [0.5.4](https://github.com/openbudgetfun/skribble/releases/tag/v0.5.4) (2026-12-25)

### Changed

- **No package-specific changes were recorded; `skribble_rough` was updated to 0.5.4 as part of group `main`.**

## [0.5.3](https://github.com/openbudgetfun/skribble/releases/tag/v0.5.3) (2026-12-25)

### Features

- **Split an outline's second pass from its first.** `RoughSvg.fromDrawable(drawable, lightRepeats: true)` puts the second pass of a rough outline in the new `RoughSvg.repeat`, and `toPathElements()` strokes it at half the outline's width. Plain SVG strokes then look as light as the ink Flutter paints. Nothing changes unless you ask for it. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #341](https://github.com/openbudgetfun/skribble/pull/341)
- **Fill shapes with a steadier hand.** Solid fills drift by hand every 24 pixels and glide in between, so a corner gets a nudge of its own while a curve stays round. Circles and ellipses fill along the new `ellipsePolygon`, whose points stray no more than a tenth of a pixel inside the curve, so the colour reaches the outline all the way round. The pen closes a shape more neatly: `closureDrift` defaults to 0.45 instead of 0.9. The Dart, TypeScript, and Rust engines still draw the same ink from the same seed. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #340](https://github.com/openbudgetfun/skribble/pull/340)

## [0.5.2](https://github.com/openbudgetfun/skribble/releases/tag/v0.5.2) (2026-12-16)

### Features

#### Speed up icons and emoji, compact emoji art, and add tree-shakeable emoji constants

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #322](https://github.com/openbudgetfun/skribble/pull/322)

- **`skribble_rough`**: Added `InkStroke.fromPoints` to sample polyline contours directly without intermediate `Op`/`PointD` allocations.
- **`skribble`**: Added pure-Dart `waverSvgPath`, `waverOval`, and `WaveredContour.toInkStroke`, bypassing Skia `PathMetric` FFI round-trips; hoisted `_WaverField` boundary trig; cached `WiredSvgIconData.hashCode` and `WiredSvgPathPrimitive.hashCode`; split colour-independent `WiredSvgIconGeometry` from `WiredSvgIconPainter` so ink and marker colour changes reuse prepared geometry; and switched icon hachures to fast rough centrelines.
- **`skribble_emoji` & `skribble_emoji_gen`**: Compacted generated emoji SVG paths with `compactSvgPath`, hoisted repeated path constants, and added tree-shakeable `SkribbleEmojis`, `SkribbleEmojiArt`, `WiredEmoji.entry`, `WiredEmoji.art`, and `emojiDrawingForArt` so apps that name their emoji drop unused catalog entries and artwork in release builds; replaced per-entry `RegExp` calls in `EmojiEntry.identifier` with a single-pass code-unit loop; deduplicated contour wavering and cached per-shape `Paint` objects in `EmojiDrawing`; and tightened the `skribble_emoji` compressed package-size budget.

#### Simplify rough ink outlines and cache decorations, glass, and boil frames

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #320](https://github.com/openbudgetfun/skribble/pull/320)

Rough pen outlines now simplify collinear points within a sub-pixel tolerance (cutting quadratic curves on a card by over 12x), `CompactSvgInkOutline` adds compact RDP-simplified SVG export to Dart, and number formatting and scanline hatching avoid per-coordinate `RegExp` and per-scanline list allocations.

In Flutter, `RoughDrawing` defaults sketched fills to fast rough centrelines (with `inkSketch: true` available when variable-width hatch strokes are wanted), adds `RoughDrawing.layers` for multi-layer cached painters (`WiredGlassInkBase` and the search magnifier), compares `RoughBoxDecoration.filler` by value with a shared bounded LRU cache, and gives `WiredCanvas` a per-element LRU cache so `WiredBoil` recycles prepared drawings with zero steady-state regenerations.

## [0.5.1](https://github.com/openbudgetfun/skribble/releases/tag/v0.5.1) (2026-12-12)

### Changed

- **No package-specific changes were recorded; `skribble_rough` was updated to 0.5.1 as part of group `main`.**

## [0.5.0](https://github.com/openbudgetfun/skribble/releases/tag/v0.5.0) (2026-12-10)

### Changed

#### No package-specific changes were recorded; `skribble_rough` was updated to 0.5.0 as part of group `main`.

## [0.4.1](https://github.com/openbudgetfun/skribble/releases/tag/v0.4.1) (2026-11-25)

### Features

#### Smaller SVG path data for server-rendered sketches

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #290](https://github.com/openbudgetfun/skribble/pull/290)

`compactSvgPath` rewrites SVG path data in its smallest equivalent form: relative commands, implicit command repeats, no leading zeros, and no separator where a minus sign or second decimal point already starts the next number. It rounds absolute coordinates to the precision you ask for (one decimal by default) and writes the deltas in whole units of that precision, so a long path never drifts. Every path command is understood, including arcs with packed flags; data it cannot parse comes back unchanged.

`RoughSvg.compact()` applies it to all three groups. At its default of two decimals it draws exactly the shape `RoughSvg.fromDrawable` writes, in about a fifth fewer bytes.

`skribble_jaspr` components now write compact path data in every ink overlay, with no change to what they draw.

## [0.4.0](https://github.com/openbudgetfun/skribble/releases/tag/v0.4.0) (2026-11-07)

### Features

#### Cached rough geometry, per-widget seeds, a shipped refresh indicator

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #271](https://github.com/openbudgetfun/skribble/pull/271)

##### Performance, held by regression gates

Every shape painter (`WiredRectangleBase`, `WiredCircleBase`, `WiredLineBase`, `WiredRoundedRectangleBase`, `WiredInvertedTriangleBase`) now has a const constructor and value equality, so the 128 call sites that build painters inline in `build` reuse their prepared rough geometry across ancestor rebuilds instead of re-running the generator, filler, and ink sampler. `WiredToggle`'s 250 ms thumb travel animates inside an `AnimatedBuilder` around a prebuilt child: a tick repositions the thumb and regenerates nothing. Icons whose `WiredSvgIconData` is built at runtime compare structurally, so they hit the icon painter cache that only const glyphs hit before. Loaders and skeletons stopped allocating `Paint` objects on every frame.

`package:skribble/testing.dart` ships `RoughGenerationCounter` and icon-cache stats so widget tests can pin all of this: rebuilding with an equal painter, a stable seed, or a runtime-equal icon must not move the counter, and a toggle animation must hold it flat. Those gates live in `test/perf/`.

##### Per-widget seeds

Same-sized shapes of the same kind drew identical wobbles — a column of cards read as photocopies. `WiredCard`, `WiredChip`, `WiredChoiceChip`, `WiredBadge`, `WiredInput`, `WiredToggle`, `WiredRadio`, and `WiredOutlinedButton` now take a `seed` (null keeps the theme's), and `WiredCanvas` derives a memoised seeded config from it.

##### WiredInput grows the common TextField surface

`enabled`, `keyboardType`, `textInputAction`, `inputFormatters`, `onSubmitted`, `maxLength`, `autofocus`, `prefix`/`suffix`, `prefixIcon`/`suffixIcon`, and `errorText` (which draws the ink and the message in the new `WiredThemeData.errorColor`); the doc comment no longer overstates the surface.

##### Callbacks follow the framework convention

`WiredRadio.onChanged` is now an optional `ValueChanged<T?>` — null disables the radio — and `WiredToggle` takes `onChanged`; the boolean-returning `onChange` is deprecated but keeps its veto semantics for one migration window.

##### WiredRefreshIndicator ships

Exported, tested, and documented. `WiredCustomRefreshIndicator` clears its spinner when a refresh fails (it wedged forever before), no longer announces its label twice, and `WiredContextMenu` ignores a long press that arrives after unmounting instead of throwing.

##### Engine types stop lying about null

`OpSet`, `Drawable`, `EllipseParams`, `EllipseResult`, `ComputedEllipsePoints`, and `Edge` have required, non-nullable fields (breaking in the pre-1.0 sense), and a filler built without a configuration owns a fresh default random stream instead of advancing one shared global stream — identical calls now draw identically regardless of construction order. The Dart-to-JS parity fixtures are unchanged.

#### Move the rough engine into the pure-Dart skribble_rough package

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #247](https://github.com/openbudgetfun/skribble/pull/247)

The Flutter-free half of the rough engine (`DrawConfig`, `Generator`, the fillers, `RoughPen`, `InkStroke`, `DrawableInk`, geometry, and the op-set data structures) now lives in the new `skribble_rough` package, which depends on nothing but the Dart SDK. Command-line tools, servers, and web frameworks can draw the same seeded shapes as the Flutter widgets without pulling in Flutter.

`skribble` depends on `skribble_rough` and re-exports exactly the names it exported before, so `import 'package:skribble/skribble.dart'` keeps working unchanged. The `dart:ui` painting layer (`RoughDrawing`, the `Rough` canvas extension, and `RoughBoxDecoration`) stays in `skribble`. Code that imported the engine's private `package:skribble/src/rough/...` files should import `package:skribble_rough/skribble_rough.dart` instead.

#### Serialize rough drawables to scalable SVG path data

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #247](https://github.com/openbudgetfun/skribble/pull/247)

`skribble_rough` adds `opSetToSvgPath`, which writes one `OpSet` as an SVG `d` attribute, and `RoughSvg.fromDrawable`, which splits a `Drawable` into the three groups the Flutter painter uses: the stroked outline, the stroked sketch fill, and the filled solid polygon. `RoughSvg.toPathElements` renders them as `<path>` elements, optionally with `vector-effect="non-scaling-stroke"` so strokes stay crisp when the SVG stretches. The new `RoughFillStyle` enum names each fill pattern and builds its `Filler` from a seeded `FillerConfig`.

Coordinates are rounded to two decimals, so the same seed always produces the same markup and server-rendered pages stay byte-stable between builds.

#### Softer, lighter ink by default

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #255](https://github.com/openbudgetfun/skribble/pull/255)

skribble now draws like a careful notebook drawing instead of a heavy marker sketch. Apps that keep the default theme see the change without touching their code:

- **A finer pen.** `WiredThemeData.strokeWidth` defaults to the new `kWiredStrokeWidth`, 1.6 logical pixels instead of 2.4. Icons follow the theme pen, so they lighten in proportion.
- **Neater lines.** Playful, the default level, wavers less: roughness 1.1, offset 1.2, and line wobble 0.35 (was 1.5, 1.6, and 0.65). Gentle is tidier still at roughness 0.9 and offset 1. `DrawConfig.defaultValues` uses the playful geometry, so fills and standalone drawings match the borders around them.
- **A lighter second pass.** `RoughPen.ink` retraces less of each shape (`repeatWidth` 0.5 and `repeatCoverage` 0.45, was 0.6 and 0.7), so outlines read as one confident line with an occasional retrace.
- **Rounder corners.** Buttons default to 10 px corners (was 6), cards 16 (was 12), text fields 12 (was 8), checkboxes 6 (was 4), and `WiredTextArea` now has the same rounded corners as `WiredInput`.
- **Colour instead of ink slabs.** `WiredFilledButton`, `WiredFloatingActionButton`, and `WiredBadge` are washed with `markerColor` under ink text instead of being filled with `borderColor`. Pass `fillColor` or `backgroundColor` to keep a darker fill. A selected `WiredRadio` shows a neat solid dot, and `WiredElevatedButton` has a paper face over a light pencil shadow.
- **Colouring stays inside the lines.** Hachure no longer spills past rounded corners: the scanline fill in `skribble_rough` now starts a shallow edge at the scanline it joins. `WiredCanvas` draws fills with the theme's hand unless a `fillerConfig` says otherwise, and `WiredCard(fill: true)` colours in with even strokes 7 px apart.
- **Labelled badges fit their text.** A `WiredBadge` with a label draws a pill that grows with it, so "new" no longer spills past a 16 px circle.

To return to the heavier look, set `strokeWidth: 2.4` and `roughnessLevel: WiredRoughness.expressive` on `WiredThemeData`, or pass explicit `roughness` and `pen` values.

Icons look drawn, too. Filled icons (Material, Boxicons and brand marks such as GitHub, Dart, Flutter and Figma) used to paint as smooth stock silhouettes. They now default to the new `WiredIconFillStyle.marker`: coloured in with broad, overlapping marker strokes that darken where they cross, then outlined with the theme pen along an edge that wavers visibly. Brand marks that fill with `currentColor` now follow `fillStyle` like every other silhouette, so `hachure` and `none` work on them as well. Pass `fillStyle: WiredIconFillStyle.solid` for the previous flat fill.

### Fixes

#### The rough engine finishes on tiny arcs, empty dash patterns, and infinite edges

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

These inputs used to hang the Dart engine or run it out of memory, and now finish the same way the JavaScript and Rust engines do:

- An arc with a sweep a hair above zero, such as a progress ring at 1e-12, or a `curveStepCount` of zero or less. Each arc pass now stops at 4,096 samples.
- A dashed fill whose `dashOffset` plus `dashGap` is under 0.1, or not finite. It now draws plain hachure lines.
- Shapes with an infinite side, lines to infinity, and ellipses of infinite size. A filled shape with an infinite side is drawn unfilled.

Output for ordinary input is unchanged; the cross-engine parity fixtures are byte-identical.

#### Every public member is documented

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

Every public class, member, and parameter in `skribble`, `skribble_rough`, and `skribble_font_roughen` now has a `///` doc comment that says what it does, its default, and its units. Parameters that pass straight through to Flutter, such as the `MaterialApp` options on `WiredMaterialApp`, link to the Flutter member they mirror.

`skribble_lints` now turns on `public_member_api_docs`, so `dart analyze --fatal-infos` fails on any undocumented public member in a package that includes it. It also drops the dead `missing_return` entry; the analyzer reports a missing return as the `body_might_complete_normally` compile error.

#### Empty arcs and negative boxes no longer hang or throw

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

`Generator.arc`, `OpSetBuilder.arc`, and `OpSetBuilder.arcPolygon` return empty ink for a sweep that is empty (`start == stop`), reversed, or not finite. Before, the arc samplers stepped by half the sweep, so a zero sweep never advanced and a reversed one walked away from its stop, hanging the isolate while it ran out of memory. A start angle far below zero is also normalised in one step instead of a turn at a time. Ordinary arcs draw exactly as before; the JavaScript parity fixtures are unchanged.

`Generator.roundedRectangle` no longer throws `ArgumentError` for a negative width or height.

### Other

- **Add parity fixtures for the npm rough engine.** `tool/js_parity_fixtures.dart` writes hashed SVG output for every shape, fill style, and pen, plus Dart's `Random(seed)` stream. The new `@skribble.dev/rough` npm package replays these fixtures in its tests and must draw byte-identical SVG, so the JavaScript port and this engine stay in step. The package's public API is unchanged. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #254](https://github.com/openbudgetfun/skribble/pull/254)

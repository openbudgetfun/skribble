# Changelog

All notable changes to this project will be documented in this file.

This changelog is managed by [monochange](https://github.com/monochange/monochange).

## rust [0.2.4](https://github.com/openbudgetfun/skribble/releases/tag/rust/v0.2.4) (2026-12-25)

### Changed

- **No package-specific changes were recorded; `skribble_rough` was updated to 0.2.4 as part of group `rust`.**

## rust [0.2.3](https://github.com/openbudgetfun/skribble/releases/tag/rust/v0.2.3) (2026-12-25)

### Features

#### Bring the spring meadow to Rust, and keep corners round

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #357](https://github.com/openbudgetfun/skribble/pull/357)

`WiredMeadow` gives a leptoskit screen the focal place skribble's Flutter and web pages have: rolling hills with flowers, clouds, a sun, and a butterfly behind its header, and a moon, stars, and fireflies by night. `rabbit`, `rainbow`, `trees`, and `clearing` change what grows there, and `WiredHills` draws the hills alone for the foot of a page. `skribble_core::Meadow` draws the same scene for any renderer, and grows the same flowers from a seed as `skribble_jaspr` does.

Boxes, cards, buttons, fields, badges, progress bars, and focus rings keep the shape of their corners at any size. Wide, low cards used to squash them into flat ovals. They are drawn with the new `ink::frame`, from `skribble_core`'s `Ink::frame`, as four corners and four edges. A solid fill is now the background of an element inside the line, so a test that looks for a filled `<svg>` path should look for a `bg-[…]` class.

Charts and maps:

- Candles and bars with room are coloured in with mint and bubblegum between ink outlines, and rising ones are hatched. Charts are ruled in lilac, like Flutter's. `ChartTheme` has the new fields `rise_wash`, `fall_wash`, and `outline`.
- A line chart marks each value where there is room, and an area is tinted under its hatching.
- A chart shrinks whole on a narrow screen instead of running off it, and a map is cut off at its frame.
- `MapStyle::tinted` puts a map on coloured land. Areas are tinted under their hatching, and pin labels and zoom buttons stand on paper.
- Pins further south stand in front, so no label covers the head of its neighbour. Keyboard and reading order still follow your list.

Other fixes:

- The pen goes over a line again more lightly, as it does in Flutter. A `drawing()` now has a second, thinner path for that pass, after the outline.
- Password fields are as tall as text fields, and both are as tall as a button.
- Radios and switch knobs are round.
- Badges, highlights, toggles, and circles follow `self-center` and `self-stretch`.
- A marker highlight covers its words with two strokes of a broad pen that run past them at both ends, and an underline no longer lifts its words out of line.

New in `skribble_core`: `InkScaling::Cover`, `InkShape::Marker`, `InkDrawing::painted`, `Theme::tint`, `Theme::accent_like`, `Tone::by_day`, and `Tone::by_night`. A `match` on `InkScaling` or `InkShape`, or a `ChartTheme` written out in full, needs the new cases. `skribble_rough` gains `Randomizer::next_int`.

- **Fill shapes with a steadier hand.** Solid fills drift by hand every 24 pixels and glide in between, so a corner gets a nudge of its own while a curve stays round. Circles and ellipses fill along the new `ellipsePolygon`, whose points stray no more than a tenth of a pixel inside the curve, so the colour reaches the outline all the way round. The pen closes a shape more neatly: `closureDrift` defaults to 0.45 instead of 0.9. The Dart, TypeScript, and Rust engines still draw the same ink from the same seed. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #340](https://github.com/openbudgetfun/skribble/pull/340)

## rust [0.2.2](https://github.com/openbudgetfun/skribble/releases/tag/rust/v0.2.2) (2026-12-16)

### Changed

- **No package-specific changes were recorded; `skribble_rough` was updated to 0.2.2 as part of group `rust`.**

## rust [0.2.1](https://github.com/openbudgetfun/skribble/releases/tag/rust/v0.2.1) (2026-12-12)

### Changed

- **No package-specific changes were recorded; `skribble_rough` was updated to 0.2.1 as part of group `rust`.**

## rust [0.2.0](https://github.com/openbudgetfun/skribble/releases/tag/rust/v0.2.0) (2026-12-10)

### Changed

#### No package-specific changes were recorded; `skribble_rough` was updated to 0.2.0 as part of group `rust`.

## rust [0.1.1](https://github.com/openbudgetfun/skribble/releases/tag/rust/v0.1.1) (2026-11-25)

### Features

#### Compact ink for drawings that ship to a browser

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #278](https://github.com/openbudgetfun/skribble/pull/278)

`skribble_rough` can write pen-shaped ink compactly: `CompactSvgInkOutline`, `InkStroke::compact_svg_path_data`, `DrawableInk::compact_svg_paths`, and `SketchOptions::tolerance`. The pen samples a stroke about every pen width, which keeps the taper smooth but writes far more points than a screen shows. Compact ink drops the samples within the tolerance of the line through their neighbours, draws through the rest with the same midpoint curves, and writes two decimals. The default output is unchanged, so ink still matches the Dart and TypeScript engines.

`skribble_core`'s `Scribble` draws compact ink within a quarter of a logical pixel. Its paths are about a sixth of the full size: a server-rendered page of sketches dropped from 1.2 MB to 370 KB.

## rust [0.1.0](https://github.com/openbudgetfun/skribble/releases/tag/rust/v0.1.0) (2026-11-07)

### Features

#### Draw skribble_leptoskit ink natively on leptoskit 0.3

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #277](https://github.com/openbudgetfun/skribble/pull/277)

`skribble_leptoskit` now builds on leptoskit 0.3 from crates.io and draws its ink with leptoskit's `Vector` element, which the web renderer shows as inline SVG and every native backend (macOS, iOS, Android, Windows, Linux) draws with its own path API. Native apps get the same rough borders, sketched fills, and ticks as the web, and `Sketch` draws on native too. Ink paints with the element's text colour, so `dark:` classes recolour it on every platform.

The `web` feature is gone: there is nothing to turn on. `skribble_rough` and `skribble_leptoskit` are now published to crates.io and release together under `rust/v<version>` tags.

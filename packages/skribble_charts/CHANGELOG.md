# Changelog

## skribble_charts [0.5.3](https://github.com/openbudgetfun/skribble/releases/tag/skribble_charts/v0.5.3) (2026-12-17)

### Changed

- **No package-specific changes were recorded; `skribble_charts` was updated to 0.5.3.**

## skribble_charts [0.5.2](https://github.com/openbudgetfun/skribble/releases/tag/skribble_charts/v0.5.2) (2026-12-16)

### Features

#### Speed up skribble_charts paint and incremental live-tick updates

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #324](https://github.com/openbudgetfun/skribble/pull/324)

- **O(1) persistent snapshots & incremental indicators**: Backed `WiredChartController` with an immutable chunked `ChartCandleSnapshot` so trailing live corrections share the finalized prefix in O(1) without copying history, and weakly cached finalized prefix state for `WiredSma`, `WiredEma`, `WiredRsi`, `WiredMacd`, and `WiredBollingerBands` (48.7× faster live updates on 20,000 candles).
- **Fast decimals & direct double mapping**: Cached `WiredChartDecimal.toDouble()` lazily with cached powers-of-ten tables and added `WiredChartPriceTransform.yForDouble(double)` to eliminate per-vertex decimal parsing on overlay indicators.
- **Batched rendering & label caching**: Replaced per-candle `HachureFiller` hatching with single-path closed-form `-45°` hatching, batched candlestick/bar/volume/histogram drawing with reused `Paint`s, and added bounded LRU caching for laid-out chart labels (5.5×–7.0× faster frame painting).

## skribble_charts [0.5.1](https://github.com/openbudgetfun/skribble/releases/tag/skribble_charts/v0.5.1) (2026-12-12)

### Changed

- **No package-specific changes were recorded; `skribble_charts` was updated to 0.5.1.**

## skribble_charts [0.5.0](https://github.com/openbudgetfun/skribble/releases/tag/skribble_charts/v0.5.0) (2026-12-10)

### Features

#### A design pass: clearer selection, readable controls, and glowing night panels

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #306](https://github.com/openbudgetfun/skribble/pull/306)

A council of five design reviewers (visual, accessibility, typography, system, and craft) scored skribble's storybook, example app, and landing page from screenshots over several rounds. These are the widget changes that came out of it.

- **Night tints.** `WiredPalette.nightTint(wash, night)` mixes a wash into night paper in OKLab and lifts its colourfulness, so dark panels glow in the wash's own hue instead of turning grey, olive, or brown. `WiredMaterialBanner` uses it on night paper, with the marker drawing the outline.
- **One selection mark.** `WiredCupertinoTabBar` puts the selected icon on a marker pill, like the other navigation controls. It gains `indicatorColor`, `activeColor` and `inactiveColor` now default to the theme, and its least `height` is 70 (was 50) so the pill keeps the ink padding around the icon. A selected `WiredInputChip` fills with the `markerColor` and writes in `onMarkerColor`, like choice and filter chips.
- **Switched-on colour.** `WiredRangeSlider` washes the chosen range in the `activeColor`, and `WiredCircularProgress` draws a broad arc in it (`strokeWidth` now defaults to 6).
- **Readable labels.** Chip labels are 14 pixels. `WiredFilledButton` sets its label at weight 600, and a disabled one keeps a pale trace of its wash. `WiredTextButton` draws a hand-drawn underline. Label badges sit on the child's corner instead of covering the icon, and `WiredBottomNavigationBar` labels share a baseline.
- **Icons.** `WiredIcon` and `WiredSvgIcon` take a `markerColor` for the `marker` fill style.
- **Time picker.** The clock face is a soft sky tint with hour ticks, and the minute hand is the accent colour.
- **Glass labels.** Each `WiredGlass` variant picks its label ink and halo for what shows through it, so tinted and clear panes keep their contrast.

`skribble_charts`: when hand-drawn, falling candles are solid and rising ones hatched, volume bars follow the same rule with rough sides, and indicator lines are 2.2 pixels wide with round caps.

`skribble_jaspr`: `WiredButton`, `WiredBox`, and `WiredCard` draw rounded rectangles like the Flutter widgets (`InkShape.roundedRectangle` with `InkCanvas.radius`), and `WiredBox` pads `0.8rem 1.25rem` so content keeps 8 pixels from the ink.

#### Glowing warm panels at night, a marker tab bar, and readable badges

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #308](https://github.com/openbudgetfun/skribble/pull/308)

Round 6 of the design council.

- **Warm night tints.** `WiredPalette.nightTint` turns sunshine and tangerine into a raspberry plum and a wine on night paper, instead of a grey-mauve or brown, so every dark panel glows.
- **One selection mark.** `WiredTabBar`'s selected tab sits on a marker pill with its label in `onMarkerColor`, in place of a heavier underline stroke.
- **Badges.** Badge labels on `WiredBadge` and the navigation icons are 11 pixels, with a little more room inside the pill.
- **Date picker.** `WiredCalendarDatePicker` sets its month name in full ink, tighter, and with narrower side padding, so "December 2026" fits on a phone.
- **Charts.** `WiredChartStyle.fromTheme` uses a berry for falling candles in place of a ticker red, and grape as the first indicator colour.

## skribble_charts [0.4.1](https://github.com/openbudgetfun/skribble/releases/tag/skribble_charts/v0.4.1) (2026-11-25)

### Changed

- **No package-specific changes were recorded; `skribble_charts` was updated to 0.4.1.**

## skribble_charts [0.4.0](https://github.com/openbudgetfun/skribble/releases/tag/skribble_charts/v0.4.0) (2026-11-07)

### Fixes

#### Chart labels fit at any text size, and dark themes get a readable palette

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

- **Labels no longer clip or collide.** The right gutter used a fixed 72 pixels, so prices such as `12345678.52` were cut to `12356…`. It now widens to the measured price and pane labels, up to 40% of the chart. Price labels are centred on their grid lines, time labels on their slots, and the time axis grows to fit its labels. When neighbouring labels would touch, the chart shows fewer price ticks and time labels. A lower pane too short for its title or for both scale labels leaves them out instead of drawing them over the next pane. "No market data" is centred on its measured width.
- **Labels follow the reader's text size**, up to double, instead of ignoring it.
- **Dark themes.** `WiredChartStyle.fromTheme(theme)` builds a palette from a skribble theme, with lighter rising, falling, and indicator inks on night paper. `WiredChartStyle` now has value equality, so a style rebuilt with the same settings keeps the laid-out chart.
- **The details strip stays readable.** The selected-candle text beneath the plot now sits on the chart's own paper. With a night chart in a light app, it was light ink on a light page.
- **Readable times and spoken values.** Details show `2026-09-10 12:30 UTC` instead of `2026-09-10T12:30:00.000Z`. The chart's semantic value spells out open, high, low, close, and volume, and with nothing selected it announces the latest close. The visual strip is no longer read a second time.
- The selection crosshair stops at the lowest pane instead of 24 pixels above the bottom edge, and pane scale labels round before choosing a unit (999,999 reads `1.0M`, not `1000.0k`).
- The committed golden image is replaced by pixel checks of wick geometry, pane contents, the annotation level, and the label gutters.

## skribble_charts [0.1.0](https://github.com/openbudgetfun/skribble/releases/tag/skribble_charts/v0.1.0) (2026-09-11)

### Features

- **Add hand-drawn financial charts.** `skribble_charts` draws precise hand-drawn financial charts over exact OHLC data with interactive viewports, indicators, annotation editing, and saved workspaces. Live chart examples ship in the documentation and Storybook. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #166](https://github.com/openbudgetfun/skribble/pull/166) · _Related issues:_ [#174](https://github.com/openbudgetfun/skribble/issues/174)

## skribble_charts [0.1.1](https://github.com/openbudgetfun/skribble/releases/tag/skribble_charts/v0.1.1) (2026-09-13)

### Changed

- **No package-specific changes were recorded; `skribble_charts` was updated to 0.1.1.**

## skribble_charts [0.2.0](https://github.com/openbudgetfun/skribble/releases/tag/skribble_charts/v0.2.0) (2026-09-14)

### Documentation

- **Lowercase the skribble brand word across documentation.** READMEs, docs site pages and titles, package descriptions, and source comments now write the brand word as lowercase skribble. Dart identifiers, bundled font families such as SkribbleGentle, asset names, and runtime strings keep their casing, so no API or behaviour changes. _Owner:_ Ifiok Jr. · _Introduced in:_ [5e3937c](https://github.com/openbudgetfun/skribble/commit/5e3937ccb6db77bc38e9ac95d273e018def98843) · _Last updated in:_ [77bb664](https://github.com/openbudgetfun/skribble/commit/77bb6649c58d5be1876aec0eb1cc3a2389c7dc89)

## skribble_charts [0.2.1](https://github.com/openbudgetfun/skribble/releases/tag/skribble_charts/v0.2.1) (2026-09-22)

### Changed

- **No package-specific changes were recorded; `skribble_charts` was updated to 0.2.1.**

## skribble_charts [0.3.0](https://github.com/openbudgetfun/skribble/releases/tag/skribble_charts/v0.3.0) (2026-10-08)

### Changed

#### No package-specific changes were recorded; `skribble_charts` was updated to 0.3.0.

## skribble_charts [0.3.1](https://github.com/openbudgetfun/skribble/releases/tag/skribble_charts/v0.3.1) (2026-10-08)

### Changed

- **No package-specific changes were recorded; `skribble_charts` was updated to 0.3.1.**

## 0.0.1

Initial development of precise hand-drawn financial charts for Flutter.

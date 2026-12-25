# Changelog

## skribble_charts [0.5.4](https://github.com/openbudgetfun/skribble/releases/tag/skribble_charts/v0.5.4) (2026-12-25)

### Changed

- **No package-specific changes were recorded; `skribble_charts` was updated to 0.5.4.**

## skribble_charts [0.5.3](https://github.com/openbudgetfun/skribble/releases/tag/skribble_charts/v0.5.3) (2026-12-25)

### Features

#### Draw charts you can read at a glance

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #359](https://github.com/openbudgetfun/skribble/pull/359)

A `WiredFinancialChart` with no `style` now draws in your skribble theme, by day and by night, and its axes count in round numbers. A dashed line and a slip on the price axis mark the last close.

- `WiredFinancialChart.style` is now nullable and used to default to a light paper palette. Pass `const WiredChartStyle()` to keep that palette. Code that reads `chart.style` needs a null check.
- `showLatestPrice` marks the last close, and is on by default. Pass `false` to leave it off.
- Prices stand at round values and times at whole minutes, hours, days, or Mondays. Dates read `10 Sep` instead of `10/09`.
- The price line and OHLC bars are bolder, and areas, Bollinger Bands, marked rectangles, and Fibonacci levels are coloured in under the grid.
- `WiredChartStyle.marker` is the highlighter behind a picked price and time, drawing labels, trend lines, and price levels. `fromTheme` takes the theme's `markerColor`.
- Notes, areas, trend lines, and Fibonacci percentages put their labels where they cover the fewest candles.
- A chart with no candles shows a small drawing over "No market data", without a grid of invented prices.
- Each overlay or pane now takes one colour of `indicatorColors` for all of its lines, and overlays are named in the top corner of the chart. A key of your own for them is no longer needed.
- A chart focused with the keyboard shows skribble's focus ring inside its edge.

Charts in Rust are ruled at round values too, where they used to be ruled at quarters of their height:

- `WiredCandlestickChart` writes its prices and marks the last close with `show_prices`, and `WiredLineChart` and `WiredBarChart` write their values with `show_values`. All three are off by default.
- In `skribble_core`, `price_ticks`, `value_ticks`, and `latest_price` return an `AxisTick` for each number to write. `CandlestickChart` has a new `show_latest_price` field, so add it, or `..CandlestickChart::new(candles)`, where you name every field.
- OHLC bars and lines are bolder, and the paper between Bollinger Bands is tinted.

- **Colour candles in like the rest of the notebook.** Roomy hand-drawn candles and volume bars are coloured in with mint and bubblegum marker and outlined in the theme's ink. `WiredChartStyle` takes the colours as `riseWash`, `fallWash`, and `outline`. Axis and pane labels grow from 9 and 10 pixels to 13, and time labels to 14. The scales under the price shorten large numbers with k, M, B, and T, the right gutter is only as wide as its labels need, the grid is ruled in lilac, and a narrow chart names both ends of its time axis instead of one time in the middle. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #340](https://github.com/openbudgetfun/skribble/pull/340)

### Fixes

- **Keep price labels clear of the chart's edge.** Price labels, and the scales of the panes below, keep 8 pixels between themselves and the end edge of the chart instead of 2, so a frame around the chart no longer crowds them. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #343](https://github.com/openbudgetfun/skribble/pull/343)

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

- **See what each package draws on its pub.dev page.** The pages for the widgets, charts, emoji, icons, and Noto lettering open with a picture of what is inside, drawn with the package itself. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #362](https://github.com/openbudgetfun/skribble/pull/362)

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

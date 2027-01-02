# Changelog

All notable changes to this project are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## leptoskit_skribble [0.6.1](https://github.com/openbudgetfun/skribble/releases/tag/leptoskit_skribble/v0.6.1) (2027-01-02)

### Fixes

- **Stop enabling serde_json/float_roundtrip in published WASM builds.** Removed `float_roundtrip` from the workspace-wide `serde_json` dependency in `Cargo.toml` and scoped it strictly to `skribble_rough`'s `[dev-dependencies]` where Dart parity fixtures need exact float roundtripping. Published `leptoskit_skribble` builds with the `geojson` feature enabled no longer pull `serde_json`'s extra float-parsing tables into WebAssembly bundles. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #378](https://github.com/openbudgetfun/skribble/pull/378) · _Related issues:_ [#226](https://github.com/openbudgetfun/skribble/issues/226)

## leptoskit_skribble [0.6.0](https://github.com/openbudgetfun/skribble/releases/tag/leptoskit_skribble/v0.6.0) (2026-12-30)

### Breaking changes

#### Colour hatched cards in as Flutter does

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #375](https://github.com/openbudgetfun/skribble/pull/375)

A hatched card in `skribble_jaspr`, `skribble_core`, and `leptoskit_skribble` now matches Flutter's `WiredCard`: its lines are 7 px apart on the 320 by 200 card canvas, down from 10, and drawn with the full 2 px pen under the 1 px outline. Jaspr drew them at 1.5 px and the Rust core at 0.75 px. The gap comes from a new `hachureGap.card` entry in `design/tokens.json` (`kSkribbleHachureGapCard` in Flutter and Jaspr), so all three draw with one value. Flutter's card looks the same as before.

Only cards change. Boxes, circles, badges, and other hatched controls keep their gaps and their three-quarter pen.

The web and Rust hatching still stretches with the card. The lines are 7 px apart on a 320 by 200 card, as in Flutter, but about 10 px apart on a 960 by 200 card and about 9 px apart on a 320 by 560 one, where Flutter keeps 7.

##### Upgrading from skribble_core 0.2 and leptoskit_skribble 0.5

`skribble_core`'s `InkFill` has a new public field, `weight`: how wide a sketched pattern's lines are, as a share of the theme's pen. `Ink::sketched(weight)` sets it, and `Ink::filled` keeps the three-quarter weight, so ink built with `Ink::filled` draws as before. `InkFill` is not `#[non_exhaustive]`, so two kinds of code stop compiling:

- A struct literal needs the new field. Write `InkFill { style, tone, weight: 0.75 }` to keep the old look, or let `ink.filled(style, tone)` build the fill and change its weight with `.sketched(...)`.
- A pattern that names every field needs `..` or `weight`. Write `let InkFill { style, tone, .. } = fill;`, and do the same in `match` arms.

```rust
// Before
let fill = InkFill { style, tone };
let InkFill { style, tone } = fill;

// After
let fill = InkFill { style, tone, weight: 0.75 };
let InkFill { style, tone, .. } = fill;
```

Before 1.0, Cargo treats a minor bump as breaking, so this is `skribble_core` 0.3. `leptoskit_skribble` bumps a minor version with it because it re-exports `skribble_core` (`leptoskit_skribble::skribble_core`) and many of its types, including `Theme`, `Tone`, `FillStyle`, and `InkDrawing`. A 0.5.x patch that moved to `skribble_core` 0.3 would break 0.5 apps: those that also depend on `skribble_core` 0.2 would pass it types that no longer match the re-exported ones, and those that name `InkFill` through the re-export would hit the errors above. Upgrade the two crates together.

#### Give checkboxes and radios a shaded edge, a small tick, and options for both

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #376](https://github.com/openbudgetfun/skribble/pull/376)

A checked checkbox now has a small tick, clear of its edge all round. By day its edge is a deeper shade of the fill's own colour instead of dark ink; by night it stays light ink. A selected radio's ring follows the same rule. Empty, disabled, and focused controls keep their colours, sizes, and tap areas. In Rust, an empty checkbox or radio in a theme with its own ink takes the softer outline by day that built-in themes already had.

Choose another look for one control or for a whole theme:

- **Edge**: `shaded` (the default), `solid` for one colour throughout, or `ink` for dark ink by day and light ink by night. With `solid`, a bright fill deepens by day until it reads on the paper.
- **Tick**: `small` (the default) or `full`, the size it was.
- **Fill**: any colour, such as a category's own. The edge and the tick follow it.

In Flutter, `WiredCheckbox` and `WiredCheckboxListTile` take `edge`, `tickSize`, and `activeColor`; `WiredRadio` and `WiredRadioListTile` take `edge` and `activeColor`. `WiredThemeData.choiceEdge` and `WiredThemeData.tickSize` set them for a whole theme. `inkOn(wash)` changes the edge to ink where a shaded or solid one would not reach 3:1 on that wash.

```dart
WiredCheckbox(
  value: done,
  onChanged: onDone,
  activeColor: theme.accentAt(3),
  edge: WiredChoiceEdge.solid,
)
```

In Rust, `ChoiceStyle` holds the three, and `components::checkbox_in` and `components::radio_in` draw with it. A leptoskit app provides one with `provide_context(ChoiceStyle::DEFAULT.edge(ChoiceEdge::Ink))`, and `WiredCheckbox` and `WiredRadio` take `edge` and `fill` of their own, with `tick_size` on the checkbox.

To keep the look from before, use the `ink` edge with the `full` tick: `WiredThemeData(choiceEdge: WiredChoiceEdge.ink, tickSize: WiredTickSize.full)`, or `ChoiceStyle::DEFAULT.edge(ChoiceEdge::Ink).tick_size(TickSize::Full)`. An empty control then has a full ink outline, too.

If you draw `InkShape::Check` yourself on a canvas with an inset deeper than the default 3, the tick now shrinks with that inset. It ignored the inset before.

In Flutter, a class that `implements WiredThemeData` needs the new `choiceEdge` and `tickSize` getters. A class that extends it needs no change.

##### Upgrading from leptoskit_skribble 0.5

The new props change how many arguments `WiredCheckbox` and `WiredRadio` take when you call them as functions, with every argument in order. Those calls stop compiling. Pass `None` for the new arguments, which come after `disabled`: `fill`, `edge`, and `tick_size` on a checkbox, `fill` and `edge` on a radio. Or use the builder, which needs no change.

```rust
// Before
WiredCheckbox(label, checked, on_toggle, false, seed, theme, None, None);
WiredRadio(label, selected, on_select, false, seed, theme, None, None);

// After
WiredCheckbox(label, checked, on_toggle, false, None, None, None, seed, theme, None, None);
WiredRadio(label, selected, on_select, false, None, None, seed, theme, None, None);

// Before and after
WiredCheckbox::builder().label(label).checked(checked).on_toggle(on_toggle).build();
```

### Fixes

- **Build against leptoskit 0.5.2.** `leptoskit_skribble` now needs leptoskit 0.5.2 or later. That release letters a server-rendered page's first frame in the fonts you declare under `[theme.fonts]`, so skribble Noto needs no `<head>` content of your own, and it lays out right-to-left languages from the root. Run `cargo update -p leptoskit` when you upgrade. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #372](https://github.com/openbudgetfun/skribble/pull/372)

#### Finish the details of moving a Rust map

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #366](https://github.com/openbudgetfun/skribble/pull/366)

- Turning the wheel in the middle of a drag keeps the new zoom, and the drag goes on if the app refuses it. It jumped back at the next movement. `CameraGesture::show` tells a drag about a camera that came from somewhere else.
- `Camera::fit` shows the whole world for bounds from -180 to 180. It zoomed in on the antimeridian instead.
- A place name keeps clear of a pin label that wraps, or breaks, onto a second line.
- A mouse drag that starts on the empty paper just above or under a pin's label, or that ends outside the map, no longer swallows the next press from the keyboard.
- `geojson::basemap` leaves out a place name longer than 80 characters, which no map has room for.
- `WiredMapPanControls` refuses a step that isn't a positive number, as the zoom controls do.

## leptoskit_skribble [0.5.2](https://github.com/openbudgetfun/skribble/releases/tag/leptoskit_skribble/v0.5.2) (2026-12-25)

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

#### Letter the first frame of a server-rendered page

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #342](https://github.com/openbudgetfun/skribble/pull/342)

`web_font::head_html` returns `<head>` content that draws a page's first frame in skribble Noto: the font's Latin core, embedded in the page, and a fallback font of the same size. Text is never missing or drawn in a system font first, and it doesn't move. `leptoskit_skribble` re-exports the module.

Set `font-family` to `web_font::FONT_STACK`, and pass a font URL to serve the characters outside the core.

A leptoskit app on a release after 0.5.1 doesn't need it. Declare the font under `[theme.fonts]`, and leptoskit's build puts its letters in every page. On 0.5.1 and earlier, add the content where your app sets the document's title:

```rust
if let Some(meta) = MetaContext::current() {
	meta.add_head_node(RawHtml::trusted(web_font::head_html(None, None)));
}
```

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

#### Fill the focus ring with a band of sky

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #354](https://github.com/openbudgetfun/skribble/pull/354)

The focus ring round a leptoskit control now matches Flutter's: inside its line runs a band of the theme's active colour, `RING_BAND` wide, and inside that a sliver of paper, so the ring stands out on a coloured card. It follows the control's shape: a circle round a radio, a pill round a switch.

A checkbox, radio, or switch that is off and not chosen now fades to the 46% outline. A chosen one keeps its muted ink.

`focus_ring` and `ring_drawing` return three paths where they returned one: the paper, the band, and the line, which is last.

- **Match Flutter's paper controls and evening tints in Rust.** Idle controls fill with paper: secondary buttons, fields, unchecked checkboxes and radios, and switches that are off now stand off a tinted page. Progress bars have rounded ends (`PROGRESS_RADIUS`). Night tints mix 24% of a wash, with sunshine turning to a deep indigo and tangerine to a berry red, day tints 38%, and a coloured card keeps a light rim at night. `leptoskit_skribble` draws with the new recipes. A disabled button gives up its wash or its paper, and a focused text field keeps its own outline and wears the same ring as a button (`focus::INPUT_RING_RADIUS`). _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #340](https://github.com/openbudgetfun/skribble/pull/340)

#### Draw maps in the theme's own colours

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #358](https://github.com/openbudgetfun/skribble/pull/358)

A `WiredMap` with no `style` now draws a town in your theme's colours: mint parks, sky-blue water, painted houses, and streets between two pen lines. In a dark theme the same town lies under a deep indigo night. It works with every colourway and reads OpenFreeMap's vector tiles, which need no API key. On the web the names are lettered in skribble Noto. Call `WiredMapStyle.themed(theme, tiles: …, glyphs: …)` to use your own tiles and fonts.

- `WiredMap.style` is now nullable and used to default to `WiredMapStyle.paper`. Pass `WiredMapStyle.paper` or `WiredMapStyle.night` to keep the quiet grey map.
- Pins wear the theme's bright washes instead of pastels, with a white paper edge.
- Routes use the theme's accent colour, held in by a line of ink and a rim of paper, so they stand off the streets, in Flutter and in Rust. `MapFeature::route` used to default to ink. Areas are hatched in the marker colour over a thin wash of it.
- Zoom buttons and the attribution badge answer like other skribble buttons, with a wash under the mouse and a focus band for the keyboard. In Rust, zoom buttons draw the same focus ring as other controls.
- The heading fan of `WiredMapLocation` is easier to see, and its dot has an ink outline.
- In Rust, each pin now carries a drawing of what it marks. `PinCategory::fill()` is replaced by `PinCategory::wash(theme)`, so pins follow the colourway.

#### Put streets under a Rust map, and move it by hand

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #365](https://github.com/openbudgetfun/skribble/pull/365)

`WiredMap` in `leptoskit_skribble` draws water, parks, streets, and place names under your pins when you pass a `basemap`. The names keep clear of the pins and of each other. The map data is yours to bring: nothing here makes a network request.

- `on_camera` receives the camera that a drag, a pinch, or the wheel with Ctrl or Command proposes. `WiredMapPanControls` moves the map with four buttons, for the keyboard, assistive technology, and hosts that send no pointers.
- `marks` lays elements of your own over the pins, and a drag that starts on one still moves the map.
- The new `geojson` feature reads GeoJSON, such as PostGIS writes: `geojson::basemap` for the land, and `geojson::features` for shapes of your own.
- `attribution` credits the map data in the corner.
- `WiredMapZoomControls` takes `labels`, so its buttons can be named in any language.
- An area can have holes with `MapFeature::with_hole`. `MapFeature::Area` has a new `holes` field, so add `..` to a pattern that names its fields, and use `MapFeature::area` to build one.
- In `skribble_core`, `Basemap`, `basemap_drawing`, `basemap_labels`, `BasemapSheet`, `features_over_land_drawing`, `CameraGesture`, `PanDirection`, `pan_button_drawing`, `Camera::bounds`, `Camera::dragged`, and `Camera::zoomed_at` do the same for any renderer.
- An area or route that reaches far past the map is only inked near it, so a country at street level draws as fast as a park.
- `MIN_ZOOM` is now -2, so places on opposite sides of the world fit on a phone. `Camera::default()` still shows the world at zoom 0.

### Fixes

- **Hold every platform to one component parity fixture.** Record Flutter's real component recipes in `design/component-parity.json` and check Jaspr and Rust against it. Each parity test lists known differences with their current values, so a visual change fails until every platform matches or the difference is documented. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #338](https://github.com/openbudgetfun/skribble/pull/338)
- **Match Flutter Notebook shapes, fills, and outline tones in skribble_core.** Move OKLab `mix`, `night_tint`, and Notebook's softened outline tones (`surface_border`, `control_border`, `outlined_button_border`, `disabled_border`), `tint_at`, and `error` into `skribble_core` so every Rust renderer shares them directly. Add `InkShape::RoundedRectangle` so cards, boxes, buttons, inputs, and checkboxes draw with Notebook's rounded corners, fill checked checkboxes and selected radios solidly with the active colour (with `on_active` ticks and dots), and fill progress bars solidly instead of with hachure. Update `leptoskit_skribble` to consume the new core recipes directly and remove its private border maths. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #333](https://github.com/openbudgetfun/skribble/pull/333)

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

- **Draw charts with a lot of hatching in native leptoskit apps.** A native leptoskit app stops when one element has more than 64 KiB of properties, and the hatching of a chart with thirty bars is a single path several times that size. `layer` and the charts now share such a drawing out over several elements, one on top of the other, and cut a long hatching path between its lines. A browser shows the same picture as before. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #344](https://github.com/openbudgetfun/skribble/pull/344)
- **Match Notebook outline tones, disabled styling, and lettering.** Surface tones and disabled button outlines now mix 46% ink into paper so they keep 3:1 contrast in light and dark themes. Boxes, enabled primary buttons, and selected marks draw with full ink; idle toggles soften to 70% ink. Disabled buttons use muted labels instead of fading the whole control with opacity. Disabled toggles use muted ink for their outlines and marks with no active wash, following Flutter's checkbox disabled policy. The examples bundle skribble Noto. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #330](https://github.com/openbudgetfun/skribble/pull/330)
- **Match Flutter underlines, disabled buttons and focus corners.** Fix the remaining cross-platform parity differences: underline highlights draw at twice the theme pen in `skribble_core` and `skribble_jaspr` (4 px at the default 2 px pen) as Flutter's slightly rising, bowed cubic while strikethrough, circle, box and marker highlights keep the base pen. The Rust underline uses a short anchored strip so stretching keeps its hand; Jaspr draws the same cubic in its inline overlay. Jaspr disabled buttons now swap to Flutter's disabled colours instead of fading with opacity, covering both `:disabled` and `aria-disabled="true"` and using `GrayText` under forced colours. Jaspr's button focus ring stands 4 px outside the button. The landing page uses the current Flutter pen presets and night tints, and the JavaScript and Rust guide examples use the sunshine swatch. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #339](https://github.com/openbudgetfun/skribble/pull/339)
- **Bring leptoskit_skribble back to skribble.** Develop and publish the leptoskit integration from the skribble repository. It draws with skribble’s Notebook defaults: white paper, a 2 px pen, and lighter pens for surfaces and idle controls. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #329](https://github.com/openbudgetfun/skribble/pull/329)
- **Fill badges with a content accent.** A badge fills with `theme.accent_at(0)`, bubblegum in sunny, instead of `theme.accent()`, as in Flutter. The accent now marks only the primary action. Pass a `fill` to choose another colour. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #343](https://github.com/openbudgetfun/skribble/pull/343)

#### Match Flutter Notebook glass, focus, chart and map styling in Rust

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #336](https://github.com/openbudgetfun/skribble/pull/336)

`leptoskit_skribble` now matches Flutter's Notebook focus: full ink at the 2 px base pen, with inputs, buttons, toggles, and map pins drawing a separate hand-drawn ring 4 px outside so focus stays visible on idle, checked, selected, and primary controls in light and dark. Glass raises dark frost to 55% and lights it from the moon, removes hachure strokes over tinted panes, draws rims at Flutter's 62% alpha, and rules prominent panes in full ink. Progress bars are 20 px tall instead of 24 px, and underline highlights default to the accent colour.

`skribble_core` adds `ChartTheme::from_theme(Theme)` matching `WiredChartStyle.fromTheme`; the default chart palette uses Notebook paper and ink, map defaults use Notebook paper and ink, and hatched cards outline in their wash's surface tone like solid cards.

## [0.5.1](https://github.com/leptoskit/leptoskit/releases/tag/v0.5.1) (2026-12-14)

### Fixes

- **Soften hand-drawn borders.** Cards and panels pick up their wash. Idle controls keep a stronger outline, and disabled controls keep their labels readable. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #1463](https://github.com/leptoskit/leptoskit/pull/1463)

#### Cut Wasm bundle size and runtime overhead across crates

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #1466](https://github.com/leptoskit/leptoskit/pull/1466)

Reduces Wasm binary size and runtime overhead across the LeptosKit stack:

- Removes `url` (`idna` / ICU tables) from `leptoskit_router` and `leptoskit_plugin_http` on `wasm32`, and removes `parking_lot` from `leptoskit_reactive` and `leptoskit_web` on `wasm32`.
- Gates `#[track_caller]`, `flight_recorder`, and arena tombstones in `leptoskit_reactive` behind the opt-in `diagnostics` feature, switches `SourceSite::file` to `Cow<'static, str>`, and avoids `Vec` allocations on `Store` field hits.
- Fixes `leptoskit_web` hydration SSR style duplication, latches `lift_splash_after_render`, gates `MemoryDom` out of `wasm32`, fixes `props_changed` / `bindings.text` / allocation-free hydration child walking, and outlines `Pattern::href` and high-fanout `Element` builders.
- Adds a release guest `Tailwind::from_guest_raw` fast path, drops workspace-wide `serde_json/float_roundtrip`, caches `leptoskit_skribble` rough drawings, inlines simple `leptoskit_l10n` plural rules, gates `leptoskit_agent_ui` prompt docs behind `reference`, and tightens `leptoskit_cli` release/guest profiles and `.ttf`/`.otf` precompression.

## [0.5.0](https://github.com/leptoskit/leptoskit/releases/tag/v0.5.0) (2026-12-12)

### Features

#### Float controls on glass

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #1345](https://github.com/leptoskit/leptoskit/pull/1345) · _Closed issues:_ [#1305](https://github.com/leptoskit/leptoskit/issues/1305)

`Element::backdrop(Backdrop::glass())` shows a material behind an element's content: what is behind it, blurred and brightened, for toolbars, sidebars, and floating buttons. On the web it is a CSS `backdrop-filter`; on macOS 26 and iOS 26 it is the system's Liquid Glass (`NSGlassEffectView`, `UIGlassEffect`), in the backdrop's style and tint and rounded like the element; earlier macOS and iOS get the system's blur material. Other platforms draw only the element's background for now. `Backdrop::clear()` blurs less, and `.blur`, `.saturation`, and `.tint` tune either.

`leptoskit_skribble` adds `WiredGlass`, skribble's hand-drawn glass: a frosted pane on a backdrop with a rough ink rim and two brush-stroke glints, in `GlassVariant::Regular`, `Clear`, `Tinted`, or `Prominent` for the one loud action. Leave `corner_radius` unset for a capsule bar or button, or set it for a panel such as a sidebar.

On macOS, a `rounded-full` view (a capsule button or chip) no longer vanishes: AppKit now keeps the corner radius to half the view's shorter side, as UIKit already did, because a masked layer with a larger radius draws nothing.

#### Upgrade `skribble_core` and `skribble_rough` to `0.2.0`

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #1456](https://github.com/leptoskit/leptoskit/pull/1456)

- Update workspace dependencies `skribble_core` and `skribble_rough` from `0.1.1` to `0.2.0`.
- Adopt the brighter Skribble `0.2.0` colourways and active fill colour (`Palette.active`, `Theme::active`, `Theme::on_active`, `Colorway::active`, with `WiredSwitch` and `WiredProgress` fills using the active colour while highlights keep `marker`).
- Exercise components, charts, maps, native vector paths, web rendering, examples, and the `leptoskit_docs_site` build against `0.2.0`.

#### Draw focus by hand on Skribble controls

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #1187](https://github.com/leptoskit/leptoskit/pull/1187)

A focused Skribble control now shows focus by redrawing its own hand-drawn outline in the focus colour with a heavier stroke, and no platform focus ring appears on it. Before, a focused `WiredInput` on macOS showed AppKit's crisp blue rounded ring around the real text field, inset inside the pen-drawn frame and over a bezelled fill of its own, so the field read as a box inside a box; browsers drew their outline the same way.

- `WiredInput` redraws its frame while the field holds focus. `WiredButton`, `WiredCheckbox`, `WiredRadio`, `WiredSwitch`, the map's zoom buttons and pressable pins redraw their outline after keyboard navigation and not after a click, as the web's `:focus-visible` does. Each takes a `focus` tone; the default, `focus::FOCUS`, is a blue ballpoint that keeps 3:1 against the paper in light and dark, drawn at twice the theme's line (at least 3 points). On a filled control the outline is drawn over a band of paper, so it stands apart from a fill close to the pen. The outline covers the control like its border does, so focus moves nothing.
- `leptoskit_skribble::focus` holds the rule and `FocusOutline`, which a control you draw yourself uses to follow it: put `indicator()` after the border and pass the focusable element through `control()`.
- `Element::draws_own_focus` says the app draws a control's focus indicator, so the platform draws none: the web sets `outline: none`, macOS turns off the field's or button's focus ring, iOS sets a focus effect that draws nothing, and Android turns off the default focus highlight. `Element::focus_indicator` marks the drawn indicator; the web shows it only while focus is inside its frame (`FocusIndicator::WhileFocused`) or the control has keyboard focus (`FocusIndicator::WhileFocusVisible`).
- The generated macOS app draws no bezel or fill of its own inside a text field the app paints (a background, border, or corners), as the AppKit backend and text areas already did, and reports focus when a field gains it rather than at the first keystroke.
- The AppKit backend turns a painted field's focus ring off only when the app draws its own, so a painted field without a drawn indicator keeps the system ring.

### Fixes

#### Port reactive runtime and wire causal observability

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #1173](https://github.com/leptoskit/leptoskit/pull/1173)

Core UI, routing, hooks, plugin, and app crates now run on `leptoskit_reactive` instead of `reactive_graph`, `reactive_stores`, and `any_spawner`, removing `wasm-bindgen` imports completely from native Wasm guests (verified on `hooks_guest_probe`, `agent_ui_guest_probe`, `soundboard_example`, and `leptoskit` with `guest,devtools`).

Causal reactive graph snapshots and zero-PII flight-recorder breadcrumbs are now wired end to end:

- `leptoskit_log` panic reports include recent reactive flight-recorder breadcrumbs with exact `file:line:col` call sites and zero signal values.
- `leptoskit_apm` snapshots carry zero-PII `ReactiveEvidence` breadcrumbs.
- `leptoskit_devtools_protocol`, `leptoskit_plugin_devtools`, and `leptoskit_devtools` expose live reactive graph nodes, edges, causal execution triggers, dependency cycles, disposal records, use-after-dispose violations, and flight-recorder trails.
- `leptoskit mcp` adds `inspect_reactive_graph`, `why_rendered`, and `flight_recorder` tools and surfaces reactive cycles and use-after-dispose faults in `runtime_errors`.
- `leptoskit_reactive` adds `ArcField<T>`, `From<T>` / `From<&str>` conversions on `Signal<T>`, callable write syntax on `WriteSignal` / `ArcWriteSignal`, and a transitional `leptos-bridge` feature (enabled only for web/query builds, never for native guests).

- **Build Skribble controls outside a reactive owner.** A focusable Skribble control (`WiredButton`, `WiredCheckbox`, `WiredRadio`, `WiredSwitch`, `WiredInput`, a pressable map pin, or a `FocusOutline` of your own) built outside any reactive owner no longer panics with "the `sandboxed-arenas` feature is active, but no Arena is active". Such a build happens when a test renders a control once, and the panic came whenever leptos' `sandboxed-arenas` feature was on, which a server build that links `leptos_axum` turns on. `FocusOutline` now keeps its focus state in a reference-counted signal, which needs no arena; under a screen it still remembers that state across rebuilds as before. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #1197](https://github.com/leptoskit/leptoskit/pull/1197)

## [0.4.0](https://github.com/leptoskit/leptoskit/releases/tag/v0.4.0) (2026-12-02)

### Features

#### Publish leptoskit_skribble with leptoskit

_Owner:_ Ifiok Jr. · _Introduced in:_ [0be1926](https://github.com/leptoskit/leptoskit/commit/0be1926c08f92341d557ce03a90226d286178c93) · _Last updated in:_ [0345a2b](https://github.com/leptoskit/leptoskit/commit/0345a2ba9c6a078d0c676584c2142cbab8ce1d89)

`leptoskit_skribble` now depends on `skribble_core` and `skribble_rough` 0.1.1 from crates.io instead of a git revision of the skribble repository, so it publishes to crates.io with the rest of leptoskit and apps add it with `cargo add leptoskit_skribble`.

leptoskit's prelude has a `Theme` of its own, so a file that glob-imports both preludes names skribble's with `use leptoskit_skribble::Theme;`.

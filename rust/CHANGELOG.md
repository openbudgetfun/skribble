# Changelog

All notable changes to this project will be documented in this file.

This changelog is managed by [monochange](https://github.com/monochange/monochange).

## rust [0.3.0](https://github.com/openbudgetfun/skribble/releases/tag/rust/v0.3.0) (2026-12-30)

Grouped release for `rust`.

### Breaking changes

#### Colour hatched cards in as Flutter does

_Packages:_ 🔴 _skribble_core_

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

### Features

#### Give checkboxes and radios a shaded edge, a small tick, and options for both

_Packages:_ 🟠 _skribble_core_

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

#### Finish the details of moving a Rust map

_Packages:_ 🟢 _skribble_core_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #366](https://github.com/openbudgetfun/skribble/pull/366)

- Turning the wheel in the middle of a drag keeps the new zoom, and the drag goes on if the app refuses it. It jumped back at the next movement. `CameraGesture::show` tells a drag about a camera that came from somewhere else.
- `Camera::fit` shows the whole world for bounds from -180 to 180. It zoomed in on the antimeridian instead.
- A place name keeps clear of a pin label that wraps, or breaks, onto a second line.
- A mouse drag that starts on the empty paper just above or under a pin's label, or that ends outside the map, no longer swallows the next press from the keyboard.
- `geojson::basemap` leaves out a place name longer than 80 characters, which no map has room for.
- `WiredMapPanControls` refuses a step that isn't a positive number, as the zoom controls do.

## rust [0.2.3](https://github.com/openbudgetfun/skribble/releases/tag/rust/v0.2.3) (2026-12-25)

Grouped release for `rust`.

### Features

#### Bring the spring meadow to Rust, and keep corners round

_Packages:_ 🟠 _rust:skribble_rough_, 🟠 _skribble_core_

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

- **Fill shapes with a steadier hand.** Solid fills drift by hand every 24 pixels and glide in between, so a corner gets a nudge of its own while a curve stays round. Circles and ellipses fill along the new `ellipsePolygon`, whose points stray no more than a tenth of a pixel inside the curve, so the colour reaches the outline all the way round. The pen closes a shape more neatly: `closureDrift` defaults to 0.45 instead of 0.9. The Dart, TypeScript, and Rust engines still draw the same ink from the same seed. _Packages:_ 🟠 _rust:skribble_rough_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #340](https://github.com/openbudgetfun/skribble/pull/340)

#### Draw charts you can read at a glance

_Packages:_ 🟠 _skribble_core_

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

- **Match Flutter Notebook shapes, fills, and outline tones in skribble_core.** Move OKLab `mix`, `night_tint`, and Notebook's softened outline tones (`surface_border`, `control_border`, `outlined_button_border`, `disabled_border`), `tint_at`, and `error` into `skribble_core` so every Rust renderer shares them directly. Add `InkShape::RoundedRectangle` so cards, boxes, buttons, inputs, and checkboxes draw with Notebook's rounded corners, fill checked checkboxes and selected radios solidly with the active colour (with `on_active` ticks and dots), and fill progress bars solidly instead of with hachure. Update `leptoskit_skribble` to consume the new core recipes directly and remove its private border maths. _Packages:_ 🟠 _skribble_core_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #333](https://github.com/openbudgetfun/skribble/pull/333)

#### Letter the first frame of a server-rendered page

_Packages:_ 🟠 _skribble_core_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #342](https://github.com/openbudgetfun/skribble/pull/342)

`web_font::head_html` returns `<head>` content that draws a page's first frame in skribble Noto: the font's Latin core, embedded in the page, and a fallback font of the same size. Text is never missing or drawn in a system font first, and it doesn't move. `leptoskit_skribble` re-exports the module.

Set `font-family` to `web_font::FONT_STACK`, and pass a font URL to serve the characters outside the core.

A leptoskit app on a release after 0.5.1 doesn't need it. Declare the font under `[theme.fonts]`, and leptoskit's build puts its letters in every page. On 0.5.1 and earlier, add the content where your app sets the document's title:

```rust
if let Some(meta) = MetaContext::current() {
	meta.add_head_node(RawHtml::trusted(web_font::head_html(None, None)));
}
```

#### Make every colourway as lively as sunny

_Packages:_ 🟠 _skribble_core_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #353](https://github.com/openbudgetfun/skribble/pull/353)

Berry, ocean, citrus, and quiet now get the care the sunny colourway had.

- **Quiet is a real pastel colourway, by night too.** Its lilac, peach, sage, and butter are fresher, and its primary action is peach instead of the same lilac as its marker. On night paper it keeps those colours, where the marker, the accent, the active colour, and every card used to turn the same dusk violet.
- **Ocean has a sunshine wash** in place of lime, so its meadows have a yellow sun, and its skies are blue instead of aqua.
- **Aqua, lime, and magenta are a little softer**, so they no longer glare beside the other washes.
- `WiredMeadow` and `WiredMeadowFriend` paint by hue: the sun is yellow, the grass is green, and a squirrel is orange in every colourway that has those colours. So is the sun beside `WiredTimePicker`, whose clock face is paler, to stand out on a panel.
- `WiredLogo` draws a dark smile on a bright face at night.
- `WiredPalette.nightTint` and Rust's `night_tint` turn a peach into a rosy berry instead of brown.

The new `WiredThemeData.accentLike` gives your own drawings the same help:

```dart
final sun = theme.accentLike(WiredPalette.sunshine);
```

If you compare colours in tests, `WiredColorway.quiet` no longer uses `WiredPalette.dusk`, and Rust's `COLORWAY_QUIET_WASHES_DARK` has four washes instead of one. `dusk` is still in the palette.

#### Make Notebook the default and guide readers between steps

_Packages:_ 🟠 _skribble_core_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #327](https://github.com/openbudgetfun/skribble/pull/327)

Use white paper, fine card and divider lines, medium control outlines and full ink on primary actions and selection. Flutter includes plain skribble Noto automatically. To retain Sketch, keep its package and set `font: WiredFont.notoSketch`. Jaspr sites can self-host `SkribbleNoto-Regular.ttf`.

Use `WiredGuide.butterfly` to follow a changing destination in Flutter or Jaspr. On the web, `skribbleGuideScript` moves a single butterfly between elements and `WiredGuide.trail` connects steps on scroll. The guides respect reduced motion.

#### Match Flutter Notebook glass, focus, chart and map styling in Rust

_Packages:_ 🟠 _skribble_core_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #336](https://github.com/openbudgetfun/skribble/pull/336)

`leptoskit_skribble` now matches Flutter's Notebook focus: full ink at the 2 px base pen, with inputs, buttons, toggles, and map pins drawing a separate hand-drawn ring 4 px outside so focus stays visible on idle, checked, selected, and primary controls in light and dark. Glass raises dark frost to 55% and lights it from the moon, removes hachure strokes over tinted panes, draws rims at Flutter's 62% alpha, and rules prominent panes in full ink. Progress bars are 20 px tall instead of 24 px, and underline highlights default to the accent colour.

`skribble_core` adds `ChartTheme::from_theme(Theme)` matching `WiredChartStyle.fromTheme`; the default chart palette uses Notebook paper and ink, map defaults use Notebook paper and ink, and hatched cards outline in their wash's surface tone like solid cards.

- **Match Flutter's paper controls and evening tints in Rust.** Idle controls fill with paper: secondary buttons, fields, unchecked checkboxes and radios, and switches that are off now stand off a tinted page. Progress bars have rounded ends (`PROGRESS_RADIUS`). Night tints mix 24% of a wash, with sunshine turning to a deep indigo and tangerine to a berry red, day tints 38%, and a coloured card keeps a light rim at night. `leptoskit_skribble` draws with the new recipes. A disabled button gives up its wash or its paper, and a focused text field keeps its own outline and wears the same ring as a button (`focus::INPUT_RING_RADIUS`). _Packages:_ 🟠 _skribble_core_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #340](https://github.com/openbudgetfun/skribble/pull/340)

#### Draw maps in the theme's own colours

_Packages:_ 🟠 _skribble_core_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #358](https://github.com/openbudgetfun/skribble/pull/358)

A `WiredMap` with no `style` now draws a town in your theme's colours: mint parks, sky-blue water, painted houses, and streets between two pen lines. In a dark theme the same town lies under a deep indigo night. It works with every colourway and reads OpenFreeMap's vector tiles, which need no API key. On the web the names are lettered in skribble Noto. Call `WiredMapStyle.themed(theme, tiles: …, glyphs: …)` to use your own tiles and fonts.

- `WiredMap.style` is now nullable and used to default to `WiredMapStyle.paper`. Pass `WiredMapStyle.paper` or `WiredMapStyle.night` to keep the quiet grey map.
- Pins wear the theme's bright washes instead of pastels, with a white paper edge.
- Routes use the theme's accent colour, held in by a line of ink and a rim of paper, so they stand off the streets, in Flutter and in Rust. `MapFeature::route` used to default to ink. Areas are hatched in the marker colour over a thin wash of it.
- Zoom buttons and the attribution badge answer like other skribble buttons, with a wash under the mouse and a focus band for the keyboard. In Rust, zoom buttons draw the same focus ring as other controls.
- The heading fan of `WiredMapLocation` is easier to see, and its dot has an ink outline.
- In Rust, each pin now carries a drawing of what it marks. `PinCategory::fill()` is replaced by `PinCategory::wash(theme)`, so pins follow the colourway.

#### Put streets under a Rust map, and move it by hand

_Packages:_ 🟠 _skribble_core_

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

- **Hold every platform to one component parity fixture.** Record Flutter's real component recipes in `design/component-parity.json` and check Jaspr and Rust against it. Each parity test lists known differences with their current values, so a visual change fails until every platform matches or the difference is documented. _Packages:_ 🟢 _skribble_core_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #338](https://github.com/openbudgetfun/skribble/pull/338)

#### Make the first app you build look finished

_Packages:_ 🟢 _skribble_core_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #361](https://github.com/openbudgetfun/skribble/pull/361)

The smallest skribble app now reads by day and at night without any setup, and every example you copy from pub.dev or the docs is a small working app: a garden planner, a price chart, a mood diary, an icon search, and a walk on a map.

- `SkribbleApp` lays the theme's paper under every route, so a page without a scaffold is no longer black.
- `WiredScaffold`, `WiredPageScaffold`, `WiredTabScaffold`, and buttons use the theme's lettering in an app without `WiredMaterialTheme`. Their text used to come out in Material's black Roboto, which can't be read on night paper. Inside a Material `Theme` of your own they still follow that theme.
- `WiredPageScaffold` and `WiredTabScaffold` are solid paper, where they used to be 30% of the fill colour over whatever was behind them.
- Dots in line icons are drawn. About 190 Lucide icons, such as `info`, `circleAlert`, `dice5`, and `calendarDays`, had lost theirs, and the dots of the "more" icon are now round.
- Candles and volume bars too narrow for an ink outline keep their mint and pink instead of going pale, in Flutter and in Rust.
- A mark in the same colour as the card it sits on deepens, so a ticked box shows on a sky-blue card. `WiredThemeData.inkOn` does this for `activeColor`, `markerColor`, and `accentColor`.

**Check your colours if you use `berry`, `ocean`, `citrus`, or `quiet`.** Their accent now comes last in `accents` instead of second, on every platform, so cards coloured with `accentAt(i)` don't match the primary button beside them. The other washes move up, and `citrus` swaps two of them to keep lime and sunshine apart. `sunny` is unchanged. Pass your own `accents` to `copyWith` to keep the old order.

#### Generate platform design constants from one token file

_Packages:_ 🟢 _skribble_core_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #337](https://github.com/openbudgetfun/skribble/pull/337)

Add `design/tokens.json` as the single authored source for the shared swatches, colourways, pen widths, outline weights, tint parameters, roughness presets, default font family, corner radii, padding, and motion durations. `tool/sync_design_tokens.dart` validates the file and writes the constants used by `skribble`, `skribble_jaspr`, and `skribble_core`; `fix:tokens` and `lint:tokens` run the generator and its stale-output check through `fix:all` and `lint:all`.

All rendered output stays unchanged in this PR. Values unique to one platform or deliberately different between platforms remain hand-written beside that platform's code.

- **Match Flutter underlines, disabled buttons and focus corners.** Fix the remaining cross-platform parity differences: underline highlights draw at twice the theme pen in `skribble_core` and `skribble_jaspr` (4 px at the default 2 px pen) as Flutter's slightly rising, bowed cubic while strikethrough, circle, box and marker highlights keep the base pen. The Rust underline uses a short anchored strip so stretching keeps its hand; Jaspr draws the same cubic in its inline overlay. Jaspr disabled buttons now swap to Flutter's disabled colours instead of fading with opacity, covering both `:disabled` and `aria-disabled="true"` and using `GrayText` under forced colours. Jaspr's button focus ring stands 4 px outside the button. The landing page uses the current Flutter pen presets and night tints, and the JavaScript and Rust guide examples use the sunshine swatch. _Packages:_ 🟢 _skribble_core_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #339](https://github.com/openbudgetfun/skribble/pull/339)
- **Fill badges with a content accent.** A badge fills with `theme.accent_at(0)`, bubblegum in sunny, instead of `theme.accent()`, as in Flutter. The accent now marks only the primary action. Pass a `fill` to choose another colour. _Packages:_ 🟢 _skribble_core_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #343](https://github.com/openbudgetfun/skribble/pull/343)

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

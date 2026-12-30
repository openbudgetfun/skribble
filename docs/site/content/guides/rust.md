---
title: skribble for Rust
description: skribble's colourways, component ink, scribbles, charts, and maps as framework-free Rust, ready for any renderer.
---

# skribble for Rust

[`skribble_core`](https://github.com/openbudgetfun/skribble/tree/main/rust/core) is skribble's design system for Rust. It holds the primitives every Rust renderer of skribble shares, with no UI framework: the colourways and theme, the ink behind each component, freehand scribbles, financial charts, and vector maps. Everything it draws is plain data, SVG path data with a light and a dark colour for each path, so any framework can paint it and a server can write it straight to SVG.

The ink comes from [`skribble_rough`](https://github.com/openbudgetfun/skribble/tree/main/rust/rough), a Rust port of the pure-Dart [rough engine](../core/rough-engine). It draws byte-identical SVG to the Dart engine, so a seed wobbles the same in a Rust app as in a Flutter app, a [Jaspr site](jaspr), or a [JavaScript project](javascript).

## Using it in a leptoskit app

[leptoskit](https://github.com/leptoskit/leptoskit) apps get skribble's components, charts, and maps from skribble's [`leptoskit_skribble`](https://github.com/openbudgetfun/skribble/tree/main/rust/leptoskit) crate. It is built on `skribble_core` and draws its ink with leptoskit's `Vector` element, so it looks the same on the web, macOS, iOS, Android, Windows, and Linux. The integration lives in this repository and follows leptoskit releases. See that crate's documentation for the components.

## 1. Install

```toml
[dependencies]
skribble_core = "0.3.0"
```

The crate depends on nothing but `skribble_rough` and builds for every target, including `wasm32-unknown-unknown`.

## 2. Draw a component's ink

Each skribble component has a recipe in `skribble_core::components` that says what it draws. A recipe returns an `Ink`: a shape, the nominal canvas it is drawn on, its outline, and its fill. Its `drawing()` stretches to the component it sits behind, with strokes kept at their width, and its `frame()` comes in pieces whose corners never stretch.

```rust
use skribble_core::Theme;
use skribble_core::colorway::Appearance;
use skribble_core::components::{self, ButtonVariant};

let theme = Theme::SKRIBBLE;
let save = components::button(ButtonVariant::Primary, 3, theme);

// The label colour that reads on the button's fill.
let label = save.content_tone();

// The rough border and fill.
let drawing = save.drawing();
let svg = drawing.to_svg(Appearance::Light);
```

| Recipe         | Draws                                                                                                       |
| -------------- | ----------------------------------------------------------------------------------------------------------- |
| `button`       | A rough rounded rectangle, filled with the accent for the primary action and with paper for the rest        |
| `boxed`        | A rough rounded rectangle, optionally filled; the fill defaults to the marker                               |
| `card`         | A roomier rounded rectangle for grouped content, with a softened surface border                             |
| `circle`       | A rough ellipse, for stickers and step numbers                                                              |
| `badge`        | A small capsule filled with the first content accent                                                        |
| `input`        | A rounded sheet of paper behind a text field, framed in the idle control border tone                        |
| `divider`      | A rough horizontal rule in the softened surface border tone                                                 |
| `checkbox`     | A rough rounded square that fills with the active colour and gets a small tick when checked; paper when not |
| `radio`        | A rough circle that fills with the active colour and gets a dot when selected; paper when not               |
| `switch`       | A capsule that fills with the active colour (paper when off), and a knob that slides to the end             |
| `progress`     | A 20 px rough track with rounded ends and a solid active filling as wide as the share done                  |
| `highlight`    | An accent underline, circle, box, strike, or marker around text                                             |
| `meadow_frame` | The line round a spring meadow, on the colour of its sky                                                    |

Give neighbouring components different seeds so their wobbles differ; the same seed always draws the same ink, so server-rendered pages are identical on every build. An underline highlight defaults to the theme's accent colour and draws at twice `Theme::stroke_width` (4 px with Notebook's 2 px pen) as a slightly rising, bowed cubic, scaling with a custom pen; other pen marks default to ink at the base pen and marker highlights to the marker. A stretched underline does not know its final text height, so the recipe omits Flutter's 8%-of-height floor.

<!-- {=rustInkRoom} -->

Buttons and controls are at least 44 pixels tall and grow with their text. Content keeps at least 12 pixels from the ink at the sides and 8 above and below. The padding also covers the few pixels the outline sits inside its component, so a box or a button pads 20 at the sides and 12 above and below, and a field pads 16 at the sides.

<!-- {/rustInkRoom} -->

### Checkboxes and radios

A checkbox and a radio are a pair. By default a chosen one keeps its bright fill, its edge is a deeper shade of that fill by day and light ink by night, and a small tick sits clear of the edge. `ChoiceStyle` changes that, and `checkbox_in` and `radio_in` draw with it:

```rust
use skribble_core::{ChoiceEdge, ChoiceStyle, Theme, TickSize, components};

/// The app's own look, in a constant beside its theme.
const CHOICES: ChoiceStyle = ChoiceStyle::DEFAULT
	.edge(ChoiceEdge::Solid)
	.tick_size(TickSize::Full);

let theme = Theme::SKRIBBLE;
let ink = components::checkbox_in(CHOICES, true, 1, theme);
// One checkbox in a category's own colour. The edge and the tick follow it.
let mint = components::checkbox_in(CHOICES.fill(theme.accent_at(3)), true, 2, theme);
let radio = components::radio_in(CHOICES, false, 3, theme);
```

| Edge     | By day                                                                                     | By night               | Empty            |
| -------- | ------------------------------------------------------------------------------------------ | ---------------------- | ---------------- |
| `Shaded` | A deeper shade of the fill. The default.                                                   | Light ink              | A softer outline |
| `Solid`  | The fill's own colour, one solid shape. A bright fill deepens until it shows on the paper. | The fill's own colour  | A softer outline |
| `Ink`    | The theme's ink, dark                                                                      | The theme's ink, light | The theme's ink  |

The edges are at least 3:1 against paper and `theme.tint_at(i)` in every built-in colourway. The recipes don't know what is behind them, so use `ChoiceEdge::Ink` on a card filled with a whole wash. `ChoiceStyle` sits beside `Theme`, not in it, so code that builds a `Theme` with a literal still compiles.

### Corners that keep their shape

A drawing stretched over a wide, low box flattens its corners into ovals. `Ink::frame` cuts the same rectangle or capsule into four corners and four edges instead. Draw a corner at its own size, and stretch an edge only along its length:

```rust
use skribble_core::{FillStyle, FrameSide, Theme, components};

let frame = components::card(4, FillStyle::None, None, Theme::SKRIBBLE)
	.frame()
	.expect("a card has corners");
for piece in &frame.pieces {
	// `across` and `down` say which corner or edge this is.
	let stretches = piece.across == FrameSide::Middle || piece.down == FrameSide::Middle;
	let drawing = &piece.drawing;
}
```

`corner`, `band`, `outset`, and `overlap` say how large each piece is and where it goes, in whole pixels, because a browser rounds an element's place to them. Fill the box `inset` pixels in with `solid` or `sketch`, and round it by `radius`. An ink without corners, such as an ellipse, returns `None`: stretch its `drawing()`.

## 3. Colour it

The [Notebook patterns](vivid-design#choose-a-pattern) apply to Rust too. Use one `ButtonVariant::Primary` per task and let the component recipes choose the pen width and border tone. The default `Theme` is the sunny colourway, the same one the Flutter widgets and `skribble_jaspr` use: deep indigo ink on clean paper, paper ink on a deep indigo night in dark mode, a sunshine marker, a tomato accent, a sky-blue `active()` colour for switched-on controls, an `error()` role (`CHERRY` / `CHERRY_GLOW`), and six washes for colour-coding content. Notebook uses a 2.0-pixel base pen with playful roughness: cards and dividers draw at half width (1.0 px), idle controls and secondary buttons at three quarters (1.5 px), and primary buttons, selected marks, and focus at full width (2.0 px). Softened outline tones (`surface_border`, `control_border`, `outlined_button_border`, `disabled_border`) mix ink into the surface in OKLab so each role steps up in contrast.

| Role        | Used by                                                                                        |
| ----------- | ---------------------------------------------------------------------------------------------- |
| `ink`       | Outlines, running text, pen marks                                                              |
| `paper`     | The page behind everything                                                                     |
| `marker`    | Marker highlights and the default fill of boxes, cards, and circles                            |
| `accent`    | The primary button: the one loud action on a screen                                            |
| `active`    | Switched-on and filled controls: switch tracks, checked checkboxes, selected radios, progress  |
| `error`     | Errors: cherry red on light paper and glowing cherry on night (`theme.error()`)                |
| `washes`    | Colour-coding with `theme.accent_at(index)` and soft surface tints with `theme.tint_at(index)` |
| `muted_ink` | Disabled labels                                                                                |

Pick another colourway with `Theme::colorway`: `Sunny` (the default), `Berry`, `Ocean`, `Citrus`, or `Quiet` for briefs that ask for calm. A `Theme` is a light and a dark `Palette`, a `stroke_width`, and a `roughness`, so you can also start from one and change what you need:

```rust
use skribble_core::colorway::{Colorway, swatch};
use skribble_core::{Palette, Theme};

pub const BERRY: Theme = Theme::colorway(Colorway::Berry);

pub const MINT_ACTIONS: Theme = Theme {
	light: Palette { accent: swatch::MINT, ..Palette::LIGHT },
	dark: Palette { accent: swatch::MINT, ..Palette::DARK },
	..Theme::SKRIBBLE
};
```

Every colour is a `Tone`: one `Rgba` for the light appearance and one for the dark. Labels on a wash use `theme.on(wash)`, which picks the ink or paper with the better contrast in each appearance, and `Ink::content_tone` does this for solid fills. Colour-coded cards, hatched or solid, take their surface border from the wash; a bare card keeps the plain paper outline. Large surfaces can use `theme.tint_at(index)` for a 38% OKLab wash tint on paper or Flutter's lifted `nightTint` on night paper, and `theme.tint(wash)` does the same for a colour of your own. `theme.accent_like(color)` finds the theme's own colour nearest in hue, so a drawing gets a yellow sun and green leaves from any colourway. The `colorway` module holds the named `swatch`es (the same values as Flutter's `WiredPalette`), the `Colorway`s, WCAG contrast helpers, and the OKLab `mix` and `night_tint` functions.

## 4. Scribble

`Scribble` draws arrows, curves, and annotations from `skribble_rough` with the pen's tapered ink, at an explicit size:

```rust
use skribble_core::{Scribble, Shape};

let arrow = Scribble::new(
	120.0,
	60.0,
	vec![Shape::curve([(4.0, 50.0), (40.0, 10.0), (80.0, 40.0), (116.0, 12.0)]).with_arrowhead()],
);
let drawing = arrow.drawing()?;
```

It returns an error for a size that is not positive and finite, or a shape the engine cannot draw.

## 5. Grow a meadow

`Meadow` is skribble's spring day: rolling hills with flowers, a sun, and a butterfly, and the same hills by night with a moon and fireflies. The same seed grows the same flowers as `skribble_jaspr`'s [`WiredMeadow`](jaspr).

```rust
use skribble_core::colorway::Appearance;
use skribble_core::{Meadow, Theme};

let meadow = Meadow {
	rabbit: true,
	rainbow: true,
	..Meadow::new(6, Theme::SKRIBBLE)
};
let sky = meadow.sky();
let hills = meadow.hills().to_svg(Appearance::Light);
let clouds = meadow.air().clouds;
```

`hills()` is an `InkScaling::Cover` drawing: it stands on the foot of its panel and fills the width. Paint the panel in `sky()`, and place the clouds and stars of `air()` where the layout has room.

## 6. Charts

The `charts` module draws candlesticks, OHLC bars, lines, areas, bars, volume, and SMA, EMA, and Bollinger overlays. Charts draw at an explicit size, so price geometry stays exact: candle bodies and wicks keep the open, high, low, and close positions the data gives them, and only the texture wobbles.

```rust
use skribble_core::charts::{Candle, CandlestickChart, Overlay, SeriesKind};

let chart = CandlestickChart {
	kind: SeriesKind::Candles,
	overlays: vec![Overlay::Sma(20), Overlay::Bollinger { period: 20, deviations: 2.0 }],
	show_volume: true,
	show_latest_price: true,
	..CandlestickChart::new(candles)
};
let drawing = chart.drawing(360.0, 220.0)?;

// The drawing holds no text: write these beside it, each centred on its `y`.
for tick in chart.price_ticks(360.0, 220.0)? {
	println!("{} at {}", tick.label, tick.y);
}
let latest = chart.latest_price(360.0, 220.0)?;
```

Every chart is ruled at round values, and `price_ticks` or, on `LineChart` and `BarChart`, `value_ticks` names them. `show_latest_price` draws a dashed line at the last close in the colour of its candle, or of the line on a line or an area, which end in a dot there, and `latest_price` says where to write it. The paper between Bollinger Bands is tinted with their colour.

Candles and bars at least six pixels wide are coloured in like the rest of skribble: `rise_wash` under hatching for a rise, a flat `fall_wash` for a fall, and an ink `outline` round both, so the two differ in texture as well as colour. Narrower ones have no room for ink or hatching: a rising candle keeps its `rise_wash` between lines of `rise`, a falling one is filled with the much darker `fall`, and bars keep both washes. `LineChart` draws a line through values or points, and marks each one where there is room, and `BarChart` draws bars growing from zero (lay its `labels()` out under the plot yourself). `ChartTheme` holds the paper, grid, rise, fall, and indicator tones; its default `ChartTheme::SKRIBBLE` is Notebook's white paper and indigo ink with lilac rules, and `ChartTheme::from_theme(theme)` matches Flutter's `WiredChartStyle.fromTheme`. The `indicators` module computes `sma`, `ema`, `bollinger`, `rsi`, and `macd` with the same numbers as the Flutter [`skribble_charts`](charts) package.

## 7. Maps

The `maps` module draws its own vector maps and makes no network request. A `Camera` projects geographic coordinates into a flat Web Mercator viewport, north up, and the rough engine inks areas, routes, and dots on paper.

```rust
use skribble_core::Theme;
use skribble_core::maps::{Camera, LatLng, MapFeature, MapStyle, features_drawing, graticule};

let start = LatLng::new(51.5074, -0.1278);
let camera = Camera::new(start, 14.0);
let style = MapStyle::PAPER;
let theme = style.inked(Theme::SKRIBBLE);

let grid = graticule(camera, 360.0, 240.0, style.graticule.expect("paper has a grid"), 1);
let ink = features_drawing(
	camera,
	360.0,
	240.0,
	&[MapFeature::route(vec![start, LatLng::new(51.516, -0.11)])],
	theme,
	1,
);
```

`MapStyle::PAPER` and `MapStyle::PLAIN` use Notebook's white paper and indigo ink by day and night paper with paper ink after dark, and `MapStyle::DARK` uses night paper with chalk ink and graticule, matching what `packages/skribble_maps` draws under the Notebook theme. `MapStyle::tinted(paper, theme)` draws a map on coloured land, such as `theme.tint_at(3)`. `pin_drawing` draws a `PinCategory` pin in one of the theme's washes, with a drawing of what it marks and a white paper edge, and `pin_origin` places it with its tip on the point, or returns `None` when it is off screen. A `MapFeature::route` is a ribbon in the theme's accent, held in by ink; `with_tone` gives it another colour. `zoom_button_drawing` and `zoom_steps` draw and step a pair of zoom buttons. `Camera::fit` frames a `LatLngBounds` with padding; latitudes clamp to `MAX_LATITUDE` and longitudes wrap across the antimeridian. `MapFeature::area(…).with_hole(ring)` leaves an island out of a lake.

### Streets under the ink

A `Basemap` holds the land of a map: water, parks, and buildings as areas, rivers, rails, paths, and roads as lines, and the names of places. It is drawn flat and quiet in the theme's own tints, so the streets stay easy to read and the hand-drawn features and pins stand out on top.

```rust
use skribble_core::Theme;
use skribble_core::maps::{Basemap, BasemapLine, BasemapPlace, Camera, LatLng, basemap_drawing, basemap_labels};

let start = LatLng::new(51.5074, -0.1278);
let land = Basemap::default()
	.line(BasemapLine::MajorRoad, vec![start, LatLng::new(51.516, -0.11)])
	.place(BasemapPlace { name: "Covent Garden".to_owned(), position: LatLng::new(51.512, -0.122), rank: 5 });
let camera = Camera::new(start, 14.0);

let streets = basemap_drawing(camera, 360.0, 240.0, &land, Theme::SKRIBBLE);
let names = basemap_labels(camera, 360.0, 240.0, &land, &[]);
```

Paint `streets` first, then the names, then your features with `features_over_land_drawing`, which leaves the tint out of an area so the streets inside it still show. `basemap_labels` returns names that overlap neither each other nor the boxes you pass, such as the ones your pins take, with the lowest `rank` first. To move the map, feed pointers to a `CameraGesture` and show the cameras it returns. When something else moves the map while a finger is down, such as the wheel, tell the gesture with `show`. `BasemapSheet::new` gives a larger sheet to draw once and slide while the map moves nearby. Data from OpenStreetMap needs [its credit](https://www.openstreetmap.org/copyright) on the map.

## 8. Icons

Turn on the `icons-lucide` feature for the 2,056 Lucide outline icons as path data, with the same hand-drawn geometry as the Flutter [`skribble_icons_lucide`](/widgets/icons) package. Each icon is a constant named after it in upper snake case, so the linker keeps only the icons an app names:

```toml
[dependencies]
skribble_core = { version = "0.3.0", features = ["icons-lucide"] }
```

```rust
use skribble_core::Theme;
use skribble_core::icons::lucide;

let ink = Theme::SKRIBBLE.ink();
let house = lucide::HOUSE.drawing(ink); // a 24 by 24 InkDrawing, stroked 2 wide
let light = lucide::HOUSE.drawing_with_stroke(ink, 1.5);
let picked = lucide::by_name("calendar-days"); // keeps every icon in the build
```

`a-arrow-down` is `A_ARROW_DOWN`, and an underscore keeps two numbers apart, so `arrow-down-0-1` is `ARROW_DOWN_0_1` and `arrow-down-01` is `ARROW_DOWN_01`. `lucide::NAMES` lists every name. The module is generated from the Dart catalog, and `melos run icons-check` fails when the two differ.

## 9. Letter the first frame

`web_font::head_html(font_url, nonce)` returns the `<head>` content that draws a server-rendered page's first frame in skribble Noto, and `web_font::FONT_STACK` is the `font-family` list to use with it. Nothing flashes and nothing moves. See [No flash on first load](first-paint).

## Painting an `InkDrawing`

Everything above ends in an `InkDrawing`: a `width` by `height` coordinate space, a scaling, and paths in paint order, each filled or stroked with a `Tone`.

- `to_svg(appearance)` writes a standalone SVG document. Use it on a server, in an email, or to check a drawing by eye.
- `runs()` groups neighbouring paths that share a tone. A UI framework draws each run as one vector element in that tone. Painting a run with the element's text colour, and switching that colour with the appearance, recolours the ink for dark mode without redrawing it.
- `painted(appearance)` joins a fill with the line round it and leaves out what the appearance does not show, in finished colours. A scene of many tones needs far fewer elements this way.
- `InkScaling::Stretch` drawings (component ink) stretch to their parent on both axes with strokes at their width. `InkScaling::Fit` drawings (scribbles, charts, maps, pins) keep their proportions. `InkScaling::Cover` drawings (a meadow's hills) cover the box from the middle of its foot, and the renderer clips the rest.

Components cannot always measure themselves, so each recipe draws into a box near its usual proportions; very wide or tall components stretch the wobble with them. `Ink::frame` avoids that for anything with corners. The ink is decorative: names, roles, and states come from the controls an integration draws it behind.

## Drawing with the engine directly

`skribble_rough` works anywhere Rust does. `sketch` returns SVG paths with their colours and widths, or an error for a shape it cannot draw; the lower-level `Generator`, `Filler`, `RoughPen`, and `DrawableInk` mirror the Dart engine. See its [README](https://github.com/openbudgetfun/skribble/tree/main/rust/rough).

```rust
use skribble_rough::{sketch, Shape, SketchOptions};

let options = SketchOptions { fill: Some("#ffd43b".to_owned()), ..SketchOptions::default() };
let badge = sketch(&[Shape::ellipse(50.0, 50.0, 90.0, 90.0)], &options)?;
let svg = badge.to_svg_string(100.0, 100.0, Some("A sketched badge"));
```

---
title: Using skribble with leptoskit (Rust)
description: leptoskit apps get skribble's hand-drawn components, charts, and maps from skribble's leptoskit_skribble crate, built on skribble_core.
---

# Using skribble with leptoskit (Rust)

[leptoskit](https://github.com/leptoskit/leptoskit) lets you write an app's interface once in Rust and render it on the web and as native widgets on macOS, iOS, Android, Windows, and Linux. skribble's [`leptoskit_skribble`](https://github.com/openbudgetfun/skribble/tree/main/rust/leptoskit) crate gives that interface skribble's hand-drawn look: rough borders, sketched fills, pen marks around text, scribbles, spring meadows, charts, and maps, drawn with leptoskit's `Vector` element on every platform.

The integration lives in this repository at `rust/leptoskit` and builds on [`skribble_core`](rust), skribble's framework-free design system for Rust. skribble supplies the colours, the component ink, the charts, and the maps; leptoskit turns them into components.

## A spring day

Give one focal place on a screen a `WiredMeadow`: its header, an empty state, or a celebration. Rolling hills with flowers, clouds, a sun, and a butterfly stand behind your words, and by night the same hills have a moon, stars, and fireflies. The words always stand clear of the hills.

```rust
WiredMeadow::builder()
	.seed(6)
	.rabbit(true)
	.children(Fragment::new().with(Heading(1, "Good morning")))
	.build()
```

`rabbit`, `rainbow`, and `trees` add more to find, and `clearing` keeps a stretch free of flowers for something of your own. The same seed grows the meadow a [Jaspr page](jaspr) grows from it, in the washes of any colourway. `WiredHills` draws the hills alone, for the foot of a page.

## Round corners at any size

Boxes, cards, buttons, fields, and progress bars are drawn with `ink::frame`: four corners that keep their shape, and four edges that stretch between them. A wide, low card has the same round corners as a small one, and its colour reaches the line without passing it. Draw a control of your own the same way, with any recipe from `skribble_core`:

```rust
let ink = components::boxed(4, FillStyle::Solid, Some(theme.tint_at(2)), theme);
let note = View()
	.class("w-full px-5 py-3")
	.child(ink::frame(&ink))
	.child(Text("The garden opens at nine"));
```

## Numbers beside a chart

`show_prices` on a `WiredCandlestickChart` writes round prices in a gutter on the right, one for each ruled line, and marks the last close with a dashed line and its price on a slip. `show_values` does the same for the values of a `WiredLineChart` or a `WiredBarChart`. The gutter is part of the `width` you give, so the chart keeps its size. Assistive technology hears the chart's `label` alone, so name what the chart shows there.

## Charts and maps on a phone

A chart shrinks whole when its parent is narrower than its `width`, while the numbers beside it keep their size. Candles are coloured in from about six pixels each, so show fewer on a phone: put a wide chart in `hidden md:flex` and one with fewer candles in `md:hidden`. A map keeps its size, because its pins stay on their places, and is cut off at the edges where there is less room, so give a phone a map of its own shape in the same way. `Camera::fit` frames the same places in both. Where pins crowd each other, the one further south stands in front, while Tab still moves through them in the order you list them.

`MapStyle::tinted(theme.tint_at(3), theme)` puts a map on coloured land, and `with_tone(theme.accent_at(i))` colours a park, a river, or a route.

## Streets, and a map that moves

Give `WiredMap` a `basemap` to draw water, parks, streets, and place names under your pins. The component makes no network request: your server decides where the land comes from, and answers with GeoJSON. With the `geojson` feature on, `geojson::basemap` reads it by the `kind` property of each feature:

| `kind`                                              | Geometry                        |
| --------------------------------------------------- | ------------------------------- |
| `water`, `park`, `building`                         | `Polygon` or `MultiPolygon`     |
| `river`, `rail`, `path`, `minor_road`, `major_road` | `LineString`, `MultiLineString` |
| `place`, with a `name` and optionally a `rank`      | `Point`                         |

The place with the lowest `rank` keeps its name the longest when names are in each other's way, and one without a `rank` gives way first.

```rust
use std::sync::Arc;
use leptoskit::prelude::*;
use leptoskit_skribble::maps::{Basemap, Camera, OnCamera, WiredMap, WiredMapPanControls, WiredMapZoomControls};

/// `land` is `Arc::new(geojson::basemap(&answer)?)`, kept between rebuilds.
fn street_map(camera: Camera, land: Arc<Basemap>, move_to: OnCamera) -> Element {
	let (zoom_to, pan_to) = (Arc::clone(&move_to), Arc::clone(&move_to));
	View()
		.class("relative")
		.child(
			WiredMap::builder()
				.camera(camera)
				.width(360.0)
				.height(420.0)
				.basemap(land)
				.attribution("© OpenStreetMap")
				.on_camera(move_to)
				.label("A street map")
				.build(),
		)
		.child(
			WiredMapZoomControls::builder()
				.zoom(camera.zoom)
				.on_zoom(move |zoom| zoom_to(Camera::new(camera.center, zoom)))
				.class("absolute right-3 top-3")
				.build(),
		)
		.child(
			WiredMapPanControls::builder()
				.camera(camera)
				.on_camera(move |next| pan_to(next))
				.class("absolute left-3 bottom-3")
				.build(),
		)
}
```

- `on_camera` receives the camera a drag, a pinch, or the wheel with Ctrl or Command proposes. Show it by passing it back as `camera`. A plain wheel still scrolls the page, and a drag that ends on a pin does not press it.
- Pass elements of your own as `marks`, such as a circle around a place, and position each at what `camera.project` answers. They lie over the pins, and a drag that starts on one still moves the map. Anything you put beside the map instead keeps the drags that start on it.
- leptoskit 0.5 sends raw pointers in browsers with a mouse. A finger on a web page scrolls the page instead, and the generated iOS and Android apps send no pointers yet, so always show `WiredMapPanControls` and `WiredMapZoomControls` as well. Assistive technology and the keyboard need them everywhere.
- Join the squares of a map that comes in tiles with `Basemap::join`. Cut a shape that crosses the antimeridian in two there, as GeoJSON asks.
- Keep the `Arc<Basemap>` between rebuilds. The land is drawn on a sheet larger than the map and slides with it, and is only drawn again once the map has moved well away.
- An area over a basemap is hatched without a tint, so the streets inside it still show.
- Pass `labels` to the controls to translate the names that assistive technology hears.
- A place name longer than 80 characters is left out, because no map has room for it.
- Data from OpenStreetMap needs [its credit](https://www.openstreetmap.org/copyright). `attribution` writes it in the corner.

`geojson::features` reads any other GeoJSON, such as what PostGIS's [`ST_AsGeoJSON`](https://postgis.net/docs/ST_AsGeoJSON.html) writes, into shapes with their properties, and `MapFeature::from` turns each into a dot, a route, or an area. Coordinates are longitude first there, and `LatLng` is latitude first; the reader turns them round and refuses a latitude past a pole.

## Checkboxes and radios

`WiredCheckbox` and `WiredRadio` draw in one shared look. Provide a `ChoiceStyle` where the app starts to change it everywhere, or set `edge`, `tick_size`, and `fill` on one control. A radio has no `tick_size`.

```rust
use leptoskit::prelude::*;
use leptoskit::reactive::provide_context;
use leptoskit_skribble::{ChoiceEdge, ChoiceStyle, Theme, TickSize, WiredCheckbox};

fn app() -> Element {
	provide_context(ChoiceStyle::DEFAULT.edge(ChoiceEdge::Ink));
	WiredCheckbox::builder()
		.label("Groceries")
		.checked(true)
		.fill(Theme::SKRIBBLE.accent_at(3))
		.tick_size(TickSize::Full)
		.on_toggle(|_: bool| {})
		.build()
}
```

The edge and the tick follow the fill. The [Rust guide](rust#checkboxes-and-radios) compares the edges, and has the `checkbox_in` and `radio_in` recipes for a control you lay out yourself.

## Notebook styling

`leptoskit_skribble` draws with skribble's Notebook defaults from `skribble_core`: white paper and a 2 px base pen in the light theme, paper ink on a deep indigo night in the dark theme, rounded corners on cards (16), inputs and boxes (12), buttons (10), and checkboxes (6), and solid active fills on checked checkboxes, selected radios, on switches, and progress bars (20 px tall). Cards and dividers mix 46% of the readable ink into their surface in OKLab for at least 3:1 contrast on both papers, while `WiredBox` keeps the full 2 px ink. A hatched card is coloured in as Flutter's is: with the full pen, under its 1 px outline, in lines 7 px apart on its 320 by 200 canvas. The hatching stretches with the card, so the lines are about 10 px apart on a 960 by 200 card and about 9 px apart on a 320 by 560 one, where Flutter keeps 7. Other hatching keeps three quarters of the pen. Glass frosts paper at 26% light and a moonlit paper at 55% dark, washes tinted panes evenly with no hachure strokes, and draws its rim in full ink at 62% alpha (100% for prominent panes). Idle controls use 70% ink at 1.5 px, secondary buttons use 85% when enabled, and enabled primary buttons and selected marks keep the full pen. Focus uses the theme's full ink at the base pen: inputs, buttons, toggles, pressable map pins, and map zoom buttons draw a separate hand-drawn ring 4 px outside, with a band of the active colour inside its line and a sliver of paper inside that, so focus stays visible on checked, selected, and primary controls too. Underline highlights default to the accent colour at twice the theme pen (4 px at Notebook's 2 px base, scaling with a custom pen) in Flutter's slightly rising, bowed cubic. A stretched underline does not know its final text height, so the recipe omits Flutter's 8%-of-height floor. Charts default to Notebook paper and ink through `ChartTheme::from_theme`, with lilac rules, rising candles hatched over mint, and falling ones filled with bubblegum, and map paper and ink follow the Notebook theme. Disabled controls remain accessible as disabled without fading the whole element with opacity: disabled button outlines soften to 46%, their labels take the theme's muted ink, and they give up their wash or paper. Disabled toggles have no active wash: a chosen one keeps its outline and mark in muted ink, and any other fades to the 46% outline, following Flutter's checkbox, radio, and switch. The bundled examples use plain skribble Noto (`SkribbleNoto-Regular.ttf`).

## Install

Install the crate from crates.io. Each release names the leptoskit version it builds against, and its minor version follows leptoskit's.

```toml
[dependencies]
leptoskit_skribble = "0.5"
```

Its documentation lists every component, chart, and map, and its `ink` module renders any `skribble_core` drawing as leptoskit elements. Read it in the [crate's README](https://github.com/openbudgetfun/skribble/tree/main/rust/leptoskit).

<!-- {=leptoskitWelcome} -->

```rust
use leptoskit::prelude::*;
// leptoskit's prelude has a `Theme` of its own, so name skribble's.
use leptoskit_skribble::Theme;
use leptoskit_skribble::*;

pub fn welcome(on_start: impl Fn() + Send + Sync + 'static) -> Element {
	let theme = Theme::SKRIBBLE;
	let title = Heading(1, "Draw it differently").class("text-2xl font-bold");
	let meadow = WiredMeadow::builder()
		.seed(6)
		.rabbit(true)
		.children(Fragment::new().with(title))
		.build();
	let start = WiredButton::builder()
		.label("Start sketching")
		.on_press(on_start)
		.build();
	let card = WiredCard::builder()
		.seed(3)
		.fill_style(FillStyle::Solid)
		.fill(theme.tint_at(1))
		.class("gap-4")
		.children(
			Fragment::new()
				.with(Text("Your sketchbook is empty."))
				.with(start),
		)
		.build();

	SkribblePage::builder()
		.class("gap-6 p-6")
		.children(Fragment::new().with(meadow).with(card))
		.build()
}
```

<!-- {/leptoskitWelcome} -->

## Letter the first frame

Declare skribble Noto in `leptoskit.toml`, and leptoskit's build puts its letters in every page. The first frame is already hand-lettered, nothing moves afterwards, and the native apps get the same font:

```toml
[theme.fonts.hand]
family = "SkribbleNoto"
faces = [{ file = "fonts/SkribbleNoto-Regular.ttf" }]
```

Draw text in it with `font-[var(--hand)]`. This needs leptoskit 0.5.2 or later. [No flash on first load](first-paint#rust-and-leptoskit) shows the lines to add on an earlier one.

## Moving from `skribble_leptoskit`

The `skribble_leptoskit`, `skribble_leptoskit_charts`, and `skribble_leptoskit_maps` crates published from this repository are replaced by `leptoskit_skribble`. The components keep their names, so most apps only change their imports:

| Before                                | After                                  |
| ------------------------------------- | -------------------------------------- |
| `use skribble_leptoskit::*;`          | `use leptoskit_skribble::*;`           |
| `use skribble_leptoskit_charts::...;` | `use leptoskit_skribble::charts::...;` |
| `use skribble_leptoskit_maps::...;`   | `use leptoskit_skribble::maps::...;`   |
| `skribble_leptoskit::colorway`        | `skribble_core::colorway`              |

leptoskit's prelude has a `Theme` of its own, so a file that glob-imports both preludes names skribble's with `use leptoskit_skribble::Theme;`.

Colours are now `skribble_core::colorway::Rgba` values everywhere a `Tone` or `Palette` takes one, so there is no `color(rgba)` conversion to make.

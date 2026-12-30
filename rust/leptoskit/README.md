<h1 align="center">leptoskit_skribble</h1>

<p align="center">
  <strong>leptoskit_skribble</strong> is hand-drawn components, charts, and maps for leptoskit, drawn by <a href="https://openbudgetfun.github.io/skribble/">skribble</a>'s framework-free Rust core.
</p>

<br>

<p align="center">
  <a href="#overview"><strong>Overview</strong></a> ·
  <a href="#how-it-fits"><strong>How it fits</strong></a> ·
  <a href="#use-it"><strong>Use it</strong></a> ·
  <a href="#learn-more"><strong>Learn more</strong></a> ·
  <a href="https://github.com/openbudgetfun/skribble/tree/main/rust/leptoskit"><strong>Repository</strong></a>
</p>

<br>

<p align="center">
  <a href="https://crates.io/crates/leptoskit_skribble"><img alt="crates.io" src="https://img.shields.io/crates/v/leptoskit_skribble.svg"></a>
  <a href="https://docs.rs/leptoskit_skribble"><img alt="docs.rs" src="https://docs.rs/leptoskit_skribble/badge.svg"></a>
  <a href="https://github.com/openbudgetfun/skribble/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/openbudgetfun/skribble/actions/workflows/ci.yml/badge.svg"></a>
  <a href="https://github.com/openbudgetfun/skribble/blob/main/rust/leptoskit/Cargo.toml"><img alt="MSRV" src="https://img.shields.io/badge/MSRV-1.95.0-blue.svg"></a>
  <a href="https://opensource.org/license/mit"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-blue.svg"></a>
</p>

<br>

## Overview

Rough borders, sketched fills, pen marks, doodles, charts, and maps for apps written once with leptoskit. `SkribblePage`, `WiredBox`, `WiredCard`, `WiredCircle`, `WiredBadge`, `WiredButton`, `WiredInput`, `WiredCheckbox`, `WiredRadio`, `WiredSwitch`, `WiredProgress`, `WiredHighlight`, `WiredDivider`, and `Sketch` cover a screen; `WiredMeadow` puts a spring day behind its header, and `WiredHills` ends it; `charts` adds candlestick, line, and bar charts with technical indicators; and `maps` adds a hand-drawn map with pressable pins and zoom controls.

The ink is leptoskit `Vector` elements, which the web renderer shows as inline SVG and every native backend draws through its own path API, so every platform gets the same strokes. Ink paints with the element's text colour, and a `text-[…] dark:text-[…]` class picks it, so dark mode follows the host without redrawing. A native app takes at most 64 KiB of properties for one element, so a drawing with more ink than that, such as a chart with thirty hatched bars, is shared out over several elements stacked in order.

A box, a card, a button, a field, or a progress bar is drawn by `ink::frame`: four corners that keep their shape and four edges that stretch between them, so a wide, low card has the same round corners as a small one. Its fill lies under the line and turns the same corners. A scene of many colours, such as a meadow's hills, is drawn by `ink::scene`, once for the day and once for the night.

The default `Theme` is skribble's sunny colourway. Colour-code cards with `theme.accent_at(i)`, keep `ButtonVariant::Primary` for the one loud action, tint large surfaces with `theme.tint_at(i)`, and pick another colourway with `Theme::colorway(Colorway::Berry)`.

Notebook uses white paper and a 2 px base pen, rounded corners on cards, boxes, buttons, inputs, and checkboxes, and solid active fills on checked checkboxes, selected radios, switches, and progress bars (20 px tall). `skribble_core` computes the softened OKLab border tones and role pen weights: cards and dividers use half the base pen at 46% ink on their wash or paper, boxes keep the full 2 px ink, idle controls and inputs use three quarters at 70% ink, enabled secondary buttons use three quarters at 85% ink, and enabled primary buttons and selected marks keep the full pen. Glass frosts paper at 26% light and a moonlit paper at 55% dark, washes tinted panes evenly with no hachure strokes, and draws its rim in full ink at 62% alpha (100% for prominent panes). Disabled buttons give up their wash or paper, keep a 46% outline, and write their label in muted ink. Disabled toggles use muted ink for their outlines and marks, with no active wash, matching Flutter's checkbox, radio, and switch disabled styling. Underline highlights default to the accent colour at twice the theme pen (4 px at Notebook's 2 px base, scaling with a custom pen) in Flutter's slightly rising, bowed cubic, charts use Notebook's paper and ink with lilac rules and candles coloured in with mint and bubblegum, and map paper and ink follow the Notebook theme. A stretched underline does not know its final text height, so the recipe omits Flutter's 8%-of-height floor. Custom ink colours keep their full strength.

Checkboxes and radios share a `ChoiceStyle`: the line round them, the size of the tick, and the fill. By day the default edge is a deeper shade of the fill, and by night it is light ink. Provide another where the app starts, such as `provide_context(ChoiceStyle::DEFAULT.edge(ChoiceEdge::Ink))`, or set `edge`, `tick_size`, and `fill` on one control.

## How it fits

<!-- {=skribbleSummary} -->

It turns the drawings of [skribble](https://openbudgetfun.github.io/skribble/), a hand-drawn design system, into leptoskit components. `skribble_core` decides what to draw; this crate lays the ink out as `Vector` elements, so the same rough strokes render on the web and every native backend.

<!-- {/skribbleSummary} -->

skribble owns [`skribble_core`](https://github.com/openbudgetfun/skribble/tree/main/rust/core): the rough engine, the theme and colourways, and every drawing as framework-neutral path data (`InkDrawing`). This crate owns everything that is leptoskit's: elements, Tailwind classes, layout, events, and accessibility. When leptoskit changes, only this crate changes; when skribble draws something new, `leptoskit_skribble::ink::frame` or `ink::layer` renders it before a component exists.

## Use it

Add `leptoskit_skribble = "0.6.0"` to your Cargo dependencies. It needs leptoskit 0.5.2 or a later 0.5 release.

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

### A spring day

`WiredMeadow` is the focal place of a screen: rolling hills with flowers, clouds, a sun, and a butterfly behind its header, and the same hills with a moon, stars, and fireflies by night. `rabbit`, `rainbow`, and `trees` add more to find, and `clearing` keeps the flowers out of the way of something of your own. The same `seed` grows the meadow that `skribble_jaspr`'s `WiredMeadow` grows. Use one or two on a screen. `WiredHills` draws the hills alone for the foot of a page. Assistive technology hears only the words.

### Rows, charts, and maps

Badges, highlights, toggles, and circles are as wide as their content in a column. Give one `self-center` to line it up with its neighbours in an `items-center` row, or `self-stretch` to fill the column.

A chart draws at the `width` and `height` you give it, and shrinks whole where its parent is narrower. It is ruled at round values: `show_prices` on a `WiredCandlestickChart` writes them beside it and marks the last close, and `show_values` does so for a `WiredLineChart` or a `WiredBarChart`. Candles need about six pixels each to be coloured in, so draw fewer of them for a phone: put one chart in `hidden md:flex` and another in `md:hidden`, as the charts example does. A map keeps its size so its pins stay on their places, and the edges are cut off where there is less room, so draw a narrow one for a phone too. `MapStyle::tinted(theme.tint_at(3), theme)` puts a map on coloured land.

A `WiredMap` with a `basemap` has water, parks, streets, and place names under its pins, from map data that your app brings. The `geojson` feature reads a `Basemap` with `maps::geojson::basemap`, and any other shapes, such as what PostGIS writes, with `maps::geojson::features`. `on_camera` receives the camera that a drag, a pinch, or a zoom wheel proposes, and `WiredMapPanControls` and `WiredMapZoomControls` do the same with buttons. See [Streets, and a map that moves](https://openbudgetfun.github.io/skribble/guides/leptoskit) for the format and what each platform sends.

### Focus

<!-- {=skribbleFocusRule} -->

A focused skribble control shows focus in the theme's full ink at the base pen: text fields, buttons, toggles, pressable map pins, and map zoom buttons keep their own outline and gain a separate hand-drawn ring 4 px outside them, with a band of the theme's active colour inside its line. No host-drawn or rectangular focus ring ever appears on a skribble control, on any host.

<!-- {/skribbleFocusRule} -->

Text fields show the ring while they hold focus; buttons, checkboxes, radios, switches, pressable map pins, and map zoom buttons show it after keyboard navigation and not after a click, as the web's `:focus-visible` does. `focus::FOCUS` is the default full ink (`theme.ink()`), indigo on paper and paper ink on the night; pass `focus` to a component to use your own ink. A control you draw yourself follows the rule with `FocusOutline`: put its `indicator()` right after the border (or inside the control a ring surrounds) and pass the focusable element through `control()`, which turns the platform's ring off and shows the outline between focus and blur.

Three examples render a static HTML page each, which doubles as a visual check of the ink in light and dark mode, on a phone and a desktop:

```sh
cargo run -p leptoskit_skribble --example notebook -- notebook.html
cargo run -p leptoskit_skribble --example charts -- charts.html
cargo run -p leptoskit_skribble --example map -- map.html
```

### The first frame

The ink is in the server's HTML. Declare skribble Noto in `leptoskit.toml`, and leptoskit's build puts the lettering there too, so a page never flashes or moves:

```toml
[theme.fonts.hand]
family = "SkribbleNoto"
faces = [{ file = "fonts/SkribbleNoto-Regular.ttf" }]
```

Draw text in it with `font-[var(--hand)]`. This needs leptoskit 0.5.2 or later. [No flash on first load](https://openbudgetfun.github.io/skribble/guides/first-paint) shows the lines to add on an earlier one.

## Learn more

- [skribble for Rust](https://openbudgetfun.github.io/skribble/guides/rust)
- [skribble_core](https://github.com/openbudgetfun/skribble/tree/main/rust/core)
- [leptoskit documentation](https://leptoskit.dev/docs/)
- [Repository](https://github.com/openbudgetfun/skribble/tree/main/rust/leptoskit)

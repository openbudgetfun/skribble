---
title: Using skribble with leptoskit (Rust)
description: leptoskit apps get skribble's hand-drawn components, charts, and maps from skribble's leptoskit_skribble crate, built on skribble_core.
---

# Using skribble with leptoskit (Rust)

[leptoskit](https://github.com/leptoskit/leptoskit) lets you write an app's interface once in Rust and render it on the web and as native widgets on macOS, iOS, Android, Windows, and Linux. skribble's [`leptoskit_skribble`](https://github.com/openbudgetfun/skribble/tree/main/rust/leptoskit) crate gives that interface skribble's hand-drawn look: rough borders, sketched fills, pen marks around text, scribbles, charts, and maps, drawn with leptoskit's `Vector` element on every platform.

The integration lives in this repository at `rust/leptoskit` and builds on [`skribble_core`](rust), skribble's framework-free design system for Rust. skribble supplies the colours, the component ink, the charts, and the maps; leptoskit turns them into components.

## Notebook styling

`leptoskit_skribble` draws with skribble's Notebook defaults from `skribble_core`: white paper and a 2 px base pen in the light theme, paper ink on a deep indigo night in the dark theme, rounded corners on cards (16), inputs and boxes (12), buttons (10), and checkboxes (6), and solid active fills on checked checkboxes, selected radios, on switches, and progress bars (20 px tall). Cards and dividers mix 46% of the readable ink into their surface in OKLab for at least 3:1 contrast on both papers, while `WiredBox` keeps the full 2 px ink. Glass frosts paper at 26% light and 55% dark, washes tinted panes evenly with no hachure strokes, and draws its rim in full ink at 62% alpha (or the fill's on-colour for prominent panes). Idle controls use 70% ink at 1.5 px, secondary buttons use 85% when enabled, and enabled primary buttons and selected marks keep the full pen. Focus uses the theme's full ink at the base pen: inputs step their own outline up to 2 px, buttons, toggles, and pressable map pins draw a separate hand-drawn ring 4 px outside, and map zoom controls thicken their own outline, so focus stays visible on checked, selected, and primary controls too. Underline highlights default to the accent colour at twice the theme pen (4 px at Notebook's 2 px base, scaling with a custom pen) in Flutter's slightly rising, bowed cubic. A stretched underline does not know its final text height, so the recipe omits Flutter's 8%-of-height floor. Charts default to Notebook paper and ink through `ChartTheme::from_theme`, and map paper and ink follow the Notebook theme. Disabled controls remain accessible as disabled without fading the whole element with opacity: disabled button outlines soften to 46%, outlined labels take the theme's muted ink, and a disabled primary button keeps a 30% accent wash mixed toward paper with a 75%-opacity label. Disabled toggles use muted ink for their outlines and marks with no active wash, following Flutter's checkbox, radio, and switch disabled styling. The bundled examples use plain skribble Noto (`SkribbleNoto-Regular.ttf`).

## Install

Install the crate from crates.io. Each release names the leptoskit version it builds against, and its minor version follows leptoskit's.

```toml
[dependencies]
leptoskit_skribble = "0.5"
```

Its documentation lists every component, chart, and map, and its `ink` module renders any `skribble_core` drawing as leptoskit elements. Read it in the [crate's README](https://github.com/openbudgetfun/skribble/tree/main/rust/leptoskit).

```rust
use leptoskit::prelude::*;
// leptoskit's prelude has a `Theme` of its own, so name skribble's.
use leptoskit_skribble::Theme;
use leptoskit_skribble::*;

pub fn welcome(on_start: impl Fn() + Send + Sync + 'static) -> Element {
	let theme = Theme::SKRIBBLE;
	view! {
		<SkribblePage class="items-center gap-6 p-6">
			<WiredCard seed=3 fill_style=FillStyle::Solid fill=theme.accent_at(0) class="gap-4">
				<WiredHighlight kind=HighlightKind::Marker seed=5>
					<Text class="text-2xl font-bold">"Draw it differently"</Text>
				</WiredHighlight>
				<WiredButton label="Start sketching" on_press=on_start />
			</WiredCard>
		</SkribblePage>
	}
}
```

## Letter the first frame

A server-rendered page can carry skribble Noto's letters with it, so the first frame is already hand-lettered and nothing moves afterwards. Add this where your app sets the document's title:

```rust
use leptoskit::web::{MetaContext, RawHtml};
use leptoskit_skribble::web_font;

if let Some(meta) = MetaContext::current() {
	meta.add_head_node(RawHtml::trusted(web_font::head_html(None, None)));
}
```

[No flash on first load](first-paint#rust-and-leptoskit) shows how to declare the same font for the native apps.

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

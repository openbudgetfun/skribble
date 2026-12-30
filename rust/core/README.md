# skribble_core

skribble's hand-drawn design system for Rust, free of any UI framework. It holds the primitives every Rust renderer of [skribble](https://openbudgetfun.github.io/skribble/) shares:

- **Colours.** The `colorway` module has the sunny, berry, ocean, citrus, and quiet colourways, the named swatches (the same values as Flutter's `WiredPalette`), WCAG contrast maths, and OKLab `mix` and `night_tint` helpers. `Theme` and `Palette` build on them: indigo ink on clean paper, a marker, an accent for the one loud action, an active colour for switched-on controls, an `error()` role (`CHERRY` / `CHERRY_GLOW`), washes for colour-coding with `theme.accent_at(i)`, soft surface tints with `theme.tint_at(i)`, `theme.on(wash)` for labels that stay readable on any fill, and Notebook's softened outline tones (`surface_border`, `control_border`, `outlined_button_border`, `disabled_border`).
- **Component ink.** The `components` module has the ink behind every skribble component: buttons, boxes, cards, circles, badges, text fields, dividers, checkboxes, radios, switches, progress bars (20 px tall), and highlights. An `Ink` is a shape (including `InkShape::RoundedRectangle`), its outline, and its fill; recipes emit Notebook's rounded corners, role-weighted outline tones, solid active fills on checked checkboxes, selected radios, switches, and progress bars, with an accent default underline at twice the theme pen and a gently rising, bowed cubic, and each drawing stretches to the component it sits behind. Because a stretched underline does not know its final text height, the recipe doubles the pen but does not apply Flutter's 8%-of-height floor. `ChoiceStyle` sets the edge, the tick size, and the fill of checkboxes and radios, for an app or for one of them.
- **Scribbles.** `Scribble` draws arrows, curves, and annotations at an explicit size with the pen's tapered ink.
- **Charts.** The `charts` module draws candlesticks, OHLC bars, lines, areas, bars, volume, and SMA, EMA, and Bollinger overlays with exact price geometry, ruled at round values that `price_ticks` and `value_ticks` name, defaults to Notebook's paper and ink, builds a palette from any `Theme` with `ChartTheme::from_theme`, and computes SMA, EMA, Bollinger Bands, RSI, and MACD with the same numbers as the Flutter `skribble_charts` package.
- **Maps.** The `maps` module has a Web Mercator `Camera`, rough areas, routes, and dots, pins in the theme's washes, Notebook paper with a graticule, and zoom-button borders, with defaults matching what `packages/skribble_maps` draws under the Notebook theme. A `Basemap` puts water, parks, streets, and place names of your own under them, and `CameraGesture` turns drags and pinches into cameras. Nothing in it makes a network request.
- **Icons.** With the `icons-lucide` feature, the `icons::lucide` module has the 2,056 Lucide outline icons as hand-drawn path data, one constant per icon (`lucide::HOUSE.drawing(tone)`), so the linker keeps only the icons an app names.

Everything ends in an `InkDrawing`: SVG path data in its own coordinate space, each path filled or stroked with a `Tone` that has a light and a dark colour. The ink comes from [`skribble_rough`](https://github.com/openbudgetfun/skribble/tree/main/rust/rough), so the same seed draws the same wobble as skribble's Flutter widgets, its Jaspr components, and the [`@skribble.dev/rough`](https://github.com/openbudgetfun/skribble/tree/main/js/rough) npm package. The crate has no other dependencies and builds for every target, including `wasm32-unknown-unknown`.

## Install

```toml
[dependencies]
skribble_core = "0.3.0"
```

## Draw a component

```rust
use skribble_core::Theme;
use skribble_core::colorway::{Appearance, Colorway};
use skribble_core::components::{self, ButtonVariant};

let theme = Theme::colorway(Colorway::Berry);
let save = components::button(ButtonVariant::Primary, 3, theme);

// The label colour that reads on the button's fill, in light and dark.
let label = save.content_tone();

// The border and fill, ready for any renderer, or as an SVG document.
let drawing = save.drawing();
let svg = drawing.to_svg(Appearance::Light);
```

Give neighbouring components different seeds so their wobbles differ. The same seed always draws the same ink. `save.frame()` gives the same border as four corners and four edges, so the corners keep their shape however wide the button is.

## Grow a meadow

`Meadow` is skribble's spring day, for a header, an empty state, or the foot of a page. By night the sun is a moon, and the butterfly makes way for fireflies.

```rust
use skribble_core::colorway::Appearance;
use skribble_core::{Meadow, Theme};

let meadow = Meadow { rabbit: true, ..Meadow::new(6, Theme::SKRIBBLE) };
let hills = meadow.hills().to_svg(Appearance::Light);
```

## Draw a chart or a map

```rust
use skribble_core::Theme;
use skribble_core::charts::{Candle, CandlestickChart, Overlay};
use skribble_core::maps::{Camera, LatLng, MapFeature, features_drawing};

let chart = CandlestickChart {
	overlays: vec![Overlay::Sma(20)],
	show_volume: true,
	..CandlestickChart::new(vec![Candle::new(1, 10.0, 12.0, 9.0, 11.0, 100.0)])
};
let price = chart.drawing(320.0, 200.0)?;

let london = LatLng::new(51.5074, -0.1278);
let walk = features_drawing(
	Camera::new(london, 14.0),
	360.0,
	240.0,
	&[MapFeature::route(vec![london, LatLng::new(51.516, -0.11)])],
	Theme::SKRIBBLE,
	1,
);
```

## Letter the first frame

`web_font::head_html` returns the `<head>` content that draws a server-rendered page's first frame in skribble Noto: the font's Latin core (14 KB) inline, and a fallback of the same size. Nothing flashes and nothing moves.

```rust
use skribble_core::web_font;

let head = web_font::head_html(Some("/fonts/SkribbleNoto-Regular.ttf"), None);
let page = format!(
	"<!doctype html><html lang=\"en\"><head>{head}<style>body{{font-family:{}}}</style></head></html>",
	web_font::FONT_STACK,
);
```

The first argument names the full font on your own server, for characters outside the core. The second is a Content Security Policy nonce. See [No flash on first load](https://openbudgetfun.github.io/skribble/guides/first-paint).

## Use it from a UI framework

skribble does not ship components for a Rust UI framework. Each framework integrates these primitives on its own schedule, so a fast-moving framework never holds skribble back and skribble never pins a framework version. An integration needs three things:

1. **Paint an `InkDrawing`.** Draw each entry of `drawing.runs()` as one vector element in the run's tone. `InkScaling::Stretch` drawings stretch to their parent with strokes at their width; `InkScaling::Fit` drawings keep their proportions; and `InkScaling::Cover` drawings cover their parent from the middle of its foot. Lay out `Ink::frame`'s pieces instead for a border whose corners keep their shape.
2. **Follow the appearance.** Pick `tone.light` or `tone.dark` with the host's light or dark mode, or emit both as a dark-mode class.
3. **Lay out each component.** Put the recipe's ink behind real, accessible controls, and give the ink room:

<!-- {=rustInkRoom} -->

Buttons and controls are at least 44 pixels tall and grow with their text. Content keeps at least 12 pixels from the ink at the sides and 8 above and below. The padding also covers the few pixels the outline sits inside its component, so a box or a button pads 20 at the sides and 12 above and below, and a field pads 16 at the sides.

<!-- {/rustInkRoom} -->

[leptoskit](https://github.com/leptoskit/leptoskit) apps get skribble through skribble's [`leptoskit_skribble`](https://github.com/openbudgetfun/skribble/tree/main/rust/leptoskit) crate, which draws these primitives as leptoskit `Vector` elements on the web, macOS, iOS, Android, Windows, and Linux.

## License

MIT

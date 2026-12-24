//! A gallery of every skribble chart, server-rendered to a static HTML file.
//!
//! ```sh
//! cargo run -p leptoskit_skribble --example charts -- charts.html
//! ```
//!
//! Open the file in a browser. It is the same `Element` tree a native app
//! commits, rendered by leptoskit's web renderer, so it doubles as a visual
//! check of the ink in light and dark mode.

use std::path::PathBuf;

use leptoskit::prelude::*;
use leptoskit_skribble::Theme;
use leptoskit_skribble::charts::*;
use leptoskit_skribble::*;
use leptoskit_web::render_element_to_string;

/// The page's colours, from skribble's sunny colourway.
const THEME: Theme = Theme::SKRIBBLE;

/// The washes of the colourway, in the order `Theme::accent_at` takes them.
const PINK: usize = 0;
const SKY: usize = 1;
const MINT: usize = 3;
const GRAPE: usize = 4;
const TANGERINE: usize = 5;

/// Illustrative prices, generated without any randomness so every run of the
/// example draws the same page.
fn candles(count: u32) -> Vec<Candle> {
	let mut previous: f64 = 100.0;
	(0..count)
		.map(|index| {
			let wave =
				(f64::from(index) * 0.55).sin() * 7.0 + (f64::from(index) * 0.17).cos() * 3.0;
			let open = previous;
			let close = 100.0 + wave;
			let high = open.max(close) + 2.5;
			let low = open.min(close) - 2.5;
			let volume = 800.0 + (f64::from(index) * 37.0) % 500.0;
			previous = close;
			Candle::new(i64::from(index), open, high, low, close, volume)
		})
		.collect()
}

fn values() -> Vec<f64> {
	(0..16)
		.map(|index| 40.0 + (f64::from(index) * 0.6).sin() * 12.0 + f64::from(index))
		.collect()
}

fn bars() -> Vec<(String, f64)> {
	["Mon", "Tue", "Wed", "Thu", "Fri"]
		.into_iter()
		.zip([4.0, -2.0, 6.0, 1.0, -3.0])
		.map(|(label, value)| (label.to_owned(), value))
		.collect()
}

/// `elements` as a component's children.
fn of(elements: impl IntoIterator<Item = Element>) -> Fragment {
	elements.into_iter().collect()
}

/// A card tinted with one wash, with a chart on paper inside it.
fn card(
	title: &'static str,
	wash: usize,
	seed: i64,
	content: impl IntoIterator<Item = Element>,
) -> Element {
	let heading = Heading(2, title).class("text-2xl font-bold");
	WiredCard::builder()
		.seed(seed)
		.fill_style(FillStyle::Solid)
		.fill(THEME.tint_at(wash))
		.class("gap-4")
		.children(of(std::iter::once(heading).chain(content)))
		.build()
}

fn header() -> Element {
	let title = View()
		.class("flex-row flex-wrap items-center gap-x-2 gap-y-1")
		.child(Heading(1, "skribble").class("text-3xl md:text-4xl font-bold"))
		.child(
			WiredHighlight::builder()
				.kind(HighlightKind::Marker)
				.seed(2)
				.children(of([Text("charts").class("text-3xl md:text-4xl font-bold")]))
				.build(),
		);
	WiredMeadow::builder()
		.seed(41)
		.trees(2)
		.class("gap-3")
		.children(of([
			title,
			Text("Hand-drawn financial charts, exact to the pixel where it counts.")
				.class("text-lg max-w-[420px]"),
		]))
		.build()
}

/// The price of `count` intervals, `width` by `height` pixels.
fn price(count: u32, width: f32, height: f32) -> Element {
	WiredCandlestickChart::builder()
		.candles(candles(count))
		.width(width)
		.height(height)
		.overlays(vec![
			Overlay::Sma(5),
			Overlay::Bollinger {
				period: 12,
				deviations: 2.0,
			},
		])
		.show_volume(true)
		.show_prices(true)
		.label("Illustrative price with volume, an average, and Bollinger Bands")
		.build()
}

/// Which line is which, in the colours the chart draws them.
fn legend() -> Element {
	let line = |name: &'static str, index: usize, seed: i64| {
		View()
			.class("flex-row items-center gap-2")
			.child(
				Sketch::builder()
					.width(28.0)
					.height(12.0)
					.shapes(vec![Shape::line((2.0, 7.0), (26.0, 5.0))])
					.stroke(ChartTheme::SKRIBBLE.indicator(index))
					.pen(RoughPen::UNIFORM)
					.seed(seed)
					.build(),
			)
			.child(Text(name).class("text-sm"))
	};
	View()
		.class("flex-row flex-wrap gap-x-5 gap-y-1")
		.child(line("Five-day average", 0, 61))
		.child(line("Bollinger Bands", 1, 62))
}

/// The chart theme with a line in the pen of indicator `pen` over a wash, for a
/// series that is neither rising nor falling.
fn drawn_in(pen: usize, wash: usize) -> ChartTheme {
	ChartTheme {
		rise: ChartTheme::SKRIBBLE.indicator(pen),
		rise_wash: THEME.accent_at(wash),
		..ChartTheme::SKRIBBLE
	}
}

fn series(kind: SeriesKind, label: &'static str, theme: ChartTheme) -> Element {
	WiredCandlestickChart::builder()
		.candles(candles(40))
		.width(420.0)
		.height(230.0)
		.kind(kind)
		.show_prices(true)
		.theme(theme)
		.label(label)
		.build()
}

fn page() -> Element {
	let line = WiredLineChart::builder()
		.series(values())
		.width(420.0)
		.height(230.0)
		.show_values(true)
		.theme(drawn_in(0, GRAPE))
		.label("Illustrative line chart")
		.build();
	let weekdays = WiredBarChart::builder()
		.bars(bars())
		.width(420.0)
		.height(208.0)
		.show_values(true)
		.label("Illustrative weekday change")
		.build();
	let small = View()
		.class("grid grid-cols-1 md:grid-cols-2 gap-6")
		.child(card(
			"OHLC bars",
			PINK,
			5,
			[series(
				SeriesKind::Ohlc,
				"Illustrative OHLC bars",
				ChartTheme::SKRIBBLE,
			)],
		))
		.child(card(
			"Area",
			SKY,
			7,
			[series(
				SeriesKind::Area,
				"Illustrative area chart",
				drawn_in(1, SKY),
			)],
		))
		.child(card("Line", TANGERINE, 9, [line]))
		.child(card("Bars", MINT, 11, [weekdays]));

	let charts = View()
		.class("w-full max-w-[992px] px-4 gap-6")
		.child(header())
		.child(card(
			"Candles, volume, and overlays",
			GRAPE,
			3,
			[
				legend(),
				// A phone shows fewer days, so each candle keeps its room.
				View()
					.class("hidden md:flex")
					.child(price(48, 912.0, 340.0)),
				View().class("md:hidden").child(price(20, 280.0, 260.0)),
			],
		))
		.child(small);

	SkribblePage::builder()
		.class("items-center justify-between gap-10 pt-6 md:pt-10")
		.children(of([
			charts,
			WiredHills::builder().seed(17).rabbit(true).build(),
		]))
		.build()
}

/// skribble's lettering, Skribble Noto, from this repository.
const FONT_DIR: &str = concat!(
	env!("CARGO_MANIFEST_DIR"),
	"/../../packages/skribble_font_noto/assets/fonts"
);
const FONT_FILE: &str = "SkribbleNoto-Regular.ttf";

/// The page fills the window. leptoskit has no font-family utility yet, so
/// `main` letters every element with `web_font::FONT_STACK` itself, which
/// reaches the root view's own system-font declaration.
const PAGE_CSS: &str = "html,body{margin:0;height:100%}";

fn main() -> std::io::Result<()> {
	let path = std::env::args_os()
		.nth(1)
		.map_or_else(|| PathBuf::from("charts.html"), PathBuf::from);
	let body = render_element_to_string(page());
	// The first frame is lettered by hand: the Latin core of skribble Noto is
	// inlined, and the full font only loads for other characters.
	let fonts = web_font::head_html(Some(FONT_FILE), None);
	let stack = web_font::FONT_STACK;
	let page = format!(
		"<!doctype html><html lang=\"en\"><head><meta charset=\"utf-8\"><meta name=\"viewport\" \
		 content=\"width=device-width, initial-scale=1\"><title>skribble charts for \
		 leptoskit</title>{fonts}<style>{PAGE_CSS}body \
		 *{{font-family:{stack}}}</style></head><body>{body}</body></html>"
	);
	std::fs::write(&path, page)?;
	std::fs::copy(
		PathBuf::from(FONT_DIR).join(FONT_FILE),
		path.with_file_name(FONT_FILE),
	)?;
	println!("wrote {}", path.display());
	Ok(())
}

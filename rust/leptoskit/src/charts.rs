//! Hand-drawn financial charts: candlesticks, OHLC bars, lines, areas,
//! volume bars, and technical overlays.
//!
//! The drawing comes from [`skribble_core::charts`], so a seed wobbles the
//! same as skribble's Flutter and Jaspr charts. These components size the ink,
//! lay out bar labels, and describe each chart for assistive technology.
//! Charts take an explicit `width` and `height` in logical pixels, so candle
//! bodies and wicks keep the exact positions the data gives them. A parent
//! with less room, such as a phone, scales the whole chart down.
//!
//! Every chart is ruled at round values. Set `show_prices` on a price chart, or
//! `show_values` on a line or bar chart, to write them beside it.
//!
//! | Component                                           | Draws                                                  |
//! | --------------------------------------------------- | ------------------------------------------------------ |
//! | [`WiredCandlestickChart`](fn@WiredCandlestickChart) | Candles, OHLC bars, lines, areas, volume, and overlays |
//! | [`WiredLineChart`](fn@WiredLineChart)               | A hand-drawn line through values or points             |
//! | [`WiredBarChart`](fn@WiredBarChart)                 | Labelled bars growing from zero                        |
//!
//! [`indicators`] has `sma`, `ema`, `bollinger`, `rsi`, and `macd`, and
//! [`geometry`] maps prices and indices to pixels for callers that need the
//! same coordinates.

use leptoskit::native::Element;
use leptoskit::native::Role;
use leptoskit::prelude::*;
use leptoskit::yoga::Dimension;
use skribble_core::Canvas;
use skribble_core::FillStyle;
use skribble_core::Ink;
use skribble_core::InkShape;
use skribble_core::Theme;
use skribble_core::Tone;
pub use skribble_core::charts::AxisTick;
use skribble_core::charts::BarChart;
pub use skribble_core::charts::Candle;
use skribble_core::charts::CandlestickChart;
pub use skribble_core::charts::ChartTheme;
use skribble_core::charts::LineChart;
pub use skribble_core::charts::LineSeries;
pub use skribble_core::charts::Overlay;
pub use skribble_core::charts::SeriesKind;
pub use skribble_core::charts::geometry;
pub use skribble_core::charts::indicators;

use crate::ink::frame;
use crate::ink::tone_class;
use crate::ink::vectors;
use crate::ink::with_class;

/// The height of a value written beside a chart.
const LABEL_HEIGHT: f32 = 20.0;

/// A hand-drawn price chart: candlesticks, OHLC bars, a line, or an area.
///
/// Candles are drawn in the order given. Rising candles use
/// [`ChartTheme::rise`], falling ones [`ChartTheme::fall`], and every body
/// keeps its exact open, high, low, and close positions; only the texture
/// wobbles. Volume, moving averages, and Bollinger Bands are optional.
///
/// The drawing paints with the element's text colour and follows the host's
/// light or dark appearance. Give it a `label` to make it an image for
/// assistive technology; without one it is decorative.
///
/// # Panics
///
/// Panics when `width` or `height` is not a positive, finite number, or when
/// an overlay's period is zero. These are mistakes in the layout or settings
/// rather than something to recover from.
///
/// ```
/// use leptoskit::prelude::*;
/// use leptoskit_skribble::charts::Candle;
/// use leptoskit_skribble::charts::Overlay;
/// use leptoskit_skribble::charts::WiredCandlestickChart;
///
/// let candles = vec![
/// 	Candle::new(1, 10.0, 12.0, 9.0, 11.0, 100.0),
/// 	Candle::new(2, 11.0, 13.0, 10.0, 12.0, 120.0),
/// ];
/// let chart = WiredCandlestickChart::builder()
/// 	.candles(candles)
/// 	.width(320.0)
/// 	.height(200.0)
/// 	.overlays(vec![Overlay::Sma(2)])
/// 	.show_volume(true)
/// 	.label("Price in US dollars")
/// 	.build();
/// assert!(chart.validate().is_ok());
/// ```
#[component]
pub fn WiredCandlestickChart(
	/// The intervals to draw, usually oldest first.
	candles: Vec<Candle>,
	/// Width in logical pixels, and the most it takes: a narrower parent scales
	/// the whole chart down.
	width: f32,
	/// Height in logical pixels.
	height: f32,
	/// Candles, OHLC bars, a line, or an area.
	#[prop(optional)]
	kind: SeriesKind,
	/// Technical overlays drawn over the price series.
	#[prop(optional)]
	overlays: Vec<Overlay>,
	/// Draws volume bars below the price pane.
	#[prop(optional)]
	show_volume: bool,
	/// Writes the round prices in a gutter on the right, inside `width`, and
	/// marks the last close with a dashed line and its price on a slip.
	#[prop(optional)]
	show_prices: bool,
	/// Chooses the wobble. The same seed always draws the same chart.
	#[prop(default = 1)]
	seed: i64,
	/// The colours and line weight to draw with.
	#[prop(default = ChartTheme::SKRIBBLE)]
	theme: ChartTheme,
	/// Names the chart for assistive technology. Without one the chart is
	/// decorative.
	#[prop(optional, into)]
	label: Option<String>,
	/// Extra Tailwind classes.
	#[prop(optional, into)]
	class: Option<String>,
) -> Element {
	assert!(
		width.is_finite() && width > 0.0 && height.is_finite() && height > 0.0,
		"a chart needs a positive, finite size, found {width} by {height}"
	);

	let chart = CandlestickChart {
		candles,
		kind,
		overlays,
		show_volume,
		show_latest_price: show_prices,
		seed,
		theme,
	};
	let axis = show_prices.then(|| {
		let ticks = chart.price_ticks(width, height);
		let latest = chart.latest_price(width, height);
		let wash = match chart.latest_rises() {
			Some(false) => theme.fall_wash,
			_ => theme.rise_wash,
		};
		Axis {
			ticks: ticks.unwrap_or_else(|error| panic!("{error}")),
			latest: latest
				.unwrap_or_else(|error| panic!("{error}"))
				.map(|price| (price, wash)),
			theme,
		}
	});
	let plot = plot_width(axis.as_ref(), width);
	let drawing = chart
		.drawing(plot, height)
		.unwrap_or_else(|error| panic!("{error}"));
	let chart = framed(vectors(&drawing), axis, width, height);
	let chart = accessible(chart, label);
	with_class(chart, class)
}

/// A hand-drawn line chart over values or explicit points.
///
/// A [`LineSeries::Values`] series plots one value per evenly spaced slot; a
/// [`LineSeries::Points`] series plots each point at its own coordinates.
/// Non-finite values are skipped, leaving a gap in the line. Give it a `label`
/// to make it an image for assistive technology; without one it is
/// decorative.
///
/// # Panics
///
/// Panics when `width` or `height` is not a positive, finite number.
///
/// ```
/// use leptoskit::prelude::*;
/// use leptoskit_skribble::charts::WiredLineChart;
///
/// let chart = WiredLineChart::builder()
/// 	.series(vec![1.0, 3.0, 2.0, 5.0])
/// 	.width(240.0)
/// 	.height(120.0)
/// 	.label("Revenue")
/// 	.build();
/// assert!(chart.validate().is_ok());
/// ```
#[component]
pub fn WiredLineChart(
	/// The values or points to draw.
	#[prop(into)]
	series: LineSeries,
	/// Width in logical pixels, and the most it takes: a narrower parent scales
	/// the whole chart down.
	width: f32,
	/// Height in logical pixels.
	height: f32,
	/// Writes the round values in a gutter on the right, inside `width`.
	#[prop(optional)]
	show_values: bool,
	/// Chooses the wobble. The same seed always draws the same chart.
	#[prop(default = 1)]
	seed: i64,
	/// The colours and line weight to draw with.
	#[prop(default = ChartTheme::SKRIBBLE)]
	theme: ChartTheme,
	/// Names the chart for assistive technology. Without one the chart is
	/// decorative.
	#[prop(optional, into)]
	label: Option<String>,
	/// Extra Tailwind classes.
	#[prop(optional, into)]
	class: Option<String>,
) -> Element {
	assert!(
		width.is_finite() && width > 0.0 && height.is_finite() && height > 0.0,
		"a chart needs a positive, finite size, found {width} by {height}"
	);

	let chart = LineChart {
		series,
		seed,
		theme,
	};
	let axis = show_values.then(|| Axis {
		ticks: chart
			.value_ticks(width, height)
			.unwrap_or_else(|error| panic!("{error}")),
		latest: None,
		theme,
	});
	let plot = plot_width(axis.as_ref(), width);
	let drawing = chart
		.drawing(plot, height)
		.unwrap_or_else(|error| panic!("{error}"));
	let chart = framed(vectors(&drawing), axis, width, height);
	let chart = accessible(chart, label);
	with_class(chart, class)
}

/// A hand-drawn bar chart with a label under every bar.
///
/// Bars grow from zero; positive values use [`ChartTheme::rise`] and negative
/// ones [`ChartTheme::fall`]. The labels sit in a row below the plot, so the
/// component is `height` plus one text line tall. Give it a `label` to make it
/// an image for assistive technology; without one it is decorative.
///
/// # Panics
///
/// Panics when `width` or `height` is not a positive, finite number.
///
/// ```
/// use leptoskit::prelude::*;
/// use leptoskit_skribble::charts::WiredBarChart;
///
/// let chart = WiredBarChart::builder()
/// 	.bars(vec![("Mon".to_owned(), 4.0), ("Tue".to_owned(), -1.0)])
/// 	.width(240.0)
/// 	.height(140.0)
/// 	.label("Weekday change")
/// 	.build();
/// assert!(chart.validate().is_ok());
/// ```
#[component]
pub fn WiredBarChart(
	/// Bars as `(label, value)` pairs, drawn left to right.
	bars: Vec<(String, f64)>,
	/// Width in logical pixels, and the most it takes: a narrower parent scales
	/// the whole chart down.
	width: f32,
	/// Height in logical pixels, before the label row.
	height: f32,
	/// Writes the round values in a gutter on the right, inside `width`.
	#[prop(optional)]
	show_values: bool,
	/// Chooses the wobble. The same seed always draws the same chart.
	#[prop(default = 1)]
	seed: i64,
	/// The colours and line weight to draw with.
	#[prop(default = ChartTheme::SKRIBBLE)]
	theme: ChartTheme,
	/// Names the chart for assistive technology. Without one the chart is
	/// decorative.
	#[prop(optional, into)]
	label: Option<String>,
	/// Extra Tailwind classes.
	#[prop(optional, into)]
	class: Option<String>,
) -> Element {
	assert!(
		width.is_finite() && width > 0.0 && height.is_finite() && height > 0.0,
		"a chart needs a positive, finite size, found {width} by {height}"
	);

	let chart = BarChart { bars, seed, theme };
	let axis = show_values.then(|| Axis {
		ticks: chart
			.value_ticks(width, height)
			.unwrap_or_else(|error| panic!("{error}")),
		latest: None,
		theme,
	});
	let plot = plot_width(axis.as_ref(), width);
	let drawing = chart
		.drawing(plot, height)
		.unwrap_or_else(|error| panic!("{error}"));
	let plot_view = framed(vectors(&drawing), axis, width, height);
	let labels = View()
		.class("flex-1 flex-row")
		.children(chart.labels().map(|label| {
			Text(label.to_owned()).class("flex-1 text-center text-xs overflow-hidden")
		}))
		// The labels stand under the bars, inside the plot's own padding.
		.class("px-2");
	let gutter = View().with_style(|style| style.width = Dimension::Points(width - plot));
	let chart_view = View()
		.class("flex-col")
		.child(plot_view)
		.child(
			View()
				.class("flex-row w-full pt-1")
				.child(labels)
				.child(gutter),
		)
		.with_style(|style| {
			style.width = Dimension::Points(width);
			style.max_width = Dimension::Percent(1.0);
		});
	let chart_view = accessible(chart_view, label);
	with_class(chart_view, class)
}

/// The values written beside a chart.
struct Axis {
	ticks: Vec<AxisTick>,
	/// The latest value, on a slip of this colour.
	latest: Option<(AxisTick, Tone)>,
	theme: ChartTheme,
}

impl Axis {
	/// The room its longest label takes.
	fn width(&self) -> f32 {
		let latest = self.latest.iter().map(|(tick, _)| tick);
		let longest = self
			.ticks
			.iter()
			.chain(latest)
			.map(|tick| tick.label.chars().count())
			.max()
			.unwrap_or(0);
		longest as f32 * 8.0 + 16.0
	}

	/// The labels, beside a chart `height` high. They follow the plot when it
	/// is scaled down, and keep their own size.
	fn labels(self, height: f32) -> Element {
		let Self {
			ticks,
			latest,
			theme,
		} = self;
		let at = |label: Element, tick: &AxisTick| {
			label
				.class("absolute left-0 right-1 flex-row items-center px-1.5")
				.with_style(|style| {
					style.height = Dimension::Points(LABEL_HEIGHT);
					style.inset.top = Dimension::Percent(tick.y as f32 / height);
					style.margin.top = Dimension::Points(-LABEL_HEIGHT / 2.0);
				})
		};
		let text = |tick: &AxisTick| Text(tick.label.clone()).class("text-[13px]");
		// The slip takes the place of the labels it would cover.
		let clear = |tick: &&AxisTick| {
			latest
				.as_ref()
				.is_none_or(|(latest, _)| (latest.y - tick.y).abs() >= f64::from(LABEL_HEIGHT))
		};
		let slip = latest.as_ref().map(|(tick, wash)| {
			let pen = Theme {
				stroke_width: theme.stroke_width,
				..Theme::SKRIBBLE
			};
			let ink = Ink::outline(
				InkShape::RoundedRectangle { radius: 5.0 },
				Canvas::new(48.0, f64::from(LABEL_HEIGHT)).inset(1.0),
				1,
				pen,
			)
			.outlined(theme.outline.unwrap_or(theme.foreground))
			.filled(FillStyle::Solid, *wash);
			let slip = View()
				.class(tone_class("text", ink.content_tone()))
				.child(frame(&ink))
				.child(text(tick));
			at(slip, tick)
		});
		View()
			.class("relative")
			.class(tone_class("text", theme.foreground))
			.aria_hidden(true)
			.children(
				ticks
					.iter()
					.filter(clear)
					.map(|tick| at(View().child(text(tick)), tick)),
			)
			.children(slip)
	}
}

/// The width that `axis` leaves for a chart's drawing.
fn plot_width(axis: Option<&Axis>, width: f32) -> f32 {
	axis.map_or(width, |axis| (width - axis.width()).max(1.0))
}

/// `ink` at the chart's size, or as wide as its parent and as much lower where
/// there is less room, with corners like a card's and `axis` on its right.
fn framed(ink: Vec<Element>, axis: Option<Axis>, width: f32, height: f32) -> Element {
	let plot_width = plot_width(axis.as_ref(), width);
	let plot = View().children(ink);
	let scaled = |element: Element, width: f32| {
		element
			.class("overflow-hidden rounded-[10px]")
			.with_style(|style| {
				style.width = Dimension::Points(width);
				style.max_width = Dimension::Percent(1.0);
			})
	};
	let Some(axis) = axis else {
		return scaled(plot, width)
			.with_style(|style| style.aspect_ratio = Some(plot_width / height));
	};
	let paper = tone_class("bg", axis.theme.background);
	let gutter = axis
		.labels(height)
		.with_style(|style| style.width = Dimension::Points(width - plot_width));
	let plot = plot
		.class("flex-1 min-w-0")
		.with_style(|style| style.aspect_ratio = Some(plot_width / height));
	scaled(View().class("flex-row").class(paper), width)
		.child(plot)
		.child(gutter)
}

fn accessible(element: Element, label: Option<String>) -> Element {
	match label {
		Some(label) => element.role(Role::Img).aria_label(label),
		None => element.aria_hidden(true),
	}
}

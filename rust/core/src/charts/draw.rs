//! Whole charts, drawn at an explicit size.

use std::fmt;

use skribble_rough::FillStyle;
use skribble_rough::Point;

use crate::InkDrawing;
use crate::Palette;
use crate::Tone;
use crate::charts::ChartTheme;
use crate::charts::data::Candle;
use crate::charts::data::LineSeries;
use crate::charts::data::Overlay;
use crate::charts::data::SeriesKind;
use crate::charts::geometry::ChartGeometry;
use crate::charts::geometry::LinearScale;
use crate::charts::geometry::PriceScale;
use crate::charts::geometry::Rect;
use crate::charts::geometry::padded_range;
use crate::charts::geometry::price_range;
use crate::charts::geometry::values_range;
use crate::charts::indicators;
use crate::charts::ink::ChartInk;
use crate::charts::ink::LAYER_GRID;
use crate::charts::ink::LAYER_MARK;
use crate::charts::ink::SKETCH_WEIGHT;
use crate::charts::ticks::AxisTick;
use crate::charts::ticks::axis_ticks;
use crate::charts::ticks::axis_value;
use crate::colorway::Rgba;
use crate::colorway::mix;
use crate::colorway::night_tint;

/// The narrowest candle or bar with room for its own outline.
const ROOMY: f64 = 6.0;

/// The width of a chart's own line.
const LINE_WIDTH: f32 = 2.6;

/// The width of the overlays drawn over a price.
const OVERLAY_WIDTH: f32 = 2.2;

/// The widest line of an OHLC bar.
const BAR_WIDTH: f64 = 2.6;

/// How much of an overlay's colour soaks into the paper between its bands.
const BAND_TINT: f64 = 0.13;

/// The length of a dash that marks the latest price, and of the gap after it.
const DASH: (f64, f64) = (6.0, 5.0);

/// The least room between two values for a dot on each of them.
const DOT_ROOM: f64 = 16.0;

/// How strongly the pen that hatches a rising candle covers its marker, of 255.
const HATCH_ALPHA: u8 = 0xb3;

/// A chart was asked to draw at a size that is not a positive, finite number.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct ChartSizeError {
	/// The width given.
	pub width: f32,
	/// The height given.
	pub height: f32,
}

impl fmt::Display for ChartSizeError {
	fn fmt(&self, formatter: &mut fmt::Formatter<'_>) -> fmt::Result {
		write!(
			formatter,
			"a chart needs a positive, finite size, found {} by {}",
			self.width, self.height
		)
	}
}

impl std::error::Error for ChartSizeError {}

fn check_size(width: f32, height: f32) -> Result<(), ChartSizeError> {
	if width.is_finite() && width > 0.0 && height.is_finite() && height > 0.0 {
		Ok(())
	} else {
		Err(ChartSizeError { width, height })
	}
}

/// A hand-drawn price chart: candlesticks, OHLC bars, a line, or an area.
///
/// Candles are drawn in the order given. Rising candles use
/// [`ChartTheme::rise`], falling ones [`ChartTheme::fall`], and every body
/// keeps its exact open, high, low, and close positions; only the texture
/// wobbles. Volume, moving averages, and Bollinger Bands are optional.
///
/// ```
/// use skribble_core::charts::Candle;
/// use skribble_core::charts::CandlestickChart;
/// use skribble_core::charts::Overlay;
///
/// let chart = CandlestickChart {
/// 	overlays: vec![Overlay::Sma(2)],
/// 	show_volume: true,
/// 	..CandlestickChart::new(vec![
/// 		Candle::new(1, 10.0, 12.0, 9.0, 11.0, 100.0),
/// 		Candle::new(2, 11.0, 13.0, 10.0, 12.0, 120.0),
/// 	])
/// };
/// let drawing = chart.drawing(320.0, 200.0).expect("a positive size");
/// assert!(!drawing.is_empty());
/// ```
#[derive(Debug, Clone, PartialEq)]
pub struct CandlestickChart {
	/// The intervals to draw, usually oldest first. Candles with a non-finite
	/// price are skipped.
	pub candles: Vec<Candle>,
	/// Candles, OHLC bars, a line, or an area.
	pub kind: SeriesKind,
	/// Technical overlays drawn over the price series.
	pub overlays: Vec<Overlay>,
	/// Draws volume bars below the price pane.
	pub show_volume: bool,
	/// Marks the last close with a dashed line across the price pane, and with
	/// a dot at the end of a line or an area. [`Self::latest_price`] says where
	/// to write its price.
	pub show_latest_price: bool,
	/// Chooses the wobble. The same seed always draws the same chart.
	pub seed: i64,
	/// The colours and line weight to draw with.
	pub theme: ChartTheme,
}

impl CandlestickChart {
	/// Candlesticks for `candles`, with no overlays or volume.
	pub fn new(candles: Vec<Candle>) -> Self {
		Self {
			candles,
			kind: SeriesKind::default(),
			overlays: Vec::new(),
			show_volume: false,
			show_latest_price: false,
			seed: 1,
			theme: ChartTheme::SKRIBBLE,
		}
	}

	/// The round prices ruled across the chart, from the lowest up, for a
	/// renderer to write beside a drawing of the same size.
	///
	/// ```
	/// use skribble_core::charts::Candle;
	/// use skribble_core::charts::CandlestickChart;
	///
	/// let chart = CandlestickChart::new(vec![Candle::new(1, 10.0, 12.0, 9.0, 11.0, 100.0)]);
	/// let ticks = chart.price_ticks(320.0, 200.0).expect("a positive size");
	/// let labels: Vec<&str> = ticks.iter().map(|tick| tick.label.as_str()).collect();
	/// assert_eq!(labels, ["9", "10", "11", "12"]);
	/// ```
	///
	/// # Errors
	///
	/// [`ChartSizeError`] when `width` or `height` is not a positive, finite
	/// number.
	///
	/// # Panics
	///
	/// Panics when an overlay's period is zero.
	pub fn price_ticks(&self, width: f32, height: f32) -> Result<Vec<AxisTick>, ChartSizeError> {
		check_size(width, height)?;
		let layout = self.layout(width, height);
		Ok(layout.ticks())
	}

	/// The last close and where it stands, or nothing without a candle. It is
	/// written at most one decimal finer than [`Self::price_ticks`].
	///
	/// # Errors
	///
	/// [`ChartSizeError`] when `width` or `height` is not a positive, finite
	/// number.
	///
	/// # Panics
	///
	/// Panics when an overlay's period is zero.
	pub fn latest_price(
		&self,
		width: f32,
		height: f32,
	) -> Result<Option<AxisTick>, ChartSizeError> {
		check_size(width, height)?;
		let layout = self.layout(width, height);
		let last = layout.candles.last();
		Ok(last.map(|candle| axis_value(&layout.geometry.price, candle.close)))
	}

	/// Whether the last close is marked in the colour of a rise, or nothing
	/// without a candle. A line or an area is drawn in that colour, so it always
	/// is, and candles and bars take the colour of the last one.
	pub fn latest_rises(&self) -> Option<bool> {
		let last = self.candles.iter().rfind(|candle| candle.is_finite())?;
		let line = matches!(self.kind, SeriesKind::Line | SeriesKind::Area);
		Some(line || last.is_bullish())
	}

	fn layout(&self, width: f32, height: f32) -> PriceLayout {
		let candles: Vec<Candle> = self
			.candles
			.iter()
			.copied()
			.filter(Candle::is_finite)
			.collect();
		let closes: Vec<f64> = candles.iter().map(|candle| candle.close).collect();
		let overlays = overlay_lines(&self.overlays, &closes, self.theme);
		let bounds = overlays
			.iter()
			.flat_map(|overlay| &overlay.lines)
			.fold(price_range(&candles), |bounds, line| {
				extend_bounds(bounds, &line.values)
			});
		let (min, max) = bounds.map_or((0.0, 1.0), |(min, max)| padded_range(min, max, 0.06));
		let geometry = ChartGeometry::new(
			f64::from(width),
			f64::from(height),
			candles.len(),
			min,
			max,
			self.show_volume,
		);
		PriceLayout {
			candles,
			overlays,
			geometry,
		}
	}

	/// The chart drawn on a `width` by `height` canvas.
	///
	/// # Errors
	///
	/// [`ChartSizeError`] when `width` or `height` is not a positive, finite
	/// number.
	///
	/// # Panics
	///
	/// Panics when an overlay's period is zero.
	pub fn drawing(&self, width: f32, height: f32) -> Result<InkDrawing, ChartSizeError> {
		check_size(width, height)?;
		let Self {
			kind,
			show_volume,
			show_latest_price,
			seed,
			theme,
			..
		} = *self;
		let layout = self.layout(width, height);
		let PriceLayout {
			candles,
			overlays,
			geometry,
		} = &layout;

		let mut ink = ChartInk::new(width, height);
		ink.background(theme.background);
		draw_rules(&mut ink, geometry.plot, &layout.ticks(), theme);
		for overlay in overlays {
			draw_band(&mut ink, overlay, geometry, theme);
		}
		if show_volume {
			draw_volume(&mut ink, candles, geometry, theme, seed);
		}
		match kind {
			SeriesKind::Candles | SeriesKind::Ohlc => {
				draw_candles(&mut ink, candles, geometry, theme, seed, kind);
			}
			SeriesKind::Line | SeriesKind::Area => {
				draw_close_series(&mut ink, candles, geometry, theme, seed, kind);
			}
		}
		if show_latest_price {
			draw_latest(&mut ink, candles, geometry, theme, seed, kind);
		}
		let lines = overlays.iter().flat_map(|overlay| &overlay.lines);
		for (index, line) in lines.enumerate() {
			draw_values(
				&mut ink,
				&line.values,
				geometry,
				line.tone,
				line.width,
				seed.wrapping_add(index as i64 * 31),
				theme.roughness,
			);
		}
		Ok(ink.finish())
	}
}

/// A hand-drawn line chart over values or explicit points.
///
/// A [`LineSeries::Values`] series plots one value per evenly spaced slot; a
/// [`LineSeries::Points`] series plots each point at its own coordinates.
/// Non-finite values are skipped, leaving a gap in the line.
///
/// ```
/// use skribble_core::charts::LineChart;
///
/// let chart = LineChart::new(vec![1.0, 3.0, 2.0, 5.0]);
/// assert!(chart.drawing(240.0, 120.0).is_ok());
/// assert!(chart.drawing(0.0, 120.0).is_err());
/// ```
#[derive(Debug, Clone, PartialEq)]
pub struct LineChart {
	/// The values or points to draw.
	pub series: LineSeries,
	/// Chooses the wobble. The same seed always draws the same chart.
	pub seed: i64,
	/// The colours and line weight to draw with.
	pub theme: ChartTheme,
}

impl LineChart {
	/// A line through `series`.
	pub fn new(series: impl Into<LineSeries>) -> Self {
		Self {
			series: series.into(),
			seed: 1,
			theme: ChartTheme::SKRIBBLE,
		}
	}

	/// The round values ruled across the chart, from the lowest up, for a
	/// renderer to write beside a drawing of the same size.
	///
	/// # Errors
	///
	/// [`ChartSizeError`] when `width` or `height` is not a positive, finite
	/// number.
	pub fn value_ticks(&self, width: f32, height: f32) -> Result<Vec<AxisTick>, ChartSizeError> {
		check_size(width, height)?;
		let plot = ChartGeometry::plot_only(f64::from(width), f64::from(height));
		let scale = self.scale(plot);
		Ok(scale.map_or_else(Vec::new, |scale| axis_ticks(&scale)))
	}

	/// The values the line covers, over the height of `plot`.
	fn scale(&self, plot: Rect) -> Option<PriceScale> {
		let range = match &self.series {
			LineSeries::Values(values) => values_range(values),
			LineSeries::Points(points) => {
				let heights: Vec<f64> = points
					.iter()
					.filter(|(x, y)| x.is_finite() && y.is_finite())
					.map(|(_, y)| *y)
					.collect();
				values_range(&heights)
			}
		};
		let (min, max) = range?;
		let (min, max) = padded_range(min, max, 0.06);
		Some(PriceScale::new(min, max, plot.y, plot.bottom()))
	}

	/// The chart drawn on a `width` by `height` canvas.
	///
	/// # Errors
	///
	/// [`ChartSizeError`] when `width` or `height` is not a positive, finite
	/// number.
	pub fn drawing(&self, width: f32, height: f32) -> Result<InkDrawing, ChartSizeError> {
		check_size(width, height)?;
		let Self { seed, theme, .. } = *self;
		let mut ink = ChartInk::new(width, height);
		ink.background(theme.background);
		let plot = ChartGeometry::plot_only(f64::from(width), f64::from(height));
		let scale = self.scale(plot);
		if let Some(scale) = &scale {
			draw_rules(&mut ink, plot, &axis_ticks(scale), theme);
		}
		draw_rule(&mut ink, plot, plot.bottom(), theme.grid);

		match &self.series {
			LineSeries::Values(values) => {
				let (min, max) = scale.map_or((0.0, 1.0), |scale| (scale.min, scale.max));
				let geometry = ChartGeometry::new(
					f64::from(width),
					f64::from(height),
					values.len(),
					min,
					max,
					false,
				);
				draw_values(
					&mut ink,
					&values.iter().copied().map(Some).collect::<Vec<_>>(),
					&geometry,
					theme.rise,
					LINE_WIDTH,
					seed,
					theme.roughness,
				);
				let points: Vec<Point> = values
					.iter()
					.enumerate()
					.filter(|(_, value)| value.is_finite())
					.map(|(index, value)| {
						Point::new(geometry.index.x(index as f64), geometry.price.y(*value))
					})
					.collect();
				draw_dots(&mut ink, &points, theme, seed);
			}
			LineSeries::Points(points) => {
				let finite: Vec<(f64, f64)> = points
					.iter()
					.copied()
					.filter(|(x, y)| x.is_finite() && y.is_finite())
					.collect();
				if let (Some((x_min, x_max)), Some(y_scale)) = (
					values_range(&finite.iter().map(|(x, _)| *x).collect::<Vec<_>>()),
					scale,
				) {
					let (x_min, x_max) = padded_range(x_min, x_max, 0.04);
					let x_scale = LinearScale::new(x_min, x_max, plot.x, plot.right());
					let mapped: Vec<Point> = finite
						.iter()
						.map(|(x, y)| Point::new(x_scale.position(*x), y_scale.y(*y)))
						.collect();
					draw_line_runs(
						&mut ink,
						&mapped,
						theme.rise,
						LINE_WIDTH,
						seed,
						theme.roughness,
					);
					draw_dots(&mut ink, &mapped, theme, seed);
				}
			}
		}
		Ok(ink.finish())
	}
}

/// A hand-drawn bar chart.
///
/// Bars grow from zero; positive values use [`ChartTheme::rise`] and negative
/// ones [`ChartTheme::fall`]. Bars with a non-finite value are skipped. The
/// labels are not drawn: lay them out under the plot as text, one per slot,
/// from [`BarChart::labels`].
///
/// ```
/// use skribble_core::charts::BarChart;
///
/// let chart = BarChart::new(vec![("Mon".to_owned(), 4.0), ("Tue".to_owned(), -1.0)]);
/// assert_eq!(chart.labels().collect::<Vec<_>>(), ["Mon", "Tue"]);
/// assert!(chart.drawing(240.0, 140.0).is_ok());
/// ```
#[derive(Debug, Clone, PartialEq)]
pub struct BarChart {
	/// Bars as `(label, value)` pairs, drawn left to right.
	pub bars: Vec<(String, f64)>,
	/// Chooses the wobble. The same seed always draws the same chart.
	pub seed: i64,
	/// The colours and line weight to draw with.
	pub theme: ChartTheme,
}

impl BarChart {
	/// Bars for `bars`, as `(label, value)` pairs.
	pub fn new(bars: Vec<(String, f64)>) -> Self {
		Self {
			bars,
			seed: 1,
			theme: ChartTheme::SKRIBBLE,
		}
	}

	/// The labels of the bars that are drawn, left to right, one per slot.
	pub fn labels(&self) -> impl Iterator<Item = &str> {
		self.bars
			.iter()
			.filter(|(_, value)| value.is_finite())
			.map(|(label, _)| label.as_str())
	}

	/// The round values ruled across the plot, from the lowest up, for a
	/// renderer to write beside a drawing of the same size.
	///
	/// # Errors
	///
	/// [`ChartSizeError`] when `width` or `height` is not a positive, finite
	/// number.
	pub fn value_ticks(&self, width: f32, height: f32) -> Result<Vec<AxisTick>, ChartSizeError> {
		check_size(width, height)?;
		let plot = ChartGeometry::plot_only(f64::from(width), f64::from(height));
		Ok(axis_ticks(&self.scale(plot)))
	}

	/// The values of the bars that are drawn, left to right.
	fn values(&self) -> impl Iterator<Item = f64> {
		self.bars
			.iter()
			.map(|(_, value)| *value)
			.filter(|value| value.is_finite())
	}

	/// The values the bars cover, with zero, over the height of `plot`.
	fn scale(&self, plot: Rect) -> PriceScale {
		let (min, max) = self.values().fold((0.0_f64, 0.0_f64), |(min, max), value| {
			(min.min(value), max.max(value))
		});
		let (min, max) = padded_range(min, max, 0.04);
		PriceScale::new(min, max, plot.y, plot.bottom())
	}

	/// The plot drawn on a `width` by `height` canvas, without the labels.
	///
	/// # Errors
	///
	/// [`ChartSizeError`] when `width` or `height` is not a positive, finite
	/// number.
	pub fn drawing(&self, width: f32, height: f32) -> Result<InkDrawing, ChartSizeError> {
		check_size(width, height)?;
		let Self { seed, theme, .. } = *self;
		let values: Vec<f64> = self.values().collect();
		let plot = ChartGeometry::plot_only(f64::from(width), f64::from(height));
		let price = self.scale(plot);
		let baseline = price.y(0.0);
		let slot = if values.is_empty() {
			0.0
		} else {
			plot.width / values.len() as f64
		};
		let bar_width = (slot * 0.64).max(0.8);

		let mut ink = ChartInk::new(width, height);
		ink.background(theme.background);
		let mut ticks = axis_ticks(&price);
		// Zero has a line of its own.
		ticks.retain(|tick| tick.value != 0.0);
		draw_rules(&mut ink, plot, &ticks, theme);
		draw_rule(
			&mut ink,
			plot,
			baseline,
			theme.outline.unwrap_or(theme.grid),
		);
		for (index, value) in values.iter().enumerate() {
			let x = plot.x + slot * (index as f64 + 0.5);
			let top = price.y(value.max(0.0)).min(baseline);
			let bottom = price.y(value.min(0.0)).max(baseline);
			let height = (bottom - top).max(0.75);
			draw_body(
				&mut ink,
				Rect::new(x - bar_width / 2.0, top, bar_width, height),
				*value >= 0.0,
				true,
				theme,
				seed.wrapping_add(index as i64 * 7919),
			);
		}
		Ok(ink.finish())
	}
}

/// A price chart's data, and where each part of it stands.
struct PriceLayout {
	candles: Vec<Candle>,
	overlays: Vec<OverlayLines>,
	geometry: ChartGeometry,
}

impl PriceLayout {
	fn ticks(&self) -> Vec<AxisTick> {
		// A chart without a candle has no prices to write.
		if self.candles.is_empty() {
			return Vec::new();
		}
		axis_ticks(&self.geometry.price)
	}
}

/// One overlay's lines. The space between the first and the last line of a
/// `band` is tinted.
struct OverlayLines {
	lines: Vec<OverlayLine>,
	band: bool,
}

/// One overlay line resolved against the theme.
struct OverlayLine {
	values: Vec<Option<f64>>,
	tone: Tone,
	width: f32,
}

fn overlay_lines(overlays: &[Overlay], closes: &[f64], theme: ChartTheme) -> Vec<OverlayLines> {
	let mut resolved = Vec::new();
	for (index, overlay) in overlays.iter().enumerate() {
		let tone = theme.indicator(index);
		let line = |values, width| OverlayLine {
			values,
			tone,
			width,
		};
		resolved.push(match *overlay {
			Overlay::Sma(period) => OverlayLines {
				lines: vec![line(indicators::sma(closes, period), OVERLAY_WIDTH)],
				band: false,
			},
			Overlay::Ema(period) => OverlayLines {
				lines: vec![line(indicators::ema(closes, period), OVERLAY_WIDTH)],
				band: false,
			},
			Overlay::Bollinger { period, deviations } => {
				let bands = indicators::bollinger(closes, period, deviations);
				OverlayLines {
					lines: vec![
						line(bands.upper, OVERLAY_WIDTH * 0.7),
						line(bands.middle, OVERLAY_WIDTH),
						line(bands.lower, OVERLAY_WIDTH * 0.7),
					],
					band: true,
				}
			}
		});
	}
	resolved
}

fn extend_bounds(bounds: Option<(f64, f64)>, values: &[Option<f64>]) -> Option<(f64, f64)> {
	let mut bounds = bounds;
	for value in values
		.iter()
		.flatten()
		.copied()
		.filter(|value| value.is_finite())
	{
		bounds = Some(bounds.map_or((value, value), |(min, max)| {
			(min.min(value), max.max(value))
		}));
	}
	bounds
}

/// The ruled lines behind the data, one at each round value.
fn draw_rules(ink: &mut ChartInk, plot: Rect, ticks: &[AxisTick], theme: ChartTheme) {
	for tick in ticks {
		draw_rule(ink, plot, tick.y, theme.grid);
	}
}

/// Tints the paper between the outer lines of an overlay's band.
fn draw_band(
	ink: &mut ChartInk,
	overlay: &OverlayLines,
	geometry: &ChartGeometry,
	theme: ChartTheme,
) {
	let [first, .., last] = overlay.lines.as_slice() else {
		return;
	};
	if !overlay.band {
		return;
	}
	let edges: Vec<(Point, Point)> = first
		.values
		.iter()
		.zip(&last.values)
		.enumerate()
		.filter_map(|(index, (upper, lower))| {
			let x = geometry.index.x(index as f64);
			let at = |value: Option<f64>| {
				value
					.filter(|value| value.is_finite())
					.map(|value| Point::new(x, geometry.price.y(value)))
			};
			Some((at(*upper)?, at(*lower)?))
		})
		.collect();
	if edges.len() < 2 {
		return;
	}
	let there = edges.iter().map(|(upper, _)| *upper);
	let back = edges.iter().rev().map(|(_, lower)| *lower);
	let outline: Vec<Point> = there.chain(back).collect();
	ink.wash(&outline, soaked(first.tone, theme.background, BAND_TINT));
}

/// Marks the last close with a dashed line, and with a dot at the end of a
/// line or an area.
fn draw_latest(
	ink: &mut ChartInk,
	candles: &[Candle],
	geometry: &ChartGeometry,
	theme: ChartTheme,
	seed: i64,
	kind: SeriesKind,
) {
	let Some(last) = candles.last() else { return };
	let y = geometry.price.y(last.close);
	let line = matches!(kind, SeriesKind::Line | SeriesKind::Area);
	let tone = if line || last.is_bullish() {
		theme.rise
	} else {
		theme.fall
	};
	let plot = geometry.plot;
	let (dash, gap) = DASH;
	let mut x = plot.x;
	while x < plot.right() {
		let end = (x + dash).min(plot.right());
		ink.exact_line((x, y), (end, y), tone, 1.3, LAYER_MARK);
		x += dash + gap;
	}
	if let (true, Some(outline)) = (line, theme.outline) {
		ink.dot(
			seed,
			theme.roughness,
			Point::new(geometry.index.x((candles.len() - 1) as f64), y),
			theme.rise_wash,
			(outline, theme.stroke_width),
		);
	}
}

fn draw_rule(ink: &mut ChartInk, plot: Rect, y: f64, tone: Tone) {
	ink.exact_line((plot.x, y), (plot.right(), y), tone, 1.0, LAYER_GRID);
}

/// `tone` at `alpha` of 255.
fn faded(tone: Tone, alpha: u8) -> Tone {
	let fade = |color: Rgba| Rgba { alpha, ..color };
	Tone {
		light: fade(tone.light),
		dark: fade(tone.dark),
	}
}

/// The tint of `wash` that a large area of the chart's `paper` takes.
fn tint(wash: Tone, paper: Tone) -> Tone {
	let on = |paper: Rgba, wash: Rgba| {
		Palette {
			paper,
			..Palette::LIGHT
		}
		.tint(wash)
	};
	Tone {
		light: on(paper.light, wash.light),
		dark: on(paper.dark, wash.dark),
	}
}

/// `amount` of `wash` soaked into the chart's `paper`.
fn soaked(wash: Tone, paper: Tone, amount: f64) -> Tone {
	let on = |paper: Rgba, wash: Rgba| {
		let palette = Palette {
			paper,
			..Palette::LIGHT
		};
		if palette.is_night() {
			night_tint(wash, paper, amount)
		} else {
			mix(wash, paper, amount)
		}
	};
	Tone {
		light: on(paper.light, wash.light),
		dark: on(paper.dark, wash.dark),
	}
}

/// Draws a candle's body or a bar. Direction never rests on hue alone: a
/// falling one is filled in solid, the way a trader's pen does, and a rising
/// one is hatched. Where the ink has no room, hatching would only grey the
/// colour, so a rising one keeps its wash and a falling candle is far darker.
/// A `bar` is far bigger than a candle, and keeps its wash both ways.
fn draw_body(ink: &mut ChartInk, body: Rect, rises: bool, bar: bool, theme: ChartTheme, seed: i64) {
	let build = |generator: &mut skribble_rough::Generator| {
		generator.rectangle(body.x, body.y, body.width, body.height)
	};
	let (tone, wash) = if rises {
		(theme.rise, theme.rise_wash)
	} else {
		(theme.fall, theme.fall_wash)
	};
	let outline = theme.outline.filter(|_| body.width >= ROOMY);
	let (fill, line, hatch) = match outline {
		Some(outline) => (
			Some(wash),
			outline,
			Some((faded(outline, HATCH_ALPHA), 1.2)),
		),
		None if theme.outline.is_some() => {
			(Some(if rises || bar { wash } else { tone }), tone, None)
		}
		None => ((!rises).then_some(tone), tone, Some((tone, SKETCH_WEIGHT))),
	};
	let roughness = theme.roughness;
	ink.shape(
		seed,
		roughness,
		FillStyle::Solid,
		fill,
		0.0,
		Some((line, theme.stroke_width)),
		build,
	);
	if let Some((tone, width)) = hatch.filter(|_| rises) {
		ink.shape(
			seed,
			roughness,
			FillStyle::Hachure,
			Some(tone),
			width,
			None,
			build,
		);
	}
}

/// Marks each value of a line that has room for it with a dot.
fn draw_dots(ink: &mut ChartInk, points: &[Point], theme: ChartTheme, seed: i64) {
	let Some(outline) = theme.outline else { return };
	let roomy = points
		.windows(2)
		.all(|pair| (pair[1].x - pair[0].x).abs() >= DOT_ROOM);
	if points.len() < 2 || !roomy {
		return;
	}
	for (index, point) in points.iter().enumerate() {
		ink.dot(
			seed.wrapping_add(index as i64 * 7919),
			theme.roughness,
			*point,
			theme.rise_wash,
			(outline, theme.stroke_width),
		);
	}
}

fn draw_candles(
	ink: &mut ChartInk,
	candles: &[Candle],
	geometry: &ChartGeometry,
	theme: ChartTheme,
	seed: i64,
	kind: SeriesKind,
) {
	let width = geometry.index.candle_width();
	let pen = if kind == SeriesKind::Ohlc {
		// A bar is all line, so its pen is as wide as the bar has room for.
		let slot = geometry.index.width / geometry.index.count.max(1) as f64;
		(slot * 0.2)
			.min(BAR_WIDTH)
			.max(f64::from(theme.stroke_width)) as f32
	} else {
		theme.stroke_width
	};
	for (index, candle) in candles.iter().enumerate() {
		let x = geometry.index.x(index as f64);
		let tone = if candle.is_bullish() {
			theme.rise
		} else {
			theme.fall
		};
		// A roomy candle is coloured in between ink lines.
		let line = match theme.outline {
			Some(outline) if kind == SeriesKind::Candles && width >= ROOMY => outline,
			_ => tone,
		};
		let shape_seed = seed.wrapping_add(index as i64 * 7919);
		let high = geometry.price.y(candle.high);
		let low = geometry.price.y(candle.low);
		ink.shape(
			shape_seed,
			theme.roughness,
			FillStyle::None,
			None,
			0.0,
			Some((line, pen)),
			|generator| generator.line(x, high, x, low),
		);
		if kind == SeriesKind::Ohlc {
			let open = geometry.price.y(candle.open);
			let close = geometry.price.y(candle.close);
			ink.shape(
				shape_seed.wrapping_add(1),
				theme.roughness,
				FillStyle::None,
				None,
				0.0,
				Some((tone, pen)),
				|generator| generator.line(x - width / 2.0, open, x, open),
			);
			ink.shape(
				shape_seed.wrapping_add(2),
				theme.roughness,
				FillStyle::None,
				None,
				0.0,
				Some((tone, pen)),
				|generator| generator.line(x, close, x + width / 2.0, close),
			);
		} else {
			let open = geometry.price.y(candle.open);
			let close = geometry.price.y(candle.close);
			let top = open.min(close);
			let bottom = open.max(close);
			let body = bottom - top;
			if body < 0.75 {
				ink.shape(
					shape_seed.wrapping_add(1),
					theme.roughness,
					FillStyle::None,
					None,
					0.0,
					Some((line, theme.stroke_width)),
					|generator| generator.line(x - width / 2.0, top, x + width / 2.0, top),
				);
			} else {
				draw_body(
					ink,
					Rect::new(x - width / 2.0, top, width, body),
					candle.is_bullish(),
					false,
					theme,
					shape_seed.wrapping_add(1),
				);
			}
		}
	}
}

fn draw_close_series(
	ink: &mut ChartInk,
	candles: &[Candle],
	geometry: &ChartGeometry,
	theme: ChartTheme,
	seed: i64,
	kind: SeriesKind,
) {
	let points: Vec<Point> = candles
		.iter()
		.enumerate()
		.map(|(index, candle)| {
			Point::new(
				geometry.index.x(index as f64),
				geometry.price.y(candle.close),
			)
		})
		.collect();
	match kind {
		SeriesKind::Area => {
			if points.len() >= 2 {
				let mut polygon = points;
				let left = polygon[0].x;
				let right = polygon[polygon.len() - 1].x;
				polygon.push(Point::new(right, geometry.plot.bottom()));
				polygon.push(Point::new(left, geometry.plot.bottom()));
				ink.wash(&polygon, tint(theme.rise_wash, theme.background));
				ink.shape(
					seed,
					theme.roughness,
					FillStyle::Hachure,
					Some(theme.rise_wash),
					1.0,
					None,
					|generator| generator.polygon(&polygon),
				);
				let line = &polygon[..polygon.len() - 2];
				draw_line_runs(ink, line, theme.rise, LINE_WIDTH, seed, theme.roughness);
			}
		}
		_ => draw_line_runs(ink, &points, theme.rise, LINE_WIDTH, seed, theme.roughness),
	}
}

fn draw_values(
	ink: &mut ChartInk,
	values: &[Option<f64>],
	geometry: &ChartGeometry,
	tone: Tone,
	width: f32,
	seed: i64,
	roughness: f64,
) {
	let mut run: Vec<Point> = Vec::new();
	let mut runs = 0_usize;
	for (index, value) in values.iter().enumerate() {
		match value {
			Some(value) if value.is_finite() => {
				run.push(Point::new(
					geometry.index.x(index as f64),
					geometry.price.y(*value),
				));
			}
			_ => {
				draw_line_runs(
					ink,
					&run,
					tone,
					width,
					seed.wrapping_add(runs as i64 * 13),
					roughness,
				);
				runs += 1;
				run.clear();
			}
		}
	}
	draw_line_runs(
		ink,
		&run,
		tone,
		width,
		seed.wrapping_add(runs as i64 * 13),
		roughness,
	);
}

fn draw_line_runs(
	ink: &mut ChartInk,
	points: &[Point],
	tone: Tone,
	width: f32,
	seed: i64,
	roughness: f64,
) {
	if points.len() >= 2 {
		ink.overlay(seed, roughness, points, tone, width);
	}
}

fn draw_volume(
	ink: &mut ChartInk,
	candles: &[Candle],
	geometry: &ChartGeometry,
	theme: ChartTheme,
	seed: i64,
) {
	let Some(volume) = geometry.volume else {
		return;
	};
	let peak = candles
		.iter()
		.map(|candle| candle.volume)
		.filter(|volume| volume.is_finite())
		.fold(0.0_f64, f64::max);
	if peak <= 0.0 {
		return;
	}
	let width = geometry.index.candle_width() * 0.9;
	for (index, candle) in candles.iter().enumerate() {
		let x = geometry.index.x(index as f64);
		let height = candle.volume / peak * volume.height;
		let top = volume.bottom() - height.max(0.75);
		draw_body(
			ink,
			Rect::new(x - width / 2.0, top, width, height.max(0.75)),
			candle.is_bullish(),
			true,
			theme,
			seed.wrapping_add(index as i64 * 7919),
		);
	}
	draw_rule(
		ink,
		volume,
		volume.bottom(),
		theme.outline.unwrap_or(theme.grid),
	);
}

#[cfg(test)]
mod tests {
	use super::*;
	use crate::InkPaint;
	use crate::InkScaling;

	fn candles() -> Vec<Candle> {
		vec![
			Candle::new(1, 10.0, 12.0, 9.0, 11.0, 100.0),
			Candle::new(2, 11.0, 13.0, 10.0, 12.0, 120.0),
			Candle::new(3, 12.0, 12.5, 10.5, 11.0, 90.0),
		]
	}

	fn tones(drawing: &InkDrawing) -> Vec<Tone> {
		drawing.paths.iter().map(|path| path.paint.tone()).collect()
	}

	#[test]
	fn candles_draw_rises_and_falls_over_paper() {
		let drawing = CandlestickChart::new(candles())
			.drawing(320.0, 200.0)
			.expect("valid");
		let theme = ChartTheme::SKRIBBLE;
		assert_eq!(drawing.scaling, InkScaling::Fit);
		assert_eq!(drawing.paths[0].paint, InkPaint::Fill(theme.background));
		let tones = tones(&drawing);
		// Coloured in with marker between ink lines.
		assert!(tones.contains(&theme.rise_wash));
		assert!(tones.contains(&theme.fall_wash));
		assert!(tones.contains(&theme.outline.expect("ink")));
		assert!(!tones.contains(&theme.rise));
	}

	#[test]
	fn candles_without_room_or_an_outline_draw_in_their_own_colours() {
		let theme = ChartTheme::SKRIBBLE;
		let narrow = CandlestickChart::new(candles())
			.drawing(36.0, 200.0)
			.expect("valid");
		let plain = CandlestickChart {
			theme: ChartTheme {
				outline: None,
				..theme
			},
			..CandlestickChart::new(candles())
		}
		.drawing(320.0, 200.0)
		.expect("valid");
		for drawing in [narrow, plain] {
			let tones = tones(&drawing);
			assert!(tones.contains(&theme.rise));
			assert!(tones.contains(&theme.fall));
			assert!(!tones.contains(&theme.fall_wash));
		}
	}

	#[test]
	fn a_narrow_rising_candle_keeps_its_wash_and_drops_the_hatching() {
		let theme = ChartTheme::SKRIBBLE;
		let drawing = CandlestickChart::new(candles())
			.drawing(36.0, 200.0)
			.expect("valid");
		let tones = tones(&drawing);
		assert!(tones.contains(&theme.rise_wash));
		assert!(!tones.contains(&faded(theme.outline.expect("ink"), HATCH_ALPHA)));
	}

	#[test]
	fn a_rising_candle_is_hatched_and_a_falling_one_is_not() {
		let strokes = |open: f64, close: f64| {
			let candle = Candle::new(1, open, 12.0, 9.0, close, 100.0);
			let drawing = CandlestickChart::new(vec![candle])
				.drawing(320.0, 200.0)
				.expect("valid");
			let hatch = faded(ChartTheme::SKRIBBLE.outline.expect("ink"), HATCH_ALPHA);
			tones(&drawing).contains(&hatch)
		};
		assert!(strokes(10.0, 11.0));
		assert!(!strokes(11.0, 10.0));
	}

	#[test]
	fn a_line_marks_its_values_when_they_have_room() {
		let dots = |values: usize| {
			let drawing = LineChart::new(vec![1.0; values])
				.drawing(320.0, 200.0)
				.expect("valid");
			tones(&drawing).contains(&ChartTheme::SKRIBBLE.rise_wash)
		};
		assert!(dots(8));
		assert!(!dots(60));
	}

	#[test]
	fn overlays_and_volume_add_ink() {
		let plain = CandlestickChart::new(candles())
			.drawing(320.0, 200.0)
			.expect("valid");
		let busy = CandlestickChart {
			overlays: vec![
				Overlay::Sma(2),
				Overlay::Ema(2),
				Overlay::Bollinger {
					period: 2,
					deviations: 2.0,
				},
			],
			show_volume: true,
			..CandlestickChart::new(candles())
		}
		.drawing(320.0, 200.0)
		.expect("valid");
		assert!(busy.paths.len() > plain.paths.len());
		assert!(tones(&busy).contains(&ChartTheme::SKRIBBLE.indicator(0)));
	}

	fn stroke(drawing: &InkDrawing, tone: Tone) -> Option<(&str, f32)> {
		drawing.paths.iter().find_map(|path| match path.paint {
			InkPaint::Stroke { tone: found, width } if found == tone => {
				Some((path.data.as_str(), width))
			}
			_ => None,
		})
	}

	#[test]
	fn every_chart_is_ruled_at_the_values_it_names() {
		let theme = ChartTheme::SKRIBBLE;
		let prices = CandlestickChart::new(candles());
		let line = LineChart::new(vec![12.0, 41.0, 27.0]);
		let points = LineChart::new(vec![(0.0, 12.0), (3.0, 41.0), (4.0, f64::NAN)]);
		let bars = BarChart::new(vec![("Up".to_owned(), 4.0), ("Down".to_owned(), -2.0)]);
		for (drawing, ticks) in [
			(
				prices.drawing(320.0, 200.0),
				prices.price_ticks(320.0, 200.0),
			),
			(line.drawing(320.0, 200.0), line.value_ticks(320.0, 200.0)),
			(
				points.drawing(320.0, 200.0),
				points.value_ticks(320.0, 200.0),
			),
			(bars.drawing(320.0, 200.0), bars.value_ticks(320.0, 200.0)),
		] {
			let (drawing, ticks) = (drawing.expect("valid"), ticks.expect("valid"));
			let (rules, _) = stroke(&drawing, theme.grid).expect("a grid");
			assert!(ticks.len() >= 3, "{ticks:?}");
			for tick in ticks {
				let height = skribble_rough::format_number(tick.y, 2);
				// Zero on a bar chart is drawn in ink instead.
				let ruled = rules.contains(&format!("M 8 {height} L"));
				assert!(ruled || tick.value == 0.0, "{tick:?} in {rules}");
			}
		}
	}

	#[test]
	fn a_chart_without_data_names_no_values() {
		let prices = CandlestickChart::new(Vec::new());
		assert_eq!(prices.price_ticks(320.0, 200.0), Ok(Vec::new()));
		assert_eq!(prices.latest_price(320.0, 200.0), Ok(None));
		assert_eq!(prices.latest_rises(), None);
		assert_eq!(
			LineChart::new(vec![f64::NAN]).value_ticks(320.0, 200.0),
			Ok(Vec::new())
		);
		assert!(prices.price_ticks(0.0, 200.0).is_err());
		assert!(prices.latest_price(0.0, 200.0).is_err());
		assert!(LineChart::new(vec![1.0]).value_ticks(0.0, 1.0).is_err());
		assert!(BarChart::new(Vec::new()).value_ticks(0.0, 1.0).is_err());
	}

	#[test]
	fn the_latest_price_is_dashed_in_the_colour_of_its_candle() {
		let theme = ChartTheme::SKRIBBLE;
		let chart = |count: usize, kind| CandlestickChart {
			show_latest_price: true,
			kind,
			..CandlestickChart::new(candles()[..count].to_vec())
		};
		for (count, tone, label) in [(2, theme.rise, "12.0"), (3, theme.fall, "11.0")] {
			let chart = chart(count, SeriesKind::Candles);
			let drawing = chart.drawing(320.0, 200.0).expect("valid");
			let (dashes, width) = stroke(&drawing, tone).expect("dashes");
			let latest = chart.latest_price(320.0, 200.0).expect("valid");
			let latest = latest.expect("a candle");
			let height = skribble_rough::format_number(latest.y, 2);
			assert_eq!(latest.label, label);
			assert_eq!(width, 1.3);
			assert!(dashes.matches(&format!(" {height} L ")).count() > 20);
			assert_eq!(chart.latest_rises(), Some(count == 2));
			let plain = CandlestickChart {
				show_latest_price: false,
				..chart
			};
			let plain = plain.drawing(320.0, 200.0).expect("valid");
			assert_eq!(stroke(&plain, tone), None);
		}
		// A line and an area end in a dot.
		for kind in [SeriesKind::Line, SeriesKind::Area] {
			let drawing = chart(3, kind).drawing(320.0, 200.0).expect("valid");
			let last = drawing.paths.last().expect("ink");
			assert_eq!(last.paint.tone(), theme.outline.expect("ink"), "{kind:?}");
		}
	}

	#[test]
	fn bollinger_bands_tint_the_paper_between_them() {
		let theme = ChartTheme::SKRIBBLE;
		let chart = |overlay| {
			CandlestickChart {
				overlays: vec![overlay],
				..CandlestickChart::new(candles())
			}
			.drawing(320.0, 200.0)
			.expect("valid")
		};
		let band = InkPaint::Fill(soaked(theme.indicator(0), theme.background, BAND_TINT));
		let bollinger = |period| Overlay::Bollinger {
			period,
			deviations: 2.0,
		};
		// Straight on the paper, under the grid and the candles.
		assert_eq!(chart(bollinger(2)).paths[1].paint, band);
		// One interval is too few to tint between.
		assert_ne!(chart(bollinger(3)).paths[1].paint, band);
		assert_ne!(chart(Overlay::Sma(2)).paths[1].paint, band);
	}

	#[test]
	fn ohlc_bars_take_a_pen_as_wide_as_they_have_room_for() {
		let theme = ChartTheme::SKRIBBLE;
		let pen = |width: f32| {
			let drawing = CandlestickChart {
				kind: SeriesKind::Ohlc,
				..CandlestickChart::new(candles())
			}
			.drawing(width, 200.0)
			.expect("valid");
			stroke(&drawing, theme.rise).expect("a bar").1
		};
		assert_eq!(pen(320.0), 2.6);
		assert_eq!(pen(46.0), 2.0);
		assert_eq!(pen(20.0), theme.stroke_width);
	}

	#[test]
	fn every_series_kind_draws() {
		for kind in [
			SeriesKind::Candles,
			SeriesKind::Ohlc,
			SeriesKind::Line,
			SeriesKind::Area,
		] {
			let chart = CandlestickChart {
				kind,
				..CandlestickChart::new(candles())
			};
			assert!(chart.drawing(200.0, 100.0).expect("valid").paths.len() > 2);
		}
	}

	#[test]
	fn bad_sizes_are_errors() {
		let error = CandlestickChart::new(candles())
			.drawing(f32::NAN, 10.0)
			.unwrap_err();
		assert!(error.to_string().contains("positive"));
		assert!(LineChart::new(vec![1.0]).drawing(10.0, -1.0).is_err());
		assert!(BarChart::new(Vec::new()).drawing(0.0, 0.0).is_err());
	}

	#[test]
	fn line_charts_take_values_or_points() {
		let values = LineChart::new(vec![1.0, f64::NAN, 2.0, 3.0])
			.drawing(200.0, 100.0)
			.expect("valid");
		assert!(tones(&values).contains(&ChartTheme::SKRIBBLE.rise));
		let points = LineChart::new(vec![(0.0, 1.0), (2.0, 3.0), (5.0, 2.0)])
			.drawing(200.0, 100.0)
			.expect("valid");
		assert!(tones(&points).contains(&ChartTheme::SKRIBBLE.rise));
	}

	#[test]
	fn bars_grow_both_ways_and_skip_gaps() {
		let chart = BarChart::new(vec![
			("Up".to_owned(), 4.0),
			("Gap".to_owned(), f64::NAN),
			("Down".to_owned(), -2.0),
		]);
		assert_eq!(chart.labels().collect::<Vec<_>>(), ["Up", "Down"]);
		let drawing = chart.drawing(200.0, 100.0).expect("valid");
		let tones = tones(&drawing);
		assert!(tones.contains(&ChartTheme::SKRIBBLE.rise_wash));
		assert!(tones.contains(&ChartTheme::SKRIBBLE.fall_wash));
	}

	#[test]
	fn the_same_seed_draws_the_same_chart() {
		let chart = CandlestickChart::new(candles());
		assert_eq!(chart.drawing(200.0, 100.0), chart.drawing(200.0, 100.0));
		let other = CandlestickChart {
			seed: 9,
			..chart.clone()
		};
		assert_ne!(chart.drawing(200.0, 100.0), other.drawing(200.0, 100.0));
	}
}

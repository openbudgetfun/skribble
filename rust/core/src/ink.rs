//! The hand-drawn layer behind components: rough borders, fills, rules, and
//! ticks that stretch to the component they sit in.
//!
//! An [`Ink`] describes one layer: a shape, the nominal [`Canvas`] it is drawn
//! on, its outline, and its fill. [`Ink::drawing`] draws it with the rough
//! engine as an [`InkDrawing`] that stretches to its parent, so a framework
//! adapter puts it first among a component's children and the content paints
//! on top.

use skribble_rough::DrawConfig;
use skribble_rough::DrawOptions;
use skribble_rough::Drawable;
use skribble_rough::FillOptions;
use skribble_rough::FillStyle;
use skribble_rough::Filler;
use skribble_rough::Generator;
use skribble_rough::Op;
use skribble_rough::OpSet;
use skribble_rough::OpSetKind;
use skribble_rough::Point;
use skribble_rough::Randomizer;
use skribble_rough::RoughPen;
use skribble_rough::RoughSvgPaths;
use skribble_rough::op_set_to_svg_path;

use crate::InkDrawing;
use crate::InkScaling;
use crate::Theme;
use crate::Tone;

/// Sketched fill lines are a little lighter than outlines.
const SKETCH_WEIGHT: f32 = 0.75;

/// What an ink layer draws, in the space of its parent.
#[derive(Debug, Clone, Copy, PartialEq)]
pub enum InkShape {
	/// A rough rectangle around the parent.
	Rectangle,
	/// A rough rectangle with rounded corners; `radius` is in nominal canvas
	/// units and is clamped to half of the shorter inner side.
	RoundedRectangle {
		/// Corner radius in nominal canvas units.
		radius: f64,
	},
	/// A rough capsule: a rectangle whose short sides are half circles.
	Capsule,
	/// A rough ellipse touching the middle of each side.
	Ellipse,
	/// A rough horizontal line across the middle.
	Rule,
	/// A rough pen stroke under text, bowing and rising toward the right.
	Underline,
	/// A rough tick. An inset deeper than a canvas's default draws it smaller,
	/// round the middle of the canvas, with the same pen.
	Check,
	/// Two overlapping strokes of a broad highlighter, each a little tilted.
	/// It is all fill, and has no outline.
	Marker,
}

/// The nominal space ink is drawn in before it stretches to its parent.
///
/// Components rarely know their final size when they are built, so each draws
/// into a box near its usual proportions; the closer the box, the less the
/// wobble stretches.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Canvas {
	/// Nominal width.
	pub width: f64,
	/// Nominal height.
	pub height: f64,
	/// Distance from the edge to the ideal outline, which leaves room for the
	/// wobble.
	pub inset: f64,
	/// Distance between sketched fill lines.
	pub gap: f64,
}

impl Canvas {
	pub(crate) const DEFAULT_INSET: f64 = 3.0;

	/// A canvas with skribble's default inset and hachure gap.
	pub const fn new(width: f64, height: f64) -> Self {
		Self {
			width,
			height,
			inset: Self::DEFAULT_INSET,
			gap: 8.0,
		}
	}

	/// This canvas with the outline `inset` from its edges.
	#[must_use]
	pub const fn inset(self, inset: f64) -> Self {
		Self { inset, ..self }
	}

	/// This canvas with fill lines `gap` apart.
	#[must_use]
	pub const fn gap(self, gap: f64) -> Self {
		Self { gap, ..self }
	}
}

/// A fill pattern, the tone it is drawn in, and the pen that sketches it.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct InkFill {
	/// The pattern.
	pub style: FillStyle,
	/// The colour.
	pub tone: Tone,
	/// How wide a sketched pattern's lines are, as a share of the theme's
	/// pen: three quarters of it unless [`Ink::sketched`] says otherwise. A
	/// solid fill has no lines, so it ignores this.
	pub weight: f32,
}

/// One hand-drawn layer: a shape, its outline, and its fill.
///
/// ```
/// use skribble_core::Canvas;
/// use skribble_core::FillStyle;
/// use skribble_core::Ink;
/// use skribble_core::InkShape;
/// use skribble_core::InkScaling;
/// use skribble_core::Theme;
///
/// let theme = Theme::SKRIBBLE;
/// let ink = Ink::outline(InkShape::Rectangle, Canvas::new(160.0, 48.0), 3, theme)
/// 	.filled(FillStyle::Solid, theme.accent());
/// let drawing = ink.drawing();
/// assert_eq!(drawing.scaling, InkScaling::Stretch);
/// // The fill, the line round it, and the lighter pass over that line.
/// assert_eq!(drawing.paths.len(), 3);
/// ```
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Ink {
	/// What to draw.
	pub shape: InkShape,
	/// The nominal space to draw it in.
	pub canvas: Canvas,
	/// Chooses the wobble. The same seed always draws the same ink.
	pub seed: i64,
	/// The outline tone, or `None` for a fill without an outline.
	pub outline: Option<Tone>,
	/// The fill, or `None` for an outline alone.
	pub fill: Option<InkFill>,
	/// The line weight and wobble.
	pub theme: Theme,
}

impl Ink {
	/// An outline in the theme's ink, without a fill.
	pub const fn outline(shape: InkShape, canvas: Canvas, seed: i64, theme: Theme) -> Self {
		Self {
			shape,
			canvas,
			seed,
			outline: Some(theme.ink()),
			fill: None,
			theme,
		}
	}

	/// This ink filled with `style` in `tone`; [`FillStyle::None`] removes the
	/// fill.
	#[must_use]
	pub fn filled(self, style: FillStyle, tone: Tone) -> Self {
		let fill = (style != FillStyle::None).then_some(InkFill {
			style,
			tone,
			weight: SKETCH_WEIGHT,
		});
		Self { fill, ..self }
	}

	/// This ink with its sketched fill lines `weight` times as wide as the
	/// theme's pen. Ink without a fill stays as it is.
	///
	/// ```
	/// use skribble_core::Canvas;
	/// use skribble_core::FillStyle;
	/// use skribble_core::Ink;
	/// use skribble_core::InkPaint;
	/// use skribble_core::InkShape;
	/// use skribble_core::Theme;
	///
	/// let theme = Theme::SKRIBBLE;
	/// let ink = Ink::outline(InkShape::Rectangle, Canvas::new(160.0, 48.0), 3, theme)
	/// 	.filled(FillStyle::Hachure, theme.accent())
	/// 	.sketched(1.0);
	/// let hatching = ink.drawing().paths[0].paint;
	/// assert_eq!(hatching, InkPaint::Stroke {
	/// 	tone: theme.accent(),
	/// 	width: theme.stroke_width,
	/// });
	/// ```
	#[must_use]
	pub fn sketched(self, weight: f32) -> Self {
		let fill = self.fill.map(|fill| InkFill { weight, ..fill });
		Self { fill, ..self }
	}

	/// This ink with its outline in `tone`.
	#[must_use]
	pub const fn outlined(self, tone: Tone) -> Self {
		Self {
			outline: Some(tone),
			..self
		}
	}

	/// This ink without its outline.
	#[must_use]
	pub const fn without_outline(self) -> Self {
		Self {
			outline: None,
			..self
		}
	}

	/// Whether this ink has a solid fill, so content over it needs the tone
	/// that reads on the fill rather than the ink.
	pub fn is_solid(&self) -> bool {
		self.fill.is_some_and(|fill| fill.style == FillStyle::Solid)
	}

	/// The tone for text and icons drawn over this ink: the one that reads on
	/// a solid fill, and the theme's ink otherwise.
	pub fn content_tone(&self) -> Tone {
		match self.fill {
			Some(fill) if fill.style == FillStyle::Solid => self.theme.on(fill.tone),
			_ => self.theme.ink(),
		}
	}

	/// The drawing this ink makes: fills under the outline, and a lighter
	/// second pass over it, stretched to its parent.
	///
	/// The corners stretch too. Use [`Self::frame`] for a box that can be much
	/// wider or taller than its canvas.
	pub fn drawing(&self) -> InkDrawing {
		let drawable = self.drawable();
		let paths = RoughSvgPaths::from_drawable(&drawable);
		let stroke_width = self.theme.stroke_width;
		let mut drawing =
			InkDrawing::new(self.canvas.width, self.canvas.height, InkScaling::Stretch);
		if let Some(fill) = self.fill {
			drawing.push_fill(paths.solid, fill.tone);
			drawing.push_stroke(paths.sketch, fill.tone, stroke_width * fill.weight);
		}
		if let Some(tone) = self.outline {
			let [first, repeat] = passes(&drawable);
			drawing.push_stroke(first, tone, stroke_width);
			// The hand goes over a line again more lightly.
			let lighter = RoughPen::INK.repeat_width as f32;
			drawing.push_stroke(repeat, tone, stroke_width * lighter);
		}
		drawing
	}

	/// The underline's own hand-drawn cubic, in a short strip anchored near the
	/// bottom of the box.
	///
	/// The geometry mirrors Flutter's `WiredHighlight` underline at a 200×32
	/// reference box: it starts 2 px in, bows up 2 px at 30%, lifts 1 px at 65%,
	/// and rises 3 px to the right. Jitter is taken from the same Dart-seeded
	/// stream Flutter uses, with the two endpoints sharing their vertical shift
	/// so the net rise stays close to 3 px across seeds.
	fn underline_drawable(&self) -> Drawable {
		let canvas = self.canvas;
		let mut random = Randomizer::new(self.seed);
		let mut jitter = |amount: f64| (random.next_double() * 2.0 - 1.0) * amount;
		let y_unit = canvas.height / 32.0;
		let x_unit = canvas.width / 200.0;
		let baseline = canvas.height * 0.88;
		let start_x = jitter(2.0 * x_unit);
		let shift_y = jitter(1.5 * y_unit);
		let control1_y = jitter(2.0 * y_unit);
		let control2_y = jitter(2.0 * y_unit);
		let end_x = jitter(2.0 * x_unit);
		let side = canvas.inset;
		let path = OpSet::path(vec![
			Op::Move {
				to: Point::new(side + start_x, baseline + shift_y),
				pass: 0,
			},
			Op::CurveTo {
				control1: Point::new(canvas.width * 0.3, baseline - 2.0 * y_unit + control1_y),
				control2: Point::new(canvas.width * 0.65, baseline + y_unit + control2_y),
				end: Point::new(
					canvas.width - side + end_x,
					baseline - 3.0 * y_unit + shift_y,
				),
			},
		]);
		Drawable {
			sets: vec![path],
			pen: RoughPen::UNIFORM,
			seed: self.seed,
		}
	}

	/// Two overlapping passes of a broad chisel marker, each a little tilted
	/// and starting and stopping where it likes, the ones `skribble_jaspr`
	/// draws from the same seed.
	fn marker_drawable(&self) -> Drawable {
		let mut random = Randomizer::new(self.seed);
		let mut near = |at: f64, reach: f64| at + (random.next_double() * 2.0 - 1.0) * reach;
		// The strokes are drawn 100 units long, on a canvas 40 units tall.
		let place = |x: f64, y: f64| {
			Point::new(x * self.canvas.width / 100.0, y * self.canvas.height / 40.0)
		};
		let mut pass = |top: f64, foot: f64| {
			let tilt = near(0.0, 1.6);
			let (start, end) = (near(1.4, 1.2), near(98.6, 1.2));
			let (left, right) = (top + tilt, top - tilt);
			let tall = foot - top;
			let curve = |one: (f64, f64), two: (f64, f64), end: (f64, f64)| Op::CurveTo {
				control1: place(one.0, one.1),
				control2: place(two.0, two.1),
				end: place(end.0, end.1),
			};
			let ops = vec![
				Op::Move {
					to: place(start + 6.0, left),
					pass: 0,
				},
				curve(
					(34.0, near(left, 0.8)),
					(66.0, near(right, 0.8)),
					(end - 6.0, right),
				),
				curve(
					(end + 1.0, right),
					(end + 1.0, right + tall),
					(end - 6.0, right + tall),
				),
				curve(
					(66.0, near(right + tall, 0.8)),
					(34.0, near(left + tall, 0.8)),
					(start + 6.0, left + tall),
				),
				curve(
					(start - 1.0, left + tall),
					(start - 1.0, left),
					(start + 6.0, left),
				),
			];
			OpSet {
				kind: OpSetKind::FillPath,
				ops,
			}
		};
		Drawable {
			sets: vec![pass(2.0, 26.0), pass(14.0, 38.0)],
			pen: RoughPen::UNIFORM,
			seed: self.seed,
		}
	}

	/// How far the hand wanders. A small circle at full strength comes out as
	/// a pentagon, so the wobble shrinks with it, as Flutter's circles do.
	fn roughness(&self) -> f64 {
		let shortest = self.canvas.width.min(self.canvas.height);
		match self.shape {
			InkShape::Ellipse => self.theme.roughness * (shortest / 60.0).min(1.0),
			_ => self.theme.roughness,
		}
	}

	/// Draws this ink with the rough engine.
	fn drawable(&self) -> Drawable {
		match self.shape {
			InkShape::Underline => return self.underline_drawable(),
			InkShape::Marker => return self.marker_drawable(),
			_ => {}
		}
		let canvas = self.canvas;
		let options = DrawOptions {
			seed: self.seed,
			roughness: self.roughness(),
			// The drawing stretches, so it keeps plain centrelines; the pen only
			// shapes ink drawn at its final size.
			pen: RoughPen::UNIFORM,
			..DrawOptions::default()
		};
		let pattern = FillOptions {
			hachure_gap: canvas.gap,
			..FillOptions::default()
		};
		let style = self.fill.map_or(FillStyle::None, |fill| fill.style);
		let mut generator = Generator::new(
			DrawConfig::new(options),
			Filler::new(style, pattern, DrawConfig::new(options)),
		);

		let (width, height, inset) = (canvas.width, canvas.height, canvas.inset);
		let inner_width = width - inset * 2.0;
		let inner_height = height - inset * 2.0;
		match self.shape {
			InkShape::Rectangle => generator.rectangle(inset, inset, inner_width, inner_height),
			InkShape::RoundedRectangle { radius } => {
				let radius = if radius.is_finite() {
					radius.max(0.0)
				} else {
					0.0
				};
				generator.rounded_rectangle(inset, inset, inner_width, inner_height, [radius; 4])
			}
			InkShape::Capsule => {
				let radius = inner_width.min(inner_height) / 2.0;
				generator.rounded_rectangle(inset, inset, inner_width, inner_height, [radius; 4])
			}
			InkShape::Ellipse => {
				generator.ellipse(width / 2.0, height / 2.0, inner_width, inner_height)
			}
			InkShape::Rule => {
				let middle = height / 2.0;
				generator.line(inset, middle + 0.5, width - inset, middle - 0.5)
			}
			InkShape::Underline | InkShape::Marker => {
				unreachable!("pen strokes under text have drawables of their own")
			}
			InkShape::Check => {
				let tick = [(0.2, 0.52), (0.42, 0.76), (0.8, 0.24)].map(|(x, y)| {
					Point::new(
						inset_from_middle(width, x, inset),
						inset_from_middle(height, y, inset),
					)
				});
				generator.linear_path(&tick, false)
			}
		}
	}
}

/// The place `at` of the way along a `side`, drawn in towards its middle by as
/// much as `inset` is deeper than a canvas's default.
fn inset_from_middle(side: f64, at: f64, inset: f64) -> f64 {
	let extra = (inset - Canvas::DEFAULT_INSET).max(0.0);
	let room = side / 2.0 - Canvas::DEFAULT_INSET;
	if extra == 0.0 || room <= 0.0 {
		return side * at;
	}
	let share = (1.0 - extra / room).max(0.0);
	side * (0.5 + (at - 0.5) * share)
}

/// The path data of `drawable`'s outline, split into its first pass and the
/// ones that go over it again.
fn passes(drawable: &Drawable) -> [String; 2] {
	let (mut first, mut repeat) = (Vec::new(), Vec::new());
	for set in &drawable.sets {
		if set.kind != OpSetKind::Path {
			continue;
		}
		let mut again = false;
		for op in &set.ops {
			if let Op::Move { pass, .. } = op {
				again = *pass != 0;
			}
			let ops = if again { &mut repeat } else { &mut first };
			ops.push(*op);
		}
	}
	[first, repeat].map(|ops| op_set_to_svg_path(&OpSet::path(ops)))
}

#[cfg(test)]
mod tests {
	use super::*;
	use crate::InkPaint;

	fn ink(shape: InkShape) -> Ink {
		Ink::outline(shape, Canvas::new(120.0, 40.0), 3, Theme::SKRIBBLE)
	}

	#[test]
	fn an_outline_is_a_stretched_stroke_and_a_lighter_pass_over_it() {
		let drawing = ink(InkShape::Rectangle).drawing();
		assert_eq!(drawing.scaling, InkScaling::Stretch);
		assert_eq!((drawing.width, drawing.height), (120.0, 40.0));
		let theme = Theme::SKRIBBLE;
		let strokes = [1.0, RoughPen::INK.repeat_width as f32].map(|weight| InkPaint::Stroke {
			tone: theme.ink(),
			width: theme.stroke_width * weight,
		});
		let paints: Vec<InkPaint> = drawing.paths.iter().map(|path| path.paint).collect();
		assert_eq!(paints, strokes);
		assert_ne!(drawing.paths[0].data, drawing.paths[1].data);
	}

	#[test]
	fn a_marker_goes_over_the_words_twice_without_an_outline() {
		let theme = Theme::SKRIBBLE;
		let marker = ink(InkShape::Marker)
			.without_outline()
			.filled(FillStyle::Solid, theme.marker());
		let drawing = marker.drawing();
		assert_eq!(drawing.paths.len(), 1);
		assert_eq!(drawing.paths[0].paint, InkPaint::Fill(theme.marker()));
		assert_eq!(drawing.paths[0].data.matches('M').count(), 2);
	}

	#[test]
	fn a_small_circle_wobbles_less_than_a_large_one() {
		let circle = |size: f64| {
			Ink::outline(
				InkShape::Ellipse,
				Canvas::new(size, size),
				3,
				Theme::SKRIBBLE,
			)
			.roughness()
		};
		assert_eq!(circle(24.0), Theme::SKRIBBLE.roughness * 0.4);
		assert_eq!(circle(60.0), Theme::SKRIBBLE.roughness);
		assert_eq!(circle(200.0), Theme::SKRIBBLE.roughness);
	}

	#[test]
	fn fills_paint_under_the_outline() {
		let theme = Theme::SKRIBBLE;
		let drawing = ink(InkShape::Rectangle)
			.filled(FillStyle::Solid, theme.accent())
			.drawing();
		assert_eq!(drawing.paths.len(), 3);
		assert_eq!(drawing.paths[0].paint, InkPaint::Fill(theme.accent()));
		assert_eq!(drawing.paths[1].paint.tone(), theme.ink());
	}

	#[test]
	fn hachure_strokes_are_lighter_than_the_outline() {
		let theme = Theme::SKRIBBLE;
		let drawing = ink(InkShape::Rectangle)
			.filled(FillStyle::Hachure, theme.marker())
			.drawing();
		let InkPaint::Stroke { width, .. } = drawing.paths[0].paint else {
			panic!("hachure is stroked");
		};
		assert!(width < theme.stroke_width);
	}

	#[test]
	fn paths_in_one_tone_share_a_run() {
		let theme = Theme::SKRIBBLE;
		let same = ink(InkShape::Rectangle)
			.filled(FillStyle::Hachure, theme.accent())
			.outlined(theme.accent());
		assert_eq!(same.drawing().runs().count(), 1);
	}

	#[test]
	fn the_same_seed_draws_the_same_ink() {
		assert_eq!(
			ink(InkShape::Capsule).drawing(),
			ink(InkShape::Capsule).drawing()
		);
		let other = Ink {
			seed: 4,
			..ink(InkShape::Capsule)
		};
		assert_ne!(ink(InkShape::Capsule).drawing(), other.drawing());
	}

	#[test]
	fn every_shape_draws_something() {
		for shape in [
			InkShape::Rectangle,
			InkShape::RoundedRectangle { radius: 12.0 },
			InkShape::Capsule,
			InkShape::Ellipse,
			InkShape::Rule,
			InkShape::Underline,
			InkShape::Check,
		] {
			assert!(!ink(shape).drawing().is_empty(), "{shape:?}");
		}
	}

	#[test]
	fn rounded_rectangle_uses_the_rough_engine_rounded_path() {
		let square = ink(InkShape::Rectangle).drawing();
		let rounded = ink(InkShape::RoundedRectangle { radius: 12.0 }).drawing();
		assert_ne!(square.paths[0].data, rounded.paths[0].data);
		// The rounded contour starts past the top-left corner arc rather than
		// at the square corner (inset = 3.0, radius = 12.0 -> x near 15.0).
		let start_x: f64 = rounded.paths[0]
			.data
			.strip_prefix('M')
			.expect("starts with M")
			.trim_start()
			.split([' ', ','])
			.next()
			.expect("x coordinate")
			.parse()
			.expect("numeric x");
		assert!(
			start_x > 12.0,
			"expected start past corner arc, got {start_x}"
		);
		// Non-finite and negative radii clamp cleanly to zero without panicking.
		assert!(
			!ink(InkShape::RoundedRectangle { radius: -5.0 })
				.drawing()
				.is_empty()
		);
		assert!(
			!ink(InkShape::RoundedRectangle { radius: f64::NAN })
				.drawing()
				.is_empty()
		);
	}

	#[test]
	fn content_reads_on_solid_fills() {
		let theme = Theme::SKRIBBLE;
		let outline = ink(InkShape::Rectangle);
		assert_eq!(outline.content_tone(), theme.ink());
		let solid = outline.filled(FillStyle::Solid, theme.accent());
		assert!(solid.is_solid());
		assert_eq!(solid.content_tone(), theme.on_accent());
		let hachure = outline.filled(FillStyle::Hachure, theme.accent());
		assert_eq!(hachure.content_tone(), theme.ink());
	}

	#[test]
	fn no_fill_style_removes_the_fill() {
		let theme = Theme::SKRIBBLE;
		let ink = ink(InkShape::Ellipse).filled(FillStyle::None, theme.accent());
		assert!(ink.fill.is_none());
		let bare = ink.without_outline();
		assert!(bare.drawing().is_empty());
	}
}

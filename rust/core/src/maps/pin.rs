//! Hand-drawn map pins in the theme's washes, with a paper edge and a drawing
//! of what they mark.

use skribble_rough::Drawable;
use skribble_rough::Op;
use skribble_rough::OpSet;
use skribble_rough::OpSetKind;
use skribble_rough::Point;
use skribble_rough::Randomizer;
use skribble_rough::RoughPen;
use skribble_rough::RoughSvgPaths;

use crate::InkDrawing;
use crate::InkScaling;
use crate::Theme;
use crate::Tone;
use crate::colorway::mix;
use crate::colorway::swatch;
use crate::maps::Camera;
use crate::maps::LatLng;

/// The width of a pin, in logical pixels.
pub const PIN_WIDTH: f32 = 52.0;

/// The height of a pin, in logical pixels.
pub const PIN_HEIGHT: f32 = 64.0;

/// The width of the box a pin's short label is laid out in, centred under
/// the pin and [`PIN_LABEL_GAP`] below its tip.
pub const PIN_LABEL_WIDTH: f32 = 140.0;

/// The gap between a pin's tip and the top of its label.
pub const PIN_LABEL_GAP: f32 = 2.0;

/// The paper edge drawn around every pin, which parts it from the map.
pub const PIN_STICKER: Tone = Tone::fixed(swatch::PAPER);

/// The dark ink of every pin, which reads on each wash by day and by night.
pub const PIN_INK: Tone = Tone::fixed(swatch::INK);

/// What a pin marks, which chooses its colour and its drawing.
///
/// The colours match skribble's Flutter map pins, so a place looks the same
/// in a Flutter app and a Rust one.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub enum PinCategory {
	/// A general place.
	#[default]
	Place,
	/// A completed check-in.
	CheckIn,
	/// A cafe or coffee stop.
	Coffee,
	/// A shop or market.
	Market,
	/// A gallery, studio, or museum.
	Gallery,
	/// A saved or favourite place.
	Favorite,
	/// A person or meeting point.
	Person,
}

impl PinCategory {
	/// The colour this category draws with: the theme's own wash nearest to
	/// orange for coffee, mint for a market, purple for a gallery, pink for a
	/// favourite, blue for a person, lime for a check-in, and yellow for any
	/// other place.
	///
	/// ```
	/// use skribble_core::Theme;
	/// use skribble_core::colorway::swatch;
	/// use skribble_core::maps::PinCategory;
	///
	/// let cafe = PinCategory::Coffee.wash(Theme::SKRIBBLE);
	/// assert_eq!(cafe.light, swatch::TANGERINE);
	/// ```
	#[must_use]
	pub fn wash(self, theme: Theme) -> Tone {
		let like = |color| theme.accent_like(color);
		match self {
			Self::Place => like(swatch::SUNSHINE),
			Self::CheckIn => {
				let (sun, leaf) = (like(swatch::SUNSHINE), like(swatch::MINT));
				Tone {
					light: mix(sun.light, leaf.light, 0.5),
					dark: mix(sun.dark, leaf.dark, 0.5),
				}
			}
			Self::Coffee => like(swatch::TANGERINE),
			Self::Market => like(swatch::MINT),
			Self::Gallery => like(swatch::GRAPE),
			Self::Favorite => like(swatch::BUBBLEGUM),
			Self::Person => like(swatch::SKY),
		}
	}

	/// The strokes of the drawing on this category's pin, on a grid of
	/// [`GLYPH_GRID`] units, so a place can be told without its colour.
	const fn glyph(self) -> &'static [Stroke] {
		match self {
			Self::Place => &[&[
				Pen::Down(10.0, 5.0),
				Pen::Curve(16.8, 5.0, 16.8, 15.0, 10.0, 15.0),
				Pen::Curve(3.2, 15.0, 3.2, 5.0, 10.0, 5.0),
			]],
			Self::CheckIn => &[&[
				Pen::Down(3.6, 10.6),
				Pen::Line(8.2, 15.4),
				Pen::Line(16.6, 5.0),
			]],
			Self::Coffee => &[
				&[
					Pen::Down(3.6, 8.0),
					Pen::Line(14.6, 8.0),
					Pen::Curve(14.6, 14.0, 13.6, 17.0, 11.4, 17.0),
					Pen::Line(6.8, 17.0),
					Pen::Curve(4.6, 17.0, 3.6, 14.0, 3.6, 8.0),
				],
				&[
					Pen::Down(14.4, 9.4),
					Pen::Curve(18.6, 8.8, 18.4, 14.2, 13.8, 13.8),
				],
				&[
					Pen::Down(7.2, 5.4),
					Pen::Curve(6.0, 4.2, 8.4, 3.4, 7.2, 2.0),
				],
				&[
					Pen::Down(11.2, 5.4),
					Pen::Curve(10.0, 4.2, 12.4, 3.4, 11.2, 2.0),
				],
			],
			Self::Market => &[
				&[
					Pen::Down(2.8, 8.0),
					Pen::Line(5.0, 3.4),
					Pen::Line(15.0, 3.4),
					Pen::Line(17.2, 8.0),
					Pen::Curve(16.8, 10.8, 12.8, 10.8, 12.4, 8.0),
					Pen::Curve(12.0, 10.8, 8.0, 10.8, 7.6, 8.0),
					Pen::Curve(7.2, 10.8, 3.2, 10.8, 2.8, 8.0),
				],
				&[
					Pen::Down(4.6, 11.0),
					Pen::Line(4.6, 17.0),
					Pen::Line(15.4, 17.0),
					Pen::Line(15.4, 11.0),
				],
			],
			Self::Gallery => &[
				&[
					Pen::Down(10.0, 2.8),
					Pen::Curve(4.6, 2.8, 2.0, 7.0, 2.4, 11.0),
					Pen::Curve(2.9, 15.2, 7.0, 17.6, 10.4, 17.2),
					Pen::Curve(12.8, 16.8, 10.8, 14.4, 12.0, 13.2),
					Pen::Curve(13.4, 11.8, 17.6, 13.8, 17.7, 9.4),
					Pen::Curve(17.8, 5.4, 14.2, 2.8, 10.0, 2.8),
				],
				&[Pen::Down(6.6, 7.6), Pen::Line(6.9, 7.8)],
				&[Pen::Down(11.2, 6.2), Pen::Line(11.5, 6.4)],
				&[Pen::Down(6.0, 11.6), Pen::Line(6.3, 11.8)],
			],
			Self::Favorite => &[&[
				Pen::Down(10.0, 17.0),
				Pen::Curve(3.6, 12.2, 1.6, 9.0, 3.2, 5.8),
				Pen::Curve(4.8, 2.8, 8.8, 3.2, 10.0, 6.6),
				Pen::Curve(11.2, 3.2, 15.2, 2.8, 16.8, 5.8),
				Pen::Curve(18.4, 9.0, 16.4, 12.2, 10.0, 17.0),
			]],
			Self::Person => &[
				&[
					Pen::Down(10.0, 2.8),
					Pen::Curve(14.6, 2.8, 14.6, 9.6, 10.0, 9.6),
					Pen::Curve(5.4, 9.6, 5.4, 2.8, 10.0, 2.8),
				],
				&[
					Pen::Down(3.4, 17.2),
					Pen::Curve(3.8, 10.6, 16.2, 10.6, 16.6, 17.2),
				],
			],
		}
	}
}

/// One movement of the pen in a pin's little drawing.
#[derive(Debug, Clone, Copy)]
enum Pen {
	/// Put the pen down here.
	Down(f64, f64),
	/// Draw straight to here.
	Line(f64, f64),
	/// Draw a curve: two control points and the end.
	Curve(f64, f64, f64, f64, f64, f64),
}

/// A line drawn without lifting the pen.
type Stroke = &'static [Pen];

/// The side of the grid a pin's drawing is planned on.
const GLYPH_GRID: f64 = 20.0;

/// The side of the drawing on a pin, in logical pixels.
const GLYPH_SIZE: f64 = 24.0;

/// How far down the pin the middle of its drawing sits, as Flutter's icon does.
const GLYPH_MIDDLE: f64 = 0.36;

/// Where a pin's top-left corner goes for a pin anchored at `position`, in
/// the map's own pixel space, or `None` when the pin is too far outside the
/// `width` by `height` viewport to paint.
///
/// The anchor is the tip of the pin: the rounded head sits above it, so a pin
/// never covers the place it marks.
///
/// ```
/// use skribble_core::maps::Camera;
/// use skribble_core::maps::LatLng;
/// use skribble_core::maps::PIN_HEIGHT;
/// use skribble_core::maps::PIN_WIDTH;
/// use skribble_core::maps::pin_origin;
///
/// let camera = Camera::new(LatLng::new(0.0, 0.0), 3.0);
/// let origin = pin_origin(camera, LatLng::new(0.0, 0.0), 400.0, 240.0);
/// assert_eq!(origin, Some((200.0 - PIN_WIDTH / 2.0, 120.0 - PIN_HEIGHT)));
/// ```
pub fn pin_origin(camera: Camera, position: LatLng, width: f32, height: f32) -> Option<(f32, f32)> {
	let (x, y) = camera.project(position, width, height);
	visible(x, y, width, height).then(|| (x - PIN_WIDTH / 2.0, y - PIN_HEIGHT))
}

/// Whether a pin's tip is near enough to the viewport to paint.
fn visible(x: f32, y: f32, width: f32, height: f32) -> bool {
	x >= -PIN_WIDTH && x <= width + PIN_WIDTH && y >= -PIN_HEIGHT && y <= height + PIN_HEIGHT
}

/// Draws one pin, [`PIN_WIDTH`] by [`PIN_HEIGHT`]: the paper edge, the
/// category's wash, the ink outline, and a small drawing of what it marks.
pub fn pin_drawing(category: PinCategory, theme: Theme, seed: i64) -> InkDrawing {
	let width = f64::from(PIN_WIDTH);
	let height = f64::from(PIN_HEIGHT);
	let stroke = f64::from(theme.stroke_width);
	let (contour, shoulder) = outline(width, height, stroke, seed);
	let mut outline_ops = contour.clone();
	outline_ops.extend(shoulder);
	let drawable = Drawable {
		sets: vec![
			OpSet {
				kind: OpSetKind::FillPath,
				ops: contour,
			},
			OpSet::path(outline_ops),
		],
		pen: RoughPen::UNIFORM,
		seed,
	};
	let paths = RoughSvgPaths::from_drawable(&drawable);
	let mut drawing = InkDrawing::new(width, height, InkScaling::Fit);

	drawing.push_fill(paths.solid.clone(), PIN_STICKER);
	if !paths.outline.is_empty() {
		drawing.push_stroke(paths.outline.clone(), PIN_STICKER, theme.stroke_width + 4.0);
	}
	drawing.push_fill(paths.solid, category.wash(theme));
	drawing.push_stroke(paths.outline, PIN_INK, theme.stroke_width);
	drawing.push_stroke(
		glyph_path(category, seed),
		PIN_INK,
		theme.stroke_width * 0.85,
	);

	drawing
}

/// The path of a pin's little drawing, each stroke a touch off true.
fn glyph_path(category: PinCategory, seed: i64) -> String {
	let scale = GLYPH_SIZE / GLYPH_GRID;
	let left = (f64::from(PIN_WIDTH) - GLYPH_SIZE) / 2.0;
	let top = f64::from(PIN_HEIGHT) * GLYPH_MIDDLE - GLYPH_SIZE / 2.0;
	let mut random = Randomizer::new(seed.wrapping_add(1));
	let mut ops = Vec::new();
	for stroke in category.glyph() {
		let lean = (
			(random.next_double() - 0.5) * 0.7,
			(random.next_double() - 0.5) * 0.7,
		);
		let point =
			|x: f64, y: f64| Point::new(left + x * scale + lean.0, top + y * scale + lean.1);
		ops.extend(stroke.iter().map(|pen| match *pen {
			Pen::Down(x, y) => Op::move_to(point(x, y)),
			Pen::Line(x, y) => Op::LineTo(point(x, y)),
			Pen::Curve(x1, y1, x2, y2, x, y) => Op::CurveTo {
				control1: point(x1, y1),
				control2: point(x2, y2),
				end: point(x, y),
			},
		}));
	}
	RoughSvgPaths::from_drawable(&Drawable {
		sets: vec![OpSet::path(ops)],
		pen: RoughPen::UNIFORM,
		seed,
	})
	.outline
}

/// The pin contour and its retraced shoulder, jittered away from the tip so
/// the marker still points at its anchor.
fn outline(width: f64, height: f64, stroke: f64, seed: i64) -> (Vec<Op>, Vec<Op>) {
	let inset = (stroke / 2.0 + 3.0).min(width.min(height) / 4.0);
	let inner_width = width - inset * 2.0;
	let inner_height = height - inset * 2.0;
	let mut random = Randomizer::new(seed);
	// Vary the shoulders, never the tip: seeded deviations keep the pen
	// irregular without letting the border flicker on rebuild or drift away
	// from the fill.
	let lean = (random.next_double() - 0.5) * 0.06;
	let wobble = (width.min(height) * 0.018).min(1.1);
	let mut point = |x: f64, y: f64| {
		if (x - 0.5).abs() < f64::EPSILON && (y - 1.0).abs() < f64::EPSILON {
			return Point::new(width / 2.0, height - inset);
		}
		Point::new(
			inset + inner_width * x + (random.next_double() - 0.5) * wobble * 2.0,
			inset + inner_height * y + (random.next_double() - 0.5) * wobble * 2.0,
		)
	};

	let contour = vec![
		Op::move_to(point(0.5, 1.0)),
		Op::CurveTo {
			control1: point(0.43, 0.84),
			control2: point(0.25, 0.72),
			end: point(0.16, 0.60),
		},
		Op::CurveTo {
			control1: point(0.06, 0.48),
			control2: point(0.02, 0.43),
			end: point(0.02, 0.35),
		},
		Op::CurveTo {
			control1: point(0.0, 0.13),
			control2: point(0.20 + lean, 0.01),
			end: point(0.47, 0.02),
		},
		Op::CurveTo {
			control1: point(0.77 + lean, 0.0),
			control2: point(0.99, 0.13),
			end: point(0.98, 0.36),
		},
		Op::CurveTo {
			control1: point(0.98, 0.48),
			control2: point(0.90, 0.59),
			end: point(0.79, 0.70),
		},
		Op::CurveTo {
			control1: point(0.66, 0.82),
			control2: point(0.58, 0.89),
			end: point(0.5, 1.0),
		},
	];
	// A short retraced shoulder reads as a pen correction rather than a
	// second outline around the whole pin.
	let shoulder = vec![
		Op::move_to(point(0.04, 0.30)),
		Op::CurveTo {
			control1: point(0.05, 0.14),
			control2: point(0.22, 0.04),
			end: point(0.40, 0.045),
		},
	];
	(contour, shoulder)
}

#[cfg(test)]
mod tests {
	use super::*;
	use crate::colorway::Rgba;
	use crate::maps::MAX_LATITUDE;

	const SIZE: (f32, f32) = (320.0, 200.0);

	fn camera() -> Camera {
		Camera::new(LatLng::new(0.0, 0.0), 4.0)
	}

	#[test]
	fn a_pin_draws_a_sticker_edge_a_category_fill_and_ink() {
		let drawing = pin_drawing(PinCategory::Coffee, Theme::SKRIBBLE, 1);
		assert_eq!(drawing.paths.len(), 5);
		assert_eq!(drawing.paths[0].paint.tone(), PIN_STICKER);
		assert_eq!(drawing.paths[1].paint.tone(), PIN_STICKER);
		assert_eq!(
			drawing.paths[2].paint.tone(),
			PinCategory::Coffee.wash(Theme::SKRIBBLE)
		);
		assert_eq!(drawing.paths[3].paint.tone(), PIN_INK);
		assert_eq!(drawing.paths[4].paint.tone(), PIN_INK);
	}

	const CATEGORIES: [PinCategory; 7] = [
		PinCategory::Place,
		PinCategory::CheckIn,
		PinCategory::Coffee,
		PinCategory::Market,
		PinCategory::Gallery,
		PinCategory::Favorite,
		PinCategory::Person,
	];

	#[test]
	fn categories_wear_the_colours_of_flutters_pins() {
		// `wired_map_pin_test.dart` in skribble_maps holds Flutter to the same.
		let washes = [
			0xfa_db2c, 0xb2_e676, 0xfc_a35a, 0x2f_eda1, 0xa8_79fa, 0xfc_7eb3, 0x60_ccfc,
		];
		for (category, wash) in CATEGORIES.into_iter().zip(washes) {
			let tone = category.wash(Theme::SKRIBBLE);
			assert_eq!(tone.light, Rgba::hex(wash), "{category:?}");
			assert_eq!(tone.dark, Rgba::hex(wash), "{category:?}");
		}
	}

	#[test]
	fn categories_differ_in_their_drawing_in_every_colourway() {
		for (index, category) in CATEGORIES.iter().enumerate() {
			for other in &CATEGORIES[index + 1..] {
				assert_ne!(
					glyph_path(*category, 1),
					glyph_path(*other, 1),
					"{category:?} and {other:?}"
				);
			}
		}
	}

	#[test]
	fn a_drawing_stays_on_the_head_of_its_pin() {
		for category in CATEGORIES {
			for pen in category.glyph().iter().copied().flatten() {
				let (x, y) = match *pen {
					Pen::Down(x, y) | Pen::Line(x, y) | Pen::Curve(_, _, _, _, x, y) => (x, y),
				};
				assert!((1.5..=18.5).contains(&x), "{category:?} at {x}");
				assert!((1.5..=18.5).contains(&y), "{category:?} at {y}");
			}
		}
	}

	#[test]
	fn a_pin_keeps_its_tip_on_the_anchor() {
		for seed in [0, 1, 7] {
			let (contour, _) = outline(f64::from(PIN_WIDTH), f64::from(PIN_HEIGHT), 2.0, seed);
			let Op::Move { to, .. } = contour[0] else {
				panic!("a contour starts with a move");
			};
			assert!((to.x - f64::from(PIN_WIDTH) / 2.0).abs() < 0.01);
			assert!((to.y - (f64::from(PIN_HEIGHT) - 4.0)).abs() < 0.01);
		}
	}

	#[test]
	fn the_same_seed_draws_the_same_pin() {
		let pin = |seed| pin_drawing(PinCategory::Place, Theme::SKRIBBLE, seed);
		assert_eq!(pin(3), pin(3));
		assert_ne!(pin(3), pin(4));
	}

	#[test]
	fn pins_sit_with_their_tip_on_the_point() {
		let (x, y) = camera().project(LatLng::default(), SIZE.0, SIZE.1);
		assert_eq!(
			pin_origin(camera(), LatLng::default(), SIZE.0, SIZE.1),
			Some((x - PIN_WIDTH / 2.0, y - PIN_HEIGHT))
		);
	}

	#[test]
	fn pins_outside_the_viewport_are_culled() {
		let far = LatLng::new(MAX_LATITUDE, 170.0);
		assert_eq!(pin_origin(camera(), far, SIZE.0, SIZE.1), None);
	}
}

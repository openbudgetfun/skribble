//! Frames that keep their corners round at any size.
//!
//! An [`Ink`]'s drawing stretches to its component, and its corners stretch
//! with it: a wide, low card gets corners like the ends of an egg. An
//! [`InkFrame`] is the same rounded rectangle in pieces. Its corners are drawn
//! at their final size, and only the edges between them stretch, each along
//! its own length. An adapter lays the pieces out:
//!
//! ```text
//! ┌──────┬────────────────────┬──────┐
//! │ top  │        top         │ top  │
//! │ left │                    │ right│
//! ├──────┼────────────────────┼──────┤
//! │ left │                    │ right│
//! ├──────┼────────────────────┼──────┤
//! │ foot │       bottom       │ foot │
//! │ left │                    │ right│
//! └──────┴────────────────────┴──────┘
//! ```
//!
//! ```
//! use skribble_core::Theme;
//! use skribble_core::components;
//! use skribble_core::components::ButtonVariant;
//!
//! let button = components::button(ButtonVariant::Primary, 1, Theme::SKRIBBLE);
//! let frame = button.frame().expect("a button is a rounded rectangle");
//! assert_eq!(frame.radius, components::BUTTON_RADIUS);
//! assert_eq!(frame.solid, Some(Theme::SKRIBBLE.accent()));
//! assert_eq!(frame.pieces.len(), 8);
//! ```

use skribble_rough::FillStyle;
use skribble_rough::Point;
use skribble_rough::RoughPen;

use crate::Canvas;
use crate::Ink;
use crate::InkDrawing;
use crate::InkScaling;
use crate::InkShape;
use crate::Tone;
use crate::hand::Hand;
use crate::hand::Strokes;
use crate::hand::smooth;

/// How long an edge is on its own sheet, before it stretches.
const LENGTH: f64 = 100.0;

/// How far a corner's drawing runs on along the edges beside it. The edges
/// start that much earlier too, so no gap shows between two pieces.
const OVERLAP: f64 = 1.0;

/// The least room on each side of a line for the hand to wander in.
const ROOM: f64 = 4.0;

/// An edge this long lets the hand wander as far as it likes. A shorter one
/// keeps it closer, where the same wander would be a kink.
const LONG: f64 = 80.0;

/// Where a [`FramePiece`] sits along one axis of its box.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum FrameSide {
	/// At the left or the top.
	Start,
	/// Between the two corners.
	Middle,
	/// At the right or the bottom.
	End,
}

/// One corner or edge of an [`InkFrame`].
#[derive(Debug, Clone, PartialEq)]
pub struct FramePiece {
	/// Where the piece is from left to right. An edge in the
	/// [`FrameSide::Middle`] stretches to fill the room between the corners.
	pub across: FrameSide,
	/// Where the piece is from top to bottom.
	pub down: FrameSide,
	/// What to draw there.
	pub drawing: InkDrawing,
}

/// A rough rounded rectangle in pieces, to lay out at any size.
///
/// See the [module docs](self) for how the pieces fit together. Every distance
/// is in logical pixels.
#[derive(Debug, Clone, PartialEq)]
pub struct InkFrame {
	/// How far the line runs inside the box. A fill stops there.
	pub inset: f64,
	/// The radius of the corners the line turns, for a fill to turn too.
	pub radius: f64,
	/// How far the pieces reach outside the box, which leaves the line room to
	/// wander. It is negative when they start inside.
	pub outset: f64,
	/// The width and height of a corner piece.
	pub corner: f64,
	/// How thick an edge piece is, across the line it draws.
	pub band: f64,
	/// How much an edge piece runs under the corner piece at each end.
	pub overlap: f64,
	/// The flat colour inside the line, if there is one.
	pub solid: Option<Tone>,
	/// The sketched pattern inside the line, if there is one. It stretches to
	/// the part of the box inside the line.
	pub sketch: Option<InkDrawing>,
	/// The four corners and the four edges, none when there is no outline.
	pub pieces: Vec<FramePiece>,
}

impl Ink {
	/// This ink as a frame whose corners keep their shape at any size.
	///
	/// `None` for a shape without corners of its own. A
	/// [`InkShape::Capsule`]'s ends are as round as its canvas is tall, so give
	/// its component at least that height.
	pub fn frame(&self) -> Option<InkFrame> {
		let Canvas {
			width,
			height,
			inset,
			gap,
		} = self.canvas;
		let (inner_width, inner_height) = (width - inset * 2.0, height - inset * 2.0);
		let half = inner_width.min(inner_height) / 2.0;
		let radius = match self.shape {
			InkShape::RoundedRectangle { radius } if radius.is_finite() => {
				radius.clamp(0.0, half.max(0.0))
			}
			InkShape::Rectangle | InkShape::RoundedRectangle { .. } => 0.0,
			InkShape::Capsule => half.max(0.0),
			_ => return None,
		};
		let (solid, sketch) = match self.fill {
			None => (None, None),
			Some(fill) if fill.style == FillStyle::Solid => (Some(fill.tone), None),
			Some(_) => {
				let inside = Self {
					shape: InkShape::RoundedRectangle { radius },
					canvas: Canvas {
						width: inner_width,
						height: inner_height,
						inset: 0.0,
						gap,
					},
					..*self
				};
				(None, Some(inside.without_outline().drawing()))
			}
		};
		// Renderers snap an element to whole pixels, so every piece is a whole
		// number of them in size and starts at the same fraction of one.
		let outset = (ROOM - inset).ceil();
		let mut frame = InkFrame {
			inset,
			radius,
			outset,
			corner: 0.0,
			band: ((outset + inset) * 2.0).ceil(),
			overlap: OVERLAP,
			solid,
			sketch,
			pieces: Vec::new(),
		};
		if let Some(tone) = self.outline {
			let mut pen = FramePen {
				hand: Hand::new(self.seed),
				roughness: self.theme.roughness,
				tone,
				width: self.theme.stroke_width,
				line: outset + inset,
			};
			pen.draw(
				&mut frame,
				[inner_width, inner_height].map(|length| length - radius * 2.0),
			);
		}
		Some(frame)
	}
}

/// Draws the pieces of one frame, in order, from one hand.
struct FramePen {
	hand: Hand,
	roughness: f64,
	tone: Tone,
	width: f32,
	/// How far the line runs from the outside of a piece.
	line: f64,
}

impl FramePen {
	fn nudge(&mut self, most: f64) -> f64 {
		self.hand.between(-most, most)
	}

	/// Draws the frame, whose edges are about `lengths` long, across and down.
	fn draw(&mut self, frame: &mut InkFrame, lengths: [f64; 2]) {
		let slack = self.roughness.min(frame.radius / 8.0);
		// Hand-drawn corners are never quite the same size.
		let radii = [(); 4].map(|()| frame.radius + self.nudge(slack));
		frame.corner = (self.line + frame.radius + slack + OVERLAP).ceil();

		let ends = [FrameSide::Start, FrameSide::End];
		for (index, (down, across)) in ends
			.into_iter()
			.flat_map(|down| ends.map(|across| (down, across)))
			.enumerate()
		{
			let drawing = self.corner(frame.corner, radii[index], across, down);
			frame.pieces.push(FramePiece {
				across,
				down,
				drawing,
			});
		}
		let line = |side: FrameSide| match side {
			FrameSide::End => frame.band - self.line,
			_ => self.line,
		};
		let lines = ends.map(line);
		for (side, line) in ends.into_iter().zip(lines) {
			let drawing = self.edge(false, line, frame.band, lengths[0]);
			frame.pieces.push(FramePiece {
				across: FrameSide::Middle,
				down: side,
				drawing,
			});
		}
		for (side, line) in ends.into_iter().zip(lines) {
			let drawing = self.edge(true, line, frame.band, lengths[1]);
			frame.pieces.push(FramePiece {
				across: side,
				down: FrameSide::Middle,
				drawing,
			});
		}
	}

	/// A quarter turn from one edge to the next, on a square sheet of `size`.
	fn corner(&mut self, size: f64, radius: f64, across: FrameSide, down: FrameSide) -> InkDrawing {
		let wander = (self.roughness * 0.75).min(radius / 4.0);
		let edge = self.line;
		let turn = edge + radius;
		// The handles of a round corner, one looser than the other.
		let handle = edge + radius * 0.45;
		let first = Point::new(handle + self.nudge(wander), edge + self.nudge(wander / 3.0));
		let second = Point::new(edge + self.nudge(wander / 3.0), handle + self.nudge(wander));
		let line = Strokes::line(
			Point::new(size, edge),
			vec![
				[
					Point::new(size, edge),
					Point::new(turn, edge),
					Point::new(turn, edge),
				],
				[first, second, Point::new(edge, turn)],
				[
					Point::new(edge, turn),
					Point::new(edge, size),
					Point::new(edge, size),
				],
			],
			false,
		);
		let flip = |side: FrameSide, value: f64| match side {
			FrameSide::End => size - value,
			_ => value,
		};
		let placed = line.placed(|point| Point::new(flip(across, point.x), flip(down, point.y)));
		let mut drawing = InkDrawing::new(size, size, InkScaling::Fit);
		drawing.push_stroke(placed.fine_data(), self.tone, self.width);
		drawing
	}

	/// A line from one corner to the next that wanders on its way, and a
	/// lighter second pass that joins it again. It stretches along its length
	/// alone, so the hand wanders as far on a wide card as on a narrow one. The
	/// line lies `line` pixels into a `band` that runs `upright` or across, and
	/// is about `length` long on its component.
	fn edge(&mut self, upright: bool, line: f64, band: f64, length: f64) -> InkDrawing {
		let roughness = self.roughness * (length / LONG).clamp(0.0, 1.0);
		let along = |at: f64, wander: f64| {
			if upright {
				Point::new(line + wander, at)
			} else {
				Point::new(at, line + wander)
			}
		};
		let (first, second) = (30.0 + self.nudge(9.0), 69.0 + self.nudge(9.0));
		let wander = roughness * 0.8;
		let (one, two) = (self.nudge(wander), self.nudge(wander));
		let points = [
			along(0.0, 0.0),
			along(first, one),
			along(second, two),
			along(LENGTH, 0.0),
		];
		let bow = roughness * self.hand.between(0.5, 1.0);
		let aside = if self.hand.pick(2) == 0 { bow } else { -bow };
		let again = [
			along(self.hand.between(1.0, 8.0), 0.0),
			along(second * 0.5, aside),
			along(second, two),
		];

		let (width, height) = if upright {
			(band, LENGTH)
		} else {
			(LENGTH, band)
		};
		let mut drawing = InkDrawing::new(width, height, InkScaling::Stretch);
		drawing.push_stroke(smooth(&points, false).fine_data(), self.tone, self.width);
		drawing.push_stroke(
			smooth(&again, false).fine_data(),
			self.tone,
			self.width * RoughPen::INK.repeat_width as f32,
		);
		drawing
	}
}

#[cfg(test)]
mod tests {
	use super::*;
	use crate::InkPaint;
	use crate::Theme;
	use crate::components;
	use crate::components::ButtonVariant;

	fn button() -> Ink {
		components::button(ButtonVariant::Secondary, 3, Theme::SKRIBBLE)
	}

	#[test]
	fn a_frame_has_four_corners_and_four_edges() {
		use FrameSide::End;
		use FrameSide::Middle;
		use FrameSide::Start;

		let frame = button().frame().expect("a frame");
		let places: Vec<_> = frame
			.pieces
			.iter()
			.map(|piece| (piece.across, piece.down))
			.collect();
		assert_eq!(
			places,
			[
				(Start, Start),
				(End, Start),
				(Start, End),
				(End, End),
				(Middle, Start),
				(Middle, End),
				(Start, Middle),
				(End, Middle),
			]
		);
	}

	#[test]
	fn corners_keep_their_size_and_only_edges_stretch() {
		let frame = button().frame().expect("a frame");
		for piece in &frame.pieces {
			let drawing = &piece.drawing;
			let edge = piece.across == FrameSide::Middle || piece.down == FrameSide::Middle;
			let (size, scaling) = if edge {
				(drawing.width.min(drawing.height), InkScaling::Stretch)
			} else {
				assert_eq!(drawing.width, drawing.height);
				(drawing.width, InkScaling::Fit)
			};
			assert_eq!(drawing.scaling, scaling);
			assert_eq!(size, if edge { frame.band } else { frame.corner });
		}
	}

	#[test]
	fn a_frame_draws_in_the_outline_at_the_pen_of_its_ink() {
		let ink = button();
		let frame = ink.frame().expect("a frame");
		let pen = InkPaint::Stroke {
			tone: ink.outline.expect("an outline"),
			width: ink.theme.stroke_width,
		};
		for piece in &frame.pieces {
			assert_eq!(piece.drawing.paths[0].paint, pen);
			for path in &piece.drawing.paths[1..] {
				let InkPaint::Stroke { tone, width } = path.paint else {
					panic!("a frame is drawn in strokes");
				};
				assert_eq!(tone, pen.tone());
				assert!(width < ink.theme.stroke_width);
			}
		}
	}

	#[test]
	fn the_same_seed_draws_the_same_frame() {
		let ink = button();
		assert_eq!(ink.frame(), ink.frame());
		assert_ne!(ink.frame(), Ink { seed: 4, ..ink }.frame());
	}

	#[test]
	fn a_capsule_is_as_round_as_it_is_tall() {
		let badge = components::badge(1, FillStyle::Solid, None, Theme::SKRIBBLE);
		let frame = badge.frame().expect("a frame");
		assert_eq!(frame.radius, 11.5);
		assert_eq!(frame.solid, Some(Theme::SKRIBBLE.accent_at(0)));
	}

	#[test]
	fn a_sketched_fill_covers_the_inside_and_needs_no_outline_of_its_own() {
		let theme = Theme::SKRIBBLE;
		let card = components::card(1, FillStyle::Hachure, None, theme);
		let frame = card.frame().expect("a frame");
		assert_eq!(frame.solid, None);
		let sketch = frame.sketch.expect("a sketch");
		assert_eq!(sketch.width, card.canvas.width - card.canvas.inset * 2.0);
		assert!(
			sketch
				.paths
				.iter()
				.all(|path| path.paint.tone() == theme.marker())
		);
	}

	#[test]
	fn a_frame_without_an_outline_is_its_fill() {
		let frame = button().without_outline().frame().expect("a frame");
		assert!(frame.pieces.is_empty());
		assert_eq!(frame.solid, Some(Theme::SKRIBBLE.paper()));
	}

	#[test]
	fn only_shapes_with_corners_have_a_frame() {
		let ink = button();
		for shape in [
			InkShape::Ellipse,
			InkShape::Rule,
			InkShape::Underline,
			InkShape::Check,
			InkShape::Marker,
		] {
			assert_eq!(Ink { shape, ..ink }.frame(), None, "{shape:?}");
		}
		let square = Ink {
			shape: InkShape::Rectangle,
			..ink
		};
		assert_eq!(square.frame().map(|frame| frame.radius), Some(0.0));
	}

	#[test]
	fn a_radius_no_box_can_hold_is_drawn_as_round_as_it_fits() {
		let radius = |radius: f64| {
			let shape = InkShape::RoundedRectangle { radius };
			let frame = Ink { shape, ..button() }.frame().expect("a frame");
			frame.radius
		};
		assert_eq!(radius(500.0), 21.5);
		assert_eq!(radius(-3.0), 0.0);
		assert_eq!(radius(f64::NAN), 0.0);
	}
}

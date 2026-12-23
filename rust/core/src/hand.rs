//! An unsteady hand that draws smooth lines the same way every time.
//!
//! `skribble_jaspr` draws its meadow with the same hand, so a seed grows the
//! same flowers on both.

use std::f64::consts::PI;
use std::fmt::Write as _;

use skribble_rough::Point;
use skribble_rough::Randomizer;
use skribble_rough::format_number;

/// Smooth lines, each a start and the curves that follow it.
#[derive(Debug, Clone, PartialEq, Default)]
pub(crate) struct Strokes(Vec<Stroke>);

#[derive(Debug, Clone, PartialEq)]
struct Stroke {
	start: Point,
	curves: Vec<[Point; 3]>,
	closed: bool,
}

impl Stroke {
	fn end(&self) -> Point {
		self.curves.last().map_or(self.start, |curve| curve[2])
	}
}

/// Straight lines from `start` through `points`, as curves.
fn straight(start: Point, points: &[Point]) -> impl Iterator<Item = [Point; 3]> + '_ {
	points.iter().scan(start, |from, to| {
		let curve = [*from, *to, *to];
		*from = *to;
		Some(curve)
	})
}

impl Strokes {
	/// One line through `curves` from `start`.
	pub(crate) fn line(start: Point, curves: Vec<[Point; 3]>, closed: bool) -> Self {
		Self(vec![Stroke {
			start,
			curves,
			closed,
		}])
	}

	/// Adds the lines of `other` after these.
	pub(crate) fn extend(&mut self, other: Self) {
		self.0.extend(other.0);
	}

	/// The first line, closed along a level `foot` under it.
	#[must_use]
	pub(crate) fn down_to(&self, foot: f64) -> Self {
		let Some(crest) = self.0.first() else {
			return Self::default();
		};
		let end = crest.end();
		let corners = [
			Point::new(end.x, foot),
			Point::new(crest.start.x, foot),
			crest.start,
		];
		let mut curves = crest.curves.clone();
		curves.extend(straight(end, &corners));
		Self::line(crest.start, curves, true)
	}

	/// The area between the first line and the first of `other`, which runs
	/// the same way.
	#[must_use]
	pub(crate) fn between(&self, other: &Self) -> Self {
		let (Some(near), Some(far)) = (self.0.first(), other.0.first()) else {
			return Self::default();
		};
		let mut curves = near.curves.clone();
		curves.extend(straight(near.end(), &[far.end()]));
		for (index, [from, to, _]) in far.curves.iter().enumerate().rev() {
			let end = match index {
				0 => far.start,
				_ => far.curves[index - 1][2],
			};
			curves.push([*to, *from, end]);
		}
		Self::line(near.start, curves, true)
	}

	/// The same lines with every point moved by `place`.
	#[must_use]
	pub(crate) fn placed(&self, place: impl Fn(Point) -> Point) -> Self {
		Self(
			self.0
				.iter()
				.map(|stroke| Stroke {
					start: place(stroke.start),
					curves: stroke
						.curves
						.iter()
						.map(|curve| curve.map(&place))
						.collect(),
					closed: stroke.closed,
				})
				.collect(),
		)
	}

	/// The lines as SVG path data with at most one decimal, which is plenty
	/// for a scene drawn larger than it shows.
	pub(crate) fn data(&self) -> String {
		self.write(push_number)
	}

	/// The lines as SVG path data with at most two decimals, for ink at its
	/// final size.
	pub(crate) fn fine_data(&self) -> String {
		self.write(|data, value| data.push_str(&format_number(value, 2)))
	}

	fn write(&self, push_number: impl Fn(&mut String, f64)) -> String {
		let push_pair = |data: &mut String, point: Point| {
			push_number(data, point.x);
			data.push(' ');
			push_number(data, point.y);
		};
		let mut data = String::new();
		for stroke in &self.0 {
			data.push('M');
			push_pair(&mut data, stroke.start);
			for curve in &stroke.curves {
				data.push('C');
				for (index, point) in curve.iter().enumerate() {
					if index > 0 {
						data.push(' ');
					}
					push_pair(&mut data, *point);
				}
			}
			if stroke.closed {
				data.push('Z');
			}
		}
		data
	}
}

/// Writes `value` with at most one decimal, a tie rounded away from zero as
/// Dart's `toStringAsFixed` rounds it.
fn push_number(data: &mut String, value: f64) {
	let tenths = value * 10.0;
	let tie = tenths.fract().abs() == 0.5 && (value * 4.0).fract() == 0.0;
	let start = data.len();
	if tie {
		let _ = write!(data, "{:.1}", tenths.round() / 10.0);
	} else {
		let _ = write!(data, "{value:.1}");
	}
	if data.ends_with(".0") {
		data.truncate(data.len() - 2);
	}
	if &data[start..] == "-0" {
		data.truncate(start);
		data.push('0');
	}
}

/// The point `radius` from `at` in the direction of `angle`.
pub(crate) fn polar(angle: f64, radius: f64, at: Point) -> Point {
	Point::new(at.x + angle.cos() * radius, at.y + angle.sin() * radius)
}

/// The middle of a drawing that is placed later.
pub(crate) const ORIGIN: Point = Point { x: 0.0, y: 0.0 };

/// An unsteady hand that draws the same way every time from one seed.
#[derive(Debug, Clone)]
pub(crate) struct Hand(Randomizer);

impl Hand {
	pub(crate) fn new(seed: i64) -> Self {
		Self(Randomizer::new(seed))
	}

	/// A number from `low` up to `high`.
	pub(crate) fn between(&mut self, low: f64, high: f64) -> f64 {
		low + self.0.next_double() * (high - low)
	}

	/// A whole number from zero up to `count`.
	pub(crate) fn pick(&mut self, count: usize) -> usize {
		self.0.next_int(count as u32) as usize
	}

	/// A round loop of `radius` about `at`.
	pub(crate) fn circle(&mut self, at: Point, radius: f64) -> Strokes {
		let points: Vec<Point> = (0..8)
			.map(|i| polar(f64::from(i) * PI / 4.0, radius, at))
			.collect();
		self.smooth(&points, true, radius * 0.02)
	}

	/// A smooth line through `points`, each nudged by up to `wobble`.
	pub(crate) fn smooth(&mut self, points: &[Point], closed: bool, wobble: f64) -> Strokes {
		let hand: Vec<Point> = points
			.iter()
			.map(|point| {
				let x = point.x + self.between(-wobble, wobble);
				Point::new(x, point.y + self.between(-wobble, wobble))
			})
			.collect();
		smooth(&hand, closed)
	}
}

/// A line that passes smoothly through `points`.
pub(crate) fn smooth(points: &[Point], closed: bool) -> Strokes {
	let count = points.len() as isize;
	let Some(start) = points.first() else {
		return Strokes::default();
	};
	let at = |i: isize| {
		let index = if closed {
			i.rem_euclid(count)
		} else {
			i.clamp(0, count - 1)
		};
		points[index as usize]
	};
	let curves = (0..if closed { count } else { count - 1 })
		.map(|i| {
			let (before, from, to, after) = (at(i - 1), at(i), at(i + 1), at(i + 2));
			[
				Point::new(
					from.x + (to.x - before.x) / 6.0,
					from.y + (to.y - before.y) / 6.0,
				),
				Point::new(
					to.x - (after.x - from.x) / 6.0,
					to.y - (after.y - from.y) / 6.0,
				),
				to,
			]
		})
		.collect();
	Strokes::line(*start, curves, closed)
}

#[cfg(test)]
mod tests {
	use super::*;

	fn number(value: f64) -> String {
		let mut data = String::new();
		push_number(&mut data, value);
		data
	}

	#[test]
	fn numbers_keep_one_decimal_as_dart_rounds_them() {
		assert_eq!(number(8.25), "8.3");
		assert_eq!(number(-8.25), "-8.3");
		assert_eq!(number(8.75), "8.8");
		assert_eq!(number(0.15), "0.1");
		assert_eq!(number(12.0), "12");
		assert_eq!(number(-0.02), "0");
	}

	#[test]
	fn a_smooth_line_passes_through_its_points() {
		let points = [(0.0, 0.0), (10.0, 5.0), (20.0, 0.0)].map(Point::from);
		let open = smooth(&points, false);
		assert_eq!(open.0[0].curves.len(), 2);
		assert_eq!(open.0[0].curves[1][2], points[2]);
		assert!(!open.data().contains('Z'));
		let closed = smooth(&points, true);
		assert_eq!(closed.0[0].curves[2][2], points[0]);
		assert!(closed.data().ends_with('Z'));
		assert!(smooth(&[], true).data().is_empty());
	}

	#[test]
	fn the_same_seed_draws_the_same_line() {
		let draw = |seed| Hand::new(seed).circle(ORIGIN, 20.0);
		assert_eq!(draw(3), draw(3));
		assert_ne!(draw(3), draw(4));
	}
}

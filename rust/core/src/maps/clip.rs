//! Cutting shapes down to the part of the paper that is worth drawing.

use skribble_rough::Point;

use crate::maps::Camera;

/// The left, top, right, and bottom edge of some paper, in viewport pixels.
pub(super) type Edges = [f64; 4];

/// The gap between two hachure lines of an area, in pixels.
pub(super) const HACHURE_GAP: f64 = 9.0;
/// The angle of the hachure, in degrees. The lines stand square to it.
pub(super) const HACHURE_ANGLE: f64 = 320.0;

/// The paper that gets rough ink: the viewport and some room round it.
///
/// Ink costs as much as it is long, and a country at street level is millions
/// of pixels long. The paper only moves on once the map has been dragged about
/// 250 pixels, by a whole number of hachure lines, so the ink lies still under
/// a finger.
pub(super) fn paper(camera: &Camera, width: f32, height: f32) -> Edges {
	/// No cut shows this far outside the map.
	const ROOM: f64 = 64.0;
	let across = (HACHURE_ANGLE + 90.0).to_radians();
	let step_x = 22.0 * HACHURE_GAP / across.sin();
	let step_y = 18.0 * HACHURE_GAP / across.cos();
	let (x, y) = camera.project_f64(camera.center);
	let span = |center: f64, size: f32, step: f64| {
		let half = f64::from(size) / 2.0;
		let origin = center - half;
		(
			((origin - ROOM) / step).floor() * step - origin,
			((center + half + ROOM) / step).ceil() * step - origin,
		)
	};
	let (left, right) = span(x, width, step_x);
	let (top, bottom) = span(y, height, step_y);
	[left, top, right, bottom]
}

/// How far a point is inside an edge, or outside it when negative.
type Inside = fn(Point, f64) -> f64;

/// The four sides of some paper.
fn sides([left, top, right, bottom]: Edges) -> [(Inside, f64); 4] {
	[
		(|point, edge| point.x - edge, left),
		(|point, edge| edge - point.x, right),
		(|point, edge| point.y - edge, top),
		(|point, edge| edge - point.y, bottom),
	]
}

/// The place `along` the way from `from` to `to`.
fn between(from: Point, to: Point, along: f64) -> Point {
	Point::new(
		from.x + (to.x - from.x) * along,
		from.y + (to.y - from.y) * along,
	)
}

/// The part of a ring on the paper, one side at a time (Sutherland and
/// Hodgman). It also runs along the sides, where no one sees it.
pub(super) fn cut_ring(mut ring: Vec<Point>, paper: Edges) -> Vec<Point> {
	for (inside, edge) in sides(paper) {
		let Some(mut previous) = ring.last().copied() else {
			break;
		};
		let mut kept = Vec::with_capacity(ring.len() + 4);
		for point in ring {
			let (from, to) = (inside(previous, edge), inside(point, edge));
			if (from < 0.0) != (to < 0.0) {
				kept.push(between(previous, point, from / (from - to)));
			}
			if to >= 0.0 {
				kept.push(point);
			}
			previous = point;
		}
		ring = kept;
	}
	ring
}

/// The parts of a line on the paper (Liang and Barsky).
pub(super) fn cut_line(line: &[Point], paper: Edges) -> Vec<Vec<Point>> {
	let mut parts: Vec<Vec<Point>> = Vec::new();
	let mut whole = false;
	for leg in line.windows(2) {
		let (mut first, mut last) = (0.0_f64, 1.0_f64);
		for (inside, edge) in sides(paper) {
			let (from, to) = (inside(leg[0], edge), inside(leg[1], edge));
			if from < 0.0 && to < 0.0 {
				last = -1.0;
			} else if from < 0.0 {
				first = first.max(from / (from - to));
			} else if to < 0.0 {
				last = last.min(from / (from - to));
			}
		}
		if first > last {
			whole = false;
			continue;
		}
		let end = if last < 1.0 {
			between(leg[0], leg[1], last)
		} else {
			leg[1]
		};
		match parts.last_mut() {
			Some(part) if whole => part.push(end),
			_ if first > 0.0 => parts.push(vec![between(leg[0], leg[1], first), end]),
			_ => parts.push(vec![leg[0], end]),
		}
		whole = last >= 1.0;
	}
	parts
}

#[cfg(test)]
mod tests {
	use super::*;
	use crate::maps::LatLng;

	const PAPER: Edges = [0.0, 0.0, 100.0, 50.0];

	fn line(points: &[(f64, f64)]) -> Vec<Point> {
		points.iter().map(|&(x, y)| Point::new(x, y)).collect()
	}

	#[test]
	fn a_shape_on_the_paper_stays_as_it_is() {
		let shape = line(&[(10.0, 10.0), (90.0, 10.0), (50.0, 40.0), (10.0, 10.0)]);
		assert_eq!(cut_ring(shape.clone(), PAPER), shape);
		assert_eq!(cut_line(&shape, PAPER), [shape]);
	}

	#[test]
	fn a_line_is_cut_where_it_leaves_and_comes_back() {
		let there_and_back = line(&[(-50.0, 10.0), (50.0, 10.0), (150.0, 10.0), (50.0, 30.0)]);
		assert_eq!(
			cut_line(&there_and_back, PAPER),
			[
				line(&[(0.0, 10.0), (50.0, 10.0), (100.0, 10.0)]),
				line(&[(100.0, 20.0), (50.0, 30.0)]),
			]
		);
		for outside in [
			[(-50.0, 10.0), (-10.0, 90.0)],
			// Past a corner: each end is outside another side.
			[(-20.0, 40.0), (20.0, 80.0)],
		] {
			assert!(cut_line(&line(&outside), PAPER).is_empty(), "{outside:?}");
		}
	}

	#[test]
	fn a_ring_round_the_paper_becomes_the_paper() {
		let country = line(&[(-1e8, -1e8), (1e8, -1e8), (1e8, 1e8), (-1e8, 1e8)]);
		let cut = cut_ring(country, PAPER);
		assert_eq!(cut.len(), 4);
		for corner in line(&[(0.0, 0.0), (100.0, 0.0), (100.0, 50.0), (0.0, 50.0)]) {
			let near = |point: &Point| point.distance_to(corner) < 1e-6;
			assert!(cut.iter().any(near), "{corner:?} in {cut:?}");
		}
	}

	#[test]
	fn the_paper_covers_the_map_and_moves_by_whole_hachure_lines() {
		let (width, height) = (360.0, 300.0);
		let start = Camera::new(LatLng::new(51.5, -0.12), 18.0);
		let across = (HACHURE_ANGLE + 90.0).to_radians();
		let mut starts = Vec::new();
		for step in 0..400_u16 {
			let camera = start.dragged(f32::from(step) * 3.0, f32::from(step) * -2.0);
			let [left, top, right, bottom] = paper(&camera, width, height);
			assert!(left <= -64.0 && top <= -64.0, "{step}: {left}, {top}");
			assert!(
				right >= 424.0 && bottom >= 364.0,
				"{step}: {right}, {bottom}"
			);
			assert!(right - left < 1000.0 && bottom - top < 1000.0);

			// Which hachure line of the world the corner is on.
			let (x, y) = camera.project_f64(camera.center);
			let (x, y) = (x - 180.0 + left, y - 150.0 + top);
			let lines = (x * across.sin() + y * across.cos()) / HACHURE_GAP;
			let off = (lines - lines.round()).abs();
			assert!(off < 1e-3, "{step}: {off}");
			if starts.last() != Some(&lines.round()) {
				starts.push(lines.round());
			}
		}
		assert!(starts.len() < 14, "moved {} times", starts.len());
	}
}

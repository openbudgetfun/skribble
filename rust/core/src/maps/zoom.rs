//! Hand-drawn zoom and move buttons for a controlled map camera.

use skribble_rough::DrawConfig;
use skribble_rough::DrawOptions;
use skribble_rough::FillOptions;
use skribble_rough::FillStyle;
use skribble_rough::Filler;
use skribble_rough::Generator;
use skribble_rough::RoughPen;
use skribble_rough::RoughSvgPaths;

use crate::InkDrawing;
use crate::InkScaling;
use crate::Theme;
use crate::maps::Camera;
use crate::maps::MAX_ZOOM;
use crate::maps::MIN_ZOOM;

/// The width and height of each zoom button, in logical pixels.
pub const ZOOM_BUTTON_SIZE: f32 = 44.0;

/// The zooms a pair of zoom buttons propose from `zoom`: one `step` closer
/// and one `step` further, each clamped to [`MIN_ZOOM`] through [`MAX_ZOOM`].
///
/// Returns `None` when `zoom` or `step` is not finite, or `step` is not
/// positive.
///
/// ```
/// use skribble_core::maps::MAX_ZOOM;
/// use skribble_core::maps::zoom_steps;
///
/// assert_eq!(zoom_steps(12.0, 1.0), Some((13.0, 11.0)));
/// assert_eq!(zoom_steps(MAX_ZOOM, 2.0), Some((MAX_ZOOM, MAX_ZOOM - 2.0)));
/// assert_eq!(zoom_steps(12.0, 0.0), None);
/// ```
pub fn zoom_steps(zoom: f64, step: f64) -> Option<(f64, f64)> {
	(zoom.is_finite() && step.is_finite() && step > 0.0).then(|| {
		(
			(zoom + step).clamp(MIN_ZOOM, MAX_ZOOM),
			(zoom - step).clamp(MIN_ZOOM, MAX_ZOOM),
		)
	})
}

/// The paper and the rounded, rough border of one zoom button,
/// [`ZOOM_BUTTON_SIZE`] square.
pub fn zoom_button_drawing(seed: i64, theme: Theme) -> InkDrawing {
	let options = DrawOptions {
		seed,
		roughness: theme.roughness.min(1.25),
		pen: RoughPen::UNIFORM,
		..DrawOptions::default()
	};
	let mut generator = Generator::new(
		DrawConfig::new(options),
		Filler::new(
			FillStyle::Solid,
			FillOptions::default(),
			DrawConfig::new(options),
		),
	);
	let inset = 3.0;
	let side = f64::from(ZOOM_BUTTON_SIZE) - inset * 2.0;
	let paths = RoughSvgPaths::from_drawable(
		&generator.rounded_rectangle(inset, inset, side, side, [9.0; 4]),
	);
	let size = f64::from(ZOOM_BUTTON_SIZE);
	let mut drawing = InkDrawing::new(size, size, InkScaling::Fit);
	drawing.push_fill(paths.solid, theme.paper());
	drawing.push_stroke(paths.outline, theme.ink(), theme.stroke_width);
	drawing
}

/// Which way a button moves the map.
///
/// ```
/// use skribble_core::maps::Camera;
/// use skribble_core::maps::LatLng;
/// use skribble_core::maps::PanDirection;
///
/// let camera = Camera::new(LatLng::new(51.5, -0.12), 14.0);
/// let north = PanDirection::North.step(camera, 80.0);
/// assert!(north.center.lat > camera.center.lat);
/// ```
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum PanDirection {
	/// Show more of the west.
	West,
	/// Show more of the north.
	North,
	/// Show more of the south.
	South,
	/// Show more of the east.
	East,
}

impl PanDirection {
	/// Every direction, in the order of the arrow keys on most keyboards when
	/// read from the left.
	pub const ALL: [Self; 4] = [Self::West, Self::North, Self::South, Self::East];

	/// `camera`, `pixels` further this way.
	#[must_use]
	pub fn step(self, camera: Camera, pixels: f32) -> Camera {
		let (x, y) = self.unit();
		camera.dragged(-x * pixels, -y * pixels)
	}

	/// One pixel this way on a screen, where y grows downwards.
	const fn unit(self) -> (f32, f32) {
		match self {
			Self::West => (-1.0, 0.0),
			Self::North => (0.0, -1.0),
			Self::South => (0.0, 1.0),
			Self::East => (1.0, 0.0),
		}
	}
}

/// One button that moves the map: the border of a zoom button round a
/// chevron, [`ZOOM_BUTTON_SIZE`] square.
pub fn pan_button_drawing(direction: PanDirection, seed: i64, theme: Theme) -> InkDrawing {
	let mut drawing = zoom_button_drawing(seed, theme);
	let middle = ZOOM_BUTTON_SIZE / 2.0;
	let (x, y) = direction.unit();
	let at = |along: f32, across: f32| {
		format!(
			"{} {}",
			middle + x * along + y * across,
			middle + y * along + x * across
		)
	};
	let chevron = format!("M{}L{}L{}", at(-3.0, -7.0), at(4.0, 0.0), at(-3.0, 7.0));
	drawing.push_stroke(chevron, theme.ink(), theme.stroke_width + 0.5);
	drawing
}

#[cfg(test)]
mod tests {
	use super::*;
	use crate::maps::LatLng;

	#[test]
	fn a_step_there_and_back_ends_where_it_began() {
		let camera = Camera::new(LatLng::new(51.5, -0.12), 14.0);
		let [west, north, south, east] = PanDirection::ALL.map(|way| way.step(camera, 80.0).center);
		assert!(west.lng < camera.center.lng && east.lng > camera.center.lng);
		assert!(north.lat > camera.center.lat && south.lat < camera.center.lat);
		let back = PanDirection::East.step(PanDirection::West.step(camera, 80.0), 80.0);
		assert!((back.center.lng - camera.center.lng).abs() < 1e-9);
	}

	#[test]
	fn a_chevron_points_the_way_it_moves() {
		let tip = |direction| {
			let drawing = pan_button_drawing(direction, 1, Theme::SKRIBBLE);
			let data = &drawing.paths.last().unwrap().data;
			data.split('L').nth(1).unwrap().to_owned()
		};
		let tips = PanDirection::ALL.map(tip);
		assert_eq!(tips, ["18 22", "22 18", "22 26", "26 22"]);
	}

	#[test]
	fn steps_clamp_to_the_zoom_range() {
		assert_eq!(zoom_steps(MIN_ZOOM, 1.0), Some((MIN_ZOOM + 1.0, MIN_ZOOM)));
		assert_eq!(zoom_steps(f64::NAN, 1.0), None);
		assert_eq!(zoom_steps(3.0, -1.0), None);
		assert_eq!(zoom_steps(3.0, f64::INFINITY), None);
	}

	#[test]
	fn a_button_is_paper_inside_one_ink_stroke() {
		let drawing = zoom_button_drawing(1, Theme::SKRIBBLE);
		assert_eq!(drawing.paths.len(), 2);
		assert_eq!(drawing.paths[0].paint.tone(), Theme::SKRIBBLE.paper());
		assert_eq!(drawing.paths[1].paint.tone(), Theme::SKRIBBLE.ink());
		assert_eq!(drawing.width, f64::from(ZOOM_BUTTON_SIZE));
		assert_ne!(drawing, zoom_button_drawing(2, Theme::SKRIBBLE));
	}
}

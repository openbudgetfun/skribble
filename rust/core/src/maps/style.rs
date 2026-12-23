//! Map backgrounds: the paper behind the ink and its faint graticule.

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
use crate::Palette;
use crate::Theme;
use crate::Tone;
use crate::colorway::Rgba;
use crate::colorway::mix;
use crate::colorway::swatch;
use crate::maps::Camera;
use crate::maps::LatLng;
use crate::maps::MAX_LATITUDE;

/// The paper a map is drawn on, and the grid sketched over it.
///
/// A map has no tiles and no network, so its background is ink on paper. The
/// presets follow Notebook's paper and night colours, and a map with no named
/// style uses [`MapStyle::PAPER`]. Build your own when a product has its own
/// colour:
///
/// ```
/// use skribble_core::Palette;
/// use skribble_core::Tone;
/// use skribble_core::maps::MapStyle;
///
/// pub const BLUE: MapStyle = MapStyle {
/// 	paper: Tone::fixed(Palette::LIGHT.accent),
/// 	graticule: None,
/// 	ink: None,
/// };
/// assert!(BLUE.graticule.is_none());
/// ```
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct MapStyle {
	/// The colour behind every feature and pin.
	pub paper: Tone,
	/// The colour of the hand-drawn graticule, or `None` for plain paper.
	pub graticule: Option<Tone>,
	/// The ink for routes, outlines, points, and pin labels on this paper, or
	/// `None` for the theme's ink. Dark paper needs light ink in both
	/// appearances.
	pub ink: Option<Tone>,
}

impl MapStyle {
	/// Notebook paper with a faint ink graticule, in both light and dark
	/// appearances: white by day and deep indigo night after dark.
	pub const PAPER: Self = Self {
		paper: Tone {
			light: swatch::PAPER,
			dark: swatch::NIGHT,
		},
		graticule: Some(Tone {
			light: Rgba::new(0x2a, 0x1a, 0x40, 0x24),
			dark: Rgba::new(0xff, 0xff, 0xff, 0x28),
		}),
		ink: None,
	};

	/// Notebook night paper with a paper graticule, the low-light preset.
	pub const DARK: Self = Self {
		paper: Tone::fixed(swatch::NIGHT),
		graticule: Some(Tone {
			light: Rgba::new(0xff, 0xff, 0xff, 0x38),
			dark: Rgba::new(0xff, 0xff, 0xff, 0x30),
		}),
		ink: Some(Tone::fixed(swatch::PAPER)),
	};

	/// Notebook paper with nothing sketched over it.
	pub const PLAIN: Self = Self {
		paper: Tone {
			light: swatch::PAPER,
			dark: swatch::NIGHT,
		},
		graticule: None,
		ink: None,
	};
}

impl MapStyle {
	/// A map on `paper`, such as a green tint for the land round a park, with
	/// a graticule in its own shade.
	///
	/// ```
	/// use skribble_core::Theme;
	/// use skribble_core::maps::MapStyle;
	///
	/// let theme = Theme::SKRIBBLE;
	/// let land = MapStyle::tinted(theme.tint_at(3), theme);
	/// assert_eq!(land.paper, theme.tint_at(3));
	/// ```
	#[must_use]
	pub fn tinted(paper: Tone, theme: Theme) -> Self {
		let ink = theme.ink();
		let line = |ink: Rgba, paper: Rgba| mix(ink, paper, 0.18);
		Self {
			paper,
			graticule: Some(Tone {
				light: line(ink.light, paper.light),
				dark: line(ink.dark, paper.dark),
			}),
			ink: None,
		}
	}

	/// `theme` on this style's paper, in this style's ink when it has one.
	#[must_use]
	pub fn inked(self, theme: Theme) -> Theme {
		let ink = self.ink.unwrap_or(theme.ink());
		Theme {
			light: Palette {
				paper: self.paper.light,
				ink: ink.light,
				..theme.light
			},
			dark: Palette {
				paper: self.paper.dark,
				ink: ink.dark,
				..theme.dark
			},
			..theme
		}
	}
}

impl Default for MapStyle {
	fn default() -> Self {
		Self::PAPER
	}
}

/// The fewest pixels allowed between neighbouring graticule lines.
const MIN_GRID_SPACING: f64 = 56.0;

/// The degree steps a graticule may choose from, fine to coarse.
const GRID_STEPS: [f64; 13] = [
	0.01, 0.02, 0.05, 0.1, 0.25, 0.5, 1.0, 2.0, 5.0, 10.0, 20.0, 30.0, 45.0,
];

/// The faint, hand-drawn grid of latitude and longitude lines for `camera`,
/// in the map's own pixel space.
pub fn graticule(camera: Camera, width: f32, height: f32, tone: Tone, seed: i64) -> InkDrawing {
	let mut drawing = InkDrawing::new(f64::from(width), f64::from(height), InkScaling::Fit);
	let world = camera.world_size();
	if !world.is_finite() || world <= 0.0 {
		return drawing;
	}
	let step = grid_step(world);
	let mut index = 0_i64;

	// Longitude lines are evenly spaced in world pixels, so they need no
	// wrapping: each multiple of the step lands on one screen column.
	let (centre_x, _) = camera.project_f64(camera.center);
	let left = centre_x - f64::from(width) / 2.0;
	let spacing = world * step / 360.0;
	if spacing > 0.0 {
		let first = (left / spacing).floor() as i64;
		let last = ((left + f64::from(width)) / spacing).ceil() as i64;
		if last - first <= 400 {
			for line in first..=last {
				let x = line as f64 * spacing - left;
				push_line(
					&mut drawing,
					(x, 0.0, x, f64::from(height)),
					tone,
					seed.wrapping_add(index),
				);
				index = index.wrapping_add(1);
			}
		}
	}

	// Latitude lines are not evenly spaced in pixels, so each one is projected
	// and kept only when it lands inside the viewport.
	let top = camera
		.unproject(width / 2.0, 0.0, width, height)
		.lat
		.min(MAX_LATITUDE);
	let bottom = camera
		.unproject(width / 2.0, height, width, height)
		.lat
		.max(-MAX_LATITUDE);
	let first = (bottom / step).floor() as i64;
	let last = (top / step).ceil() as i64;
	if last - first <= 200 {
		for line in first..=last {
			let latitude = (line as f64 * step).clamp(-MAX_LATITUDE, MAX_LATITUDE);
			let (_, y) = camera.project(LatLng::new(latitude, camera.center.lng), width, height);
			push_line(
				&mut drawing,
				(0.0, f64::from(y), f64::from(width), f64::from(y)),
				tone,
				seed.wrapping_add(index),
			);
			index = index.wrapping_add(1);
		}
	}

	drawing
}

/// The finest step whose lines stay at least [`MIN_GRID_SPACING`] apart.
fn grid_step(world: f64) -> f64 {
	let mut step = GRID_STEPS[GRID_STEPS.len() - 1];
	for candidate in GRID_STEPS {
		if world * candidate / 360.0 >= MIN_GRID_SPACING {
			step = candidate;
			break;
		}
	}
	step
}

/// Adds one faint, slightly wobbly line to the graticule.
fn push_line(drawing: &mut InkDrawing, line: (f64, f64, f64, f64), tone: Tone, seed: i64) {
	let options = DrawOptions {
		seed,
		roughness: 0.7,
		max_randomness_offset: 0.7,
		line_wobble: 0.25,
		pen: RoughPen::UNIFORM,
		..DrawOptions::default()
	};
	let mut generator = Generator::new(
		DrawConfig::new(options),
		Filler::new(
			FillStyle::None,
			FillOptions::default(),
			DrawConfig::new(options),
		),
	);
	let paths = RoughSvgPaths::from_drawable(&generator.line(line.0, line.1, line.2, line.3));
	drawing.push_stroke(paths.outline, tone, 1.0);
}

#[cfg(test)]
mod tests {
	use super::*;

	const SIZE: (f32, f32) = (320.0, 200.0);

	fn camera() -> Camera {
		Camera::new(LatLng::new(0.0, 0.0), 2.0)
	}

	#[test]
	fn a_graticule_draws_lines_in_its_tone() {
		let drawing = graticule(
			camera(),
			SIZE.0,
			SIZE.1,
			MapStyle::PAPER.graticule.expect("a grid"),
			1,
		);
		assert!(!drawing.is_empty());
		assert!(
			drawing
				.paths
				.iter()
				.all(|path| path.paint.tone() == MapStyle::PAPER.graticule.expect("a grid"))
		);
	}

	#[test]
	fn the_grid_step_keeps_lines_apart_at_every_zoom() {
		for zoom in 0..=20 {
			let world = 512.0 * 2f64.powi(zoom);
			let step = grid_step(world);
			let spacing = world * step / 360.0;
			assert!(spacing >= MIN_GRID_SPACING, "zoom {zoom} spaced {spacing}");
		}
	}

	#[test]
	fn the_same_seed_draws_the_same_graticule() {
		let tone = MapStyle::PAPER.graticule.expect("a grid");
		assert_eq!(
			graticule(camera(), SIZE.0, SIZE.1, tone, 2),
			graticule(camera(), SIZE.0, SIZE.1, tone, 2)
		);
	}

	#[test]
	fn plain_paper_names_no_grid() {
		assert!(MapStyle::PLAIN.graticule.is_none());
		assert!(MapStyle::PAPER.graticule.is_some());
		assert!(MapStyle::DARK.graticule.is_some());
		assert_eq!(MapStyle::default(), MapStyle::PAPER);
	}

	/// Notebook's map paper and ink are what `packages/skribble_maps` draws
	/// under the Notebook theme: `theme.fillColor` (#ffffff / #181232) behind
	/// the map and `theme.borderColor` (#2a1a40 / #ffffff) for its ink.
	#[test]
	fn the_map_defaults_use_notebook_paper_and_ink() {
		let theme = Theme::SKRIBBLE;
		assert_eq!(MapStyle::PAPER.paper, theme.paper());
		assert_eq!(MapStyle::PLAIN.paper, theme.paper());
		assert_eq!(MapStyle::PAPER.paper.light, Rgba::hex(0xff_ff_ff));
		assert_eq!(
			MapStyle::PAPER.paper.dark,
			Rgba::new(0x18, 0x12, 0x32, 0xff)
		);
		assert_eq!(MapStyle::PLAIN.paper.light, Rgba::hex(0xff_ff_ff));
		assert_eq!(
			MapStyle::PLAIN.paper.dark,
			Rgba::new(0x18, 0x12, 0x32, 0xff)
		);
		assert_eq!(MapStyle::PAPER.ink, None);
		assert_eq!(MapStyle::PLAIN.ink, None);
		assert_eq!(
			MapStyle::PAPER.graticule.expect("a grid").light,
			Rgba::new(0x2a, 0x1a, 0x40, 0x24)
		);
		assert_eq!(
			MapStyle::PAPER.graticule.expect("a grid").dark,
			Rgba::new(0xff, 0xff, 0xff, 0x28)
		);

		assert_eq!(MapStyle::DARK.paper, Tone::fixed(swatch::NIGHT));
		assert_eq!(
			MapStyle::DARK.paper.light,
			Rgba::new(0x18, 0x12, 0x32, 0xff)
		);
		assert_eq!(MapStyle::DARK.paper.dark, Rgba::new(0x18, 0x12, 0x32, 0xff));
		assert_eq!(MapStyle::DARK.ink, Some(Tone::fixed(theme.ink().dark)));
		assert_eq!(MapStyle::DARK.ink, Some(Tone::fixed(Rgba::hex(0xff_ff_ff))));
		assert_eq!(
			MapStyle::DARK.inked(theme).ink(),
			Tone::fixed(theme.ink().dark)
		);
	}
}

#[cfg(test)]
mod ink_tests {
	use super::*;

	#[test]
	fn dark_paper_inks_in_chalk_and_paper_keeps_the_theme() {
		let theme = Theme::SKRIBBLE;
		let chalk = MapStyle::DARK.inked(theme).ink();
		assert_eq!(chalk, MapStyle::DARK.ink.expect("dark paper has ink"));
		assert_ne!(chalk, theme.ink());
		assert_eq!(MapStyle::PAPER.inked(theme), theme);
		assert_eq!(MapStyle::PLAIN.inked(theme), theme);
	}

	#[test]
	fn a_map_is_drawn_on_its_own_paper() {
		let theme = Theme::SKRIBBLE;
		let land = MapStyle::tinted(theme.tint_at(3), theme);
		assert_eq!(land.inked(theme).paper(), theme.tint_at(3));
		assert_eq!(land.inked(theme).ink(), theme.ink());
		assert_eq!(
			MapStyle::DARK.inked(theme).paper(),
			Tone::fixed(swatch::NIGHT)
		);
		// The graticule is a darker shade by day and a lighter one by night.
		let line = land.graticule.expect("a grid");
		assert!(line.light.luminance() < land.paper.light.luminance());
		assert!(line.dark.luminance() > land.paper.dark.luminance());
	}
}

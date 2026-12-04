//! Hand-drawn icons as path data.
//!
//! Each icon set is a module behind its own Cargo feature, so an app compiles
//! only the sets it asks for, and the linker keeps only the icons it names.
//! The path data is the same geometry skribble's Flutter icon packages ship,
//! already bent by skribble's rough pass, so an icon looks the same in every
//! renderer.
//!
//! - `icons-lucide`: [`lucide`], the 2,056 Lucide outline icons (ISC).
//!
//! ```
//! # #[cfg(feature = "icons-lucide")]
//! # {
//! use skribble_core::Theme;
//! use skribble_core::colorway::Appearance;
//! use skribble_core::icons::lucide;
//!
//! let house = lucide::HOUSE.drawing(Theme::SKRIBBLE.ink());
//! assert!(house.to_svg(Appearance::Light).contains("<path"));
//!
//! // A name chosen at runtime works too.
//! assert_eq!(lucide::by_name("house"), Some(&lucide::HOUSE));
//! # }
//! ```

use crate::InkDrawing;
use crate::InkScaling;
use crate::Tone;

#[cfg(feature = "icons-lucide")]
#[rustfmt::skip]
pub mod lucide;

/// One path of an [`Icon`].
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct IconPath {
	/// SVG path data in the icon's coordinate space.
	pub data: &'static str,
	/// Whether the path is also filled, under its stroke.
	pub filled: bool,
}

/// A hand-drawn icon: stroked paths on a `width` by `height` grid.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Icon {
	/// The icon's name in its upstream set, such as `"a-arrow-down"`.
	pub name: &'static str,
	/// The width of the icon's grid.
	pub width: f32,
	/// The height of the icon's grid.
	pub height: f32,
	/// The stroke width the set draws with, in grid units.
	pub stroke_width: f32,
	/// The paths, bottom first.
	pub paths: &'static [IconPath],
}

impl Icon {
	/// The icon inked in `tone`, scaled evenly to whatever box it is drawn
	/// in.
	pub fn drawing(&self, tone: Tone) -> InkDrawing {
		self.drawing_with_stroke(tone, self.stroke_width)
	}

	/// The icon inked in `tone` with strokes `stroke_width` grid units wide.
	/// Thinner strokes read lighter, as `weight` does on Flutter's
	/// `WiredSvgIcon`.
	pub fn drawing_with_stroke(&self, tone: Tone, stroke_width: f32) -> InkDrawing {
		let mut drawing = InkDrawing::new(
			f64::from(self.width),
			f64::from(self.height),
			InkScaling::Fit,
		);
		for path in self.paths {
			if path.filled {
				drawing.push_fill(path.data.to_owned(), tone);
			}
			drawing.push_stroke(path.data.to_owned(), tone, stroke_width);
		}

		drawing
	}
}

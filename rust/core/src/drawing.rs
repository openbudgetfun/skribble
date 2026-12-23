//! Finished ink: path data and paint, ready for any renderer.
//!
//! Every recipe in this crate ends in an [`InkDrawing`]: SVG path data in the
//! drawing's own coordinate space, each path filled or stroked with a
//! [`Tone`]. A UI framework turns it into its own vector elements; anything
//! else can call [`InkDrawing::to_svg`].

use std::fmt::Write as _;

use skribble_rough::escape_attribute;
use skribble_rough::format_number;

use crate::Tone;
use crate::colorway::Appearance;
use crate::colorway::Rgba;

/// How one path is painted.
#[derive(Debug, Clone, Copy, PartialEq)]
pub enum InkPaint {
	/// Filled with a tone.
	Fill(Tone),
	/// Stroked with a tone, `width` logical pixels wide, with round caps and
	/// joins.
	Stroke {
		/// The stroke colour.
		tone: Tone,
		/// The stroke width, in logical pixels.
		width: f32,
	},
}

impl InkPaint {
	/// The tone this paint uses.
	pub const fn tone(self) -> Tone {
		match self {
			Self::Fill(tone) | Self::Stroke { tone, .. } => tone,
		}
	}
}

/// One path, as SVG path data, and its paint.
#[derive(Debug, Clone, PartialEq)]
pub struct InkPath {
	/// SVG path data in the drawing's coordinate space.
	pub data: String,
	/// How the path is painted.
	pub paint: InkPaint,
}

/// How a drawing fills a box of another size.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub enum InkScaling {
	/// Scale evenly and keep the drawing's proportions. Doodles, charts, maps,
	/// and pins drawn at their final size use this.
	#[default]
	Fit,
	/// Stretch to the box on both axes while strokes keep their width. The
	/// borders of boxes, buttons, and fields use this, so one drawing fits a
	/// component at any size.
	Stretch,
	/// Scale evenly until the drawing covers the box, standing in the middle
	/// of its foot, while strokes keep their width. What reaches past the box
	/// is for the renderer to clip. A [`Meadow`](crate::Meadow) uses this, so
	/// its hills fill a panel of any width.
	Cover,
}

/// A finished drawing: paths in paint order, in a `width` by `height`
/// coordinate space.
///
/// ```
/// use skribble_core::InkDrawing;
/// use skribble_core::InkScaling;
/// use skribble_core::Theme;
/// use skribble_core::colorway::Appearance;
///
/// let mut drawing = InkDrawing::new(20.0, 10.0, InkScaling::Fit);
/// drawing.push_stroke("M 1 1 L 19 9".to_owned(), Theme::SKRIBBLE.ink(), 1.6);
/// let svg = drawing.to_svg(Appearance::Light);
/// assert!(svg.starts_with("<svg"));
/// assert!(svg.contains(r##"stroke="#2a1a40""##));
/// ```
#[derive(Debug, Clone, PartialEq)]
pub struct InkDrawing {
	/// The width of the coordinate space the paths are drawn in.
	pub width: f64,
	/// The height of the coordinate space the paths are drawn in.
	pub height: f64,
	/// How the drawing fills a box of another size.
	pub scaling: InkScaling,
	/// The paths, bottom first.
	pub paths: Vec<InkPath>,
}

/// One path of a drawing in the finished colours of one appearance: see
/// [`InkDrawing::painted`].
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct PaintedPath<'a> {
	/// SVG path data in the drawing's coordinate space.
	pub data: &'a str,
	/// The colour inside the path.
	pub fill: Option<Rgba>,
	/// The colour of the line along the path, and its width in logical pixels.
	pub stroke: Option<(Rgba, f32)>,
}

/// A run of neighbouring paths that share one tone.
///
/// Renderers that recolour ink through the element's text colour, so a dark
/// mode class switches it, draw each run as one vector element.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct InkRun<'a> {
	/// The tone every path in the run uses.
	pub tone: Tone,
	/// The paths, bottom first.
	pub paths: &'a [InkPath],
}

impl InkDrawing {
	/// An empty drawing on a `width` by `height` canvas.
	pub const fn new(width: f64, height: f64, scaling: InkScaling) -> Self {
		Self {
			width,
			height,
			scaling,
			paths: Vec::new(),
		}
	}

	/// Adds `data` as a path filled with `tone`. Empty data adds nothing.
	pub fn push_fill(&mut self, data: String, tone: Tone) {
		if !data.is_empty() {
			self.paths.push(InkPath {
				data,
				paint: InkPaint::Fill(tone),
			});
		}
	}

	/// Adds `data` as a path stroked `width` wide with `tone`. Empty data adds
	/// nothing.
	pub fn push_stroke(&mut self, data: String, tone: Tone, width: f32) {
		if !data.is_empty() {
			self.paths.push(InkPath {
				data,
				paint: InkPaint::Stroke { tone, width },
			});
		}
	}

	/// Whether this drawing has anything to paint.
	pub fn is_empty(&self) -> bool {
		self.paths.is_empty()
	}

	/// The paths grouped into runs of one tone, bottom first.
	pub fn runs(&self) -> impl Iterator<Item = InkRun<'_>> {
		self.paths
			.chunk_by(|a, b| a.paint.tone() == b.paint.tone())
			.map(|paths| InkRun {
				tone: paths[0].paint.tone(),
				paths,
			})
	}

	/// What shows in `appearance`, bottom first, in finished colours.
	///
	/// A fill and the line round it are one path with two paints, and a path
	/// whose tone is clear in `appearance`, such as a moon by day, is left out.
	/// A scene of many tones costs a renderer one element this way, where
	/// [`Self::runs`] would cost it one for each change of tone.
	pub fn painted(&self, appearance: Appearance) -> Vec<PaintedPath<'_>> {
		let mut painted: Vec<PaintedPath<'_>> = Vec::new();
		for path in &self.paths {
			let color = path.paint.tone().get(appearance);
			if color.alpha == 0 {
				continue;
			}
			match path.paint {
				InkPaint::Fill(_) => painted.push(PaintedPath {
					data: &path.data,
					fill: Some(color),
					stroke: None,
				}),
				InkPaint::Stroke { width, .. } => {
					let stroke = Some((color, width));
					match painted.last_mut() {
						Some(last) if last.stroke.is_none() && last.data == path.data => {
							last.stroke = stroke;
						}
						_ => painted.push(PaintedPath {
							data: &path.data,
							fill: None,
							stroke,
						}),
					}
				}
			}
		}
		painted
	}

	/// The drawing as a standalone SVG document in `appearance`'s colours,
	/// `width` by `height` pixels. Paths that are clear in `appearance` are
	/// left out.
	///
	/// [`InkScaling::Stretch`] and [`InkScaling::Cover`] drawings keep their
	/// stroke widths through `vector-effect`, so they can be resized with CSS.
	pub fn to_svg(&self, appearance: Appearance) -> String {
		let width = format_number(self.width, 2);
		let height = format_number(self.height, 2);
		let aspect = match self.scaling {
			InkScaling::Fit => "",
			InkScaling::Stretch => r#" preserveAspectRatio="none""#,
			// Tall things in a scene stand a little over the top of their sheet.
			InkScaling::Cover => r#" preserveAspectRatio="xMidYMax slice" overflow="visible""#,
		};
		let mut svg = format!(
			r#"<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {width} {height}" width="{width}" height="{height}"{aspect} aria-hidden="true">"#
		);
		let effect = match self.scaling {
			InkScaling::Fit => "",
			InkScaling::Stretch | InkScaling::Cover => r#" vector-effect="non-scaling-stroke""#,
		};
		for path in self.painted(appearance) {
			let data = escape_attribute(path.data);
			let fill = path.fill.map_or_else(|| "none".to_owned(), Rgba::css_hex);
			let _ = write!(svg, r#"<path d="{data}" fill="{fill}""#);
			if let Some((color, width)) = path.stroke {
				let _ = write!(
					svg,
					r#" stroke="{}" stroke-width="{}" stroke-linecap="round" stroke-linejoin="round"{effect}"#,
					color.css_hex(),
					format_number(f64::from(width), 2),
				);
			}
			svg.push_str("/>");
		}
		svg.push_str("</svg>");
		svg
	}
}

#[cfg(test)]
mod tests {
	use super::*;
	use crate::Theme;

	fn drawing() -> InkDrawing {
		let theme = Theme::SKRIBBLE;
		let mut drawing = InkDrawing::new(100.0, 50.0, InkScaling::Fit);
		drawing.push_fill("M0 0 L10 0 L10 10 Z".to_owned(), theme.marker());
		drawing.push_stroke("M0 0 L5 5".to_owned(), theme.marker(), 1.2);
		drawing.push_stroke("M0 0 L10 10".to_owned(), theme.ink(), theme.stroke_width);
		drawing
	}

	#[test]
	fn paths_in_one_tone_form_one_run_in_paint_order() {
		let drawing = drawing();
		let runs: Vec<_> = drawing.runs().collect();
		assert_eq!(runs.len(), 2);
		assert_eq!(runs[0].tone, Theme::SKRIBBLE.marker());
		assert_eq!(runs[0].paths.len(), 2);
		assert_eq!(runs[1].tone, Theme::SKRIBBLE.ink());
	}

	#[test]
	fn empty_paths_are_dropped() {
		let mut drawing = InkDrawing::new(10.0, 10.0, InkScaling::Fit);
		drawing.push_fill(String::new(), Theme::SKRIBBLE.ink());
		drawing.push_stroke(String::new(), Theme::SKRIBBLE.ink(), 2.0);
		assert!(drawing.is_empty());
		assert_eq!(drawing.runs().count(), 0);
	}

	#[test]
	fn svg_paints_each_appearance() {
		let drawing = drawing();
		let light = drawing.to_svg(Appearance::Light);
		let dark = drawing.to_svg(Appearance::Dark);
		assert!(light.contains(r#"viewBox="0 0 100 50""#));
		assert!(light.contains(r##"fill="#fadb2c""##));
		assert!(light.contains(r##"stroke="#2a1a40""##));
		assert!(dark.contains(r##"stroke="#ffffff""##));
		assert!(!light.contains("preserveAspectRatio"));
	}

	#[test]
	fn stretched_svg_keeps_its_stroke_width() {
		let drawing = InkDrawing {
			scaling: InkScaling::Stretch,
			..drawing()
		};
		let svg = drawing.to_svg(Appearance::Light);
		assert!(svg.contains(r#"preserveAspectRatio="none""#));
		assert!(svg.contains(r#"vector-effect="non-scaling-stroke""#));
	}

	#[test]
	fn a_covering_svg_stands_on_its_foot_and_keeps_its_stroke_width() {
		let drawing = InkDrawing {
			scaling: InkScaling::Cover,
			..drawing()
		};
		let svg = drawing.to_svg(Appearance::Light);
		assert!(svg.contains(r#"preserveAspectRatio="xMidYMax slice""#));
		assert!(svg.contains(r#"vector-effect="non-scaling-stroke""#));
	}

	#[test]
	fn a_fill_and_the_line_round_it_are_painted_as_one_path() {
		let theme = Theme::SKRIBBLE;
		let mut drawing = InkDrawing::new(10.0, 10.0, InkScaling::Fit);
		drawing.push_fill("M0 0 L9 0 L9 9 Z".to_owned(), theme.marker());
		drawing.push_stroke("M0 0 L9 0 L9 9 Z".to_owned(), theme.ink(), 1.0);
		drawing.push_stroke("M0 0 L9 0 L9 9 Z".to_owned(), theme.ink(), 2.0);
		drawing.push_fill("M0 0 L5 0 L5 5 Z".to_owned(), theme.accent());
		drawing.push_stroke("M1 1 L5 5".to_owned(), theme.ink(), 1.0);

		let painted = drawing.painted(Appearance::Light);
		let shapes: Vec<_> = painted
			.iter()
			.map(|path| (path.fill, path.stroke))
			.collect();
		let ink = theme.light.ink;
		assert_eq!(
			shapes,
			[
				(Some(theme.light.marker), Some((ink, 1.0))),
				(None, Some((ink, 2.0))),
				(Some(theme.light.accent), None),
				(None, Some((ink, 1.0))),
			]
		);
	}

	#[test]
	fn what_only_shows_by_night_is_left_out_by_day() {
		let star = Theme::SKRIBBLE.marker().dark;
		let mut drawing = InkDrawing::new(10.0, 10.0, InkScaling::Fit);
		drawing.push_fill("M0 0 L9 0 L9 9 Z".to_owned(), Tone::by_night(star));
		assert!(drawing.painted(Appearance::Light).is_empty());
		assert_eq!(drawing.painted(Appearance::Dark)[0].fill, Some(star));
		assert!(!drawing.to_svg(Appearance::Light).contains("<path"));
	}
}

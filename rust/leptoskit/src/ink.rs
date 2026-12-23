//! skribble ink as leptoskit vector drawings, which every backend draws
//! natively.
//!
//! [`skribble_core`] describes everything it draws as an [`InkDrawing`]: path
//! data with a light and a dark [`Tone`] per path. This module is the only
//! place that knows how that becomes leptoskit elements: each run of paths in
//! one tone is one `Vector` painting with `currentColor`, and the element's
//! `text-[…] dark:text-[…]` class picks the colour, so dark mode recolours the
//! ink on every platform without redrawing it.

use std::cell::RefCell;
use std::collections::HashMap;
use std::mem::Discriminant;
use std::sync::Arc;

use leptoskit::native::Color;
use leptoskit::native::Drawing;
use leptoskit::native::Element;
use leptoskit::native::NativeKind;
use leptoskit::native::Paint;
use leptoskit::native::PathData;
use leptoskit::native::Stroke;
use leptoskit::native::VectorPath;
use leptoskit::native::VectorScaling;
use leptoskit::native::ViewBox;
use leptoskit::prelude::View;
use skribble_core::FillStyle;
use skribble_core::Ink;
use skribble_core::InkDrawing;
use skribble_core::InkPaint;
use skribble_core::InkPath;
use skribble_core::InkScaling;
use skribble_core::InkShape;
use skribble_core::Tone;
use skribble_core::colorway::Rgba;

/// Covers the parent, so the drawing stretches with it.
pub(crate) const COVER: &str = "absolute top-0 left-0 w-full h-full";

/// Maximum entries retained per thread-local drawing cache before clearing.
const MAX_CACHE_ENTRIES: usize = 512;
/// Maximum path count for caching arbitrary `InkDrawing` values in `vectors`/`layer`.
const MAX_CACHED_DRAWING_PATHS: usize = 8;
/// Maximum combined SVG path byte length for caching arbitrary `InkDrawing` values.
const MAX_CACHED_DRAWING_BYTES: usize = 8192;

/// The most path data drawn by one element. A native app refuses an element
/// whose properties take more than 64 KiB, and a chart of hatched bars can
/// have more ink than that.
const MAX_ELEMENT_BYTES: usize = 32 * 1024;
/// What a path's paint, width and caps take beside its data, at most.
const PATH_FIELDS_BYTES: usize = 128;

#[derive(Clone, Copy, PartialEq, Eq, Hash)]
enum ShapeKey {
	Rectangle,
	RoundedRectangle(u64),
	Capsule,
	Ellipse,
	Rule,
	Underline,
	Check,
}

impl ShapeKey {
	fn from_shape(shape: InkShape) -> Self {
		match shape {
			InkShape::Rectangle => Self::Rectangle,
			InkShape::RoundedRectangle { radius } => {
				let normalized = if radius.is_finite() {
					radius.max(0.0)
				} else {
					0.0
				};
				// Normalize `-0.0` to `+0.0` so equal radii share a cache slot.
				Self::RoundedRectangle((normalized + 0.0).to_bits())
			}
			InkShape::Capsule => Self::Capsule,
			InkShape::Ellipse => Self::Ellipse,
			InkShape::Rule => Self::Rule,
			InkShape::Underline => Self::Underline,
			InkShape::Check => Self::Check,
		}
	}
}

#[derive(Clone, Copy, PartialEq, Eq, Hash)]
struct InkKey {
	shape: ShapeKey,
	width_bits: u64,
	height_bits: u64,
	inset_bits: u64,
	gap_bits: u64,
	seed: i64,
	outline: Option<Tone>,
	fill: Option<(Discriminant<FillStyle>, Tone)>,
	stroke_width_bits: u32,
	roughness_bits: u64,
}

impl InkKey {
	fn from_ink(ink: &Ink) -> Self {
		Self {
			shape: ShapeKey::from_shape(ink.shape),
			width_bits: ink.canvas.width.to_bits(),
			height_bits: ink.canvas.height.to_bits(),
			inset_bits: ink.canvas.inset.to_bits(),
			gap_bits: ink.canvas.gap.to_bits(),
			seed: ink.seed,
			outline: ink.outline,
			fill: ink
				.fill
				.map(|fill| (std::mem::discriminant(&fill.style), fill.tone)),
			stroke_width_bits: ink.theme.stroke_width.to_bits(),
			roughness_bits: ink.theme.roughness.to_bits(),
		}
	}
}

#[derive(Clone)]
struct CachedInk {
	drawing: Arc<InkDrawing>,
	runs: Arc<[(String, Drawing)]>,
}

#[derive(Clone, PartialEq, Eq, Hash)]
struct DrawingCacheKey {
	width_bits: u64,
	height_bits: u64,
	scaling: u8,
	paths: Vec<PathCacheKey>,
}

#[derive(Clone, PartialEq, Eq, Hash)]
struct PathCacheKey {
	data: String,
	paint: PaintCacheKey,
}

#[derive(Clone, Copy, PartialEq, Eq, Hash)]
enum PaintCacheKey {
	Fill(Tone),
	Stroke { tone: Tone, width_bits: u32 },
}

impl DrawingCacheKey {
	fn from_drawing(drawing: &InkDrawing) -> Option<Self> {
		if drawing.paths.len() > MAX_CACHED_DRAWING_PATHS {
			return None;
		}
		let total_bytes: usize = drawing.paths.iter().map(|path| path.data.len()).sum();
		if total_bytes > MAX_CACHED_DRAWING_BYTES {
			return None;
		}
		let scaling = match drawing.scaling {
			InkScaling::Fit => 0,
			InkScaling::Stretch => 1,
		};
		let paths = drawing
			.paths
			.iter()
			.map(|path| PathCacheKey {
				data: path.data.clone(),
				paint: match path.paint {
					InkPaint::Fill(tone) => PaintCacheKey::Fill(tone),
					InkPaint::Stroke { tone, width } => PaintCacheKey::Stroke {
						tone,
						width_bits: width.to_bits(),
					},
				},
			})
			.collect();
		Some(Self {
			width_bits: drawing.width.to_bits(),
			height_bits: drawing.height.to_bits(),
			scaling,
			paths,
		})
	}
}

type CachedDrawings = Arc<[(String, Drawing)]>;

thread_local! {
	static INK_CACHE: RefCell<HashMap<InkKey, CachedInk>> = RefCell::new(HashMap::new());
	static DRAWING_CACHE: RefCell<HashMap<DrawingCacheKey, CachedDrawings>> =
		RefCell::new(HashMap::new());
}

/// `rgba`, a skribble colour, as a leptoskit colour.
///
/// ```
/// use leptoskit::native::Color;
/// use leptoskit_skribble::colorway::swatch;
/// use leptoskit_skribble::ink::color;
///
/// assert_eq!(color(swatch::TOMATO), Color::rgba(0xfb, 0x6a, 0x50, 0xff));
/// ```
pub const fn color(rgba: Rgba) -> Color {
	Color::rgba(rgba.red, rgba.green, rgba.blue, rgba.alpha)
}

/// A Tailwind utility for `tone`, such as `text-[#2a1a40]
/// dark:text-[#ffffff]`, with the dark half only when the tone changes in
/// dark mode.
///
/// ```
/// use leptoskit_skribble::Theme;
/// use leptoskit_skribble::ink::tone_class;
///
/// assert_eq!(
/// 	tone_class("bg", Theme::SKRIBBLE.paper()),
/// 	"bg-[#ffffff] dark:bg-[#181232]"
/// );
/// ```
pub fn tone_class(utility: &str, tone: Tone) -> String {
	let light = format!("{utility}-[{}]", tone.light.css_hex());

	if tone.is_fixed() {
		light
	} else {
		format!("{light} dark:{utility}-[{}]", tone.dark.css_hex())
	}
}

/// `paths` shared out over what one element each can carry, in order.
fn elements_of(paths: &[InkPath]) -> Vec<Vec<VectorPath>> {
	let mut elements = vec![Vec::new()];
	let mut bytes = 0;

	for path in paths {
		for data in pieces_of(path) {
			let more = data.len() + PATH_FIELDS_BYTES;

			if bytes > 0 && bytes + more > MAX_ELEMENT_BYTES {
				elements.push(Vec::new());
				bytes = 0;
			}

			bytes += more;

			if let Some(element) = elements.last_mut() {
				element.push(vector_path(data, path.paint));
			}
		}
	}

	elements
}

/// The data of `path`, cut between its lines when it is too much for one
/// element. The hatching of a whole chart is one path. A fill stays whole:
/// its outlines decide together what is inside.
fn pieces_of(path: &InkPath) -> Vec<&str> {
	let data = path.data.as_str();
	let whole = data.len() <= MAX_ELEMENT_BYTES
		|| matches!(path.paint, InkPaint::Fill(_))
		|| data.contains('m');

	if whole {
		return vec![data];
	}

	let mut pieces = Vec::new();
	let (mut start, mut end) = (0, 0);
	let lines = data.match_indices('M').map(|(at, _)| at);

	for at in lines.chain([data.len()]) {
		if at - start > MAX_ELEMENT_BYTES && end > start {
			pieces.push(&data[start..end]);
			start = end;
		}

		end = at;
	}

	pieces.push(&data[start..]);
	pieces
}

fn build_runs(drawing: &InkDrawing) -> Arc<[(String, Drawing)]> {
	let view_box = ViewBox::new(0.0, 0.0, drawing.width as f32, drawing.height as f32)
		.expect("ink is drawn on a positive, finite canvas");
	let scaling = match drawing.scaling {
		InkScaling::Fit => VectorScaling::Fit,
		InkScaling::Stretch => VectorScaling::Stretch,
	};
	let runs: Vec<(String, Drawing)> = drawing
		.runs()
		.flat_map(|run| {
			let class = tone_class("text", run.tone);
			elements_of(run.paths).into_iter().map(move |paths| {
				let vector = paths
					.into_iter()
					.fold(Drawing::new(view_box).scaling(scaling), Drawing::path);
				(class.clone(), vector)
			})
		})
		.collect();
	runs.into()
}

fn cached_runs(drawing: &InkDrawing) -> Arc<[(String, Drawing)]> {
	let Some(key) = DrawingCacheKey::from_drawing(drawing) else {
		return build_runs(drawing);
	};

	if let Some(runs) = DRAWING_CACHE.with_borrow(|cache| cache.get(&key).cloned()) {
		return runs;
	}

	let runs = build_runs(drawing);
	DRAWING_CACHE.with_borrow_mut(|cache| {
		if cache.len() >= MAX_CACHE_ENTRIES {
			cache.clear();
		}
		cache.insert(key, Arc::clone(&runs));
	});
	runs
}

fn cached_ink_entry(ink: &Ink) -> CachedInk {
	let key = InkKey::from_ink(ink);
	if let Some(entry) = INK_CACHE.with_borrow(|cache| cache.get(&key).cloned()) {
		return entry;
	}

	let drawing = Arc::new(ink.drawing());
	let runs = build_runs(&drawing);
	let entry = CachedInk { drawing, runs };
	INK_CACHE.with_borrow_mut(|cache| {
		if cache.len() >= MAX_CACHE_ENTRIES {
			cache.clear();
		}
		cache.insert(key, entry.clone());
	});
	entry
}

/// Returns the cached [`InkDrawing`] for `ink`, computing rough geometry once
/// per distinct `(shape, canvas, seed, outline, fill, stroke_width, roughness)`.
pub(crate) fn cached_drawing(ink: &Ink) -> Arc<InkDrawing> {
	cached_ink_entry(ink).drawing
}

/// Returns both the cached [`InkDrawing`] and the decorative layer element for
/// `ink` in a single cache lookup, so focusable controls never compute rough
/// geometry twice.
pub(crate) fn cached_ink(ink: &Ink) -> (Arc<InkDrawing>, Element) {
	let entry = cached_ink_entry(ink);
	let element = layer_from_runs(&entry.runs);
	(entry.drawing, element)
}

/// One decorative element for `ink`, reusing cached rough geometry and parsed
/// vector [`Drawing`]s across renders.
pub(crate) fn ink_layer(ink: &Ink) -> Element {
	let entry = cached_ink_entry(ink);
	layer_from_runs(&entry.runs)
}

fn run_element((class, drawing): &(String, Drawing)) -> Element {
	Element::new(NativeKind::Vector)
		.drawing(drawing.clone())
		.class(COVER)
		.class(class.as_str())
		.aria_hidden(true)
}

fn layer_from_runs(runs: &[(String, Drawing)]) -> Element {
	if let [only] = runs {
		return run_element(only);
	}
	View()
		.class(COVER)
		.aria_hidden(true)
		.children(runs.iter().map(run_element))
}

/// The vector elements that draw `drawing`, covering their parent.
///
/// Each run of paths in one tone becomes one `Vector` painting with
/// `currentColor`, so a `dark:` text colour recolours it on every platform.
/// A run with more ink than one native element can carry becomes several.
/// The runs stack in order, so fills stay under outlines.
///
/// # Panics
///
/// Panics when the drawing's canvas is not positive and finite, which
/// skribble's recipes never produce.
pub fn vectors(drawing: &InkDrawing) -> Vec<Element> {
	let runs = cached_runs(drawing);
	runs.iter().map(run_element).collect()
}

/// One decorative element that draws `drawing` over its whole parent. Put it
/// first among the parent's children so content paints on top.
pub fn layer(drawing: &InkDrawing) -> Element {
	let runs = cached_runs(drawing);
	layer_from_runs(&runs)
}

/// `data` as a vector path painted with the element's text colour.
fn vector_path(data: &str, paint: InkPaint) -> VectorPath {
	let data = PathData::parse(data).expect("the rough engine writes valid path data");
	let vector = VectorPath::new(data);

	match paint {
		InkPaint::Fill(_) => vector.fill(Paint::CurrentColor),
		InkPaint::Stroke { width, .. } => vector.stroke(
			Stroke::new(Paint::CurrentColor, width)
				.expect("skribble stroke widths are positive")
				.round(),
		),
	}
}

/// `element` with the caller's extra classes, when there are any.
pub(crate) fn with_class(element: Element, class: Option<String>) -> Element {
	match class {
		Some(class) => element.class(class),
		None => element,
	}
}

#[cfg(test)]
mod tests {
	use leptoskit::native::NativeKind;
	use skribble_core::Canvas;
	use skribble_core::FillStyle;
	use skribble_core::Ink;
	use skribble_core::InkShape;
	use skribble_core::Theme;
	use skribble_core::colorway::swatch;

	use super::*;

	fn ink(shape: InkShape) -> Ink {
		Ink::outline(shape, Canvas::new(120.0, 40.0), 3, Theme::SKRIBBLE)
	}

	#[test]
	fn outlines_are_one_stretched_vector_in_the_ink_colour() {
		let layer = layer(&ink(InkShape::Rectangle).drawing());
		assert_eq!(layer.kind, NativeKind::Vector);
		let drawing = layer.props.drawing.as_ref().expect("a drawing");
		assert_eq!(drawing.vector_scaling(), VectorScaling::Stretch);
		assert_eq!(drawing.paths().len(), 1);
		let stroke = drawing.paths()[0].stroke_style().expect("an outline");
		assert_eq!(stroke.width(), Theme::SKRIBBLE.stroke_width);
		assert!(drawing.uses_current_color());
	}

	#[test]
	fn dark_mode_recolours_ink_through_the_text_colour() {
		let classes = tone_class("text", Theme::SKRIBBLE.ink());
		assert!(classes.contains("dark:text-"));
		let layer = layer(&ink(InkShape::Ellipse).drawing());

		for class in classes.split(' ') {
			assert!(
				layer.classes().classes().split(' ').any(|own| own == class),
				"{class}"
			);
		}
	}

	#[test]
	fn fills_paint_under_the_outline() {
		let theme = Theme::SKRIBBLE;
		let filled = ink(InkShape::Rectangle).filled(FillStyle::Solid, theme.accent());
		let vectors = vectors(&filled.drawing());
		assert_eq!(vectors.len(), 2);
		let fill = vectors[0].props.drawing.as_ref().expect("a fill");
		assert!(fill.paths()[0].fill_paint().is_some());
		let outline = vectors[1].props.drawing.as_ref().expect("an outline");
		assert!(outline.paths()[0].stroke_style().is_some());

		let layer = layer(&filled.drawing());
		assert_eq!(layer.children.len(), 2);
		assert_eq!(layer.props.aria().hidden, Some(true));
	}

	/// How many lines each element of `drawing` holds, in order, after
	/// checking that a native app takes every one.
	fn lines_of_each_element(drawing: &InkDrawing) -> Vec<usize> {
		vectors(drawing)
			.iter()
			.map(|vector| {
				let paths = vector.props.drawing.as_ref().expect("a drawing").paths();
				let data: Vec<String> = paths.iter().map(|path| path.data().to_string()).collect();
				let bytes: usize = data.iter().map(|data| data.len() + PATH_FIELDS_BYTES).sum();
				assert!(bytes <= 64 * 1024, "{bytes}");
				data.iter().map(|data| data.matches('M').count()).sum()
			})
			.collect()
	}

	#[test]
	fn a_drawing_with_much_ink_is_drawn_by_several_elements() {
		let tone = Theme::SKRIBBLE.marker();
		let line = "M0.12 0.34 C1.23 4.56 7.89 1.23 9.87 6.54 ";
		let mut many = InkDrawing::new(10.0, 10.0, InkScaling::Fit);

		for _ in 0..2_000 {
			many.push_stroke(line.to_owned(), tone, 1.5);
		}

		let each = lines_of_each_element(&many);
		assert!(each.len() > 4, "{each:?}");
		assert_eq!(each.iter().sum::<usize>(), 2_000);
		assert_eq!(layer(&many).children.len(), each.len());

		// The same lines as one path, as hatching comes.
		let mut one = InkDrawing::new(10.0, 10.0, InkScaling::Fit);
		one.push_stroke(line.repeat(2_000), tone, 1.5);
		let each = lines_of_each_element(&one);
		assert!(each.len() > 1, "{each:?}");
		assert_eq!(each.iter().sum::<usize>(), 2_000);
	}

	#[test]
	fn fitted_drawings_keep_their_proportions() {
		let mut drawing = InkDrawing::new(10.0, 10.0, InkScaling::Fit);
		drawing.push_fill("M0 0 L10 0 L10 10 Z".to_owned(), Theme::SKRIBBLE.marker());
		let vectors = vectors(&drawing);
		let vector = vectors[0].props.drawing.as_ref().expect("a drawing");
		assert_eq!(vector.vector_scaling(), VectorScaling::Fit);
	}

	#[test]
	fn fixed_tones_need_no_dark_class() {
		let fixed = ink(InkShape::Rule).outlined(Tone::fixed(swatch::INK));
		let layer = layer(&fixed.drawing());
		assert!(!layer.classes().classes().contains("dark:"));
		assert_eq!(
			tone_class("text", Tone::fixed(swatch::INK)),
			"text-[#2a1a40]"
		);
	}

	#[test]
	fn translucent_colours_keep_their_alpha() {
		assert_eq!(
			tone_class("bg", Tone::fixed(Rgba::new(1, 2, 3, 0x80))),
			"bg-[#01020380]"
		);
		assert_eq!(color(Rgba::new(1, 2, 3, 4)), Color::rgba(1, 2, 3, 4));
	}

	#[test]
	fn cached_ink_reuses_arc_drawings_and_bounds_cache_size() {
		let rect = ink(InkShape::Rectangle);
		let (first_drawing, first_layer) = cached_ink(&rect);
		let (second_drawing, second_layer) = cached_ink(&rect);
		assert!(Arc::ptr_eq(&first_drawing, &second_drawing));
		assert_eq!(first_layer.props.drawing, second_layer.props.drawing);

		let different = Ink { seed: 99, ..rect };
		let (other_drawing, _) = cached_ink(&different);
		assert_ne!(first_drawing.paths, other_drawing.paths);

		let small_radius = ink(InkShape::RoundedRectangle { radius: 6.0 });
		let large_radius = ink(InkShape::RoundedRectangle { radius: 16.0 });
		assert_ne!(
			cached_drawing(&small_radius).paths,
			cached_drawing(&large_radius).paths
		);

		// Filling past MAX_CACHE_ENTRIES clears cleanly without growing unbounded.
		for seed in 1000..1000 + (MAX_CACHE_ENTRIES as i64) + 16 {
			let _ = cached_drawing(&Ink { seed, ..rect });
		}
		INK_CACHE.with_borrow(|cache| assert!(cache.len() <= MAX_CACHE_ENTRIES));
	}
}

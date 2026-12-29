//! skribble ink as leptoskit vector drawings, which every backend draws
//! natively.
//!
//! [`skribble_core`] describes everything it draws as an [`InkDrawing`]: path
//! data with a light and a dark [`Tone`] per path. This module is the only
//! place that knows how that becomes leptoskit elements: each run of paths in
//! one tone is one `Vector` painting with `currentColor`, and the element's
//! `text-[…] dark:text-[…]` class picks the colour, so dark mode recolours the
//! ink on every platform without redrawing it.
//!
//! A box, a card, a button, or a field is a [`frame`]: its corners keep their
//! shape and only its edges stretch. A scene of many colours is a [`scene`],
//! which draws each appearance once and shows the one the host is in.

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
use leptoskit::native::VectorAlign;
use leptoskit::native::VectorAlignment;
use leptoskit::native::VectorPath;
use leptoskit::native::VectorScaling;
use leptoskit::native::ViewBox;
use leptoskit::prelude::View;
use leptoskit::yoga::Align;
use leptoskit::yoga::Dimension;
use leptoskit::yoga::PositionType;
use leptoskit::yoga::Style;
use skribble_core::FillStyle;
use skribble_core::FrameSide;
use skribble_core::Ink;
use skribble_core::InkDrawing;
use skribble_core::InkPaint;
use skribble_core::InkPath;
use skribble_core::InkScaling;
use skribble_core::InkShape;
use skribble_core::Tone;
use skribble_core::colorway::Appearance;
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
	Marker,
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
			InkShape::Marker => Self::Marker,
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
	fill: Option<(Discriminant<FillStyle>, Tone, u32)>,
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
			fill: ink.fill.map(|fill| {
				(
					std::mem::discriminant(&fill.style),
					fill.tone,
					fill.weight.to_bits(),
				)
			}),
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
			InkScaling::Cover => 2,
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

/// An [`InkFrame`](skribble_core::InkFrame) with its paths parsed.
struct CachedFrame {
	inset: f32,
	radius: f64,
	outset: f32,
	/// How far a corner reaches from the outside of the frame, and an edge.
	corner: f32,
	band: f32,
	/// Where an edge begins, from the outside of the frame.
	edge: f32,
	solid: Option<Tone>,
	sketch: Option<CachedDrawings>,
	pieces: Vec<(FrameSide, FrameSide, CachedDrawings)>,
}

thread_local! {
	static INK_CACHE: RefCell<HashMap<InkKey, CachedInk>> = RefCell::new(HashMap::new());
	static FRAME_CACHE: RefCell<HashMap<InkKey, Option<Arc<CachedFrame>>>> =
		RefCell::new(HashMap::new());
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

/// An empty vector on `drawing`'s canvas that resizes as it does.
fn sheet(drawing: &InkDrawing) -> Drawing {
	let view_box = ViewBox::new(0.0, 0.0, drawing.width as f32, drawing.height as f32)
		.expect("ink is drawn on a positive, finite canvas");
	let sheet = Drawing::new(view_box);
	match drawing.scaling {
		InkScaling::Fit => sheet.scaling(VectorScaling::Fit),
		InkScaling::Stretch => sheet.scaling(VectorScaling::Stretch),
		InkScaling::Cover => sheet
			.scaling(VectorScaling::Fill)
			.align(VectorAlignment::new(VectorAlign::Center, VectorAlign::End)),
	}
}

pub(crate) fn build_runs(drawing: &InkDrawing) -> Arc<[(String, Drawing)]> {
	let sheet = sheet(drawing);
	let runs: Vec<(String, Drawing)> = drawing
		.runs()
		.flat_map(|run| {
			let class = tone_class("text", run.tone);
			let sheet = &sheet;
			elements_of(run.paths).into_iter().map(move |paths| {
				let vector = paths.into_iter().fold(sheet.clone(), Drawing::path);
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

fn cached_frame(ink: &Ink) -> Option<Arc<CachedFrame>> {
	let key = InkKey::from_ink(ink);
	if let Some(frame) = FRAME_CACHE.with_borrow(|cache| cache.get(&key).cloned()) {
		return frame;
	}

	let frame = ink.frame().map(|frame| {
		Arc::new(CachedFrame {
			inset: frame.inset as f32,
			radius: frame.radius,
			outset: frame.outset as f32,
			corner: frame.corner as f32,
			band: frame.band as f32,
			edge: (frame.corner - frame.overlap) as f32,
			solid: frame.solid,
			sketch: frame.sketch.as_ref().map(build_runs),
			pieces: frame
				.pieces
				.iter()
				.map(|piece| (piece.across, piece.down, build_runs(&piece.drawing)))
				.collect(),
		})
	});
	FRAME_CACHE.with_borrow_mut(|cache| {
		if cache.len() >= MAX_CACHE_ENTRIES {
			cache.clear();
		}
		cache.insert(key, frame.clone());
	});
	frame
}

/// Holds an element `from` pixels in from the start, the end, or both sides of
/// its parent along one axis.
fn hold(side: FrameSide, from: f32, room: (&mut Dimension, &mut Dimension)) {
	let (start, end) = room;
	if side != FrameSide::End {
		*start = Dimension::Points(from);
	}
	if side != FrameSide::Start {
		*end = Dimension::Points(from);
	}
}

/// Lays a frame's corner or edge out over the frame's box.
fn lay_out(style: &mut Style, frame: &CachedFrame, across: FrameSide, down: FrameSide) {
	style.position = PositionType::Absolute;
	// An edge lies between two corners; everything else touches the outside.
	let from = |side: FrameSide| match side {
		FrameSide::Middle => frame.edge - frame.outset,
		_ => -frame.outset,
	};
	let thick = if across == FrameSide::Middle || down == FrameSide::Middle {
		frame.band
	} else {
		frame.corner
	};
	hold(
		across,
		from(across),
		(&mut style.inset.left, &mut style.inset.right),
	);
	hold(
		down,
		from(down),
		(&mut style.inset.top, &mut style.inset.bottom),
	);
	if across != FrameSide::Middle {
		style.width = Dimension::Points(thick);
	}
	if down != FrameSide::Middle {
		style.height = Dimension::Points(thick);
	}
}

/// Fills the part of a frame inside its line.
fn inside(frame: &CachedFrame) -> Element {
	View()
		.class(format!("rounded-[{}px]", frame.radius))
		.with_style(|style| {
			style.position = PositionType::Absolute;
			style.inset.top = Dimension::Points(frame.inset);
			style.inset.right = Dimension::Points(frame.inset);
			style.inset.bottom = Dimension::Points(frame.inset);
			style.inset.left = Dimension::Points(frame.inset);
		})
}

/// One decorative element that draws `ink` round its whole parent, with
/// corners that keep their shape however wide or low the parent is. Put it
/// first among the parent's children so content paints on top.
///
/// An ink without corners, such as an ellipse or a rule, is a stretched
/// [`layer`].
///
/// ```
/// use leptoskit::prelude::*;
/// use leptoskit_skribble::Theme;
/// use leptoskit_skribble::ink::frame;
/// use leptoskit_skribble::skribble_core::components;
///
/// let theme = Theme::SKRIBBLE;
/// let ink = components::boxed(4, Default::default(), None, theme);
/// let banner = View()
/// 	.class("w-full px-5 py-3")
/// 	.child(frame(&ink))
/// 	.child(Text("The garden opens at nine"));
/// assert!(banner.validate().is_ok());
/// ```
pub fn frame(ink: &Ink) -> Element {
	let Some(frame) = cached_frame(ink) else {
		return ink_layer(ink);
	};
	let mut element = View().class(COVER).aria_hidden(true);
	if let Some(tone) = frame.solid {
		element = element.child(inside(&frame).class(tone_class("bg", tone)));
	}
	if let Some(sketch) = &frame.sketch {
		element = element.child(
			inside(&frame)
				.class("overflow-hidden")
				.children(sketch.iter().map(run_element)),
		);
	}
	element.children(frame.pieces.iter().map(|(across, down, runs)| {
		View()
			.with_style(|style| lay_out(style, &frame, *across, *down))
			.children(runs.iter().map(run_element))
	}))
}

/// One decorative element that draws `drawing` over its whole parent, as
/// [`layer`] does, for a scene of many colours such as a
/// [`Meadow`](skribble_core::Meadow)'s hills.
///
/// [`layer`] makes one element for each change of colour, which is right for a
/// frame or a doodle. A scene changes colour dozens of times, so this draws it
/// once in its light colours and once in its dark ones, and shows the one the
/// host's appearance asks for.
///
/// # Panics
///
/// Panics when the drawing's canvas is not positive and finite, which
/// skribble's recipes never produce.
pub fn scene(drawing: &InkDrawing) -> Element {
	let shown = |appearance: Appearance, class: &str| {
		View()
			.class(COVER)
			.class(class)
			.children(painted(drawing, appearance).into_iter().map(|vector| {
				Element::new(NativeKind::Vector)
					.drawing(vector)
					.class(COVER)
					.aria_hidden(true)
			}))
	};
	View()
		.class(COVER)
		.aria_hidden(true)
		.child(shown(Appearance::Light, "dark:hidden"))
		.child(shown(Appearance::Dark, "hidden dark:flex"))
}

/// `drawing` in the finished colours of `appearance`, in as few vectors as a
/// native app takes.
fn painted(drawing: &InkDrawing, appearance: Appearance) -> Vec<Drawing> {
	let sheet = sheet(drawing);
	let mut vectors = vec![sheet.clone()];
	let mut bytes = 0;
	for path in drawing.painted(appearance) {
		let more = path.data.len() + PATH_FIELDS_BYTES;
		if bytes > 0 && bytes + more > MAX_ELEMENT_BYTES {
			vectors.push(sheet.clone());
			bytes = 0;
		}
		bytes += more;

		let data = PathData::parse(path.data).expect("the core writes valid path data");
		let mut vector = VectorPath::new(data);
		if let Some(fill) = path.fill {
			vector = vector.fill(Paint::Color(color(fill)));
		}
		if let Some((tone, width)) = path.stroke {
			vector = vector.stroke(round_stroke(Paint::Color(color(tone)), width));
		}
		if let Some(last) = vectors.last_mut() {
			last.push(vector);
		}
	}
	vectors
}

/// Returns the cached [`InkDrawing`] for `ink`, computing rough geometry once
/// per distinct `(shape, canvas, seed, outline, fill, stroke_width, roughness)`.
pub(crate) fn cached_drawing(ink: &Ink) -> Arc<InkDrawing> {
	cached_ink_entry(ink).drawing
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

pub(crate) fn layer_from_runs(runs: &[(String, Drawing)]) -> Element {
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
		InkPaint::Stroke { width, .. } => vector.stroke(round_stroke(Paint::CurrentColor, width)),
	}
}

fn round_stroke(paint: Paint, width: f32) -> Stroke {
	Stroke::new(paint, width)
		.expect("skribble stroke widths are positive")
		.round()
}

/// `element` as wide as its content where its parent would stretch it. A
/// caller's class such as `self-center` or `self-stretch` still wins, which it
/// would not against a `self-start` class.
pub(crate) fn hug(element: Element) -> Element {
	element.with_style(|style| style.align_self = Align::FlexStart)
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
		// The line, and the lighter pass over it.
		let widths: Vec<f32> = drawing
			.paths()
			.iter()
			.map(|path| path.stroke_style().expect("an outline").width())
			.collect();
		assert_eq!(widths.len(), 2);
		assert_eq!(widths[0], Theme::SKRIBBLE.stroke_width);
		assert!(widths[1] < widths[0], "{widths:?}");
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
		assert!(Arc::ptr_eq(&cached_drawing(&rect), &cached_drawing(&rect)));
		assert_eq!(
			ink_layer(&rect).props.drawing,
			ink_layer(&rect).props.drawing
		);

		let different = Ink { seed: 99, ..rect };
		assert_ne!(
			cached_drawing(&rect).paths,
			cached_drawing(&different).paths
		);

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

	/// The elements of a frame round a rounded box.
	fn framed(ink: &Ink) -> Element {
		let frame = frame(ink);
		assert_eq!(frame.props.aria().hidden, Some(true));
		frame
	}

	#[test]
	fn a_frame_keeps_its_corners_and_stretches_its_edges() {
		let frame = framed(&ink(InkShape::RoundedRectangle { radius: 12.0 }));
		assert_eq!(frame.children.len(), 8);
		let fixed = |dimension: Dimension| match dimension {
			Dimension::Points(points) => Some(points),
			_ => None,
		};
		let sizes: Vec<_> = frame
			.children
			.iter()
			.map(|piece| (fixed(piece.style.width), fixed(piece.style.height)))
			.collect();

		// Four corners of one size, two edges as wide as the box, and two as
		// tall.
		let corners: Vec<_> = sizes
			.iter()
			.filter(|(width, height)| width.is_some() && height.is_some())
			.collect();
		assert_eq!(corners.len(), 4);
		assert!(corners.iter().all(|corner| *corner == corners[0]));
		let along = sizes.iter().filter(|(width, _)| width.is_none()).count();
		let down = sizes.iter().filter(|(_, height)| height.is_none()).count();
		assert_eq!((along, down), (2, 2));

		// A browser puts an element on whole pixels, so a piece of any other
		// size would leave a step where it meets the next.
		for size in sizes.iter().flat_map(|(width, height)| [width, height]) {
			assert!(size.is_none_or(|size| size.fract() == 0.0), "{sizes:?}");
		}
	}

	#[test]
	fn a_hatched_cards_vector_carries_the_full_pen_and_the_recipes_lines() {
		let theme = Theme::SKRIBBLE;
		let card =
			skribble_core::components::card(1, FillStyle::Hachure, Some(theme.accent_at(0)), theme);
		let sketch = card
			.frame()
			.and_then(|frame| frame.sketch)
			.expect("a hatched card is sketched");
		let hatched = framed(&card);
		let hatching = hatched.children[0].children[0]
			.props
			.drawing
			.as_ref()
			.expect("hatching");
		let [path] = hatching.paths() else {
			panic!("one path of hatching");
		};
		// Flutter colours a card in with its full pen, over twice the width
		// of the card's 1 px outline.
		let stroke = path.stroke_style().expect("hatching is stroked");
		assert_eq!(stroke.width(), theme.stroke_width);
		assert_eq!(
			path.data(),
			&PathData::parse(&sketch.paths[0].data).expect("valid path data")
		);

		// A box keeps its lighter hatching.
		let boxed = framed(&skribble_core::components::boxed(
			1,
			FillStyle::Hachure,
			None,
			theme,
		));
		let hatching = boxed.children[0].children[0]
			.props
			.drawing
			.as_ref()
			.expect("hatching");
		let width = hatching.paths()[0]
			.stroke_style()
			.expect("hatching is stroked")
			.width();
		assert_eq!(width, theme.stroke_width * 0.75);
	}

	#[test]
	fn inks_that_differ_only_in_their_hatching_weight_are_cached_apart() {
		let theme = Theme::SKRIBBLE;
		let light = ink(InkShape::Rectangle).filled(FillStyle::Hachure, theme.accent());
		let heavy = light.sketched(1.0);
		let width = |ink: &Ink| match cached_drawing(ink).paths[0].paint {
			InkPaint::Stroke { width, .. } => width,
			InkPaint::Fill(_) => panic!("hatching is stroked"),
		};
		assert_eq!(width(&light), theme.stroke_width * 0.75);
		assert_eq!(width(&heavy), theme.stroke_width);
	}

	#[test]
	fn a_frames_fill_lies_under_its_line_and_inside_it() {
		let theme = Theme::SKRIBBLE;
		let rounded = ink(InkShape::RoundedRectangle { radius: 12.0 });

		let washed = framed(&rounded.filled(FillStyle::Solid, theme.accent()));
		assert_eq!(washed.children.len(), 9);
		let fill = washed.children[0].classes().classes();
		assert!(fill.contains(&tone_class("bg", theme.accent())), "{fill}");
		assert!(fill.contains("rounded-[12px]"), "{fill}");
		assert!(washed.children[0].children.is_empty());

		let hatched = framed(&rounded.filled(FillStyle::Hachure, theme.accent()));
		assert_eq!(hatched.children.len(), 9);
		let fill = &hatched.children[0];
		assert!(fill.classes().classes().contains("overflow-hidden"));
		let hatching = fill.children[0].props.drawing.as_ref().expect("hatching");
		assert_eq!(hatching.vector_scaling(), VectorScaling::Stretch);
	}

	#[test]
	fn an_ink_without_corners_is_one_stretched_layer() {
		for shape in [InkShape::Ellipse, InkShape::Rule] {
			let ink = ink(shape);
			let frame = frame(&ink);
			assert_eq!(frame.kind, NativeKind::Vector, "{shape:?}");
			assert_eq!(frame.props.drawing, ink_layer(&ink).props.drawing);
		}
	}

	#[test]
	fn a_scene_shows_one_appearance_and_paints_both() {
		let theme = Theme::SKRIBBLE;
		let mut drawing = InkDrawing::new(100.0, 50.0, InkScaling::Cover);
		drawing.push_fill("M0 0 L10 0 L10 10 Z".to_owned(), theme.accent_at(0));
		drawing.push_stroke("M0 0 L10 0".to_owned(), theme.ink(), 1.5);
		drawing.push_fill("M5 5 L10 5 L10 10 Z".to_owned(), theme.accent_at(1));
		let scene = scene(&drawing);
		assert_eq!(scene.props.aria().hidden, Some(true));

		let [day, night] = scene.children.as_slice() else {
			panic!("a day and a night");
		};
		assert!(day.classes().classes().contains("dark:hidden"));
		assert!(night.classes().classes().contains("dark:flex"));
		for (shown, appearance) in [(day, Appearance::Light), (night, Appearance::Dark)] {
			let [vector] = shown.children.as_slice() else {
				panic!("one vector for the whole scene");
			};
			let vector = vector.props.drawing.as_ref().expect("a drawing");
			assert_eq!(vector.vector_scaling(), VectorScaling::Fill);
			let fills: Vec<_> = vector
				.paths()
				.iter()
				.filter_map(VectorPath::fill_paint)
				.collect();
			let expected =
				[0, 1].map(|wash| Paint::Color(color(theme.accent_at(wash).get(appearance))));
			assert_eq!(fills, expected, "{appearance:?}");
		}
	}

	#[test]
	fn a_scene_with_much_ink_is_drawn_by_several_elements() {
		let line = "M0.12 0.34 C1.23 4.56 7.89 1.23 9.87 6.54 ";
		let mut drawing = InkDrawing::new(10.0, 10.0, InkScaling::Cover);
		for index in 0..2_000 {
			let tone = Theme::SKRIBBLE.accent_at(index % 6);
			drawing.push_stroke(line.to_owned(), tone, 1.5);
		}

		for shown in &scene(&drawing).children {
			assert!(shown.children.len() > 1);
			let mut lines = 0;
			for vector in &shown.children {
				let paths = vector.props.drawing.as_ref().expect("a drawing").paths();
				let bytes: usize = paths
					.iter()
					.map(|path| path.data().to_string().len() + PATH_FIELDS_BYTES)
					.sum();
				assert!(bytes <= 64 * 1024, "{bytes}");
				lines += paths.len();
			}
			assert_eq!(lines, 2_000);
		}
	}
}

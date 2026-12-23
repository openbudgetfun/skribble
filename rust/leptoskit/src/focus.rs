//! Focus, drawn by hand.
//!
//! <!-- {=skribbleFocusRule|trim|linePrefix:"//! ":true} -->
//! A focused skribble control shows focus in the theme's full ink at the base pen: text fields, buttons, toggles, and pressable map pins keep their own outline and gain a separate hand-drawn ring 4 px outside them, with a band of the theme's active colour inside its line, and map zoom buttons thicken their own outline in the same ink. No host-drawn or rectangular focus ring ever appears on a skribble control, on any host.
//! <!-- {/skribbleFocusRule} -->
//!
//! A platform's focus ring is a crisp rounded rectangle; a skribble frame is
//! a wobbly pen line. Drawn together they are two shapes, two weights, and
//! two hands, and the ring sits on the real widget inside the frame rather
//! than on the frame itself. So every control in this crate that can take
//! focus follows the Flutter reference and does three things, and a control
//! you draw yourself should too:
//!
//! 1. It keeps one [`FocusOutline`]. Text fields, buttons, toggles, and
//!    pressable map pins draw a separate hand-drawn ring 4 logical pixels
//!    outside, over a band of the theme's active colour, with
//!    [`FocusOutline::ring_frame`] round a [`frame`](crate::ink::frame), or
//!    [`FocusOutline::ring`] (or [`FocusOutline::ring_drawn`]) round a drawing
//!    of a fixed size, so focus stays visible even when the control's own
//!    outline is already full ink. Map zoom buttons thicken their own outline
//!    in full ink with [`FocusOutline::drawn`], matching Flutter's map
//!    controls.
//! 2. It puts [`FocusOutline::indicator`] right after its border, or inside
//!    the control it surrounds. The ring is positioned outside its parent and
//!    never moves layout.
//! 3. It passes the focusable element through [`FocusOutline::control`],
//!    which turns the host's own ring off
//!    ([`Element::draws_own_focus`](leptoskit::native::Element::draws_own_focus))
//!    and shows the outline between the control's focus and blur.
//!
//! Text fields show the ring whenever they hold focus, because someone
//! typing needs to see where the text goes. Buttons, checkboxes, radios,
//! switches, and map controls follow the web's `:focus-visible`: Tab shows the
//! outline, a mouse click does not leave one behind.
//!
//! ```
//! use leptoskit::prelude::*;
//! use leptoskit_skribble::FocusIndicator;
//! use leptoskit_skribble::Theme;
//! use leptoskit_skribble::focus::BUTTON_RING_RADIUS;
//! use leptoskit_skribble::focus::FOCUS;
//! use leptoskit_skribble::focus::FocusOutline;
//! use leptoskit_skribble::ink::frame;
//! use leptoskit_skribble::skribble_core::components;
//!
//! // A tag that can be pressed, framed like a button.
//! let ink = components::button(Default::default(), 4, Theme::SKRIBBLE);
//! let focus = FocusOutline::ring_frame(
//! 	&ink,
//! 	FOCUS,
//! 	BUTTON_RING_RADIUS,
//! 	FocusIndicator::WhileFocusVisible,
//! 	"Groceries",
//! );
//! let tag = focus.control(
//! 	Pressable("Groceries")
//! 		.class("items-center px-4 py-2")
//! 		.child(frame(&ink))
//! 		.child(focus.indicator())
//! 		.child(Text("Groceries")),
//! );
//! assert!(tag.props.draws_own_focus());
//! ```

use std::hash::Hash;

use leptoskit::native::Element;
use leptoskit::native::EventOutcome;
use leptoskit::native::FocusIndicator;
use leptoskit::native::NativeEventSlot;
use leptoskit::native::reactive::Get;
use leptoskit::native::reactive::Set;
use leptoskit::native::reactive::Show;
use leptoskit::prelude::View;
use leptoskit::reactive::ArcRwSignal;
use leptoskit::reactive::Owner;
use leptoskit::remember::remember_keyed;
use leptoskit::yoga::Dimension;
use leptoskit::yoga::PositionType;
use skribble_core::Canvas;
use skribble_core::Ink;
use skribble_core::InkDrawing;
use skribble_core::InkPaint;
use skribble_core::InkShape;
use skribble_core::Theme;
use skribble_core::Tone;
use skribble_core::colorway::swatch;
use skribble_core::components;

use crate::ink::COVER;
use crate::ink::frame;
use crate::ink::layer;
use crate::ink::tone_class;

/// The default focus pen: the full ink of skribble's Notebook theme, indigo
/// on paper and paper ink on the night, the same as Flutter's `borderColor`.
pub const FOCUS: Tone = Tone {
	light: swatch::INK,
	dark: swatch::PAPER,
};

/// How far the line of a focus ring runs outside the box of the control it
/// surrounds, in logical pixels, matching Flutter's focus ring.
pub const RING_GAP: f32 = 4.0;

/// The width of the band of colour inside a focus ring's line, in logical
/// pixels. The band is the theme's active colour, and leaves a sliver of paper
/// between itself and the control's own outline.
pub const RING_BAND: f32 = 4.0;

/// The width of the sliver of paper inside the band. The ring is drawn over the
/// control, so it stops short of the wobble of the control's own line.
const RING_PAPER: f32 = 1.5;

/// The room between a control's own line and its ring's, which makes the
/// ring's corners rounder so the two run side by side. The control's line runs
/// about 3 pixels inside its box.
const RING_ROOM: f64 = RING_GAP as f64 + 3.0;

/// The corner radius of a button's focus ring, in logical pixels, matching
/// Flutter's button focus ring.
pub const BUTTON_RING_RADIUS: f64 = components::BUTTON_RADIUS + RING_ROOM;

/// The corner radius of a text field's focus ring, in logical pixels.
pub const INPUT_RING_RADIUS: f64 = components::INPUT_RADIUS + RING_ROOM;

/// The corner radius of the focus ring of a checkbox and other small square
/// controls, in logical pixels.
pub const CONTROL_RING_RADIUS: f64 = components::CHECKBOX_RADIUS + RING_ROOM;

/// The seed that gives every focus ring its own wobble, matching Flutter's.
const RING_SEED: i64 = 7;

/// The width of the focus outline for a theme whose base pen is
/// `stroke_width`.
///
/// Focus draws at the full base pen, which is 2 logical pixels for Notebook,
/// matching Flutter's focus ring.
///
/// ```
/// use leptoskit_skribble::focus::focus_width;
///
/// assert_eq!(focus_width(2.0), 2.0);
/// assert_eq!(focus_width(1.5), 1.5);
/// ```
pub fn focus_width(stroke_width: f32) -> f32 {
	stroke_width
}

/// `ink`'s outline as its focus outline: the same path, in `tone`, at
/// [`focus_width`], with no fill.
///
/// Use this for a control that sits edge to edge with its neighbours, where a
/// ring outside it would cross them. The path is taken from the ink's own
/// drawing, so it matches the border stroke for stroke. Ink without an
/// outline has no focus outline.
///
/// ```
/// use leptoskit_skribble::Theme;
/// use leptoskit_skribble::focus::FOCUS;
/// use leptoskit_skribble::focus::focus_drawing;
/// use leptoskit_skribble::focus::focus_width;
/// use leptoskit_skribble::skribble_core::InkPaint;
/// use leptoskit_skribble::skribble_core::components;
///
/// let ink = components::input(1, Theme::SKRIBBLE);
/// let focus = focus_drawing(&ink, FOCUS);
/// // The outline, and the lighter pass over it.
/// assert_eq!(focus.paths.len(), 2);
/// // The field's paper comes first, then its outline.
/// assert_eq!(focus.paths[0].data, ink.drawing().paths[1].data);
/// assert!(matches!(focus.paths[0].paint, InkPaint::Stroke { width, .. } if width == focus_width(ink.theme.stroke_width)));
/// ```
pub fn focus_drawing(ink: &Ink, tone: Tone) -> InkDrawing {
	let outline = Ink { fill: None, ..*ink };
	let drawing = crate::ink::cached_drawing(&outline);
	outline_focus(&drawing, tone, focus_width(ink.theme.stroke_width))
}

/// The separate hand-drawn focus ring `RING_GAP` logical pixels outside
/// `ink`'s control, in `tone` at the theme's full pen, with `radius` corners.
/// Its first path is a sliver of the theme's paper, which parts the ring from
/// the control on a coloured card too. Its second is the [`RING_BAND`] of the
/// theme's active colour, and its last is the line.
///
/// The ring is drawn on a canvas larger by twice the gap so it stretches to
/// the ring frame around the control; it never traces the control's own
/// outline, so it stays visible on checked, selected, and primary controls.
///
/// ```
/// use leptoskit_skribble::Theme;
/// use leptoskit_skribble::focus::CONTROL_RING_RADIUS;
/// use leptoskit_skribble::focus::FOCUS;
/// use leptoskit_skribble::focus::focus_ring;
/// use leptoskit_skribble::skribble_core::components;
///
/// let ink = components::checkbox(true, 1, Theme::SKRIBBLE).square;
/// let ring = focus_ring(&ink, FOCUS, CONTROL_RING_RADIUS);
/// assert_eq!(ring.width, ink.canvas.width + f64::from(leptoskit_skribble::focus::RING_GAP) * 2.0);
/// assert_eq!(ring.paths[0].paint.tone(), Theme::SKRIBBLE.paper());
/// assert_eq!(ring.paths[1].paint.tone(), Theme::SKRIBBLE.active());
/// assert_eq!(ring.paths[2].paint.tone(), FOCUS);
/// ```
pub fn focus_ring(ink: &Ink, tone: Tone, radius: f64) -> InkDrawing {
	ring_drawing_from_canvas(ink.canvas, ink.theme, tone, radius, ink.theme.stroke_width)
}

/// The separate focus ring for `ink` drawn at `stroke_width`, the theme's
/// full base pen before the control recipe scaled its outline.
pub(crate) fn focus_ring_with_width(
	ink: &Ink,
	tone: Tone,
	radius: f64,
	stroke_width: f32,
) -> InkDrawing {
	ring_drawing_from_canvas(ink.canvas, ink.theme, tone, radius, stroke_width)
}

/// The separate focus ring for a drawing that fills `width` by `height`
/// logical pixels, such as a map control's border, in `tone` at the theme's
/// full pen with `radius` corners.
///
/// ```
/// use leptoskit_skribble::Theme;
/// use leptoskit_skribble::focus::CONTROL_RING_RADIUS;
/// use leptoskit_skribble::focus::FOCUS;
/// use leptoskit_skribble::focus::ring_drawing;
///
/// let ring = ring_drawing(44.0, 44.0, Theme::SKRIBBLE, FOCUS, CONTROL_RING_RADIUS);
/// assert_eq!((ring.width, ring.height), (52.0, 52.0));
/// ```
pub fn ring_drawing(width: f64, height: f64, theme: Theme, tone: Tone, radius: f64) -> InkDrawing {
	let canvas = Canvas::new(width, height).inset(0.0);
	ring_drawing_from_canvas(canvas, theme, tone, radius, theme.stroke_width)
}

fn ring_drawing_from_canvas(
	canvas: Canvas,
	theme: Theme,
	tone: Tone,
	radius: f64,
	stroke_width: f32,
) -> InkDrawing {
	let ring = ring_line(canvas, theme, tone, radius, stroke_width);

	// An even stroke under the line, `depth` pixels in. It starts at the line's
	// outer edge, so the two stay together when a wide control stretches the
	// drawing.
	let half_pen = stroke_width / 2.0;
	let even = |depth: f32, tone: Tone| {
		let inset = f64::from(depth - half_pen) / 2.0;
		Ink::outline(
			InkShape::RoundedRectangle {
				radius: radius - inset,
			},
			ring.canvas.inset(inset),
			RING_SEED,
			Theme {
				stroke_width: depth + half_pen,
				roughness: 0.0,
				..theme
			},
		)
		.outlined(tone)
	};
	let paper = even(RING_BAND + RING_PAPER, theme.paper());
	let band = even(RING_BAND, theme.active());

	// A band is one even stroke. Only the line has a lighter pass over it.
	let mut drawing = (*crate::ink::cached_drawing(&ring)).clone();
	let bands = [paper, band].map(|band| crate::ink::cached_drawing(&band).paths[0].clone());
	drawing.paths.splice(0..0, bands);
	drawing
}

/// The line of a focus ring `RING_GAP` outside a control on `canvas`, without
/// the bands inside it.
fn ring_line(canvas: Canvas, theme: Theme, tone: Tone, radius: f64, stroke_width: f32) -> Ink {
	let gap = f64::from(RING_GAP);
	let ring_canvas = Canvas {
		width: canvas.width + gap * 2.0,
		height: canvas.height + gap * 2.0,
		// The ring path sits on the ring frame edge, `RING_GAP` outside the
		// control, with its stroke centred on that path like Flutter's ring.
		inset: 0.0,
		gap: canvas.gap,
	};
	Ink::outline(
		InkShape::RoundedRectangle { radius },
		ring_canvas,
		RING_SEED,
		Theme {
			stroke_width,
			..theme
		},
	)
	.outlined(tone)
}

/// The focus outline of a finished drawing whose outline is its last stroke,
/// as every skribble border is: that line alone, with the lighter pass over it
/// if it has one, in `tone`, `width` thick. Use it for drawings that are not an
/// [`Ink`], such as a map's zoom button.
pub fn outline_focus(drawing: &InkDrawing, tone: Tone, width: f32) -> InkDrawing {
	let mut focus = InkDrawing::new(drawing.width, drawing.height, drawing.scaling);
	let mut strokes = drawing
		.paths
		.iter()
		.rev()
		.filter_map(|path| match path.paint {
			InkPaint::Stroke { tone, width } => Some((&path.data, tone, width)),
			InkPaint::Fill(_) => None,
		});
	let Some((last, own_tone, last_width)) = strokes.next() else {
		return focus;
	};

	match strokes.next() {
		// The pen goes over its line again more lightly, so the line itself is
		// the wider stroke before the last.
		Some((line, before, line_width)) if before == own_tone && line_width > last_width => {
			focus.push_stroke(line.clone(), tone, width);
			focus.push_stroke(last.clone(), tone, width * last_width / line_width);
		}
		_ => focus.push_stroke(last.clone(), tone, width),
	}

	focus
}

/// What a [`FocusOutline`] shows.
#[derive(Clone)]
enum Mark {
	/// A finished drawing, stretched to the control.
	Drawing(InkDrawing),
	/// A ring whose corners keep their shape at any size. It is drawn from the
	/// ring's line, with its bands of paper and colour inside.
	Frame(Box<Ink>),
}

impl Mark {
	fn element(&self) -> Element {
		let line = match self {
			Self::Drawing(drawing) => return layer(drawing),
			Self::Frame(line) => line,
		};
		let InkShape::RoundedRectangle { radius } = line.shape else {
			return frame(line);
		};
		let theme = line.theme;
		let half_pen = theme.stroke_width / 2.0;
		// An even band under the line, `depth` pixels in from it. It starts at
		// the line's outer edge.
		let band = |depth: f32, tone: Tone| {
			View()
				.class(format!(
					"border-[{}px] rounded-[{}px]",
					depth + half_pen,
					radius + f64::from(half_pen)
				))
				.class(tone_class("border", tone))
				.with_style(|style| {
					style.position = PositionType::Absolute;
					style.inset.top = Dimension::Points(-half_pen);
					style.inset.right = Dimension::Points(-half_pen);
					style.inset.bottom = Dimension::Points(-half_pen);
					style.inset.left = Dimension::Points(-half_pen);
				})
		};
		View()
			.class(COVER)
			.aria_hidden(true)
			.child(band(RING_BAND + RING_PAPER, theme.paper()))
			.child(band(RING_BAND, theme.active()))
			.child(frame(line))
	}
}

/// Where a [`FocusOutline`]'s indicator sits relative to its parent.
#[derive(Clone, Copy)]
enum Placement {
	/// Covers the parent like the control's border, redrawing its outline.
	Cover,
	/// Positioned `RING_GAP` outside the parent, for a control's focus ring.
	Ring,
}

/// One control's focus outline and the state that shows it.
///
/// See the [module docs](self) for the rule it carries out.
#[derive(Clone)]
pub struct FocusOutline {
	focused: ArcRwSignal<bool>,
	mark: Mark,
	placement: Placement,
	shows: FocusIndicator,
}

impl FocusOutline {
	/// The separate focus ring of the control drawn with `ink`, in `tone`,
	/// using the default [`CONTROL_RING_RADIUS`].
	///
	/// `key` names the control on its screen, so its focus survives a
	/// rebuild and follows it when controls move: its accessible name is a
	/// good key. Controls with the same key share their focus state.
	pub fn new(ink: &Ink, tone: Tone, shows: FocusIndicator, key: impl Hash) -> Self {
		Self::ring(ink, tone, CONTROL_RING_RADIUS, shows, key)
	}

	/// The separate focus ring of the control drawn with `ink`, in `tone`,
	/// with `radius` corners in nominal canvas units.
	///
	/// Buttons use [`BUTTON_RING_RADIUS`], text fields
	/// [`INPUT_RING_RADIUS`], and other controls
	/// [`CONTROL_RING_RADIUS`].
	pub fn ring(ink: &Ink, tone: Tone, radius: f64, shows: FocusIndicator, key: impl Hash) -> Self {
		Self::ring_drawn(focus_ring(ink, tone, radius), shows, key)
	}

	/// The separate focus ring for a control whose recipe scaled its outline,
	/// drawn at the theme's full base pen `stroke_width`.
	pub(crate) fn ring_at_base_pen(
		ink: &Ink,
		tone: Tone,
		radius: f64,
		stroke_width: f32,
		shows: FocusIndicator,
		key: impl Hash,
	) -> Self {
		Self::ring_drawn(
			focus_ring_with_width(ink, tone, radius, stroke_width),
			shows,
			key,
		)
	}

	/// The separate focus ring of a control drawn with a
	/// [`frame`](crate::ink::frame) of `ink`, in `tone`, with `radius` corners
	/// in logical pixels that keep their shape as the control's own do.
	///
	/// [`BUTTON_RING_RADIUS`] suits a button, and [`INPUT_RING_RADIUS`] a text
	/// field.
	pub fn ring_frame(
		ink: &Ink,
		tone: Tone,
		radius: f64,
		shows: FocusIndicator,
		key: impl Hash,
	) -> Self {
		Self::frame_at_base_pen(ink, tone, radius, ink.theme.stroke_width, shows, key)
	}

	/// [`Self::ring_frame`] for a control whose recipe scaled its outline,
	/// drawn at the theme's full base pen `stroke_width`.
	pub(crate) fn frame_at_base_pen(
		ink: &Ink,
		tone: Tone,
		radius: f64,
		stroke_width: f32,
		shows: FocusIndicator,
		key: impl Hash,
	) -> Self {
		let line = ring_line(ink.canvas, ink.theme, tone, radius, stroke_width);
		Self::with_placement(Mark::Frame(Box::new(line)), Placement::Ring, shows, key)
	}

	/// The control's own outline redrawn in `tone` at the full pen, for a
	/// control with no room round it for a separate ring.
	pub fn outline(ink: &Ink, tone: Tone, shows: FocusIndicator, key: impl Hash) -> Self {
		Self::drawn(focus_drawing(ink, tone), shows, key)
	}

	/// A focus outline that draws `drawing`, made with [`focus_drawing`] or
	/// [`outline_focus`]; `key` is as for [`new`](Self::new).
	pub fn drawn(drawing: InkDrawing, shows: FocusIndicator, key: impl Hash) -> Self {
		Self::with_placement(Mark::Drawing(drawing), Placement::Cover, shows, key)
	}

	/// A separate ring that draws `drawing`, made with [`focus_ring`] or
	/// [`ring_drawing`], positioned [`RING_GAP`] pixels outside its parent;
	/// `key` is as for [`new`](Self::new).
	pub fn ring_drawn(drawing: InkDrawing, shows: FocusIndicator, key: impl Hash) -> Self {
		Self::with_placement(Mark::Drawing(drawing), Placement::Ring, shows, key)
	}

	fn with_placement(
		mark: Mark,
		placement: Placement,
		shows: FocusIndicator,
		key: impl Hash,
	) -> Self {
		// Outside any owner, as when a control is built once in a test, there
		// is no screen to remember into, and with leptos' sandboxed arenas no
		// arena to hold a `RwSignal` either: a reference-counted signal needs
		// neither.
		let focused = if Owner::current().is_some() {
			remember_keyed(&(KEY, key), || false).into()
		} else {
			ArcRwSignal::new(false)
		};

		Self {
			focused,
			mark,
			placement,
			shows,
		}
	}

	/// The outline or ring, covering its parent or positioned outside it, and
	/// shown only while the control has focus. Put it right after the
	/// control's border, or inside the control a ring surrounds.
	pub fn indicator(&self) -> Element {
		let focused = self.focused.clone();
		let mark = self.mark.clone();
		let shown = Show(move || focused.get(), move || mark.element())
			.aria_hidden(true)
			.focus_indicator(self.shows);
		match self.placement {
			Placement::Cover => shown.class(COVER),
			Placement::Ring => shown.with_style(|style| {
				style.position = PositionType::Absolute;
				style.inset.top = Dimension::Points(-RING_GAP);
				style.inset.right = Dimension::Points(-RING_GAP);
				style.inset.bottom = Dimension::Points(-RING_GAP);
				style.inset.left = Dimension::Points(-RING_GAP);
			}),
		}
	}

	/// `control`, the element that takes focus, with the host's own focus
	/// ring off and its focus and blur showing and hiding the outline.
	///
	/// The handlers leave the events unhandled, so the app's own focus and
	/// blur handlers still run.
	pub fn control(&self, control: Element) -> Element {
		let focus = self.focused.clone();
		let blur = self.focused.clone();
		control
			.draws_own_focus()
			.on(NativeEventSlot::Focus, move |_| {
				focus.set(true);
				EventOutcome::Unhandled
			})
			.on(NativeEventSlot::Blur, move |_| {
				blur.set(false);
				EventOutcome::Unhandled
			})
	}

	/// Whether the control has focus, as its last focus or blur said.
	pub fn is_focused(&self) -> bool {
		self.focused.get()
	}
}

/// Keeps this crate's remembered focus apart from the app's own keys.
const KEY: &str = "leptoskit_skribble::focus";

#[cfg(test)]
mod tests {
	use skribble_core::Theme;
	use skribble_core::colorway::Colorway;
	use skribble_core::components;
	use skribble_core::components::ButtonVariant;

	use super::*;

	#[test]
	fn the_focus_pen_is_the_full_ink_and_reads_on_every_paper() {
		assert_eq!(FOCUS, Theme::SKRIBBLE.ink());
		assert_eq!(FOCUS.light, skribble_core::colorway::Rgba::hex(0x2a_1a_40));
		assert_eq!(FOCUS.dark, skribble_core::colorway::Rgba::hex(0xff_ff_ff));
		for colorway in Colorway::ALL {
			let theme = Theme::colorway(colorway);
			let light = FOCUS.light.contrast(theme.light.paper);
			let dark = FOCUS.dark.contrast(theme.dark.paper);
			assert!(light >= 3.0, "{colorway:?} light: {light}");
			assert!(dark >= 3.0, "{colorway:?} dark: {dark}");
		}
	}

	#[test]
	fn a_focus_outline_redraws_the_border_at_the_full_pen() {
		let theme = Theme::SKRIBBLE;
		let ink = components::input(1, theme);
		let drawing = ink.drawing();
		let full = Ink { theme, ..ink };
		let focus = focus_drawing(&full, FOCUS);
		// The field's paper, its outline, and the lighter pass over it.
		assert_eq!((drawing.paths.len(), focus.paths.len()), (3, 2));
		assert_eq!(focus.paths[0].data, drawing.paths[1].data);
		assert_eq!(focus.paths[1].data, drawing.paths[2].data);
		assert!(matches!(
			focus.paths[0].paint,
			InkPaint::Stroke { tone, width } if tone == FOCUS && width == theme.stroke_width
		));
		assert_eq!(focus.width, drawing.width);
		assert_eq!(focus.scaling, drawing.scaling);
	}

	#[test]
	fn a_focus_ring_sits_outside_the_control_apart_from_its_outline() {
		let ink = components::button(ButtonVariant::Primary, 3, Theme::SKRIBBLE);
		let drawing = ink.drawing();
		let ring = focus_ring(&ink, FOCUS, BUTTON_RING_RADIUS);
		let [_, band, line, _] = ring.paths.as_slice() else {
			panic!("paper, a band and a line, not {} paths", ring.paths.len());
		};
		assert_ne!(line.data, drawing.paths[1].data);
		assert!(matches!(
			line.paint,
			InkPaint::Stroke { tone, width } if tone == FOCUS && width == ink.theme.stroke_width
		));
		assert!(matches!(
			band.paint,
			InkPaint::Stroke { tone, width } if tone == ink.theme.active() && width >= RING_BAND
		));
		assert_eq!(ring.width, ink.canvas.width + f64::from(RING_GAP) * 2.0);
		assert_eq!(ring.height, ink.canvas.height + f64::from(RING_GAP) * 2.0);
	}

	#[test]
	fn ink_without_an_outline_draws_no_focus_outline() {
		let ink = components::button(ButtonVariant::Primary, 3, Theme::SKRIBBLE).without_outline();
		assert!(focus_drawing(&ink, FOCUS).paths.is_empty());
	}

	#[test]
	fn controls_with_a_full_ink_outline_still_get_a_separate_ring() {
		let theme = Theme::SKRIBBLE;
		for ink in [
			components::checkbox(true, 1, theme).square,
			components::radio(true, 1, theme).ring,
			components::switch(true, 1, theme).track,
			components::button(ButtonVariant::Primary, 1, theme),
		] {
			let own = ink.drawing();
			let ring = focus_ring(&ink, FOCUS, CONTROL_RING_RADIUS);
			assert!(!ring.is_empty());
			assert_ne!(
				ring.paths.last().expect("a line").data,
				own.paths.last().expect("an outline").data,
				"a ring must not trace the control's own outline"
			);
		}
	}
}

//! Focus, drawn by hand.
//!
//! <!-- {=skribbleFocusRule|trim|linePrefix:"//! ":true} -->
//! A focused skribble control shows focus by redrawing its own hand-drawn outline in the focus colour with a heavier stroke. No host-drawn or rectangular focus ring ever appears on a skribble control, on any host.
//! <!-- {/skribbleFocusRule} -->
//!
//! A platform's focus ring is a crisp rounded rectangle; a skribble frame is
//! a wobbly pen line. Drawn together they are two shapes, two weights, and
//! two hands, and the ring sits on the real widget inside the frame rather
//! than on the frame itself. So every control in this crate that can take
//! focus does three things, and a control you draw yourself should too:
//!
//! 1. It keeps one [`FocusOutline`] made from the same [`Ink`] as its border:
//!    the same seed draws the same path, in [`FOCUS`] (or the tone you pass)
//!    and [`focus_width`] thick. The outline covers its parent like the
//!    border does, so focus never moves anything.
//! 2. It puts [`FocusOutline::indicator`] right after its border, inside the
//!    frame, so the heavier line paints over the plain one.
//! 3. It passes the focusable element through [`FocusOutline::control`],
//!    which turns the host's own ring off
//!    ([`Element::draws_own_focus`](leptoskit::native::Element::draws_own_focus))
//!    and shows the outline between the control's focus and blur.
//!
//! Text fields show the outline whenever they hold focus, because someone
//! typing needs to see where the text goes. Buttons, checkboxes, radios,
//! switches, and map controls follow the web's `:focus-visible`: Tab shows the
//! outline, a mouse click does not leave one behind.
//!
//! ```
//! use leptoskit::prelude::*;
//! use leptoskit_skribble::FocusIndicator;
//! use leptoskit_skribble::Theme;
//! use leptoskit_skribble::focus::FOCUS;
//! use leptoskit_skribble::focus::FocusOutline;
//! use leptoskit_skribble::ink::layer;
//! use leptoskit_skribble::skribble_core::components;
//!
//! // A tag that can be pressed, framed like a button.
//! let ink = components::button(Default::default(), 4, Theme::SKRIBBLE);
//! let focus = FocusOutline::new(&ink, FOCUS, FocusIndicator::WhileFocusVisible, "Groceries");
//! let tag = focus.control(
//! 	Pressable("Groceries")
//! 		.class("items-center px-4 py-2")
//! 		.child(layer(&ink.drawing()))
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
use leptoskit::reactive::ArcRwSignal;
use leptoskit::reactive::Owner;
use leptoskit::remember::remember_keyed;
use skribble_core::Ink;
use skribble_core::InkDrawing;
use skribble_core::InkPaint;
use skribble_core::Tone;
use skribble_core::colorway::Rgba;
use skribble_core::colorway::swatch;

use crate::ink::COVER;
use crate::ink::layer;

/// The focus pen: a blue ballpoint, at least 3:1 against the paper of every
/// colourway in light and dark, as a focus indicator must be.
pub const FOCUS: Tone = Tone {
	light: Rgba::hex(0x2b_59_c3),
	dark: swatch::COBALT,
};

/// How many times heavier than the theme's line the focus outline is.
const FOCUS_WEIGHT: f32 = 2.0;

/// The thinnest focus outline, in logical pixels: thick enough to see at arm's
/// length whatever the theme's line.
const FOCUS_MIN_WIDTH: f32 = 3.0;

/// How far the band of paper under a filled control's focus outline reaches
/// past each side of it, in logical pixels.
const FOCUS_GAP: f32 = 1.5;

/// The width of the focus outline for a theme whose line is `stroke_width`.
///
/// ```
/// use leptoskit_skribble::focus::focus_width;
///
/// assert_eq!(focus_width(1.6), 3.2);
/// assert_eq!(focus_width(1.0), 3.0);
/// ```
pub fn focus_width(stroke_width: f32) -> f32 {
	(stroke_width * FOCUS_WEIGHT).max(FOCUS_MIN_WIDTH)
}

/// `ink`'s outline as its focus outline: the same path, in `tone`, at
/// [`focus_width`], with no fill.
///
/// The path is taken from the ink's own drawing, so it matches the border
/// stroke for stroke whatever the fill. Ink without an outline has no focus
/// outline. A filled control's outline is drawn over a band of the theme's
/// paper on the same path, so the focus line stands apart from a fill as
/// close to the pen as a blue primary button.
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
/// assert_eq!(focus.paths.len(), 1);
/// assert_eq!(focus.paths[0].data, ink.drawing().paths[0].data);
/// assert!(matches!(focus.paths[0].paint, InkPaint::Stroke { width, .. } if width == focus_width(ink.theme.stroke_width)));
/// ```
pub fn focus_drawing(ink: &Ink, tone: Tone) -> InkDrawing {
	let drawing = crate::ink::cached_drawing(ink);
	focus_drawing_from(ink, &drawing, tone)
}

/// Like [`focus_drawing`], reusing an already-computed `drawing` of `ink` so
/// controls do not run rough geometry generation twice.
pub(crate) fn focus_drawing_from(ink: &Ink, drawing: &InkDrawing, tone: Tone) -> InkDrawing {
	if ink.outline.is_none() {
		return InkDrawing::new(drawing.width, drawing.height, drawing.scaling);
	}

	let width = focus_width(ink.theme.stroke_width);
	let focus = outline_focus(drawing, tone, width);
	if ink.fill.is_none() {
		return focus;
	}

	let paper = Tone {
		light: ink.theme.light.paper,
		dark: ink.theme.dark.paper,
	};

	let mut banded = InkDrawing::new(focus.width, focus.height, focus.scaling);

	for path in focus.paths {
		banded.push_stroke(path.data.clone(), paper, width + 2.0 * FOCUS_GAP);
		banded.push_stroke(path.data, tone, width);
	}

	banded
}

/// The focus outline of a finished drawing whose outline is its last stroke,
/// as every skribble border is: that path alone, in `tone`, `width` thick.
/// Use it for drawings that are not an [`Ink`], such as a map's zoom button.
pub fn outline_focus(drawing: &InkDrawing, tone: Tone, width: f32) -> InkDrawing {
	let mut focus = InkDrawing::new(drawing.width, drawing.height, drawing.scaling);
	let outline = drawing
		.paths
		.iter()
		.rev()
		.find(|path| matches!(path.paint, InkPaint::Stroke { .. }));

	if let Some(outline) = outline {
		focus.push_stroke(outline.data.clone(), tone, width);
	}

	focus
}

/// One control's focus outline and the state that shows it.
///
/// See the [module docs](self) for the rule it carries out.
#[derive(Clone)]
pub struct FocusOutline {
	focused: ArcRwSignal<bool>,
	drawing: InkDrawing,
	shows: FocusIndicator,
}

impl FocusOutline {
	/// The focus outline of the control drawn with `ink`, in `tone`.
	///
	/// `key` names the control on its screen, so its focus survives a
	/// rebuild and follows it when controls move: its accessible name is a
	/// good key. Controls with the same key share their focus state.
	pub fn new(ink: &Ink, tone: Tone, shows: FocusIndicator, key: impl Hash) -> Self {
		Self::drawn(focus_drawing(ink, tone), shows, key)
	}

	/// Like [`new`](Self::new), reusing an already-computed `drawing` of `ink`.
	pub(crate) fn from_ink_drawing(
		ink: &Ink,
		drawing: &InkDrawing,
		tone: Tone,
		shows: FocusIndicator,
		key: impl Hash,
	) -> Self {
		Self::drawn(focus_drawing_from(ink, drawing, tone), shows, key)
	}

	/// A focus outline that draws `drawing`, made with [`focus_drawing`] or
	/// [`outline_focus`]; `key` is as for [`new`](Self::new).
	pub fn drawn(drawing: InkDrawing, shows: FocusIndicator, key: impl Hash) -> Self {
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
			drawing,
			shows,
		}
	}

	/// The heavier outline, covering its parent and shown only while the
	/// control has focus. Put it right after the control's border.
	pub fn indicator(&self) -> Element {
		let focused = self.focused.clone();
		let drawing = self.drawing.clone();
		Show(move || focused.get(), move || layer(&drawing))
			.class(COVER)
			.aria_hidden(true)
			.focus_indicator(self.shows)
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
	fn the_focus_pen_reads_against_every_paper() {
		for colorway in Colorway::ALL {
			let theme = Theme::colorway(colorway);
			let light = FOCUS.light.contrast(theme.light.paper);
			let dark = FOCUS.dark.contrast(theme.dark.paper);
			assert!(light >= 3.0, "{colorway:?} light: {light}");
			assert!(dark >= 3.0, "{colorway:?} dark: {dark}");
		}
	}

	#[test]
	fn a_filled_button_focuses_on_its_outline_not_its_fill() {
		let ink = components::button(ButtonVariant::Primary, 3, Theme::SKRIBBLE);
		let drawing = ink.drawing();
		let focus = focus_drawing(&ink, FOCUS);
		let outline = &drawing.paths.last().expect("an outline").data;
		// A band of paper, then the pen, both on the outline's own path.
		assert_eq!(focus.paths.len(), 2);
		assert!(focus.paths.iter().all(|path| &path.data == outline));
		assert!(matches!(
			focus.paths[0].paint,
			InkPaint::Stroke { tone, width } if tone.light == Theme::SKRIBBLE.light.paper && width == focus_width(ink.theme.stroke_width) + 2.0 * FOCUS_GAP
		));
		assert!(matches!(
			focus.paths[1].paint,
			InkPaint::Stroke { tone, width } if tone == FOCUS && width == focus_width(ink.theme.stroke_width)
		));

		assert_eq!(focus.width, drawing.width);
		assert_eq!(focus.scaling, drawing.scaling);
	}

	#[test]
	fn ink_without_an_outline_draws_no_focus_outline() {
		let ink = components::button(ButtonVariant::Primary, 3, Theme::SKRIBBLE).without_outline();
		assert!(focus_drawing(&ink, FOCUS).paths.is_empty());
	}
}

//! Hand-drawn checkboxes, radio buttons, and switches.
//!
//! Each is one accessible control containing its drawing and its label, so
//! the whole row responds to a press and assistive technology announces the
//! label with the state. Keyboard focus draws a separate hand-drawn ring 4
//! pixels outside the mark in the theme's full ink at the base pen, so focus
//! stays visible even when the mark is already checked, selected, or on.
//!
//! Checkboxes and radios are a pair: both draw in the [`ChoiceStyle`] that the
//! app provides with `provide_context`, and each can change its own `edge` and
//! `fill`.

use leptoskit::native::Element;
use leptoskit::native::FocusIndicator;
use leptoskit::native::Role;
use leptoskit::prelude::*;
use leptoskit::reactive::use_context;
use skribble_core::ChoiceEdge;
use skribble_core::ChoiceStyle;
use skribble_core::FillStyle;
use skribble_core::Ink;
use skribble_core::InkShape;
use skribble_core::TickSize;
use skribble_core::Tone;
use skribble_core::components;

use crate::Theme;
use crate::focus::CONTROL_RING_RADIUS;
use crate::focus::FocusOutline;
use crate::ink::hug;
use crate::ink::ink_layer;
use crate::ink::tone_class;
use crate::ink::with_class;

/// The focus ring of a toggle whose mark is drawn with `ink`. It follows the
/// mark's shape: round for a radio, a pill for a switch.
fn mark_focus(ink: &Ink, focus: Tone, base_width: f32, label: &str) -> FocusOutline {
	let radius = match ink.shape {
		InkShape::Ellipse | InkShape::Capsule => f64::from(u16::MAX),
		_ => CONTROL_RING_RADIUS,
	};
	FocusOutline::ring_at_base_pen(
		ink,
		focus,
		radius,
		base_width,
		FocusIndicator::WhileFocusVisible,
		label,
	)
}

/// The [`ChoiceStyle`] the app provides, with one control's own changes.
fn choice_style(edge: Option<ChoiceEdge>, fill: Option<Tone>) -> ChoiceStyle {
	let mut style = use_context::<ChoiceStyle>().unwrap_or_default();
	style.edge = edge.unwrap_or(style.edge);
	style.fill = fill.or(style.fill);
	style
}

/// The outline of a toggle that is switched off: faded, unless it is `chosen`,
/// which keeps the heavier muted ink of a choice that was made.
fn disabled_outline(theme: &Theme, chosen: bool) -> Tone {
	if chosen {
		theme.muted_ink()
	} else {
		theme.disabled_border()
	}
}

/// The shared row: an accessible control with `role` and `checked`, its
/// drawing, then its label. The drawing holds `outline`'s indicator.
#[allow(
	clippy::too_many_arguments,
	reason = "one private helper shared by three components"
)]
fn toggle_row(
	label: String,
	role: Role,
	checked: bool,
	disabled: bool,
	drawing: Element,
	outline: &FocusOutline,
	theme: Theme,
	on_press: impl Fn() + Send + Sync + 'static,
) -> Element {
	let row = Pressable(label.clone())
		.role(role)
		.aria_checked(checked)
		.enabled(!disabled)
		.class("flex-row items-center gap-3 min-h-11")
		.class(tone_class(
			"text",
			if disabled {
				theme.muted_ink()
			} else {
				theme.ink()
			},
		))
		.child(drawing)
		.child(Text(label).class("text-base"))
		.on_press(on_press);
	hug(outline.control(row))
}

/// A checkbox drawn by hand: a rough square that gets a tick.
///
/// Like every leptoskit control it shows `checked` and proposes the opposite
/// through `on_toggle`; keep the value in your state and rebuild with it.
///
/// ```
/// use leptoskit::prelude::*;
/// use leptoskit_skribble::WiredCheckbox;
///
/// let row = WiredCheckbox::builder()
/// 	.label("Email me updates")
/// 	.checked(true)
/// 	.on_toggle(|on: bool| println!("{on}"))
/// 	.build();
/// assert_eq!(row.text_content(), "Email me updates");
/// ```
///
/// Its `edge`, `tick_size`, and `fill` come from the [`ChoiceStyle`] the app
/// provides, which its radios share, or from the checkbox itself:
///
/// ```
/// use leptoskit::prelude::*;
/// use leptoskit::reactive::provide_context;
/// use leptoskit_skribble::ChoiceEdge;
/// use leptoskit_skribble::ChoiceStyle;
/// use leptoskit_skribble::Theme;
/// use leptoskit_skribble::WiredCheckbox;
///
/// fn app() -> Element {
/// 	provide_context(ChoiceStyle::DEFAULT.edge(ChoiceEdge::Solid));
/// 	WiredCheckbox::builder()
/// 		.label("Groceries")
/// 		.checked(true)
/// 		.fill(Theme::SKRIBBLE.accent_at(3))
/// 		.on_toggle(|_: bool| {})
/// 		.build()
/// }
/// # let _ = app;
/// ```
#[component]
pub fn WiredCheckbox(
	/// The visible label, which also names the checkbox.
	#[prop(into)]
	label: String,
	/// Whether the box is ticked.
	checked: bool,
	/// Receives the proposed new state.
	on_toggle: impl Fn(bool) + Send + Sync + 'static,
	/// Shows the checkbox but ignores presses.
	#[prop(optional)]
	disabled: bool,
	/// The fill while checked, such as a category's own colour; the edge and the
	/// tick follow it. Defaults to the style's, then to the theme's active colour.
	#[prop(optional, into)]
	fill: Option<Tone>,
	/// The line round the box. Defaults to the style's.
	#[prop(optional, into)]
	edge: Option<ChoiceEdge>,
	/// How big the tick is. Defaults to the style's.
	#[prop(optional, into)]
	tick_size: Option<TickSize>,
	/// Chooses the wobble. The same seed always draws the same box and tick.
	#[prop(default = 1)]
	seed: i64,
	/// The colours to draw with.
	#[prop(default = Theme::SKRIBBLE)]
	theme: Theme,
	/// The ink the focus ring draws with. Defaults to the theme's ink.
	#[prop(optional, into)]
	focus: Option<Tone>,
	/// Extra Tailwind classes for the row.
	#[prop(optional, into)]
	class: Option<String>,
) -> Element {
	let mut style = choice_style(edge, fill);
	style.tick_size = tick_size.unwrap_or(style.tick_size);
	let mut ink = components::checkbox_in(style, checked, seed, theme);
	if disabled {
		ink.square = ink
			.square
			.filled(FillStyle::None, theme.active())
			.outlined(disabled_outline(&theme, checked));
		ink.tick = ink.tick.map(|tick| tick.outlined(theme.muted_ink()));
	}
	let square_layer = ink_layer(&ink.square);
	let focus = focus.unwrap_or_else(|| theme.ink());
	let outline = mark_focus(&ink.square, focus, theme.stroke_width, &label);
	let drawing = View()
		.class("w-6 h-6")
		.child(square_layer)
		.child(outline.indicator())
		.children(ink.tick.map(|tick| ink_layer(&tick)));
	let row = toggle_row(
		label,
		Role::Checkbox,
		checked,
		disabled,
		drawing,
		&outline,
		theme,
		move || on_toggle(!checked),
	);
	with_class(row, class)
}

/// A radio button drawn by hand: a rough circle that gets a dot.
///
/// Render one per option, select at most one, and group the options in a
/// view with the radio group role and a name, so assistive technology
/// announces them as one set. `on_select` runs when this option is chosen.
///
/// ```
/// use leptoskit::native::Role;
/// use leptoskit::prelude::*;
/// use leptoskit_skribble::WiredRadio;
///
/// let options = View()
/// 	.role(Role::RadioGroup)
/// 	.aria_label("Tool")
/// 	.class("gap-2")
/// 	.child(
/// 		WiredRadio::builder()
/// 			.label("Pencil")
/// 			.selected(true)
/// 			.on_select(|| {})
/// 			.build()
/// 			.into_view(),
/// 	)
/// 	.child(
/// 		WiredRadio::builder()
/// 			.label("Brush")
/// 			.seed(2)
/// 			.selected(false)
/// 			.on_select(|| {})
/// 			.build()
/// 			.into_view(),
/// 	);
/// assert_eq!(options.children.len(), 2);
/// ```
#[component]
pub fn WiredRadio(
	/// The visible label, which also names the option.
	#[prop(into)]
	label: String,
	/// Whether this option is the selected one.
	selected: bool,
	/// Runs when this option is chosen.
	on_select: impl Fn() + Send + Sync + 'static,
	/// Shows the option but ignores presses.
	#[prop(optional)]
	disabled: bool,
	/// The fill while selected, such as a category's own colour; the edge and the
	/// dot follow it. Defaults to the style's, then to the theme's active colour.
	#[prop(optional, into)]
	fill: Option<Tone>,
	/// The line round the circle. Defaults to the style's.
	#[prop(optional, into)]
	edge: Option<ChoiceEdge>,
	/// Chooses the wobble. The same seed always draws the same circle.
	#[prop(default = 1)]
	seed: i64,
	/// The colours to draw with.
	#[prop(default = Theme::SKRIBBLE)]
	theme: Theme,
	/// The ink the focus ring draws with. Defaults to the theme's ink.
	#[prop(optional, into)]
	focus: Option<Tone>,
	/// Extra Tailwind classes for the row.
	#[prop(optional, into)]
	class: Option<String>,
) -> Element {
	let style = choice_style(edge, fill);
	let mut ink = components::radio_in(style, selected, seed, theme);
	if disabled {
		ink.ring = ink
			.ring
			.filled(FillStyle::None, theme.active())
			.outlined(disabled_outline(&theme, selected));
		ink.dot = ink
			.dot
			.map(|dot| dot.filled(FillStyle::Solid, theme.muted_ink()));
	}
	let ring_layer = ink_layer(&ink.ring);
	let focus = focus.unwrap_or_else(|| theme.ink());
	let outline = mark_focus(&ink.ring, focus, theme.stroke_width, &label);
	let drawing = View()
		.class("w-6 h-6")
		.child(ring_layer)
		.child(outline.indicator())
		.children(ink.dot.map(|dot| ink_layer(&dot)));
	let row = toggle_row(
		label,
		Role::Radio,
		selected,
		disabled,
		drawing,
		&outline,
		theme,
		on_select,
	);
	with_class(row, class)
}

/// A switch drawn by hand: a rough capsule that fills with the active
/// colour, and a knob that slides to the end.
///
/// ```
/// use leptoskit::prelude::*;
/// use leptoskit_skribble::WiredSwitch;
///
/// let row = WiredSwitch::builder()
/// 	.label("Dark paper")
/// 	.on(false)
/// 	.on_toggle(|on: bool| println!("{on}"))
/// 	.build();
/// assert_eq!(row.text_content(), "Dark paper");
/// ```
#[component]
pub fn WiredSwitch(
	/// The visible label, which also names the switch.
	#[prop(into)]
	label: String,
	/// Whether the switch is on.
	on: bool,
	/// Receives the proposed new state.
	on_toggle: impl Fn(bool) + Send + Sync + 'static,
	/// Shows the switch but ignores presses.
	#[prop(optional)]
	disabled: bool,
	/// Chooses the wobble. The same seed always draws the same track and knob.
	#[prop(default = 1)]
	seed: i64,
	/// The colours to draw with.
	#[prop(default = Theme::SKRIBBLE)]
	theme: Theme,
	/// The ink the focus ring draws with. Defaults to the theme's ink.
	#[prop(optional, into)]
	focus: Option<Tone>,
	/// Extra Tailwind classes for the row.
	#[prop(optional, into)]
	class: Option<String>,
) -> Element {
	let mut ink = components::switch(on, seed, theme);
	if disabled {
		// A disabled switch keeps no active wash, like a disabled checked
		// checkbox; the muted track and knob show its state.
		ink.track = ink
			.track
			.filled(FillStyle::None, theme.active())
			.outlined(disabled_outline(&theme, on));
		ink.knob = ink.knob.outlined(disabled_outline(&theme, on));
	}
	let track_layer = ink_layer(&ink.track);
	let focus = focus.unwrap_or_else(|| theme.ink());
	let outline = mark_focus(&ink.track, focus, theme.stroke_width, &label);
	let drawing = View()
		.class("w-[52px] h-7")
		.child(track_layer)
		.child(outline.indicator())
		.child(
			View()
				.class("absolute top-[4px] w-5 h-5")
				.class(format!("left-[{}px]", ink.knob_left))
				.child(ink_layer(&ink.knob)),
		);
	let row = toggle_row(
		label,
		Role::Switch,
		on,
		disabled,
		drawing,
		&outline,
		theme,
		move || on_toggle(!on),
	);
	with_class(row, class)
}

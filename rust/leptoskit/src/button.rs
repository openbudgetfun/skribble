//! The hand-drawn button.

use leptoskit::native::Element;
use leptoskit::native::FocusIndicator;
use leptoskit::prelude::*;
use skribble_core::Tone;
use skribble_core::components;
use skribble_core::components::ButtonVariant;

use crate::Theme;
use crate::focus::FOCUS;
use crate::focus::FocusOutline;
use crate::ink::cached_ink;
use crate::ink::tone_class;
use crate::ink::with_class;

/// A button drawn by hand: a rough rectangle around its label, filled with
/// the accent when it is the primary action.
///
/// It is a real button on every platform, named by its label, and at least
/// 44 pixels tall so it is easy to hit; larger text makes it taller. Keyboard
/// focus redraws its border in the focus pen with a heavier line; a click
/// leaves no ring behind, and the platform draws none of its own.
///
/// ```
/// use leptoskit::prelude::*;
/// use leptoskit_skribble::ButtonVariant;
/// use leptoskit_skribble::WiredButton;
///
/// let actions = View()
/// 	.class("flex-row gap-3")
/// 	.child(
/// 		WiredButton::builder()
/// 			.label("Save")
/// 			.on_press(|| println!("saved"))
/// 			.build()
/// 			.into_view(),
/// 	)
/// 	.child(
/// 		WiredButton::builder()
/// 			.label("Cancel")
/// 			.seed(2)
/// 			.variant(ButtonVariant::Secondary)
/// 			.on_press(|| {})
/// 			.build()
/// 			.into_view(),
/// 	);
/// assert_eq!(actions.children.len(), 2);
/// ```
#[component]
pub fn WiredButton(
	/// The visible label, which also names the button for assistive
	/// technology.
	#[prop(into)]
	label: String,
	/// Runs when the button is activated by pointer, touch, or keyboard.
	on_press: impl Fn() + Send + Sync + 'static,
	/// Filled with the accent, or an outline only.
	#[prop(optional)]
	variant: ButtonVariant,
	/// Shows the button but ignores activation.
	#[prop(optional)]
	disabled: bool,
	/// Chooses the wobble. The same seed always draws the same border; give
	/// neighbouring buttons different seeds.
	#[prop(default = 1)]
	seed: i64,
	/// The colours to draw with.
	#[prop(default = Theme::SKRIBBLE)]
	theme: Theme,
	/// The pen the border is redrawn with while the button has keyboard
	/// focus.
	#[prop(default = FOCUS)]
	focus: Tone,
	/// Extra Tailwind classes, such as `w-full`.
	#[prop(optional, into)]
	class: Option<String>,
) -> Element {
	let ink = components::button(variant, seed, theme).outlined(crate::border::control(
		theme,
		Some(variant),
		disabled,
	));
	let (drawing, border) = cached_ink(&ink);
	let outline = FocusOutline::from_ink_drawing(
		&ink,
		&drawing,
		focus,
		FocusIndicator::WhileFocusVisible,
		&label,
	);

	let button = Pressable(label.clone())
		.class("self-start items-center justify-center min-h-11 px-5 py-3")
		.class(tone_class("text", ink.content_tone()))
		.enabled(!disabled)
		.child(border)
		.child(outline.indicator())
		.child(Text(label).class("text-[17px] font-semibold text-center"))
		.on_press(on_press);
	let button = outline.control(button);
	let button = if disabled {
		button.class("opacity-50")
	} else {
		button
	};
	with_class(button, class)
}

//! The hand-drawn button.

use leptoskit::native::Element;
use leptoskit::native::FocusIndicator;
use leptoskit::prelude::*;
use skribble_core::FillStyle;
use skribble_core::Tone;
use skribble_core::colorway;
use skribble_core::colorway::Rgba;
use skribble_core::components;
use skribble_core::components::ButtonVariant;

/// How much of a disabled filled button's accent stays in its paper wash.
const DISABLED_FILL_WEIGHT: f64 = 0.3;
/// How opaque a disabled filled button's label is.
const DISABLED_LABEL_ALPHA: u8 = 0xa8; // (0.66 * 255.0).round()

use crate::Theme;
use crate::focus::BUTTON_RING_RADIUS;
use crate::focus::FocusOutline;
use crate::ink::cached_ink;
use crate::ink::tone_class;
use crate::ink::with_class;

/// A button drawn by hand: a rough rectangle around its label, filled with
/// the accent when it is the primary action.
///
/// It is a real button on every platform, named by its label, and at least
/// 44 pixels tall so it is easy to hit; larger text makes it taller. Keyboard
/// focus draws a separate hand-drawn ring 4 pixels outside in the theme's full
/// ink at the base pen; a click leaves no ring behind, and the platform draws
/// none of its own.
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
	/// Filled with the accent, or an outline round bare paper.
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
	/// The ink the focus ring draws with. Defaults to the theme's ink.
	#[prop(optional, into)]
	focus: Option<Tone>,
	/// Extra Tailwind classes, such as `w-full`.
	#[prop(optional, into)]
	class: Option<String>,
) -> Element {
	let mut ink = components::button(variant, seed, theme);
	let label_tone = if disabled {
		ink = ink.outlined(theme.disabled_border());
		match variant {
			ButtonVariant::Primary => {
				let accent = theme.accent();
				let fill = Tone {
					light: colorway::mix(accent.light, theme.light.paper, DISABLED_FILL_WEIGHT),
					dark: colorway::mix(accent.dark, theme.dark.paper, DISABLED_FILL_WEIGHT),
				};
				ink = ink.filled(FillStyle::Solid, fill);
				let readable = theme.on(fill);
				Tone {
					light: Rgba {
						alpha: DISABLED_LABEL_ALPHA,
						..readable.light
					},
					dark: Rgba {
						alpha: DISABLED_LABEL_ALPHA,
						..readable.dark
					},
				}
			}
			ButtonVariant::Secondary => {
				// A disabled outlined button gives up its paper.
				ink = ink.filled(FillStyle::None, theme.paper());
				theme.muted_ink()
			}
		}
	} else {
		ink.content_tone()
	};
	let (_, border) = cached_ink(&ink);
	let focus = focus.unwrap_or_else(|| theme.ink());
	let outline = FocusOutline::ring_at_base_pen(
		&ink,
		focus,
		BUTTON_RING_RADIUS,
		theme.stroke_width,
		FocusIndicator::WhileFocusVisible,
		&label,
	);

	let button = Pressable(label.clone())
		.class("self-start items-center justify-center min-h-11 px-5 py-3")
		.class(tone_class("text", label_tone))
		.enabled(!disabled)
		.child(border)
		.child(outline.indicator())
		.child(Text(label).class("text-[17px] font-semibold text-center"))
		.on_press(on_press);
	let button = outline.control(button);
	with_class(button, class)
}

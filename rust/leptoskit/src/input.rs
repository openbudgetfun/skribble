//! The hand-drawn text field.

use leptoskit::native::Element;
use leptoskit::native::FocusIndicator;
use leptoskit::prelude::*;
use skribble_core::Tone;
use skribble_core::components;

use crate::Theme;
use crate::focus::FocusOutline;
use crate::focus::INPUT_RING_RADIUS;
use crate::ink::frame;
use crate::ink::tone_class;
use crate::ink::with_class;

/// A single-line text field inside a hand-drawn box.
///
/// The field is the platform's own, so typing, selection, and keyboards work
/// as users expect; only its frame is drawn. While the field has focus, a
/// hand-drawn ring in the theme's full ink stands round the frame, and the
/// platform draws no focus ring or field chrome of its own. Like every
/// leptoskit control, it shows `value` and proposes changes through
/// `on_change`: keep the text in your state and rebuild with it.
///
/// ```
/// use leptoskit::prelude::*;
/// use leptoskit_skribble::WiredInput;
///
/// let field = WiredInput::builder()
/// 	.label("Name")
/// 	.value("Ada")
/// 	.placeholder("Your name")
/// 	.on_change(|name: &str| println!("{name}"))
/// 	.build();
/// // The frame, its focus ring, and the field.
/// assert_eq!(field.children.len(), 3);
/// ```
#[component]
pub fn WiredInput(
	/// Names the field for assistive technology.
	#[prop(into)]
	label: String,
	/// The text the field shows.
	#[prop(into)]
	value: String,
	/// Receives each proposed new text.
	on_change: impl Fn(&str) + Send + Sync + 'static,
	/// Hint text shown while the field is empty.
	#[prop(optional, into)]
	placeholder: Option<String>,
	/// Masks the text, for passwords.
	#[prop(optional)]
	secret: bool,
	/// Chooses the wobble. The same seed always draws the same frame.
	#[prop(default = 1)]
	seed: i64,
	/// The colours to draw with.
	#[prop(default = Theme::SKRIBBLE)]
	theme: Theme,
	/// The ink the focus ring draws with. Defaults to the theme's ink.
	#[prop(optional, into)]
	focus: Option<Tone>,
	/// Extra Tailwind classes for the frame, such as a width.
	#[prop(optional, into)]
	class: Option<String>,
) -> Element {
	let ink = components::input(seed, theme);
	let focus = focus.unwrap_or_else(|| theme.ink());
	let outline = FocusOutline::frame_at_base_pen(
		&ink,
		focus,
		INPUT_RING_RADIUS,
		theme.stroke_width,
		FocusIndicator::WhileFocused,
		&label,
	);
	let field = if secret { PasswordInput() } else { TextInput() };
	// A transparent background replaces the platform's own frame, so only the
	// drawn one shows. The line is tall enough for the dots of a password,
	// which often come from another font, so every field is the same height.
	let field = field
		.class("w-full border-0 bg-[#00000000] text-base leading-[1.75]")
		.class(tone_class("text", theme.ink()))
		.aria_label(label)
		.value(value)
		.on_change(on_change);
	let field = outline.control(field);
	let field = match placeholder {
		Some(placeholder) => field.placeholder(placeholder),
		None => field,
	};

	let element = View()
		.class("justify-center min-h-11 px-4 py-2")
		.child(frame(&ink))
		.child(outline.indicator())
		.child(field);
	with_class(element, class)
}

//! Hand-drawn containers: boxes, cards, circles, badges, and the page.

use leptoskit::native::Element;
use leptoskit::prelude::*;
use skribble_core::FillStyle;
use skribble_core::Ink;
use skribble_core::components;

use crate::Theme;
use crate::Tone;
use crate::ink::frame;
use crate::ink::hug;
use crate::ink::tone_class;
use crate::ink::with_class;

/// A column with `ink` behind `children`. Text is in the theme's ink, or in
/// whichever of its ink and paper reads on a solid fill.
pub(crate) fn inked(ink: Ink, layout: &str, class: Option<String>, children: Children) -> Element {
	with_class(framed(ink, layout, children), class)
}

fn framed(ink: Ink, layout: &str, children: Children) -> Element {
	View()
		.class(layout)
		.class(tone_class("text", ink.content_tone()))
		.child(frame(&ink))
		.children(children)
}

/// The root of a skribble screen: the theme's paper behind everything, and
/// its ink as the default text colour.
///
/// ```
/// use leptoskit::prelude::*;
/// use leptoskit_skribble::SkribblePage;
///
/// let page = SkribblePage::builder()
/// 	.class("gap-6 p-6")
/// 	.children(Fragment::new().with(Text("Sketchbook").class("text-2xl font-bold")))
/// 	.build();
/// assert_eq!(page.text_content(), "Sketchbook");
/// ```
#[component]
pub fn SkribblePage(
	/// The colours to draw with.
	#[prop(default = Theme::SKRIBBLE)]
	theme: Theme,
	/// Extra Tailwind classes, such as padding and gaps.
	#[prop(optional, into)]
	class: Option<String>,
	/// The screen's content.
	children: Children,
) -> Element {
	let page = View()
		.class("w-full min-h-full")
		.class(tone_class("bg", theme.paper()))
		.class(tone_class("text", theme.ink()))
		.children(children);
	with_class(page, class)
}

/// Wraps content in a hand-drawn rectangle, optionally filled with a
/// sketched pattern.
///
/// The edges stretch with the box and its corners keep their shape, so the box
/// can be any size. Content keeps at least 12 pixels from the ink at the sides
/// and 8 above and below: the padding also covers the few pixels the outline
/// sits inside the box.
///
/// ```
/// use leptoskit::prelude::*;
/// use leptoskit_skribble::FillStyle;
/// use leptoskit_skribble::WiredBox;
///
/// let tier = WiredBox::builder()
/// 	.seed(4)
/// 	.fill_style(FillStyle::Hachure)
/// 	.children(Fragment::new().with(Text("Pro")))
/// 	.build();
/// assert_eq!(tier.text_content(), "Pro");
/// ```
#[component]
pub fn WiredBox(
	/// Chooses the wobble. The same seed always draws the same border; give
	/// neighbouring boxes different seeds.
	#[prop(default = 1)]
	seed: i64,
	/// The pattern drawn inside the border.
	#[prop(optional)]
	fill_style: FillStyle,
	/// The fill colour. Defaults to the theme's marker; pass
	/// `theme.accent_at(i)` to colour-code a run of them.
	#[prop(optional, into)]
	fill: Option<Tone>,
	/// The colours to draw with.
	#[prop(default = Theme::SKRIBBLE)]
	theme: Theme,
	/// Extra Tailwind classes, such as a width or gap.
	#[prop(optional, into)]
	class: Option<String>,
	/// The content drawn over the ink.
	children: Children,
) -> Element {
	let ink = components::boxed(seed, fill_style, fill, theme);
	inked(ink, "px-5 py-3", class, children)
}

/// A hand-drawn card: a roomy box for grouping related content.
///
/// Give it a heading for screen readers; the border itself is decorative.
#[component]
pub fn WiredCard(
	/// Chooses the wobble. The same seed always draws the same border.
	#[prop(default = 1)]
	seed: i64,
	/// The pattern drawn inside the border.
	#[prop(optional)]
	fill_style: FillStyle,
	/// The fill colour. Defaults to the theme's marker; pass
	/// `theme.accent_at(i)` to colour-code a run of them.
	#[prop(optional, into)]
	fill: Option<Tone>,
	/// The colours to draw with.
	#[prop(default = Theme::SKRIBBLE)]
	theme: Theme,
	/// Extra Tailwind classes.
	#[prop(optional, into)]
	class: Option<String>,
	/// The card's content.
	children: Children,
) -> Element {
	let ink = components::card(seed, fill_style, fill, theme);
	inked(ink, "gap-3 px-6 py-5", class, children)
}

/// Wraps content in a hand-drawn ellipse, like a circled note.
///
/// The ellipse stretches with the element, so a square element gets a
/// circle. Use it for stickers and step numbers.
#[component]
pub fn WiredCircle(
	/// Chooses the wobble. The same seed always draws the same ellipse.
	#[prop(default = 1)]
	seed: i64,
	/// The pattern drawn inside the ellipse.
	#[prop(optional)]
	fill_style: FillStyle,
	/// The fill colour. Defaults to the theme's marker; pass
	/// `theme.accent_at(i)` to colour-code a run of them.
	#[prop(optional, into)]
	fill: Option<Tone>,
	/// The colours to draw with.
	#[prop(default = Theme::SKRIBBLE)]
	theme: Theme,
	/// Extra Tailwind classes, such as `size-16`.
	#[prop(optional, into)]
	class: Option<String>,
	/// The content drawn inside the ellipse.
	children: Children,
) -> Element {
	let ink = components::circle(seed, fill_style, fill, theme);
	inked(
		ink,
		"items-center justify-center px-5 py-4",
		class,
		children,
	)
}

/// A small hand-drawn capsule for a status or count, filled like a sticker
/// with the first of the theme's content accents. Its text takes whichever of
/// the ink and paper reads on the fill.
///
/// Screen readers read its text where it appears, so keep it meaningful on its
/// own, such as "3 new" rather than "3".
#[component]
pub fn WiredBadge(
	/// Chooses the wobble. The same seed always draws the same capsule.
	#[prop(default = 1)]
	seed: i64,
	/// The pattern drawn inside the capsule.
	#[prop(default = FillStyle::Solid)]
	fill_style: FillStyle,
	/// The fill colour. Defaults to the first of the theme's content accents.
	#[prop(optional, into)]
	fill: Option<Tone>,
	/// The colours to draw with.
	#[prop(default = Theme::SKRIBBLE)]
	theme: Theme,
	/// Extra Tailwind classes.
	#[prop(optional, into)]
	class: Option<String>,
	/// The badge's text.
	children: Children,
) -> Element {
	let ink = components::badge(seed, fill_style, fill, theme);
	let badge = framed(
		ink,
		"items-center justify-center min-h-7 px-3 py-1 text-xs font-semibold",
		children,
	);
	with_class(hug(badge), class)
}

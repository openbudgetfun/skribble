//! A hand-drawn spring day behind a screen's focal place.

use leptoskit::native::Element;
use leptoskit::prelude::*;
use skribble_core::InkDrawing;
use skribble_core::Meadow;
use skribble_core::components;

use crate::Theme;
use crate::ink::frame;
use crate::ink::layer;
use crate::ink::scene;
use crate::ink::tone_class;
use crate::ink::with_class;

/// How tall the hills are on each width of screen. A meadow's words stop above
/// its tallest blossom tree, with a little more sky on a phone, where they fill
/// its whole width.
const HILLS: &str = "h-24 md:h-32 lg:h-40";
const ABOVE_HILLS: &str = "pb-36 lg:pb-48";

/// Where the clouds drift: one low on a phone, clear of the words, and two at
/// the top right of anything wider.
const CLOUDS: [(usize, &str); 3] = [
	(0, "left-[5%] bottom-[100px] w-[52px] h-[29px] md:hidden"),
	(
		0,
		"right-[5%] top-[14%] w-[72px] h-[40px] lg:w-[90px] lg:h-[50px] hidden md:flex",
	),
	(
		1,
		"right-[27%] top-[26%] w-[52px] h-[29px] lg:w-[65px] lg:h-[36px] hidden md:flex",
	),
];

/// Where the stars stand by night. A phone has room for two.
const STARS: [&str; 5] = [
	"right-[20%] top-[12%] size-[18px] hidden md:flex",
	"right-[11%] bottom-[118px] md:bottom-auto md:top-[34%] size-[13px]",
	"right-[32%] top-[9%] size-[13px] hidden md:flex",
	"right-[30%] top-[47%] size-3 hidden md:flex",
	"right-[3%] top-[20%] size-3.5",
];

/// `drawing` at the place in the sky that `class` gives it.
fn aloft(drawing: &InkDrawing, class: &str) -> Element {
	View().class("absolute").class(class).child(layer(drawing))
}

/// A hand-drawn spring day behind a screen's focal place: rolling hills with
/// flowers, clouds, a sun, and a butterfly. On night paper the same hills have
/// a moon, stars, and fireflies.
///
/// Use it for a header, an empty state, or a celebration, and keep it to one
/// or two on a screen. The hills keep to the foot of the panel, and `children`
/// always stand clear of them in the sky. The scene is decorative, so
/// assistive technology hears the children alone.
///
/// The same seed grows the meadow `skribble_jaspr`'s `WiredMeadow` grows, and
/// the colours are the theme's own washes, so another
/// [`Colorway`](crate::Colorway) paints another meadow.
///
/// ```
/// use leptoskit::prelude::*;
/// use leptoskit_skribble::WiredMeadow;
///
/// let welcome = WiredMeadow::builder()
/// 	.seed(6)
/// 	.rabbit(true)
/// 	.children(Fragment::new().with(Heading(1, "Good morning")))
/// 	.build();
/// assert_eq!(welcome.text_content(), "Good morning");
/// ```
#[component]
pub fn WiredMeadow(
	/// Which meadow grows here. The same seed always grows the same flowers.
	#[prop(default = 1)]
	seed: i64,
	/// Whether the sun comes up behind the hills, or the moon by night.
	#[prop(default = true)]
	sun: bool,
	/// Whether a rabbit sits among the flowers.
	#[prop(optional)]
	rabbit: bool,
	/// Whether a rainbow stands behind the hills by day.
	#[prop(optional)]
	rainbow: bool,
	/// How many blossom trees grow on the middle hill, up to three. A narrow
	/// meadow shows its middle, so they stand outside it.
	#[prop(optional)]
	trees: u8,
	/// Where no flowers grow, from and to as fractions of the width, for
	/// something of your own to stand there.
	#[prop(optional, into)]
	clearing: Option<(f64, f64)>,
	/// The colours to draw with.
	#[prop(default = Theme::SKRIBBLE)]
	theme: Theme,
	/// Extra Tailwind classes, such as a gap.
	#[prop(optional, into)]
	class: Option<String>,
	/// What stands in the sky.
	children: Children,
) -> Element {
	let meadow = Meadow {
		seed,
		sun,
		rabbit,
		rainbow,
		trees,
		clearing,
		theme,
	};
	let air = meadow.air();
	// Inside the drawn frame, whose line covers this edge.
	let sky = View()
		.class("absolute top-[3px] right-[3px] bottom-[3px] left-[3px]")
		.class("overflow-hidden rounded-[13px]")
		.class(tone_class("bg", meadow.sky()))
		.aria_hidden(true)
		.children(CLOUDS.map(|(cloud, class)| aloft(&air.clouds[cloud], class)))
		.child(
			View()
				.class("absolute top-0 left-0 w-full h-full hidden dark:flex")
				.children(
					air.stars
						.iter()
						.zip(STARS)
						.map(|(star, class)| aloft(star, class)),
				),
		)
		.child(
			View()
				.class("absolute left-0 right-0 bottom-0")
				.class(HILLS)
				.child(scene(&meadow.hills())),
		);

	let panel = View()
		.class("px-7 pt-7")
		.class(ABOVE_HILLS)
		.class(tone_class("text", theme.ink()))
		.child(sky)
		.child(frame(&components::meadow_frame(&meadow)))
		.children(children);
	with_class(panel, class)
}

/// The hills of a [`WiredMeadow`](fn@WiredMeadow) alone, without a sky or a
/// frame, for the foot of a page or the edge of a section of your own.
///
/// They are as wide as their parent and decorative, so assistive technology
/// passes over them.
///
/// ```
/// use leptoskit::prelude::*;
/// use leptoskit_skribble::WiredHills;
///
/// let page = View()
/// 	.class("flex-1 justify-between")
/// 	.child(Text("That's all for today."))
/// 	.child(WiredHills::builder().seed(498).rainbow(true).build().into_view());
/// assert_eq!(page.text_content(), "That's all for today.");
/// ```
#[component]
pub fn WiredHills(
	/// Which meadow grows here. The same seed always grows the same flowers.
	#[prop(default = 1)]
	seed: i64,
	/// Whether the sun comes up behind the hills, or the moon by night.
	#[prop(optional)]
	sun: bool,
	/// Whether a rabbit sits among the flowers.
	#[prop(optional)]
	rabbit: bool,
	/// Whether a rainbow stands behind the hills by day.
	#[prop(optional)]
	rainbow: bool,
	/// How many blossom trees grow on the middle hill, up to three. A narrow
	/// screen shows the middle of the hills, so they stand outside it.
	#[prop(optional)]
	trees: u8,
	/// Where no flowers grow, from and to as fractions of the width, for
	/// something of your own to stand there.
	#[prop(optional, into)]
	clearing: Option<(f64, f64)>,
	/// The colours to draw with.
	#[prop(default = Theme::SKRIBBLE)]
	theme: Theme,
	/// Extra Tailwind classes, such as a taller height.
	#[prop(optional, into)]
	class: Option<String>,
) -> Element {
	let meadow = Meadow {
		seed,
		sun,
		rabbit,
		rainbow,
		trees,
		clearing,
		theme,
	};
	let hills = View()
		.class("w-full")
		.class(HILLS)
		.aria_hidden(true)
		.child(scene(&meadow.hills()));
	with_class(hills, class)
}

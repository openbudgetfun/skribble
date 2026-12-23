//! Hand-drawn glass for bars, sidebars, and floating controls.

use leptoskit::native::Backdrop;
use leptoskit::native::Element;
use leptoskit::prelude::*;
use skribble_core::Canvas;
use skribble_core::FillStyle;
use skribble_core::Ink;
use skribble_core::InkShape;
use skribble_core::Point;
use skribble_core::RoughPen;
use skribble_core::Scribble;
use skribble_core::Shape;
use skribble_core::colorway::Rgba;
use skribble_core::colorway::mix;

use crate::Theme;
use crate::Tone;
use crate::ink::color;
use crate::ink::ink_layer;
use crate::ink::tone_class;
use crate::ink::vectors;
use crate::ink::with_class;

/// Which kind of glass a [`WiredGlass`](fn@WiredGlass) pane is.
///
/// They follow Apple's Liquid Glass variants: `Regular` is
/// `Glass.regular`, `Clear` is `.clear`, `Tinted` is `.tint(_:)`, and
/// `Prominent` is `.glassProminent`.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, Default)]
pub enum GlassVariant {
	/// Frosted paper over whatever is behind: toolbars, sidebars, tab bars.
	#[default]
	Regular,
	/// Barely frosted, for panes over photos and other rich content.
	Clear,
	/// Frost washed evenly with a colour, for a pane that belongs to one
	/// colour-coded section.
	Tinted,
	/// Filled with a strong colour: the one loud action floating on glass.
	Prominent,
}

/// How opaque each kind of frost is, as an alpha channel.
const REGULAR_FROST_LIGHT: u8 = 0x42; // 26 %
const REGULAR_FROST_DARK: u8 = 0x8c; // 55 %
const CLEAR_FROST: u8 = 0x0a; // 4 %
const PROMINENT_FILL: u8 = 0xe6; // 90 %
/// How much moonlight, the page's ink, lifts the frost off night paper. Frost in
/// the paper's own colour would look like clear glass over a dark sky.
const MOONLIGHT: f64 = 0.24;
/// The rim sits at Flutter's `WiredGlassStyle.rimStrength`.
const RIM_ALPHA: u8 = 0x9e; // 62 %
/// The glints are paper, nearly opaque.
const GLINT: u8 = 0xeb; // 92 %

/// Flutter's light and dark frost fractions for regular and tinted glass.
const FROST_LIGHT: f64 = 0.26;
const FROST_DARK: f64 = 0.55;
/// A tinted pane never lets the wash drop below this alpha.
const TINTED_MIN_WASH_ALPHA: f64 = 0.45;

const fn with_alpha(rgba: Rgba, alpha: u8) -> Rgba {
	Rgba { alpha, ..rgba }
}

const fn tone_alpha(tone: Tone, light: u8, dark: u8) -> Tone {
	Tone {
		light: with_alpha(tone.light, light),
		dark: with_alpha(tone.dark, dark),
	}
}

/// `WiredGlass`'s tinted surface: half paper frosted at `frost` and half the
/// wash at `max(frost, 0.45)`, interpolated in straight sRGB channels like
/// Flutter's `Color.lerp`.
fn tinted_surface(wash: Tone, theme: Theme) -> Tone {
	fn lerp(paper: Rgba, wash: Rgba, frost: f64) -> Rgba {
		let wash_alpha = frost.max(TINTED_MIN_WASH_ALPHA);
		let channel = |from: u8, to: u8| {
			(f64::from(from) + (f64::from(to) - f64::from(from)) * 0.5).round() as u8
		};
		Rgba::new(
			channel(paper.red, wash.red),
			channel(paper.green, wash.green),
			channel(paper.blue, wash.blue),
			((frost + wash_alpha) * 0.5 * 255.0).round() as u8,
		)
	}

	Tone {
		light: lerp(theme.light.paper, wash.light, FROST_LIGHT),
		dark: lerp(theme.dark.paper, wash.dark, FROST_DARK),
	}
}

/// Two brush strokes where the light catches the pane: one along the top
/// edge turning down the left, and a short one along the bottom turning up
/// the right. Each is drawn at a fixed size in its own corner, so it keeps
/// its shape on a pane of any size.
fn glints(seed: i64, theme: Theme) -> [Element; 2] {
	// Light catches glass the same way on night paper, so the glints are
	// the light paper in both appearances.
	let paper = tone_alpha(Tone::fixed(theme.paper().light), GLINT, GLINT);
	// A thicker, calmer stroke than the rim: light, not ink.
	let pen = Theme {
		stroke_width: theme.stroke_width * 1.4,
		roughness: theme.roughness * 0.6,
		..theme
	};
	let stroke = |width: f32, height: f32, points: [(f64, f64); 4], seed: i64, class: &str| {
		let scribble = Scribble {
			width,
			height,
			shapes: vec![Shape::Curve {
				points: points.iter().map(|&(x, y)| Point::new(x, y)).collect(),
				arrowhead: false,
			}],
			seed,
			pen: RoughPen::BRUSH,
			fill_style: FillStyle::None,
			fill: paper,
			stroke: paper,
			theme: pen,
		};
		let drawing = scribble
			.drawing()
			.expect("the glint curves are fixed and valid");
		View()
			.class(class)
			.aria_hidden(true)
			.with_style(|style| {
				style.width = Dimension::Points(width);
				style.height = Dimension::Points(height);
			})
			.children(vectors(&drawing))
	};
	[
		stroke(
			72.0,
			26.0,
			[(4.0, 22.0), (5.5, 12.0), (12.0, 5.0), (68.0, 3.5)],
			seed + 23,
			"absolute top-0 left-0",
		),
		stroke(
			46.0,
			24.0,
			[(4.0, 20.5), (30.0, 20.0), (39.0, 17.0), (42.0, 9.0)],
			seed + 29,
			"absolute bottom-0 right-0",
		),
	]
}

/// A hand-drawn pane of glass for bars, sidebars, and floating controls,
/// in the spirit of Apple's Liquid Glass.
///
/// What is behind the pane shows through it, blurred and brightened; a
/// rough ink rim at 62% alpha edges it (full ink round a prominent pane, as
/// round any primary action), and two brush strokes catch the light. Dark
/// frost is 55% and moonlit, a little lighter than the paper, and tinted glass
/// washes its frost evenly with no hachure strokes. Use it on the
/// navigation layer only, over colourful content that scrolls beneath, and
/// never put glass on glass: mark a selected row inside a glass sidebar with a
/// marker wash instead.
///
/// | Platform | Behind the ink |
/// | -------- | -------------- |
/// | Web | A CSS `backdrop-filter` blur and saturation |
/// | macOS 26, iOS 26 and later | The system's Liquid Glass |
/// | Earlier macOS and iOS | The system's blur material |
/// | Android, Linux, Windows, terminal | The frost alone |
///
/// ```
/// use leptoskit::prelude::*;
/// use leptoskit_skribble::GlassVariant;
/// use leptoskit_skribble::WiredGlass;
///
/// let toolbar = View()
/// 	.class("flex-row gap-3")
/// 	.child(
/// 		WiredGlass::builder()
/// 			.children(Fragment::new().with(Text("Weekend")))
/// 			.build(),
/// 	)
/// 	.child(
/// 		WiredGlass::builder()
/// 			.variant(GlassVariant::Prominent)
/// 			.seed(4)
/// 			.children(Fragment::new().with(Text("New plan")))
/// 			.build(),
/// 	);
/// assert_eq!(toolbar.text_content(), "Weekend New plan");
/// ```
#[component]
pub fn WiredGlass(
	/// Which kind of glass.
	#[prop(optional)]
	variant: GlassVariant,
	/// The colour of a `Tinted` or `Prominent` pane. Defaults to the
	/// theme's marker for `Tinted` and its accent for `Prominent`.
	#[prop(optional, into)]
	tint: Option<Tone>,
	/// The corner radius, in layout units. Leave it unset for a capsule
	/// that lays its content out in a row, which suits bars and buttons;
	/// give a panel such as a sidebar about 24, and it lays its content out
	/// in a column.
	#[prop(optional)]
	corner_radius: Option<f32>,
	/// Chooses the wobble of the rim and the glints.
	#[prop(default = 3)]
	seed: i64,
	/// Whether to draw the glints.
	#[prop(default = true)]
	glint: bool,
	/// The colours to draw with.
	#[prop(default = Theme::SKRIBBLE)]
	theme: Theme,
	/// Extra Tailwind classes, such as padding or a width.
	#[prop(optional, into)]
	class: Option<String>,
	/// What floats on the glass.
	children: Children,
) -> Element {
	let (surface, wash) = match variant {
		GlassVariant::Regular => {
			let paper = theme.paper();
			let frost = Tone {
				light: paper.light,
				dark: mix(theme.ink().dark, paper.dark, MOONLIGHT),
			};
			(
				tone_alpha(frost, REGULAR_FROST_LIGHT, REGULAR_FROST_DARK),
				None,
			)
		}
		GlassVariant::Clear => (tone_alpha(theme.paper(), CLEAR_FROST, CLEAR_FROST), None),
		GlassVariant::Tinted => {
			let wash = tint.unwrap_or(theme.marker());
			(tinted_surface(wash, theme), Some(wash))
		}
		GlassVariant::Prominent => {
			let fill = tint.unwrap_or(theme.accent());
			(tone_alpha(fill, PROMINENT_FILL, PROMINENT_FILL), Some(fill))
		}
	};
	let content = match variant {
		GlassVariant::Prominent => theme.on(wash.unwrap_or(theme.accent())),
		_ => theme.ink(),
	};

	let backdrop = match variant {
		GlassVariant::Clear => Backdrop::clear(),
		_ => Backdrop::glass(),
	};
	let backdrop = match wash {
		Some(wash) => backdrop.tint(color(wash.light)),
		None => backdrop,
	};

	// The rim stretches with the pane, so it is drawn on a canvas near the
	// pane's usual proportions: a bar for a capsule, a sidebar for a panel.
	// A panel's rim is a rectangle that the rounded corners trim, which
	// leaves the corners open like a quick sketch.
	let (shape, canvas) = if corner_radius.is_some() {
		(InkShape::Rectangle, Canvas::new(240.0, 480.0))
	} else {
		(InkShape::Capsule, Canvas::new(160.0, 44.0))
	};
	let rim_tone = match variant {
		GlassVariant::Prominent => theme.ink(),
		_ => tone_alpha(theme.ink(), RIM_ALPHA, RIM_ALPHA),
	};
	let rim = Ink::outline(shape, canvas.gap(6.0), seed, theme).outlined(rim_tone);

	// A capsule lays its content out in a row, like a bar or a button; a
	// panel in a column, like a sidebar. Both keep the ink padding.
	let layout = corner_radius.map_or_else(
		|| "flex-row items-center gap-2 px-3 py-2 rounded-full".to_owned(),
		|radius| format!("flex-col gap-1 px-3 py-2 rounded-[{}px]", radius.max(0.0)),
	);
	let mut pane = View()
		.class(layout)
		.class(tone_class("bg", surface))
		.class(tone_class("text", content))
		.backdrop(backdrop)
		.child(ink_layer(&rim));
	if glint {
		pane = pane.children(glints(seed, theme));
	}
	with_class(pane.children(children), class)
}

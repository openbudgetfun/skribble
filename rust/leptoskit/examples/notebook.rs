//! A notebook page of every skribble component, server-rendered to a static
//! HTML file.
//!
//! ```sh
//! cargo run -p leptoskit_skribble --example notebook -- notebook.html
//! ```
//!
//! Open the file in a browser. It is the same `Element` tree a native app
//! commits, rendered by leptoskit's web renderer, so it doubles as a visual
//! check of the ink in light and dark mode.

use std::f64::consts::TAU;
use std::path::PathBuf;

use leptoskit::native::Role;
use leptoskit::prelude::*;
use leptoskit_skribble::Theme;
use leptoskit_skribble::*;
use leptoskit_web::render_element_to_string;

/// The page's colours, from skribble's sunny colourway.
const THEME: Theme = Theme::SKRIBBLE;

/// The washes of the colourway, in the order `Theme::accent_at` takes them.
const PINK: usize = 0;
const SUNSHINE: usize = 2;
const MINT: usize = 3;
const GRAPE: usize = 4;
const TANGERINE: usize = 5;

/// `elements` as a component's children.
fn of(elements: impl IntoIterator<Item = Element>) -> Fragment {
	elements.into_iter().collect()
}

/// A card tinted with one wash, under a heading whose number is circled in the
/// same wash at full strength.
fn section(
	number: &'static str,
	title: &'static str,
	wash: usize,
	seed: i64,
	content: impl IntoIterator<Item = Element>,
) -> Element {
	let circle = WiredCircle::builder()
		.seed(seed + 1)
		.fill_style(FillStyle::Solid)
		.fill(THEME.accent_at(wash))
		.class("size-11 px-0 py-0")
		.children(of([Text(number).class("text-base font-bold")]))
		.build();
	let heading = View()
		.class("flex-row items-center gap-3")
		.child(circle)
		.child(Heading(2, title).class("flex-1 text-2xl font-bold"));

	WiredCard::builder()
		.seed(seed)
		.fill_style(FillStyle::Solid)
		.fill(THEME.tint_at(wash))
		.class("gap-5")
		.children(of(std::iter::once(heading).chain(content)))
		.build()
}

fn marked(kind: HighlightKind, seed: i64, words: Element) -> Element {
	WiredHighlight::builder()
		.kind(kind)
		.seed(seed)
		.children(of([words]))
		.build()
}

fn header() -> Element {
	let title = View()
		.class("flex-row flex-wrap items-center gap-x-2 gap-y-1")
		.child(Heading(1, "skribble").class("text-4xl font-bold"))
		.child(marked(
			HighlightKind::Marker,
			2,
			Text("for leptoskit").class("text-4xl font-bold"),
		));
	let words =
		"One interface, written once and drawn by hand on the web and every native platform.";

	WiredMeadow::builder()
		.seed(6)
		.rabbit(true)
		.class("gap-3")
		.children(of([title, Text(words).class("text-lg max-w-[420px]")]))
		.build()
}

fn controls() -> Element {
	let name = WiredInput::builder()
		.label("Name")
		.value("Ada Lovelace")
		.on_change(|_: &str| {})
		.seed(13)
		.build();
	let password = WiredInput::builder()
		.label("Password")
		.value("analytical")
		.secret(true)
		.on_change(|_: &str| {})
		.seed(14)
		.build();
	let email = WiredCheckbox::builder()
		.label("Email me new sketches")
		.checked(true)
		.on_toggle(|_: bool| {})
		.seed(15)
		.build();
	let paper = WiredSwitch::builder()
		.label("Dark paper")
		.on(true)
		.on_toggle(|_: bool| {})
		.seed(16)
		.build();
	let tool = |label: &'static str, selected: bool, seed: i64| {
		WiredRadio::builder()
			.label(label)
			.selected(selected)
			.on_select(|| {})
			.seed(seed)
			.build()
	};
	let tools = View()
		.role(Role::RadioGroup)
		.aria_label("Tool")
		.class("flex-row flex-wrap gap-x-6")
		.child(tool("Pencil", true, 17))
		.child(tool("Brush", false, 18));
	let button = |label: &'static str, variant: ButtonVariant, seed: i64| {
		WiredButton::builder()
			.label(label)
			.variant(variant)
			.on_press(|| {})
			.seed(seed)
			.build()
	};
	let actions = View()
		.class("flex-row flex-wrap gap-3")
		.child(button("Start sketching", ButtonVariant::Primary, 19))
		.child(button("Later", ButtonVariant::Secondary, 20));

	section(
		"1",
		"Controls",
		GRAPE,
		11,
		[
			name,
			password,
			View().class("gap-1").children([email, paper, tools]),
			actions,
		],
	)
}

/// Six boxes in six patterns and six washes, and the marks a pen makes.
fn fills() -> Element {
	let swatches = [
		(FillStyle::Hachure, "hachure"),
		(FillStyle::CrossHatch, "cross-hatch"),
		(FillStyle::ZigZag, "zigzag"),
		(FillStyle::Dashed, "dashed"),
		(FillStyle::Dots, "dots"),
		(FillStyle::Solid, "solid"),
	]
	.into_iter()
	.zip(30..)
	.enumerate()
	.map(|(index, ((style, name), seed))| {
		let swatch = WiredBox::builder()
			.seed(seed)
			.fill_style(style)
			.fill(THEME.accent_at(index + 1))
			.class("w-full h-[76px]")
			.children(Fragment::new())
			.build();
		View()
			.class("items-center gap-1")
			.child(swatch)
			.child(Text(name).class("text-sm"))
	});
	let badges = ["New", "Beta", "Popular", "In stock", "Draft", "Hot"]
		.into_iter()
		.zip(50..)
		.enumerate()
		.map(|(index, (name, seed))| {
			WiredBadge::builder()
				.seed(seed)
				.fill(THEME.accent_at(index))
				.children(of([Text(name)]))
				.build()
		});
	let marks = View()
		.class("flex-row flex-wrap items-center gap-x-1.5 gap-y-2")
		.children([
			marked(HighlightKind::Circle, 40, Text("Circle")),
			Text("it,"),
			marked(HighlightKind::Box, 41, Text("box")),
			Text("it,"),
			marked(HighlightKind::Strikethrough, 42, Text("cross")),
			Text("it out, or"),
			marked(HighlightKind::Underline, 43, Text("underline")),
			Text("it."),
		]);

	section(
		"2",
		"Fills and marks",
		PINK,
		21,
		[
			View()
				.class("grid grid-cols-2 sm:grid-cols-3 gap-3")
				.children(swatches),
			marks,
			View().class("flex-row flex-wrap gap-2").children(badges),
		],
	)
}

/// The corners of a doodle 80 pixels square, `count` steps round it.
fn around(count: u32, place: impl Fn(u32, f64) -> (f64, f64)) -> Shape {
	Shape::Polygon {
		points: (0..count)
			.map(|step| Point::from(place(step, f64::from(step) / f64::from(count) * TAU)))
			.collect(),
	}
}

fn star() -> Vec<Shape> {
	vec![around(10, |step, angle| {
		let reach = if step % 2 == 0 { 38.0 } else { 17.0 };
		(40.0 + reach * angle.sin(), 42.0 - reach * angle.cos())
	})]
}

fn heart() -> Vec<Shape> {
	vec![around(36, |_, angle| {
		let across = 16.0 * angle.sin().powi(3);
		let up = 13.0 * angle.cos()
			- 5.0 * (angle * 2.0).cos()
			- 2.0 * (angle * 3.0).cos()
			- (angle * 4.0).cos();
		(40.0 + across * 2.2, 39.0 - up * 2.2)
	})]
}

fn sun() -> Vec<Shape> {
	let rays = (0..8).map(|ray| {
		let angle = f64::from(ray) / 8.0 * TAU;
		let at = |reach: f64| Point::from((40.0 + reach * angle.cos(), 40.0 + reach * angle.sin()));
		Shape::Line {
			from: at(26.0),
			to: at(37.0),
			arrowhead: false,
		}
	});
	let disc = Shape::Circle {
		x: 40.0,
		y: 40.0,
		diameter: 38.0,
	};
	std::iter::once(disc).chain(rays).collect()
}

fn doodles() -> Element {
	let progress = View()
		.class("gap-2")
		.child(
			View()
				.class("flex-row justify-between")
				.child(Text("Inking the sketchbook"))
				.child(Text("64%").class("font-semibold")),
		)
		.child(
			WiredProgress::builder()
				.label("Inking the sketchbook")
				.value(0.64)
				.seed(53)
				.build(),
		);
	let doodle = |label: &'static str, shapes: Vec<Shape>, wash: usize, seed: i64| {
		Sketch::builder()
			.width(80.0)
			.height(80.0)
			.shapes(shapes)
			.seed(seed)
			.pen(RoughPen::UNIFORM)
			.fill_style(FillStyle::Solid)
			.fill(THEME.accent_at(wash))
			.label(label)
			.build()
	};
	let ellipse = Sketch::builder()
		.width(80.0)
		.height(80.0)
		.shapes(vec![Shape::ellipse(40.0, 40.0, 74.0, 54.0)])
		.seed(58)
		.pen(RoughPen::BRUSH)
		.fill_style(FillStyle::CrossHatch)
		.fill(THEME.accent_at(TANGERINE))
		.label("An ellipse drawn with a brush")
		.build();
	let arrow = Sketch::builder()
		.width(152.0)
		.height(80.0)
		.shapes(vec![
			Shape::curve([(6.0, 62.0), (48.0, 16.0), (92.0, 54.0), (142.0, 14.0)]).with_arrowhead(),
		])
		.seed(59)
		.pen(RoughPen::BRUSH)
		.label("An arrow pointing right")
		.build();
	let row = View()
		.class("flex-row flex-wrap items-center justify-between gap-4")
		.children([
			doodle("A sun", sun(), SUNSHINE, 55),
			doodle("A heart", heart(), PINK, 56),
			doodle("A star", star(), GRAPE, 57),
			ellipse,
			arrow,
		]);

	section(
		"3",
		"Progress and doodles",
		MINT,
		51,
		[progress, WiredDivider::builder().seed(54).build(), row],
	)
}

fn notebook() -> Element {
	let page = View()
		.class("w-full max-w-[992px] px-4 gap-6")
		.child(header())
		.child(
			View()
				.class("grid grid-cols-1 md:grid-cols-2 gap-6")
				.child(controls())
				.child(fills()),
		)
		.child(doodles());

	SkribblePage::builder()
		.class("items-center justify-between gap-10 pt-6 md:pt-10")
		.children(of([
			page,
			WiredHills::builder().seed(498).rainbow(true).build(),
		]))
		.build()
}

/// skribble's lettering, Skribble Noto, from this repository.
const FONT_DIR: &str = concat!(
	env!("CARGO_MANIFEST_DIR"),
	"/../../packages/skribble_font_noto/assets/fonts"
);
const FONT_FILE: &str = "SkribbleNoto-Regular.ttf";

/// The page fills the window. leptoskit has no font-family utility yet, so
/// `main` letters every element with `web_font::FONT_STACK` itself, which
/// reaches the root view's own system-font declaration.
const PAGE_CSS: &str = "html,body{margin:0;height:100%}";

fn main() -> std::io::Result<()> {
	let path = std::env::args_os()
		.nth(1)
		.map_or_else(|| PathBuf::from("notebook.html"), PathBuf::from);
	let body = render_element_to_string(notebook());
	// The first frame is lettered by hand: the Latin core of skribble Noto is
	// inlined, and the full font only loads for other characters.
	let fonts = web_font::head_html(Some(FONT_FILE), None);
	let stack = web_font::FONT_STACK;
	let page = format!(
		"<!doctype html><html lang=\"en\"><head><meta charset=\"utf-8\"><meta name=\"viewport\" \
		 content=\"width=device-width, initial-scale=1\"><title>skribble for \
		 leptoskit</title>{fonts}<style>{PAGE_CSS}body \
		 *{{font-family:{stack}}}</style></head><body>{body}</body></html>"
	);
	std::fs::write(&path, page)?;
	std::fs::copy(
		PathBuf::from(FONT_DIR).join(FONT_FILE),
		path.with_file_name(FONT_FILE),
	)?;
	println!("wrote {}", path.display());
	Ok(())
}

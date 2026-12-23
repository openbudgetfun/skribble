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

use std::path::PathBuf;

use leptoskit::native::Role;
use leptoskit::prelude::*;
use leptoskit_skribble::Theme;
use leptoskit_skribble::*;
use leptoskit_web::render_element_to_string;

/// A numbered section heading, with the number circled by hand.
#[component]
fn Section(
	number: &'static str,
	#[prop(into)] title: String,
	#[prop(default = 1)] seed: i64,
) -> Element {
	View()
		.class("flex-row items-center gap-3")
		.child(
			WiredCircle::builder()
				.seed(seed)
				.class("size-11 px-0 py-0")
				.children(Fragment::new().with(Text(number).class("text-base font-bold")))
				.build()
				.into_view(),
		)
		.child(Heading(2, title).class("text-xl font-bold"))
}

fn header() -> Element {
	View()
		.class("gap-3")
		.child(
			View()
				.class("flex-row flex-wrap items-center gap-2")
				.child(Heading(1, "skribble").class("text-4xl font-bold"))
				.child(
					WiredHighlight::builder()
						.kind(HighlightKind::Marker)
						.seed(2)
						.children(
							Fragment::new().with(Text("for leptoskit").class("text-4xl font-bold")),
						)
						.build()
						.into_view(),
				),
		)
		.child(
			View()
				.class("flex-row flex-wrap items-center gap-1")
				.child(Text("One interface, written once, drawn by").class("text-lg"))
				.child(
					WiredHighlight::builder()
						.kind(HighlightKind::Underline)
						.seed(7)
						.children(Fragment::new().with(Text("hand").class("text-lg")))
						.build()
						.into_view(),
				)
				.child(Text("on the web and every native platform.").class("text-lg")),
		)
}

fn sign_up() -> Element {
	WiredCard::builder()
		.seed(11)
		.class("flex-1 min-w-[300px]")
		.children(
			Fragment::new()
				.with(Section("1", "Controls".into(), 12))
				.with(
					WiredInput::builder()
						.label("Name")
						.value("Ada Lovelace")
						.on_change(|_: &str| {})
						.seed(13)
						.build(),
				)
				.with(
					WiredInput::builder()
						.label("Password")
						.value("analytical")
						.secret(true)
						.on_change(|_: &str| {})
						.seed(14)
						.build(),
				)
				.with(
					WiredCheckbox::builder()
						.label("Email me new sketches")
						.checked(true)
						.on_toggle(|_: bool| {})
						.seed(15)
						.build(),
				)
				.with(
					WiredSwitch::builder()
						.label("Dark paper")
						.on(true)
						.on_toggle(|_: bool| {})
						.seed(16)
						.build(),
				)
				.with(
					View()
						.role(Role::RadioGroup)
						.aria_label("Tool")
						.class("flex-row flex-wrap gap-4")
						.child(
							WiredRadio::builder()
								.label("Pencil")
								.selected(true)
								.on_select(|| {})
								.seed(17)
								.build()
								.into_view(),
						)
						.child(
							WiredRadio::builder()
								.label("Brush")
								.selected(false)
								.on_select(|| {})
								.seed(18)
								.build()
								.into_view(),
						),
				)
				.with(
					View()
						.class("flex-row flex-wrap gap-3 pt-2")
						.child(
							WiredButton::builder()
								.label("Start sketching")
								.on_press(|| {})
								.seed(19)
								.build()
								.into_view(),
						)
						.child(
							WiredButton::builder()
								.label("Later")
								.variant(ButtonVariant::Secondary)
								.on_press(|| {})
								.seed(20)
								.build()
								.into_view(),
						),
				),
		)
		.build()
}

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
		// Colour-code the swatches: six boxes, six washes.
		let wash = Theme::SKRIBBLE.accent_at(index);
		View()
			.class("items-center gap-1")
			.child(
				WiredBox::builder()
					.seed(seed)
					.fill_style(style)
					.fill(wash)
					.class("w-[104px] h-[64px]")
					.children(Fragment::new())
					.build()
					.into_view(),
			)
			.child(Text(name).class("text-sm"))
	});

	WiredCard::builder()
		.seed(21)
		.class("flex-1 min-w-[300px]")
		.children(
			Fragment::new()
				.with(Section("2", "Fills and marks".into(), 22))
				.with(
					View()
						.class("flex-row flex-wrap gap-3")
						.children(swatches.collect::<Fragment>()),
				)
				.with(
					View()
						.class("flex-row flex-wrap items-center gap-3 pt-2")
						.child(
							WiredHighlight::builder()
								.kind(HighlightKind::Circle)
								.seed(40)
								.children(Fragment::new().with(Text("circled")))
								.build()
								.into_view(),
						)
						.child(
							WiredHighlight::builder()
								.kind(HighlightKind::Box)
								.seed(41)
								.children(Fragment::new().with(Text("boxed")))
								.build()
								.into_view(),
						)
						.child(
							WiredHighlight::builder()
								.kind(HighlightKind::Strikethrough)
								.seed(42)
								.children(Fragment::new().with(Text("struck")))
								.build()
								.into_view(),
						)
						.child(
							WiredBadge::builder()
								.seed(43)
								.children(Fragment::new().with(Text("New")))
								.build()
								.into_view(),
						)
						.child(
							WiredBadge::builder()
								.seed(44)
								.fill_style(FillStyle::None)
								.children(Fragment::new().with(Text("Beta")))
								.build()
								.into_view(),
						),
				),
		)
		.build()
}

fn progress_and_doodles() -> Element {
	let arrow =
		Shape::curve([(6.0, 70.0), (60.0, 18.0), (120.0, 58.0), (184.0, 14.0)]).with_arrowhead();
	let star = Shape::Polygon {
		points: [
			(40.0, 4.0),
			(50.0, 30.0),
			(78.0, 30.0),
			(55.0, 47.0),
			(64.0, 74.0),
			(40.0, 57.0),
			(16.0, 74.0),
			(25.0, 47.0),
			(2.0, 30.0),
			(30.0, 30.0),
		]
		.map(Point::from)
		.to_vec(),
	};

	WiredCard::builder()
		.seed(51)
		.class("w-full")
		.children(
			Fragment::new()
				.with(Section("3", "Progress and doodles".into(), 52))
				.with(
					View()
						.class("gap-3")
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
								.build()
								.into_view(),
						),
				)
				.with(WiredDivider::builder().seed(54).class("my-2").build())
				.with(
					View()
						.class("flex-row flex-wrap items-center gap-6")
						.child(
							Sketch::builder()
								.width(190.0)
								.height(80.0)
								.shapes(vec![arrow])
								.seed(55)
								.label("An arrow pointing right")
								.build()
								.into_view(),
						)
						.child(
							Sketch::builder()
								.width(80.0)
								.height(80.0)
								.shapes(vec![star])
								.seed(56)
								.fill_style(FillStyle::Hachure)
								.label("A star")
								.build()
								.into_view(),
						)
						.child(
							Sketch::builder()
								.width(120.0)
								.height(80.0)
								.shapes(vec![Shape::ellipse(60.0, 40.0, 110.0, 64.0)])
								.seed(57)
								.pen(RoughPen::BRUSH)
								.fill_style(FillStyle::CrossHatch)
								.label("A brush-drawn ellipse")
								.build()
								.into_view(),
						),
				),
		)
		.build()
}

fn notebook() -> Element {
	SkribblePage::builder()
		.class("items-center px-4 py-10")
		.children(
			Fragment::new().with(
				View()
					.class("w-full max-w-[960px] gap-8")
					.child(header())
					.child(
						View()
							.class("flex-row flex-wrap gap-6")
							.child(sign_up())
							.child(fills()),
					)
					.child(progress_and_doodles()),
			),
		)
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

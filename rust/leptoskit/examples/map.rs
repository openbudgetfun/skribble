//! A hand-drawn atlas page, server-rendered to a static HTML file.
//!
//! ```sh
//! cargo run -p leptoskit_skribble --example map -- map.html
//! ```
//!
//! Open the file in a browser. It is the same `Element` tree a native app
//! commits, rendered by leptoskit's web renderer, so it doubles as a visual
//! check of the ink in light and dark mode.

use std::path::PathBuf;

use leptoskit::prelude::*;
use leptoskit_skribble::HighlightKind;
use leptoskit_skribble::Palette;
use leptoskit_skribble::SkribblePage;
use leptoskit_skribble::Theme;
use leptoskit_skribble::WiredBadge;
use leptoskit_skribble::WiredCard;
use leptoskit_skribble::WiredHighlight;
use leptoskit_skribble::colorway::Rgba;
use leptoskit_web::render_element_to_string;
// leptoskit grew a `Camera` widget of its own, so the glob alone would leave
// the name ambiguous; the explicit import keeps this crate's projection type.
use leptoskit_skribble::maps::Camera;
use leptoskit_skribble::maps::*;

/// The subject of the page: a walk through a made-up city square.
const START: LatLng = LatLng::new(51.5074, -0.1278);
const FINISH: LatLng = LatLng::new(51.5160, -0.1100);

/// A warmer accent for the park, so the page shows a custom theme.
const MEADOW: Theme = Theme {
	light: Palette {
		accent: Rgba::new(0x9d, 0xd4, 0x8f, 0xff),
		..Palette::LIGHT
	},
	dark: Palette {
		accent: Rgba::new(0x6f, 0xa8, 0x63, 0xff),
		..Palette::DARK
	},
	..Theme::SKRIBBLE
};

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
						.children(Fragment::new().with(Text("maps").class("text-4xl font-bold")))
						.build()
						.into_view(),
				),
		)
		.child(
			Text("One sketch map, projected from coordinates and drawn by hand.").class("text-lg"),
		)
}

fn park() -> MapFeature {
	MapFeature::area(vec![
		LatLng::new(51.5040, -0.1400),
		LatLng::new(51.5040, -0.1250),
		LatLng::new(51.5080, -0.1180),
		LatLng::new(51.5130, -0.1240),
	])
	.with_tone(MEADOW.accent())
}

fn route() -> MapFeature {
	MapFeature::route(vec![
		START,
		LatLng::new(51.5095, -0.1240),
		LatLng::new(51.5110, -0.1205),
		LatLng::new(51.5140, -0.1140),
		FINISH,
	])
}

fn pins() -> Vec<MapPin> {
	vec![
		MapPin::new(START, "Coffee first")
			.with_category(PinCategory::Coffee)
			.with_on_press(|| println!("start the walk")),
		MapPin::new(LatLng::new(51.5110, -0.1205), "Market").with_category(PinCategory::Market),
		MapPin::new(LatLng::new(51.5140, -0.1140), "Gallery").with_category(PinCategory::Gallery),
		MapPin::new(FINISH, "Finish").with_category(PinCategory::Favorite),
	]
}

fn map_paper() -> Element {
	WiredCard::builder()
		.seed(11)
		.class("flex-1 min-w-[320px] overflow-hidden")
		.children(
			Fragment::new()
				.with(
					View()
						.class("flex-row items-center justify-between")
						.child(Heading(2, "Paper with a graticule").class("text-xl font-bold"))
						.child(
							WiredBadge::builder()
								.seed(12)
								.children(Fragment::new().with(Text("MapStyle::PAPER")))
								.build()
								.into_view(),
						),
				)
				.with(
					WiredMap::builder()
						.camera(Camera::fit(
							LatLngBounds::new(LatLng::new(51.5040, -0.1400), FINISH),
							480.0,
							330.0,
							72.0,
						))
						.width(480.0)
						.height(330.0)
						.features(vec![park(), route(), MapFeature::point(FINISH)])
						.pins(pins())
						.theme(MEADOW)
						.label("A sketch map of a city walk")
						.build(),
				),
		)
		.build()
}

fn map_night() -> Element {
	WiredCard::builder()
		.seed(21)
		.class("flex-1 min-w-[320px] overflow-hidden")
		.children(
			Fragment::new()
				.with(
					View()
						.class("flex-row items-center justify-between")
						.child(Heading(2, "Charcoal paper").class("text-xl font-bold"))
						.child(
							WiredBadge::builder()
								.seed(22)
								.children(Fragment::new().with(Text("MapStyle::DARK")))
								.build()
								.into_view(),
						),
				)
				.with(
					WiredMap::builder()
						.camera(Camera::fit(
							LatLngBounds::new(START, FINISH),
							480.0,
							330.0,
							72.0,
						))
						.width(480.0)
						.height(330.0)
						.features(vec![route()])
						.pins(pins())
						.background(MapStyle::DARK)
						.theme(MEADOW)
						.seed(3)
						.label("The same walk on charcoal paper")
						.build(),
				),
		)
		.build()
}

fn controls() -> Element {
	WiredCard::builder()
		.seed(31)
		.class("w-full")
		.children(
			Fragment::new()
				.with(Heading(2, "Zoom controls").class("text-xl font-bold"))
				.with(Text(
					"A controlled pair: they show the zoom and propose the next one.",
				))
				.with(
					View()
						.class("flex-row items-center gap-6")
						.child(
							WiredMapZoomControls::builder()
								.zoom(14.0)
								.on_zoom(|next: f64| println!("zoom to {next}"))
								.build()
								.into_view(),
						)
						.child(
							WiredMap::builder()
								.camera(Camera::new(FINISH, 16.0))
								.width(280.0)
								.height(180.0)
								.features(vec![MapFeature::point(FINISH)])
								.pins(vec![
									MapPin::new(FINISH, "Close up")
										.with_category(PinCategory::Person),
								])
								.background(MapStyle::PLAIN)
								.label("A close-up of the finish")
								.build()
								.into_view(),
						),
				),
		)
		.build()
}

fn atlas() -> Element {
	SkribblePage::builder()
		.class("items-center px-4 py-10")
		.children(
			Fragment::new().with(
				View()
					.class("w-full max-w-[1120px] gap-8")
					.child(header())
					.child(
						View()
							.class("flex-row flex-wrap gap-6")
							.child(map_paper())
							.child(map_night()),
					)
					.child(controls()),
			),
		)
		.build()
}

/// skribble's lettering, Skribble Noto Sketch, from this repository.
const FONT_DIR: &str = concat!(
	env!("CARGO_MANIFEST_DIR"),
	"/../../packages/skribble_font_noto_sketch/assets/fonts"
);
const FONT_FILE: &str = "SkribbleNotoSketch-Regular.ttf";

/// leptoskit has no font-family utility yet, so the page sets skribble's
/// lettering itself, on every element so it reaches the root view's own
/// system-font declaration.
const PAGE_CSS: &str = "html,body{margin:0;height:100%}@font-face{font-family:'SkribbleNotoSketch'\
                        ;src:url('SkribbleNotoSketch-Regular.ttf') format('truetype')}body \
                        *{font-family:'SkribbleNotoSketch','Segoe Print','Bradley Hand',cursive}";

fn main() -> std::io::Result<()> {
	let path = std::env::args_os()
		.nth(1)
		.map_or_else(|| PathBuf::from("map.html"), PathBuf::from);
	let body = render_element_to_string(atlas());
	let page = format!(
		"<!doctype html><html lang=\"en\"><head><meta charset=\"utf-8\"><meta name=\"viewport\" \
		 content=\"width=device-width, initial-scale=1\"><title>skribble maps for \
		 leptoskit</title><style>{PAGE_CSS}</style></head><body>{body}</body></html>"
	);
	std::fs::write(&path, page)?;
	std::fs::copy(
		PathBuf::from(FONT_DIR).join(FONT_FILE),
		path.with_file_name(FONT_FILE),
	)?;
	println!("wrote {}", path.display());
	Ok(())
}

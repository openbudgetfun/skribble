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
use std::sync::Arc;

use leptoskit::prelude::*;
use leptoskit_skribble::Theme;
use leptoskit_skribble::*;
use leptoskit_web::render_element_to_string;
// leptoskit grew a `Camera` widget of its own, so the glob alone would leave
// the name ambiguous; the explicit import keeps this crate's projection type.
use leptoskit_skribble::maps::Camera;
use leptoskit_skribble::maps::*;

/// The page's colours, from skribble's sunny colourway.
const THEME: Theme = Theme::SKRIBBLE;

/// The washes of the colourway, in the order `Theme::accent_at` takes them.
const PINK: usize = 0;
const SKY: usize = 1;
const MINT: usize = 3;
const GRAPE: usize = 4;

/// The subject of the page: a walk through a made-up city, along its river.
const START: LatLng = LatLng::new(51.5074, -0.1278);
const MARKET: LatLng = LatLng::new(51.5088, -0.1162);
const GALLERY: LatLng = LatLng::new(51.5132, -0.1214);
const FINISH: LatLng = LatLng::new(51.5168, -0.1100);

/// `elements` as a component's children.
fn of(elements: impl IntoIterator<Item = Element>) -> Fragment {
	elements.into_iter().collect()
}

fn header() -> Element {
	let title = View()
		.class("flex-row flex-wrap items-center gap-x-2 gap-y-1")
		.child(Heading(1, "skribble").class("text-3xl md:text-4xl font-bold"))
		.child(
			WiredHighlight::builder()
				.kind(HighlightKind::Marker)
				.seed(2)
				.children(of([Text("maps").class("text-3xl md:text-4xl font-bold")]))
				.build(),
		);
	WiredMeadow::builder()
		.seed(2)
		.rainbow(true)
		.class("gap-3")
		.children(of([
			title,
			Text("Projected from coordinates and drawn by hand, with streets when you have them.")
				.class("text-lg max-w-[420px]"),
		]))
		.build()
}

/// A park round `centre`, `tall` by `wide` degrees, with a hand-drawn edge.
fn park(centre: LatLng, tall: f64, wide: f64, wobble: f64) -> MapFeature {
	let edge = (0..32)
		.map(|step| {
			let angle = f64::from(step) * std::f64::consts::TAU / 32.0;
			let reach = 0.5 + 0.05 * (3.0 * angle + wobble).sin() + 0.03 * (5.0 * angle).cos();
			LatLng::new(
				centre.lat + tall * reach * angle.sin(),
				centre.lng + wide * reach * angle.cos(),
			)
		})
		.collect::<Vec<_>>();
	MapFeature::area(edge)
}

/// The river, winding from west to east with both its banks.
fn river() -> MapFeature {
	let bank = |offset: f64| {
		(0..=48).map(move |step| {
			let along = f64::from(step) / 48.0;
			let bend = 0.0010 * (along * 14.0).sin() + 0.0004 * (along * 31.0).cos();
			LatLng::new(51.5053 + bend + offset, -0.1750 + 0.1200 * along)
		})
	};
	let near = bank(-0.0010).collect::<Vec<_>>();
	MapFeature::area(
		bank(0.0010)
			.chain(near.into_iter().rev())
			.collect::<Vec<_>>(),
	)
}

/// The parks and the river of the city, in list order from the bottom up.
fn city() -> Vec<MapFeature> {
	vec![
		river().with_tone(THEME.accent_at(SKY)),
		park(LatLng::new(51.5134, -0.1370), 0.0070, 0.0170, 0.0).with_tone(THEME.accent_at(MINT)),
		park(LatLng::new(51.5116, -0.1000), 0.0050, 0.0110, 2.0).with_tone(THEME.accent_at(PINK)),
	]
}

/// The walk. It reaches and leaves every pin from the side, so no name covers
/// it.
fn route() -> MapFeature {
	MapFeature::route(winding(&[
		START,
		LatLng::new(51.5080, -0.1236),
		LatLng::new(51.5084, -0.1196),
		MARKET,
		LatLng::new(51.5096, -0.1132),
		LatLng::new(51.5118, -0.1130),
		LatLng::new(51.5130, -0.1164),
		GALLERY,
		LatLng::new(51.5142, -0.1254),
		LatLng::new(51.5168, -0.1262),
		LatLng::new(51.5184, -0.1218),
		LatLng::new(51.5180, -0.1160),
		FINISH,
	]))
}

/// A path that bends through every one of `stops`, the way feet turn a corner.
fn winding(stops: &[LatLng]) -> Vec<LatLng> {
	const STEPS: usize = 8;
	let at = |index: usize| stops[index.min(stops.len() - 1)];
	let mut path = Vec::new();
	for leg in 0..stops.len() - 1 {
		let around = [at(leg.saturating_sub(1)), at(leg), at(leg + 1), at(leg + 2)];
		path.extend((0..STEPS).map(|step| {
			let along = step as f64 / STEPS as f64;
			let bend = |a: f64, b: f64, c: f64, d: f64| {
				let slope = c - a;
				let curve = 2.0 * a - 5.0 * b + 4.0 * c - d;
				let twist = 3.0 * (b - c) + d - a;
				b + 0.5 * along * (slope + along * (curve + along * twist))
			};
			let [a, b, c, d] = around;
			LatLng::new(
				bend(a.lat, b.lat, c.lat, d.lat),
				bend(a.lng, b.lng, c.lng, d.lng),
			)
		}));
	}
	path.extend(stops.last());
	path
}

fn pins() -> Vec<MapPin> {
	vec![
		MapPin::new(START, "Coffee first")
			.with_category(PinCategory::Coffee)
			.with_on_press(|| println!("start the walk")),
		MapPin::new(MARKET, "Market").with_category(PinCategory::Market),
		MapPin::new(GALLERY, "Gallery").with_category(PinCategory::Gallery),
		MapPin::new(FINISH, "Finish").with_category(PinCategory::Favorite),
	]
}

/// A card tinted with one wash, with a map inside it.
fn card(
	title: &'static str,
	words: &'static str,
	wash: usize,
	seed: i64,
	content: Element,
) -> Element {
	WiredCard::builder()
		.seed(seed)
		.fill_style(FillStyle::Solid)
		.fill(THEME.tint_at(wash))
		.class("gap-4")
		.children(of([
			View()
				.class("gap-1")
				.child(Heading(2, title).class("text-2xl font-bold"))
				.child(Text(words)),
			content,
		]))
		.build()
}

/// The walk on a map `width` by `height` pixels, close enough to see all of
/// it with `room` pixels round it.
fn walk(width: f32, height: f32, room: f32, style: MapStyle, label: &'static str) -> Element {
	let mut features = city();
	features.push(route());
	WiredMap::builder()
		.camera(Camera::fit(
			LatLngBounds::new(START, FINISH),
			width,
			height,
			room,
		))
		.width(width)
		.height(height)
		.features(features)
		.pins(pins())
		.background(style)
		.theme(THEME)
		.label(label)
		.build()
}

/// A map drawn for each width of screen. A map keeps its size, so a phone gets
/// one of its own shape, with every pin in sight.
fn on_each_screen(wide: Element, phone: Element) -> Element {
	View()
		.child(View().class("hidden md:flex").child(wide))
		.child(View().class("md:hidden").child(phone))
}

fn zoom() -> Element {
	let controls = WiredMapZoomControls::builder()
		.zoom(16.0)
		.on_zoom(|next: f64| println!("zoom to {next}"))
		.class("absolute right-3 top-3")
		.build();
	let map = WiredMap::builder()
		.camera(Camera::new(LatLng::new(51.5169, -0.1100), 16.0))
		.width(420.0)
		.height(340.0)
		.features(vec![
			park(LatLng::new(51.5158, -0.1124), 0.0024, 0.0044, 1.0)
				.with_tone(THEME.accent_at(MINT)),
			park(LatLng::new(51.5178, -0.1078), 0.0018, 0.0044, 3.0)
				.with_tone(THEME.accent_at(PINK)),
			route(),
		])
		.pins(vec![
			MapPin::new(FINISH, "Meet here").with_category(PinCategory::Person),
		])
		.background(MapStyle::tinted(THEME.tint_at(GRAPE), THEME))
		.theme(THEME)
		.label("A close-up of the finish")
		.build();
	View().child(map).child(controls)
}

/// The streets, water, parks, and names of another made-up city. An app gets
/// them from its own server, as `GeoJSON` for `geojson::basemap`.
fn streets() -> Basemap {
	// A grid turned a little off north, a block to each step.
	let at = |east: f64, north: f64| {
		LatLng::new(
			51.5110 + 0.0014 * north - 0.0002 * east,
			-0.1200 + 0.0026 * east + 0.0005 * north,
		)
	};
	let bank = |side: f64| {
		(-60..=60).map(move |step| {
			let east = f64::from(step) / 4.0;
			at(east, -3.4 + side + 0.9 * (east * 0.45).sin())
		})
	};
	let block = |west: f64, south: f64, east: f64, north: f64| {
		vec![
			at(west, south),
			at(east, south),
			at(east, north),
			at(west, north),
		]
	};
	let far_bank = bank(-0.55).collect::<Vec<_>>();
	let mut land = Basemap::default()
		.area(
			BasemapArea::Water,
			vec![bank(0.55).chain(far_bank.into_iter().rev()).collect()],
		)
		.area(BasemapArea::Park, vec![block(-2.9, 1.1, -0.1, 2.9)])
		.area(BasemapArea::Park, vec![block(3.1, -1.9, 4.9, -0.1)])
		.area(BasemapArea::Park, vec![block(-7.9, -1.9, -6.1, -1.1)])
		.line(
			BasemapLine::Path,
			vec![at(-2.9, 1.1), at(-1.4, 2.1), at(-0.1, 2.9)],
		)
		.line(
			BasemapLine::Path,
			vec![at(-2.9, 2.9), at(-1.4, 2.1), at(-0.1, 1.1)],
		)
		.line(
			BasemapLine::Rail,
			vec![at(-15.0, 5.6), at(-4.0, 4.4), at(15.0, 4.6)],
		);
	for step in -15..=15 {
		let step = f64::from(step);
		// A park keeps the streets that would cross it out.
		for (south, north) in [(-2.0, 1.0), (3.0, 9.0), (-9.0, -5.0)] {
			land = land.line(
				BasemapLine::MinorRoad,
				vec![at(step, south), at(step, north)],
			);
		}
	}
	for north in [-7.0, -6.0, -1.0, 1.0, 3.0, 4.0, 6.0, 7.0] {
		land = land.line(
			BasemapLine::MinorRoad,
			vec![at(-15.0, north), at(15.0, north)],
		);
	}
	let place = |name: &str, east, north, rank| BasemapPlace {
		name: name.to_owned(),
		position: at(east, north),
		rank,
	};
	land.line(BasemapLine::MajorRoad, vec![at(-15.0, 0.0), at(15.0, 0.0)])
		.line(BasemapLine::MajorRoad, vec![at(0.0, -9.0), at(0.0, 9.0)])
		.line(
			BasemapLine::MajorRoad,
			vec![at(-15.0, -5.0), at(15.0, -5.0)],
		)
		.line(
			BasemapLine::MajorRoad,
			vec![at(0.0, 0.0), at(6.0, 4.0), at(9.0, 9.0)],
		)
		.place(place("Inkwell", 2.4, 3.4, 0))
		.place(place("Pencil Row", -4.6, 0.5, 6))
		.place(place("Paper Quay", 4.0, -2.0, 6))
		.place(place("Crayon Park", -1.5, 1.6, 7))
}

/// The city with streets, a place to be inside of, and buttons to move it.
fn street_map(width: f32, height: f32, zoom: f64) -> Element {
	let here = LatLng::new(51.5118, -0.1128);
	let camera = Camera::new(LatLng::new(51.5094, -0.1146), zoom);
	let ring = (0..48)
		.map(|step| {
			let angle = f64::from(step) * std::f64::consts::TAU / 48.0;
			LatLng::new(
				here.lat + 0.00135 * angle.sin(),
				here.lng + 0.00217 * angle.cos(),
			)
		})
		.collect::<Vec<_>>();
	let map = WiredMap::builder()
		.camera(camera)
		.width(width)
		.height(height)
		.basemap(Arc::new(streets()))
		.attribution("A made-up city")
		.features(vec![
			MapFeature::area(ring).with_tone(THEME.accent_at(PINK)),
		])
		.pins(vec![
			MapPin::new(here, "Draw here").with_category(PinCategory::Gallery),
		])
		.on_camera(Arc::new(|next: Camera| println!("move to {next:?}")))
		.theme(THEME)
		.label("A street map of a made-up city")
		.build();
	View()
		.class("relative self-center")
		.child(map)
		.child(
			WiredMapZoomControls::builder()
				.zoom(zoom)
				.on_zoom(|next: f64| println!("zoom to {next}"))
				.class("absolute right-3 top-3")
				.build(),
		)
		.child(
			WiredMapPanControls::builder()
				.camera(camera)
				.on_camera(|next: Camera| println!("move to {next:?}"))
				.class("absolute left-3 bottom-3")
				.build(),
		)
}

fn atlas() -> Element {
	const NIGHT: &str = "The same walk on night paper";
	const DAY: &str = "A sketch map of a walk along the river";
	let maps = View()
		.class("w-full max-w-[992px] px-4 gap-6")
		.child(header())
		.child(card(
			"A walk by the river",
			"Areas, a route, and pins that stay where the map puts them.",
			MINT,
			11,
			on_each_screen(
				walk(912.0, 420.0, 80.0, MapStyle::PAPER, DAY),
				walk(280.0, 360.0, 46.0, MapStyle::PAPER, DAY),
			),
		))
		.child(card(
			"Streets to move through",
			"Drag the paper, or use the buttons. The streets stay readable inside an area.",
			SKY,
			41,
			on_each_screen(
				street_map(912.0, 440.0, 14.0),
				street_map(280.0, 380.0, 13.5),
			),
		))
		.child(
			View()
				.class("grid grid-cols-1 md:grid-cols-2 gap-6")
				.child(card(
					"Night paper",
					"MapStyle::DARK keeps the night on its paper.",
					GRAPE,
					21,
					on_each_screen(
						walk(420.0, 340.0, 74.0, MapStyle::DARK, NIGHT),
						walk(280.0, 360.0, 46.0, MapStyle::DARK, NIGHT),
					),
				))
				.child(card(
					"Zoom controls",
					"They show the zoom and propose the next one.",
					PINK,
					31,
					zoom(),
				)),
		);

	SkribblePage::builder()
		.class("items-center justify-between gap-10 pt-6 md:pt-10")
		.children(of([maps, WiredHills::builder().seed(88).trees(2).build()]))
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
		.map_or_else(|| PathBuf::from("map.html"), PathBuf::from);
	let body = render_element_to_string(atlas());
	// The first frame is lettered by hand: the Latin core of skribble Noto is
	// inlined, and the full font only loads for other characters.
	let fonts = web_font::head_html(Some(FONT_FILE), None);
	let stack = web_font::FONT_STACK;
	let page = format!(
		"<!doctype html><html lang=\"en\"><head><meta charset=\"utf-8\"><meta name=\"viewport\" \
		 content=\"width=device-width, initial-scale=1\"><title>skribble maps for \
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

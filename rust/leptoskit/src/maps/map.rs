//! The hand-drawn map itself.

use std::sync::Arc;

use leptoskit::native::Element;
use leptoskit::native::Role;
use leptoskit::prelude::*;
use leptoskit::yoga::Dimension;
use skribble_core::maps::Basemap;
use skribble_core::maps::Camera;
use skribble_core::maps::MapFeature;
use skribble_core::maps::MapStyle;
use skribble_core::maps::features_drawing;
use skribble_core::maps::features_over_land_drawing;
use skribble_core::maps::graticule;

use super::hand::Hand;
use super::hand::OnCamera;
use super::land;
use super::pin::MapPin;
use super::pin::elements as pin_elements;
use crate::Theme;
use crate::ink::layer;
use crate::ink::tone_class;
use crate::ink::with_class;

/// A hand-drawn map: rough areas, routes, dots, and pins at an explicit size.
///
/// leptoskit has no vector map engine, so this map draws itself. There are no
/// tiles and no network: the camera's Web Mercator projection turns
/// coordinates into pixels, and the rough engine inks them on paper. Areas get
/// a light hachure fill, routes a round-capped wobbling line, and pins the
/// theme's wash for what they mark, with a drawing of it inside a paper edge.
///
/// The map takes its size in logical pixels and draws in that coordinate
/// space, so a feature never drifts from the pin that marks it. A narrower
/// parent, such as a phone, crops its sides and keeps the camera's centre in
/// the middle. Features and pins outside the viewport are culled.
///
/// Give it a [`Basemap`] of your own map data to draw water, parks, streets,
/// and names under the ink, in the theme's tints, and credit the source with
/// `attribution`. Without one the paper stays plain, with a faint graticule.
///
/// With `on_camera` people move the map by hand: a drag, a pinch, or a wheel
/// with ctrl or command held proposes a camera, and the map moves when you
/// rebuild it with that camera. Not every host reports drags yet, so put
/// [`WiredMapPanControls`](super::WiredMapPanControls) and
/// [`WiredMapZoomControls`](super::WiredMapZoomControls) beside it as well.
///
/// A `label` makes the map an image with that name. Without one the map is
/// decorative, while its pressable pins keep their own names.
///
/// ```
/// use leptoskit::prelude::*;
/// use leptoskit_skribble::maps::Camera;
/// use leptoskit_skribble::maps::LatLng;
/// use leptoskit_skribble::maps::MapFeature;
/// use leptoskit_skribble::maps::MapPin;
/// use leptoskit_skribble::maps::WiredMap;
///
/// let map = WiredMap::builder()
/// 	.camera(Camera::new(LatLng::new(51.5074, -0.1278), 12.0))
/// 	.width(320.0)
/// 	.height(200.0)
/// 	.features(vec![MapFeature::point(LatLng::new(51.5074, -0.1278))])
/// 	.pins(vec![MapPin::new(LatLng::new(51.5074, -0.1278), "You are here")])
/// 	.label("A sketch map of London")
/// 	.build();
/// assert_eq!(
/// 	map.props.accessibility_label.as_deref(),
/// 	Some("A sketch map of London")
/// );
/// ```
///
/// # Panics
///
/// Panics when `width` or `height` is not a positive, finite number. A map
/// with no size is a mistake in the layout rather than something to recover
/// from.
#[component]
pub fn WiredMap(
	/// Where the map looks and how close.
	camera: Camera,
	/// Width, in logical pixels, in the map's own coordinates.
	width: f32,
	/// Height, in logical pixels, in the map's own coordinates.
	height: f32,
	/// Areas, routes, and dots, painted in list order under the pins.
	#[prop(default = Vec::new())]
	features: Vec<MapFeature>,
	/// Pins anchored to geographic points, painted last.
	#[prop(default = Vec::new())]
	pins: Vec<MapPin>,
	/// Your own marks over the pins, in list order, each placed at what
	/// [`Camera::project`] answers. They are part of the map, so a drag that
	/// starts on one moves the map. Only a pin knows not to answer the press
	/// that such a drag ends in.
	#[prop(default = Vec::new())]
	marks: Vec<Element>,
	/// The water, parks, streets, and names under them. Share one `Arc`
	/// between rebuilds, and the land is only drawn again once the map has
	/// moved well away.
	#[prop(optional)]
	basemap: Option<Arc<Basemap>>,
	/// Who the map data comes from, written in the corner, such as
	/// `© OpenStreetMap`.
	#[prop(optional, into)]
	attribution: Option<String>,
	/// Receives the camera proposed by a drag, a pinch, or a zoom wheel.
	#[prop(optional)]
	on_camera: Option<OnCamera>,
	/// The paper and graticule behind the ink. Defaults to
	/// [`MapStyle::PAPER`].
	#[prop(optional)]
	background: Option<MapStyle>,
	/// Chooses the wobble. The same seed always draws the same map.
	#[prop(default = 1)]
	seed: i64,
	/// The colours and line weight to draw with.
	#[prop(default = Theme::SKRIBBLE)]
	theme: Theme,
	/// Names the map for assistive technology. Without one the map is
	/// decorative.
	#[prop(optional, into)]
	label: Option<String>,
	/// Extra Tailwind classes.
	#[prop(optional, into)]
	class: Option<String>,
) -> Element {
	assert!(
		width.is_finite() && width > 0.0 && height.is_finite() && height > 0.0,
		"a map needs a positive, finite size, found {width} by {height}"
	);

	let style = background.unwrap_or(MapStyle::PAPER);
	let theme = style.inked(theme);
	let mut sheet = View();

	let land = basemap.filter(|land| !land.is_empty());

	if let Some(land) = &land {
		sheet = sheet.child(land::sheet(land, camera, width, height, theme));
	} else if let Some(tone) = style.graticule {
		let grid = graticule(camera, width, height, tone, seed);
		if !grid.is_empty() {
			sheet = sheet.child(layer(&grid));
		}
	}

	let draw = if land.is_some() {
		features_over_land_drawing
	} else {
		features_drawing
	};
	let features = draw(camera, width, height, &features, theme, seed);
	if !features.is_empty() {
		sheet = sheet.child(layer(&features));
	}

	if let Some(land) = &land {
		sheet = sheet.children(land::names(land, camera, width, height, &pins, theme));
	}

	let hand = on_camera.as_ref().map(|_| Hand::new());
	let pins = match &hand {
		Some(hand) => hand.guard(pins),
		None => pins,
	};

	let over_pins = pins.len() as i32 + 1;
	let mut sheet = sheet
		.children(pin_elements(camera, width, height, &pins, theme, seed))
		.children(marks.into_iter().map(|mark| mark.z_index(over_pins)))
		// The pins stand in front of each other inside the sheet, and never in
		// front of what the caller lays over the map.
		.z_index(0)
		.with_style(|style| {
			style.width = Dimension::Points(width);
			style.height = Dimension::Points(height);
		});

	if let (Some(hand), Some(on_camera)) = (&hand, &on_camera) {
		sheet = hand.hold(sheet, camera, (width, height), pins, on_camera);
	}

	// The sheet keeps its size, so a narrower parent crops its sides and the
	// middle of the map stays in the middle.
	let mut map = View()
		.class("relative overflow-hidden items-center rounded-[10px]")
		.class(tone_class("bg", style.paper))
		.class(tone_class("text", theme.ink()))
		.child(sheet)
		.with_style(|style| {
			style.width = Dimension::Points(width);
			style.max_width = Dimension::Percent(1.0);
			style.height = Dimension::Points(height);
		});

	if let Some(attribution) = attribution {
		map = map.child(
			Text(attribution)
				.class("absolute bottom-0 right-0 px-1 text-[10px] leading-tight rounded-tl-md")
				.class(tone_class("bg", style.paper))
				.class(tone_class("text", theme.ink())),
		);
	}

	if let Some(label) = label {
		map = map.role(Role::Img).aria_label(label);
	}

	with_class(map, class)
}

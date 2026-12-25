//! Hand-drawn zoom and move controls for a controlled map camera.

use std::sync::Arc;

use leptoskit::native::Element;
use leptoskit::native::FocusIndicator;
use leptoskit::prelude::*;
use leptoskit::yoga::Dimension;
use skribble_core::InkDrawing;
use skribble_core::maps::Camera;
use skribble_core::maps::PanDirection;
use skribble_core::maps::ZOOM_BUTTON_SIZE;
use skribble_core::maps::pan_button_drawing;
use skribble_core::maps::zoom_button_drawing;
use skribble_core::maps::zoom_steps;

use crate::Theme;
use crate::focus::BUTTON_RING_RADIUS;
use crate::focus::FocusOutline;
use crate::focus::ring_drawing;
use crate::ink::layer;
use crate::ink::tone_class;
use crate::ink::with_class;

/// Two hand-drawn buttons that propose a closer or further camera.
///
/// Like every leptoskit control it holds no state: it shows `zoom` and
/// proposes `zoom + step` or `zoom - step` through `on_zoom`. Keep the zoom in
/// your own state, build the [`Camera`](super::Camera) from it, and rebuild
/// with the value you accept. A keyboard-focused button gains a hand-drawn ring
/// over a band of the theme's active colour, like every other skribble button.
///
/// ```
/// use leptoskit::prelude::*;
/// use leptoskit_skribble::maps::WiredMapZoomControls;
///
/// let controls = WiredMapZoomControls::builder()
/// 	.zoom(12.0)
/// 	.on_zoom(|next: f64| println!("zoom to {next}"))
/// 	.build();
/// assert_eq!(controls.children.len(), 2);
/// ```
///
/// # Panics
///
/// Panics when `step` or `zoom` is not finite, or when `step` is not positive.
#[component]
pub fn WiredMapZoomControls(
	/// The zoom the map is showing now.
	zoom: f64,
	/// Receives the proposed zoom. Clamp it to your own limits and rebuild.
	on_zoom: impl Fn(f64) + Send + Sync + 'static,
	/// How far one press moves the zoom.
	#[prop(default = 1.0)]
	step: f64,
	/// Names the buttons for assistive technology, closer first. Pass your own
	/// in an app in another language.
	#[prop(default = ["Zoom in".to_owned(), "Zoom out".to_owned()])]
	labels: [String; 2],
	/// Chooses the wobble. The same seed always draws the same buttons.
	#[prop(default = 1)]
	seed: i64,
	/// The colours and line weight to draw with.
	#[prop(default = Theme::SKRIBBLE)]
	theme: Theme,
	/// Extra Tailwind classes for the column.
	#[prop(optional, into)]
	class: Option<String>,
) -> Element {
	let Some((next_closer, next_further)) = zoom_steps(zoom, step) else {
		panic!(
			"zoom controls need a finite zoom and a positive step, found zoom {zoom} and step \
			 {step}"
		);
	};

	let on_zoom = Arc::new(on_zoom);
	let closer = Arc::clone(&on_zoom);
	let further = Arc::clone(&on_zoom);

	let glyph = |glyph: &str| Some(Text(glyph.to_owned()).class("text-2xl font-bold"));
	let [zoom_in, zoom_out] = labels;
	let controls = View()
		.class("flex-col gap-2")
		.child(button(
			&zoom_in,
			&zoom_button_drawing(seed, theme),
			glyph("+"),
			theme,
			move || closer(next_closer),
		))
		.child(button(
			&zoom_out,
			&zoom_button_drawing(seed.wrapping_add(1), theme),
			glyph("−"),
			theme,
			move || further(next_further),
		));

	with_class(controls, class)
}

/// Four hand-drawn buttons that propose a camera further west, north, south,
/// or east.
///
/// Put them beside a map that moves by hand, for everyone who can't drag it:
/// with a keyboard, with a switch, or on a platform that keeps drags to
/// itself.
///
/// ```
/// use leptoskit::prelude::*;
/// use leptoskit_skribble::maps::Camera;
/// use leptoskit_skribble::maps::LatLng;
/// use leptoskit_skribble::maps::WiredMapPanControls;
///
/// let controls = WiredMapPanControls::builder()
/// 	.camera(Camera::new(LatLng::new(51.5074, -0.1278), 12.0))
/// 	.on_camera(|next: Camera| println!("look at {next:?}"))
/// 	.build();
/// assert_eq!(controls.children.len(), 4);
/// ```
///
/// # Panics
///
/// Panics when `step` is not positive and finite.
#[component]
pub fn WiredMapPanControls(
	/// Where the map looks now.
	camera: Camera,
	/// Receives the proposed camera. Rebuild with the one you accept.
	on_camera: impl Fn(Camera) + Send + Sync + 'static,
	/// How far one press moves the map, in pixels.
	#[prop(default = 96.0)]
	step: f32,
	/// Names the buttons for assistive technology: west, north, south, and
	/// east. Pass your own in an app in another language.
	#[prop(default = ["Move west", "Move north", "Move south", "Move east"].map(str::to_owned))]
	labels: [String; 4],
	/// Chooses the wobble. The same seed always draws the same buttons.
	#[prop(default = 1)]
	seed: i64,
	/// The colours and line weight to draw with.
	#[prop(default = Theme::SKRIBBLE)]
	theme: Theme,
	/// Extra Tailwind classes for the row.
	#[prop(optional, into)]
	class: Option<String>,
) -> Element {
	assert!(
		step.is_finite() && step > 0.0,
		"move controls need a positive step, found {step}"
	);

	let on_camera = Arc::new(on_camera);
	let buttons =
		PanDirection::ALL
			.into_iter()
			.zip(&labels)
			.zip(0..)
			.map(|((direction, label), index)| {
				let on_camera = Arc::clone(&on_camera);
				let drawing = pan_button_drawing(direction, seed.wrapping_add(index), theme);
				button(label, &drawing, None, theme, move || {
					on_camera(direction.step(camera, step));
				})
			});
	with_class(View().class("flex-row gap-2").children(buttons), class)
}

/// One square, pressable button with its rough border.
fn button(
	label: &str,
	drawing: &InkDrawing,
	glyph: Option<Element>,
	theme: Theme,
	on_press: impl Fn() + Send + Sync + 'static,
) -> Element {
	let ring = ring_drawing(
		drawing.width,
		drawing.height,
		theme,
		theme.ink(),
		BUTTON_RING_RADIUS,
	);
	let outline = FocusOutline::ring_drawn(ring, FocusIndicator::WhileFocusVisible, label);
	let button = Pressable(label.to_owned())
		.class("items-center justify-center")
		.class(tone_class("text", theme.ink()))
		.child(layer(drawing))
		.child(outline.indicator())
		.children(glyph)
		.with_style(|style| {
			style.width = Dimension::Points(ZOOM_BUTTON_SIZE);
			style.height = Dimension::Points(ZOOM_BUTTON_SIZE);
		})
		.on_press(on_press);
	outline.control(button)
}

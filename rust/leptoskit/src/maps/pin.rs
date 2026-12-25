//! Hand-drawn map pins in the theme's washes, with a paper edge.

use std::fmt;
use std::sync::Arc;

use leptoskit::native::Element;
use leptoskit::native::FocusIndicator;
use leptoskit::native::Role;
use leptoskit::prelude::Pressable;
use leptoskit::prelude::Text;
use leptoskit::prelude::View;
use leptoskit::yoga::Dimension;
use leptoskit::yoga::PositionType;
use skribble_core::maps::Camera;
use skribble_core::maps::LatLng;
use skribble_core::maps::PIN_HEIGHT;
use skribble_core::maps::PIN_LABEL_GAP;
use skribble_core::maps::PIN_LABEL_WIDTH;
use skribble_core::maps::PIN_WIDTH;
use skribble_core::maps::PinCategory;
use skribble_core::maps::pin_drawing;
use skribble_core::maps::pin_origin;

use crate::Theme;
use crate::focus::CONTROL_RING_RADIUS;
use crate::focus::FocusOutline;
use crate::focus::ring_drawing;
use crate::ink::tone_class;
use crate::ink::vectors;

/// A hand-drawn pin anchored to one geographic point.
///
/// The point is the tip of the pin: the rounded head sits above it, so a pin
/// never covers the place it marks. A short label can sit under the tip. With
/// an `on_press` the pin is a real button named by its label that draws a
/// hand-drawn focus ring 4 px outside in the theme's full ink; without one it
/// is a decorative image.
///
/// ```
/// use leptoskit_skribble::maps::LatLng;
/// use leptoskit_skribble::maps::MapPin;
/// use leptoskit_skribble::maps::PinCategory;
///
/// let cafe = MapPin::new(LatLng::new(51.5074, -0.1278), "Favourite cafe")
/// 	.with_category(PinCategory::Coffee);
/// assert_eq!(cafe.category, PinCategory::Coffee);
/// ```
#[derive(Clone)]
pub struct MapPin {
	/// The geographic anchor, at the tip of the pin.
	pub position: LatLng,
	/// A short label shown under the pin, and its accessible name.
	pub label: String,
	/// What the pin marks, which chooses its colour and its drawing.
	pub category: PinCategory,
	/// Runs when the pin is activated. Without one the pin is decorative.
	pub on_press: Option<Arc<dyn Fn() + Send + Sync>>,
}

impl MapPin {
	/// A pin at `position` carrying `label`.
	#[must_use]
	pub fn new(position: LatLng, label: impl Into<String>) -> Self {
		Self {
			position,
			label: label.into(),
			category: PinCategory::Place,
			on_press: None,
		}
	}

	/// The same pin in another category.
	#[must_use]
	pub fn with_category(mut self, category: PinCategory) -> Self {
		self.category = category;
		self
	}

	/// The same pin, pressable.
	#[must_use]
	pub fn with_on_press(self, on_press: impl Fn() + Send + Sync + 'static) -> Self {
		Self {
			on_press: Some(Arc::new(on_press)),
			..self
		}
	}

	/// A pin with no position and no label, useful as a placeholder.
	#[must_use]
	pub fn empty() -> Self {
		Self::new(LatLng::default(), String::new())
	}
}

impl Default for MapPin {
	fn default() -> Self {
		Self::empty()
	}
}

impl fmt::Debug for MapPin {
	fn fmt(&self, formatter: &mut fmt::Formatter<'_>) -> fmt::Result {
		formatter
			.debug_struct("MapPin")
			.field("position", &self.position)
			.field("label", &self.label)
			.field("category", &self.category)
			.field("on_press", &self.on_press.is_some())
			.finish()
	}
}

/// Whether `at` is on a pin of `pins` that can be pressed, or on its label.
/// Nothing outside the map can be.
pub(crate) fn pressable_at(
	pins: &[MapPin],
	(at_x, at_y): (f32, f32),
	camera: Camera,
	(width, height): (f32, f32),
) -> bool {
	if !((0.0..=width).contains(&at_x) && (0.0..=height).contains(&at_y)) {
		return false;
	}
	pins.iter().filter(|pin| pin.on_press.is_some()).any(|pin| {
		let Some((left, top)) = pin_origin(camera, pin.position, width, height) else {
			return false;
		};
		let (tip_x, tip_y) = (left + PIN_WIDTH / 2.0, top + PIN_HEIGHT);
		let (aside, below) = ((at_x - tip_x).abs(), at_y - tip_y);
		let on_head = aside <= PIN_WIDTH / 2.0 && (-PIN_HEIGHT..=0.0).contains(&below);
		let on_label = !pin.label.is_empty()
			&& aside <= PIN_LABEL_WIDTH / 2.0
			&& (PIN_LABEL_GAP..=PIN_LABEL_GAP + label_size(&pin.label).1).contains(&below);
		on_head || on_label
	})
}

/// The most room that the paper behind a pin's `text` takes, wide and tall. A
/// long label wraps onto more lines, and starts one at each line break.
pub(crate) fn label_size(text: &str) -> (f32, f32) {
	/// Room for the widest letters.
	const LETTER: f32 = 7.6;
	/// The height of a line of `text-xs`, with a little to spare.
	const LINE: f32 = 18.0;
	/// The paper on both sides of the text.
	const EDGES: f32 = 8.0;
	let (mut widest, mut lines) = (0.0_f32, 0.0);
	for line in text.split('\n') {
		let written = line.chars().count() as f32 * LETTER;
		widest = widest.max(written);
		lines += (written / (PIN_LABEL_WIDTH - EDGES)).ceil().max(1.0);
	}
	((widest + EDGES).min(PIN_LABEL_WIDTH), lines * LINE)
}

/// The pin elements inside the map, positioned and culled.
pub(crate) fn elements(
	camera: Camera,
	width: f32,
	height: f32,
	pins: &[MapPin],
	theme: Theme,
	seed: i64,
) -> Vec<Element> {
	// A pin further south stands in front of those behind it, so no label
	// covers its neighbour's head. The elements keep the order of the list, for
	// the keyboard and for assistive technology.
	let mut from_the_north: Vec<usize> = (0..pins.len()).collect();
	from_the_north.sort_by(|one, other| {
		let latitude = |index: usize| pins[index].position.lat;
		latitude(*other).total_cmp(&latitude(*one))
	});
	let mut depths = vec![0; pins.len()];
	for (depth, index) in from_the_north.into_iter().enumerate() {
		depths[index] = depth as i32 + 1;
	}

	pins.iter()
		.enumerate()
		.filter_map(|(index, pin)| {
			let (left, top) = pin_origin(camera, pin.position, width, height)?;
			let drawing = pin_drawing(pin.category, theme, seed.wrapping_add(index as i64));
			let mut children = vectors(&drawing);
			let container = if let Some(on_press) = &pin.on_press {
				let on_press = Arc::clone(on_press);
				let name = if pin.label.is_empty() {
					"Map pin"
				} else {
					pin.label.as_str()
				};
				// A pressable pin is a control, so keyboard focus draws a
				// separate ring 4 pixels outside in the theme's full ink.
				let ring = ring_drawing(
					drawing.width,
					drawing.height,
					theme,
					theme.ink(),
					CONTROL_RING_RADIUS,
				);
				let outline = FocusOutline::ring_drawn(
					ring,
					FocusIndicator::WhileFocusVisible,
					(name, index),
				);
				children.push(outline.indicator());
				outline.control(
					Pressable(name.to_owned())
						.class("items-center")
						.on_press(move || on_press()),
				)
			} else {
				let view = View();
				if pin.label.is_empty() {
					view.aria_hidden(true)
				} else {
					view.role(Role::Img).aria_label(pin.label.clone())
				}
			};
			if !pin.label.is_empty() {
				children.push(label(pin, theme));
			}
			let container = container.children(children).z_index(depths[index]);
			Some(container.with_style(|style| {
				style.position = PositionType::Absolute;
				style.width = Dimension::Points(PIN_WIDTH);
				style.height = Dimension::Points(PIN_HEIGHT);
				style.inset.left = Dimension::Points(left);
				style.inset.top = Dimension::Points(top);
			}))
		})
		.collect()
}

/// The pin's short label, centred under the tip on a scrap of the map's paper,
/// so a route under it never strikes it out.
fn label(pin: &MapPin, theme: Theme) -> Element {
	View()
		.class("items-center")
		.child(
			Text(pin.label.clone())
				.class("text-xs leading-tight text-center px-1 rounded-full")
				.class(tone_class("bg", theme.paper()))
				.class(tone_class("text", theme.ink())),
		)
		.with_style(|style| {
			style.position = PositionType::Absolute;
			style.width = Dimension::Points(PIN_LABEL_WIDTH);
			style.inset.left = Dimension::Points((PIN_WIDTH - PIN_LABEL_WIDTH) / 2.0);
			style.inset.top = Dimension::Points(PIN_HEIGHT + PIN_LABEL_GAP);
		})
}

#[cfg(test)]
mod tests {
	use skribble_core::maps::MAX_LATITUDE;

	use super::*;

	const SIZE: (f32, f32) = (320.0, 200.0);

	fn camera() -> Camera {
		Camera::new(LatLng::new(0.0, 0.0), 4.0)
	}

	#[test]
	fn pins_are_positioned_with_their_tip_at_the_point() {
		let pin = MapPin::new(LatLng::default(), "Centre");
		let (x, y) = camera().project(LatLng::default(), SIZE.0, SIZE.1);
		let elements = elements(camera(), SIZE.0, SIZE.1, &[pin], Theme::SKRIBBLE, 1);
		assert_eq!(elements.len(), 1);
		let style = elements[0].style.clone();
		assert_eq!(style.position, PositionType::Absolute);
		assert_eq!(style.width, Dimension::Points(PIN_WIDTH));
		assert_eq!(style.height, Dimension::Points(PIN_HEIGHT));
		assert_eq!(style.inset.left, Dimension::Points(x - PIN_WIDTH / 2.0));
		assert_eq!(style.inset.top, Dimension::Points(y - PIN_HEIGHT));
	}

	#[test]
	fn pins_outside_the_viewport_are_culled() {
		let far = MapPin::new(LatLng::new(MAX_LATITUDE, 170.0), "Far");
		let elements = elements(camera(), SIZE.0, SIZE.1, &[far], Theme::SKRIBBLE, 1);
		assert!(elements.is_empty());
	}

	#[test]
	fn a_label_takes_a_line_for_each_break_and_each_wrap() {
		let (wide, one) = label_size("Oak");
		assert_eq!(label_size("Oak\nElm"), (wide, one * 2.0));
		assert_eq!(label_size("Oak\n\nElm").1, one * 3.0);
		let long = "A bench under the old oak";
		assert_eq!(label_size(long), (PIN_LABEL_WIDTH, one * 2.0));
		assert_eq!(label_size(&format!("Oak\n{long}")).1, one * 3.0);
	}

	#[test]
	fn nothing_outside_the_map_can_be_pressed() {
		let on = |x: f32, y: f32| {
			let position = camera().unproject(x, y, SIZE.0, SIZE.1);
			vec![MapPin::new(position, "Oak").with_on_press(|| {})]
		};
		let hit = |pins: &[MapPin], at| pressable_at(pins, at, camera(), SIZE);
		// The head of this pin crosses the right edge.
		let edge = on(310.0, 100.0);
		assert!(hit(&edge, (315.0, 80.0)));
		assert!(!hit(&edge, (325.0, 80.0)));
		// Too far out to be drawn, though its name would reach the map.
		assert!(!hit(&on(-60.0, 100.0), (5.0, 108.0)));
	}

	#[test]
	fn a_pressable_pin_is_a_button_named_by_its_label() {
		let pressed = Arc::new(std::sync::atomic::AtomicBool::new(false));
		let shared = Arc::clone(&pressed);
		let pin = MapPin::new(LatLng::default(), "Favourite cafe")
			.with_on_press(move || shared.store(true, std::sync::atomic::Ordering::SeqCst));
		let elements = elements(camera(), SIZE.0, SIZE.1, &[pin], Theme::SKRIBBLE, 1);
		assert_eq!(
			elements[0].props.accessibility_label.as_deref(),
			Some("Favourite cafe")
		);
	}

	#[test]
	fn a_pin_without_a_label_is_hidden_from_assistive_technology() {
		let pin = MapPin::new(LatLng::default(), "");
		let elements = elements(camera(), SIZE.0, SIZE.1, &[pin], Theme::SKRIBBLE, 1);
		assert_eq!(elements[0].props.aria().hidden, Some(true));
	}

	#[test]
	fn empty_pins_draw_their_shape_without_a_label() {
		let pin = MapPin::empty();
		let elements = elements(camera(), SIZE.0, SIZE.1, &[pin], Theme::SKRIBBLE, 1);
		assert_eq!(elements[0].children.len(), 3);
	}
}

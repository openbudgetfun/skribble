//! Behaviour, layout, and semantics of the hand-drawn map, through
//! leptoskit's real renderer and layout engine.

use std::sync::Arc;
use std::sync::Mutex;
use std::sync::PoisonError;
use std::sync::atomic::AtomicUsize;
use std::sync::atomic::Ordering;

use leptoskit::native::Element;
use leptoskit::native::NativeEvent;
use leptoskit::native::PointerEvent;
use leptoskit::native::PointerKind;
use leptoskit::native::PointerPhase;
use leptoskit::native::Role;
use leptoskit::native::WheelEvent;
use leptoskit::prelude::*;
use leptoskit::reactive::Owner;
use leptoskit::remember::ScreenState;
// leptoskit grew a `Camera` widget of its own, so the glob alone would leave
// the name ambiguous; the explicit import keeps this crate's projection type.
use leptoskit_skribble::maps::Camera;
use leptoskit_skribble::maps::*;
use leptoskit_testing::Finder;
use leptoskit_testing::WidgetTester;

const SCREEN: (f32, f32) = (390.0, 844.0);

fn mount(render: impl FnMut() -> Element + 'static) -> WidgetTester {
	WidgetTester::new(render, SCREEN.0, SCREEN.1).expect("the screen mounts")
}

fn london() -> LatLng {
	LatLng::new(51.5074, -0.1278)
}

fn camera() -> Camera {
	Camera::new(london(), 12.0)
}

fn park() -> MapFeature {
	MapFeature::area(vec![
		LatLng::new(51.505, -0.135),
		LatLng::new(51.505, -0.120),
		LatLng::new(51.515, -0.125),
	])
}

#[test]
fn a_map_renders_with_its_name_and_its_own_size() {
	let tester = mount(|| {
		WiredMap::builder()
			.camera(camera())
			.width(320.0)
			.height(200.0)
			.features(vec![park()])
			.pins(vec![MapPin::new(london(), "You are here")])
			.label("A sketch map")
			.build()
	});
	let map = tester
		.find(&Finder::aria_role(Role::Img, "A sketch map"))
		.expect("one map");
	assert_eq!((map.frame.width, map.frame.height), (320.0, 200.0));
}

#[test]
fn a_map_without_a_label_has_no_image_role() {
	let tester = mount(|| {
		WiredMap::builder()
			.camera(camera())
			.width(320.0)
			.height(200.0)
			.build()
	});
	let surface = tester.surface();
	let map = surface.root().expect("a committed root");
	let aria = surface.props(map).aria();
	assert_eq!(aria.role, None);
	assert_eq!(aria.hidden, None);
}

#[test]
fn a_pressable_pin_is_a_button_that_fires_its_callback() {
	let presses = Arc::new(AtomicUsize::new(0));
	let counter = Arc::clone(&presses);
	let mut tester = mount(move || {
		let counter = Arc::clone(&counter);
		WiredMap::builder()
			.camera(camera())
			.width(320.0)
			.height(200.0)
			.pins(vec![
				MapPin::new(london(), "Favourite cafe")
					.with_category(PinCategory::Coffee)
					.with_on_press(move || {
						counter.fetch_add(1, Ordering::SeqCst);
					}),
			])
			.build()
	});

	tester
		.tap(&Finder::aria_role(Role::Button, "Favourite cafe"))
		.expect("the pin is pressable");
	assert_eq!(presses.load(Ordering::SeqCst), 1);
}

#[test]
fn a_pin_shows_its_short_label() {
	let tester = mount(|| {
		WiredMap::builder()
			.camera(camera())
			.width(320.0)
			.height(200.0)
			.pins(vec![MapPin::new(london(), "Market stall")])
			.build()
	});
	let label = tester
		.find(&Finder::text("Market stall"))
		.expect("the label");
	let pin = tester
		.find(&Finder::aria_role(Role::Img, "Market stall"))
		.expect("the pin");
	// The label sits under the pin's tip, not over its head.
	assert!(label.frame.y > pin.frame.y + pin.frame.height - 1.0);
}

#[test]
fn zoom_controls_propose_a_closer_and_further_zoom() {
	let zoom = Arc::new(Mutex::new(4.0_f64));
	let shared = Arc::clone(&zoom);
	let mut tester = mount(move || {
		let current = *shared.lock().unwrap_or_else(PoisonError::into_inner);
		let update = Arc::clone(&shared);
		View().child(
			WiredMapZoomControls::builder()
				.zoom(current)
				.on_zoom(move |next: f64| {
					*update.lock().unwrap_or_else(PoisonError::into_inner) = next;
				})
				.build()
				.into_view(),
		)
	});

	tester
		.tap(&Finder::aria_role(Role::Button, "Zoom in"))
		.expect("the closer button is pressable");
	assert_eq!(*zoom.lock().unwrap_or_else(PoisonError::into_inner), 5.0);

	tester
		.tap(&Finder::aria_role(Role::Button, "Zoom out"))
		.expect("the further button is pressable");
	assert_eq!(*zoom.lock().unwrap_or_else(PoisonError::into_inner), 4.0);
}

#[test]
fn a_new_camera_rebuilds_the_pins() {
	let state = Arc::new(Mutex::new(camera()));
	let shared = Arc::clone(&state);
	let mut tester = mount(move || {
		let camera = *shared.lock().unwrap_or_else(PoisonError::into_inner);
		let update = Arc::clone(&shared);
		View()
			.child(
				WiredMap::builder()
					.camera(camera)
					.width(320.0)
					.height(200.0)
					.pins(vec![MapPin::new(
						LatLng::new(51.5090, -0.1250),
						"Corner shop",
					)])
					.build()
					.into_view(),
			)
			.child(
				WiredMapZoomControls::builder()
					.zoom(camera.zoom)
					.on_zoom(move |next: f64| {
						update.lock().unwrap_or_else(PoisonError::into_inner).zoom = next;
					})
					.build()
					.into_view(),
			)
	});
	let finder = Finder::aria_role(Role::Img, "Corner shop");
	let before = tester.find(&finder).expect("the pin").frame;
	tester
		.tap(&Finder::aria_role(Role::Button, "Zoom in"))
		.expect("the closer button is pressable");
	let after = tester.find(&finder).expect("the pin").frame;
	assert_ne!(before.x, after.x, "{before:?}");
	assert!(after.x > before.x, "{before:?} to {after:?}");
}

#[test]
fn zoom_controls_stop_at_the_camera_limits() {
	let zoom = Arc::new(Mutex::new(MIN_ZOOM));
	let shared = Arc::clone(&zoom);
	let mut tester = mount(move || {
		let current = *shared.lock().unwrap_or_else(PoisonError::into_inner);
		let update = Arc::clone(&shared);
		View().child(
			WiredMapZoomControls::builder()
				.zoom(current)
				.on_zoom(move |next: f64| {
					*update.lock().unwrap_or_else(PoisonError::into_inner) = next;
				})
				.build()
				.into_view(),
		)
	});
	tester
		.tap(&Finder::aria_role(Role::Button, "Zoom out"))
		.expect("the further button is pressable");
	assert_eq!(
		*zoom.lock().unwrap_or_else(PoisonError::into_inner),
		MIN_ZOOM
	);
}

#[test]
fn a_map_with_no_features_or_pins_still_draws() {
	let tester = mount(|| {
		WiredMap::builder()
			.camera(camera())
			.width(200.0)
			.height(120.0)
			.label("Empty map")
			.build()
	});
	tester
		.find(&Finder::aria_role(Role::Img, "Empty map"))
		.expect("one map");
}

#[test]
fn features_at_the_poles_and_across_the_antimeridian_build() {
	let screen = View()
		.child(
			WiredMap::builder()
				.camera(Camera::new(LatLng::new(0.0, 180.0), 3.0))
				.width(320.0)
				.height(200.0)
				.features(vec![
					MapFeature::area(vec![
						LatLng::new(10.0, 179.0),
						LatLng::new(10.0, -179.0),
						LatLng::new(-10.0, 180.0),
					]),
					MapFeature::route(vec![LatLng::new(90.0, 179.0), LatLng::new(-90.0, -179.0)]),
					MapFeature::point(LatLng::new(90.0, 0.0)),
				])
				.build()
				.into_view(),
		)
		.child(
			WiredMap::builder()
				.camera(Camera::new(london(), 13.0))
				.width(320.0)
				.height(200.0)
				.features(vec![MapFeature::area(vec![london(), london(), london()])])
				.build()
				.into_view(),
		);
	screen
		.validate()
		.expect("every feature builds a valid tree");
}

#[test]
fn every_seed_draws_without_overflowing() {
	for seed in [i64::MIN, -1, 0, i64::MAX] {
		let screen = View()
			.child(
				WiredMap::builder()
					.camera(camera())
					.width(320.0)
					.height(200.0)
					.seed(seed)
					.features(vec![park()])
					.pins(vec![MapPin::new(london(), "Pin")])
					.build()
					.into_view(),
			)
			.child(
				WiredMapZoomControls::builder()
					.zoom(3.0)
					.seed(seed)
					.on_zoom(|_: f64| {})
					.build()
					.into_view(),
			);
		screen.validate().expect("every seed builds a valid tree");
	}
}

#[test]
fn plain_and_dark_paper_change_the_background() {
	let plain = WiredMap::builder()
		.camera(camera())
		.width(200.0)
		.height(120.0)
		.background(MapStyle::PLAIN)
		.label("Plain map")
		.build();
	let dark = WiredMap::builder()
		.camera(camera())
		.width(200.0)
		.height(120.0)
		.background(MapStyle::DARK)
		.label("Dark map")
		.build();
	plain.validate().expect("plain paper");
	dark.validate().expect("dark paper");
}

#[test]
#[should_panic(expected = "a map needs a positive, finite size")]
fn a_map_rejects_a_size_it_cannot_draw_at() {
	let _ = WiredMap::builder()
		.camera(camera())
		.width(f32::NAN)
		.height(200.0)
		.build();
}

#[test]
#[should_panic(expected = "zoom controls need a finite zoom and a positive step")]
fn zoom_controls_reject_a_non_positive_step() {
	let _ = WiredMapZoomControls::builder()
		.zoom(3.0)
		.step(0.0)
		.on_zoom(|_: f64| {})
		.build();
}

#[test]
#[should_panic(expected = "move controls need a positive step")]
fn move_controls_reject_a_step_that_is_not_a_number() {
	let _ = WiredMapPanControls::builder()
		.camera(camera())
		.step(f32::NAN)
		.on_camera(|_: Camera| {})
		.build();
}

/// A map that keeps the camera it proposes, over a street along the middle.
fn movable(camera: &Arc<Mutex<Camera>>, presses: &Arc<AtomicUsize>) -> WidgetTester {
	movable_within(f64::INFINITY, camera, presses)
}

/// [`movable`], whose app refuses a camera zoomed in past `closest`.
fn movable_within(
	closest: f64,
	camera: &Arc<Mutex<Camera>>,
	presses: &Arc<AtomicUsize>,
) -> WidgetTester {
	let camera = Arc::clone(camera);
	let presses = Arc::clone(presses);
	let street = vec![LatLng::new(51.5074, -0.2), LatLng::new(51.5074, -0.05)];
	let land = Arc::new(Basemap::default().line(BasemapLine::MajorRoad, street));
	// As a host does: what the map remembers outlives each build.
	let owner = Owner::new();
	let state = owner.with(ScreenState::new);
	let build = move || {
		let current = *camera.lock().unwrap_or_else(PoisonError::into_inner);
		let camera = Arc::clone(&camera);
		let presses = Arc::clone(&presses);
		WiredMap::builder()
			.camera(current)
			.width(320.0)
			.height(200.0)
			.basemap(Arc::clone(&land))
			.attribution("© OpenStreetMap")
			.pins(vec![MapPin::new(london(), "Oak").with_on_press(
				move || {
					presses.fetch_add(1, Ordering::SeqCst);
				},
			)])
			.on_camera(Arc::new(move |next: Camera| {
				if next.zoom <= closest {
					*camera.lock().unwrap_or_else(PoisonError::into_inner) = next;
				}
			}))
			.label("A map to move")
			.build()
	};
	mount(move || {
		owner.with(|| {
			state.provide();
			state.build(&build)
		})
	})
}

/// Sends an event to the sheet inside the map, and shows what came of it.
fn send(tester: &mut WidgetTester, event: &NativeEvent) {
	let map = tester.surface().root().expect("the map");
	let sheet = tester.surface().children(map)[0];
	tester.surface().dispatch_event(sheet, event);
	tester.pump();
}

fn pointer(phase: PointerPhase, id: u64, x: f32, y: f32) -> NativeEvent {
	NativeEvent::Pointer(PointerEvent {
		phase,
		x,
		y,
		local_x: x,
		local_y: y,
		pointer_id: id,
		kind: PointerKind::Touch,
		button: 0,
		pressure: 0.5,
	})
}

#[test]
fn a_drag_moves_the_map_through_every_rebuild_and_presses_nothing() {
	let shown = Arc::new(Mutex::new(camera()));
	let presses = Arc::new(AtomicUsize::new(0));
	let mut tester = movable(&shown, &presses);
	let look = || *shown.lock().unwrap_or_else(PoisonError::into_inner);

	send(&mut tester, &pointer(PointerPhase::Down, 1, 160.0, 90.0));
	for step in 1..=4 {
		let x = 160.0 + 20.0 * step as f32;
		send(&mut tester, &pointer(PointerPhase::Move, 1, x, 90.0));
	}
	let (x, y) = look().project(london(), 320.0, 200.0);
	assert!(
		(x - 240.0).abs() < 0.1 && (y - 100.0).abs() < 0.1,
		"{x}, {y}"
	);
	send(&mut tester, &pointer(PointerPhase::Up, 1, 240.0, 90.0));

	let pin = Finder::aria_role(Role::Button, "Oak");
	tester.tap(&pin).expect("the pin");
	assert_eq!(presses.load(Ordering::SeqCst), 0, "the drag ended on it");

	send(&mut tester, &pointer(PointerPhase::Down, 1, 240.0, 90.0));
	send(&mut tester, &pointer(PointerPhase::Up, 1, 240.0, 90.0));
	tester.tap(&pin).expect("the pin");
	assert_eq!(presses.load(Ordering::SeqCst), 1);
}

#[test]
fn a_drag_that_presses_nothing_leaves_the_keyboard_its_next_press() {
	let pin = Finder::aria_role(Role::Button, "Oak");
	// The pin stands at 160, 100 and moves with the paper.
	let paper = (40.0, 40.0);
	let on_pin = (160.0, 90.0);
	let under_its_name = (150.0, 130.0);
	let above_its_name = (160.0, 101.0);
	let ends = [PointerPhase::Up, PointerPhase::Cancel];
	for (from, end) in [
		(paper, ends[0]),
		(paper, ends[1]),
		(on_pin, ends[1]),
		(under_its_name, ends[0]),
		(above_its_name, ends[0]),
	] {
		let shown = Arc::new(Mutex::new(camera()));
		let presses = Arc::new(AtomicUsize::new(0));
		let mut tester = movable(&shown, &presses);
		send(&mut tester, &pointer(PointerPhase::Down, 1, from.0, from.1));
		let to = from.0 + 30.0;
		send(&mut tester, &pointer(PointerPhase::Move, 1, to, from.1));
		assert_ne!(
			*shown.lock().unwrap_or_else(PoisonError::into_inner),
			camera()
		);
		send(&mut tester, &pointer(end, 1, to, from.1));
		tester.tap(&pin).expect("the pin");
		assert_eq!(presses.load(Ordering::SeqCst), 1, "{from:?}, {end:?}");
	}
}

#[test]
fn a_mark_of_your_own_is_part_of_the_map_and_stands_over_its_pins() {
	let tester = mount(|| {
		WiredMap::builder()
			.camera(camera())
			.width(320.0)
			.height(200.0)
			.pins(vec![
				MapPin::new(london(), "Oak"),
				MapPin::new(london(), "Elm"),
			])
			.marks(vec![View().test_id("mine").class("absolute w-4 h-4")])
			.on_camera(Arc::new(|_| {}))
			.build()
	});
	let surface = tester.surface();
	let map = surface.root().expect("the map");
	// The sheet takes the drags, so a mark beside it would stop them.
	let sheet = surface.children(map)[0];
	let depths: Vec<_> = surface
		.children(sheet)
		.iter()
		.map(|&layer| surface.props(layer))
		.filter_map(|props| Some((props.z_index?, props.test_id() == Some("mine"))))
		.collect();
	assert_eq!(depths.len(), 3, "two pins and a mark: {depths:?}");
	assert_eq!(depths.iter().max(), Some(&(3, true)), "{depths:?}");
}

#[test]
fn two_fingers_and_the_held_wheel_zoom_and_a_plain_wheel_scrolls_the_page() {
	let shown = Arc::new(Mutex::new(camera()));
	let mut tester = movable(&shown, &Arc::default());
	let zoom = || shown.lock().unwrap_or_else(PoisonError::into_inner).zoom;

	send(&mut tester, &pointer(PointerPhase::Down, 1, 140.0, 100.0));
	send(&mut tester, &pointer(PointerPhase::Down, 2, 180.0, 100.0));
	send(&mut tester, &pointer(PointerPhase::Move, 1, 120.0, 100.0));
	send(&mut tester, &pointer(PointerPhase::Move, 2, 200.0, 100.0));
	assert!((zoom() - 13.0).abs() < 1e-6, "{}", zoom());
	send(&mut tester, &pointer(PointerPhase::Cancel, 1, 0.0, 0.0));
	send(&mut tester, &pointer(PointerPhase::Cancel, 2, 0.0, 0.0));

	let wheel = |ctrl| {
		NativeEvent::Wheel(WheelEvent {
			delta_x: 0.0,
			delta_y: 50.0,
			ctrl,
			shift: false,
			alt: false,
			meta: false,
		})
	};
	send(&mut tester, &wheel(false));
	assert!((zoom() - 13.0).abs() < 1e-6);
	send(&mut tester, &wheel(true));
	assert!((zoom() - 12.5).abs() < 1e-6);

	// The wheel turned in the middle of a drag keeps its zoom.
	send(&mut tester, &pointer(PointerPhase::Down, 1, 40.0, 40.0));
	send(&mut tester, &pointer(PointerPhase::Move, 1, 60.0, 40.0));
	send(&mut tester, &wheel(true));
	assert!((zoom() - 12.0).abs() < 1e-6);
	send(&mut tester, &pointer(PointerPhase::Move, 1, 80.0, 40.0));
	assert!((zoom() - 12.0).abs() < 1e-6, "{}", zoom());
}

#[test]
fn a_drag_goes_on_after_a_zoom_the_app_refused() {
	let shown = Arc::new(Mutex::new(camera()));
	let mut tester = movable_within(camera().zoom, &shown, &Arc::default());
	let look = || *shown.lock().unwrap_or_else(PoisonError::into_inner);

	send(&mut tester, &pointer(PointerPhase::Down, 1, 40.0, 40.0));
	send(&mut tester, &pointer(PointerPhase::Move, 1, 60.0, 40.0));
	let closer = NativeEvent::Wheel(WheelEvent {
		delta_x: 0.0,
		delta_y: -50.0,
		ctrl: true,
		shift: false,
		alt: false,
		meta: false,
	});
	send(&mut tester, &closer);
	send(&mut tester, &pointer(PointerPhase::Move, 1, 80.0, 40.0));
	assert_eq!(look().zoom, camera().zoom);
	let (x, y) = look().project(london(), 320.0, 200.0);
	assert!(
		(x - 200.0).abs() < 0.1 && (y - 100.0).abs() < 0.1,
		"{x}, {y}"
	);
}

#[test]
fn a_mouse_let_go_outside_the_map_stops_dragging_it() {
	let shown = Arc::new(Mutex::new(camera()));
	let mut tester = movable(&shown, &Arc::default());
	let mouse = |phase, x, pressure| match pointer(phase, 1, x, 50.0) {
		NativeEvent::Pointer(event) => NativeEvent::Pointer(PointerEvent {
			kind: PointerKind::Mouse,
			pressure,
			..event
		}),
		event => event,
	};
	send(&mut tester, &mouse(PointerPhase::Down, 100.0, 0.5));
	send(&mut tester, &mouse(PointerPhase::Move, 300.0, 0.5));
	let left = *shown.lock().unwrap_or_else(PoisonError::into_inner);
	assert_ne!(left, camera());
	send(&mut tester, &mouse(PointerPhase::Move, 100.0, 0.0));
	send(&mut tester, &mouse(PointerPhase::Move, 200.0, 0.5));
	assert_eq!(*shown.lock().unwrap_or_else(PoisonError::into_inner), left);
}

#[test]
fn the_land_follows_a_small_move_without_being_drawn_again() {
	let shown = Arc::new(Mutex::new(camera()));
	let mut tester = movable(&shown, &Arc::default());
	let road = |tester: &WidgetTester| {
		let surface = tester.surface();
		let map = surface.root().expect("the map");
		let sheet = surface.children(map)[0];
		let land = surface.children(sheet)[0];
		let ink = surface.children(land)[0];
		let line = surface.children(ink).first().copied().unwrap_or(ink);
		(
			surface.frame(land).expect("a laid-out sheet").x,
			surface.props(line).drawing.clone().expect("a drawing"),
		)
	};
	let (before, drawn) = road(&tester);
	send(&mut tester, &pointer(PointerPhase::Down, 1, 100.0, 100.0));
	send(&mut tester, &pointer(PointerPhase::Move, 1, 108.0, 100.0));
	let (after, same) = road(&tester);
	assert!((after - before - 8.0).abs() < 0.5, "{before} to {after}");
	assert_eq!(drawn, same);
}

#[test]
fn a_map_credits_its_data_and_keeps_names_off_its_pins() {
	let place = |name: &str, position| BasemapPlace {
		name: name.to_owned(),
		position,
		rank: 0,
	};
	let land = Basemap::default()
		.place(place("Under the pin", london()))
		.place(place("Camden", LatLng::new(51.5144, -0.142)));
	let land = Arc::new(land);
	let tester = mount(move || {
		WiredMap::builder()
			.camera(camera())
			.width(320.0)
			.height(200.0)
			.basemap(Arc::clone(&land))
			.attribution("© OpenStreetMap")
			.pins(vec![MapPin::new(london(), "Oak")])
			.build()
	});
	assert!(tester.find(&Finder::text("© OpenStreetMap")).is_ok());
	assert!(tester.find(&Finder::text("Camden")).is_ok());
	assert!(tester.find(&Finder::text("Under the pin")).is_err());
}

#[test]
fn a_name_keeps_clear_of_a_pin_label_on_two_lines() {
	let below = camera().unproject(160.0, 140.0, 320.0, 200.0);
	let land = Arc::new(Basemap::default().place(BasemapPlace {
		name: "Soho".to_owned(),
		position: below,
		rank: 0,
	}));
	for (label, written) in [("Oak", true), ("The old oak by the river gate", false)] {
		let land = Arc::clone(&land);
		let tester = mount(move || {
			WiredMap::builder()
				.camera(camera())
				.width(320.0)
				.height(200.0)
				.basemap(Arc::clone(&land))
				.pins(vec![MapPin::new(london(), label)])
				.build()
		});
		let found = tester.find(&Finder::text("Soho")).is_ok();
		assert_eq!(found, written, "{label}");
	}
}

#[test]
fn move_controls_propose_a_camera_each_way() {
	let shown = Arc::new(Mutex::new(camera()));
	let current = Arc::clone(&shown);
	let mut tester = mount(move || {
		let camera = *current.lock().unwrap_or_else(PoisonError::into_inner);
		let update = Arc::clone(&current);
		View().child(
			WiredMapPanControls::builder()
				.camera(camera)
				.on_camera(move |next: Camera| {
					*update.lock().unwrap_or_else(PoisonError::into_inner) = next;
				})
				.labels(["Links", "Hoch", "Runter", "Rechts"].map(str::to_owned))
				.build()
				.into_view(),
		)
	});
	let look = || shown.lock().unwrap_or_else(PoisonError::into_inner).center;
	for (button, east, north) in [
		("Links", -1.0, 0.0),
		("Rechts", 1.0, 0.0),
		("Hoch", 0.0, 1.0),
		("Runter", 0.0, -1.0),
	] {
		let before = look();
		let button = Finder::aria_role(Role::Button, button);
		let size = tester.find(&button).expect("a button").frame;
		assert!(size.width >= 44.0 && size.height >= 44.0);
		tester.tap(&button).expect("a button");
		tester.pump();
		let moved = look();
		let sign = |change: f64| {
			if change.abs() < 1e-9 {
				0.0
			} else {
				change.signum()
			}
		};
		assert_eq!(sign(moved.lng - before.lng), east);
		assert_eq!(sign(moved.lat - before.lat), north);
	}
}

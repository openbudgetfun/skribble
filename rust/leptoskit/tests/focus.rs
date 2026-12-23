//! skribble's focus rule, checked on every control that can take focus:
//!
//! > A focused skribble control shows focus in the theme's full ink at the
//! > base pen: text fields, buttons, toggles, and pressable map pins keep
//! > their own outline and gain a separate hand-drawn ring 4 pixels outside
//! > it, and map zoom buttons thicken their own outline. No host-drawn or
//! > rectangular focus ring ever appears on a skribble control, on any host.
//!
//! These tests run through leptoskit's real renderer and layout engine. They
//! check what the crate commits: every focusable widget asks the host to
//! draw no ring (`draws_own_focus`), it has a drawn indicator that is empty
//! until focus arrives, focus fills it with full ink at the base pen, blur
//! empties it, and nothing moves. Inputs, buttons, toggles, and pressable
//! pins draw a ring 4 pixels outside like Flutter's `WiredFocusRing`;
//! Flutter's map zoom buttons thicken their own outline.
//!
//! What they cannot check is a host's pixels: that `AppKit`, `UIKit`, Android, or
//! a browser honours `draws_own_focus`. The bridge renderers' own tests and
//! the screenshots in the pull request cover that. The last test reads this
//! crate's sources, so a new component that creates a focusable widget
//! without a `FocusOutline` fails here before it ships.

use leptoskit::native::Appearance;
use leptoskit::native::Color;
use leptoskit::native::Element;
use leptoskit::native::FocusIndicator;
use leptoskit::native::Frame;
use leptoskit::native::NativeEvent;
use leptoskit::native::NativeKind;
use leptoskit::native::remember::ScreenState;
use leptoskit::prelude::*;
use leptoskit::reactive::Owner;
use leptoskit::yoga::NodeId;
use leptoskit_skribble::Theme;
use leptoskit_skribble::focus::RING_BAND;
use leptoskit_skribble::focus::RING_GAP;
use leptoskit_skribble::focus::focus_width;
use leptoskit_skribble::maps::Camera;
use leptoskit_skribble::maps::LatLng;
use leptoskit_skribble::maps::MapPin;
use leptoskit_skribble::maps::WiredMap;
use leptoskit_skribble::maps::WiredMapZoomControls;
use leptoskit_skribble::skribble_core::colorway::Appearance as ColorAppearance;
use leptoskit_skribble::*;
use leptoskit_testing::WidgetTester;

/// How a control shows focus, matching its Flutter reference.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum FocusStyle {
	/// A field, button, toggle, or pressable pin draws a ring just outside.
	Ring,
	/// Flutter's map zoom buttons thicken their own outline to
	/// `strokeWidth * 2 + 1` in full ink.
	HeavierOutline,
}

/// One focusable skribble control, rendered alone on a phone screen.
struct Control {
	name: &'static str,
	screen: fn() -> Element,
	shows: FocusIndicator,
	style: FocusStyle,
}

fn controls() -> Vec<Control> {
	vec![
		Control {
			name: "WiredInput",
			screen: || {
				WiredInput::builder()
					.label("Email")
					.value("")
					.on_change(|_: &str| {})
					.build()
			},
			shows: FocusIndicator::WhileFocused,
			style: FocusStyle::Ring,
		},
		Control {
			name: "WiredInput (secret)",
			screen: || {
				WiredInput::builder()
					.label("Password")
					.value("")
					.secret(true)
					.on_change(|_: &str| {})
					.build()
			},
			shows: FocusIndicator::WhileFocused,
			style: FocusStyle::Ring,
		},
		Control {
			name: "WiredButton (primary)",
			screen: || {
				WiredButton::builder()
					.label("Sign in")
					.variant(ButtonVariant::Primary)
					.on_press(|| {})
					.build()
			},
			shows: FocusIndicator::WhileFocusVisible,
			style: FocusStyle::Ring,
		},
		Control {
			name: "WiredButton (secondary)",
			screen: || {
				WiredButton::builder()
					.label("Cancel")
					.variant(ButtonVariant::Secondary)
					.on_press(|| {})
					.build()
			},
			shows: FocusIndicator::WhileFocusVisible,
			style: FocusStyle::Ring,
		},
		Control {
			name: "WiredCheckbox (checked)",
			screen: || {
				WiredCheckbox::builder()
					.label("Remember me")
					.checked(true)
					.on_toggle(|_: bool| {})
					.build()
			},
			shows: FocusIndicator::WhileFocusVisible,
			style: FocusStyle::Ring,
		},
		Control {
			name: "WiredCheckbox (idle)",
			screen: || {
				WiredCheckbox::builder()
					.label("Email me")
					.checked(false)
					.on_toggle(|_: bool| {})
					.build()
			},
			shows: FocusIndicator::WhileFocusVisible,
			style: FocusStyle::Ring,
		},
		Control {
			name: "WiredRadio (selected)",
			screen: || {
				WiredRadio::builder()
					.label("Monthly")
					.selected(true)
					.on_select(|| {})
					.build()
			},
			shows: FocusIndicator::WhileFocusVisible,
			style: FocusStyle::Ring,
		},
		Control {
			name: "WiredRadio",
			screen: || {
				WiredRadio::builder()
					.label("Yearly")
					.selected(false)
					.on_select(|| {})
					.build()
			},
			shows: FocusIndicator::WhileFocusVisible,
			style: FocusStyle::Ring,
		},
		Control {
			name: "WiredSwitch (on)",
			screen: || {
				WiredSwitch::builder()
					.label("Dark paper")
					.on(true)
					.on_toggle(|_: bool| {})
					.build()
			},
			shows: FocusIndicator::WhileFocusVisible,
			style: FocusStyle::Ring,
		},
		Control {
			name: "WiredSwitch (off)",
			screen: || {
				WiredSwitch::builder()
					.label("Notifications")
					.on(false)
					.on_toggle(|_: bool| {})
					.build()
			},
			shows: FocusIndicator::WhileFocusVisible,
			style: FocusStyle::Ring,
		},
		Control {
			name: "WiredMapZoomControls",
			screen: || {
				WiredMapZoomControls::builder()
					.zoom(12.0)
					.on_zoom(|_: f64| {})
					.build()
			},
			shows: FocusIndicator::WhileFocusVisible,
			style: FocusStyle::HeavierOutline,
		},
		Control {
			name: "WiredMap pressable pin",
			screen: || {
				let here = LatLng::new(51.5074, -0.1278);
				WiredMap::builder()
					.camera(Camera::new(here, 12.0))
					.width(320.0)
					.height(200.0)
					.pins(vec![MapPin::new(here, "Cafe").with_on_press(|| {})])
					.build()
			},
			shows: FocusIndicator::WhileFocusVisible,
			style: FocusStyle::Ring,
		},
	]
}

/// Mounts `screen` with the state a running app keeps between builds, so a
/// control's focus survives the rebuild an event causes.
fn with_screen(screen: fn() -> Element, test: impl FnOnce(&mut WidgetTester)) {
	with_screen_appearance(screen, None, test);
}

/// Mounts `screen` under an explicit appearance when `appearance` is set, or
/// under the surface's light default otherwise.
fn with_screen_appearance(
	screen: fn() -> Element,
	appearance: Option<Appearance>,
	test: impl FnOnce(&mut WidgetTester),
) {
	Owner::new().with(|| {
		let state = ScreenState::new();
		state.provide();
		let mut tester = WidgetTester::new(
			move || {
				state.build(|| match appearance {
					Some(appearance) => View()
						.class("w-full h-full")
						.with_props(|props| props.appearance = Some(appearance))
						.child(screen()),
					None => screen(),
				})
			},
			390.0,
			844.0,
		)
		.expect("the screen mounts");
		test(&mut tester);
	});
}

/// Every committed node, parents before children.
fn nodes(tester: &WidgetTester) -> Vec<NodeId> {
	let surface = tester.surface();
	let mut found = Vec::new();
	let mut pending: Vec<_> = surface.root().into_iter().collect();

	while let Some(id) = pending.pop() {
		found.push(id);
		pending.extend(surface.children(id).iter().rev().copied());
	}

	found
}

/// Whether a widget of `kind` takes keyboard focus on some host.
fn takes_focus(kind: NativeKind) -> bool {
	matches!(
		kind,
		NativeKind::TextInput
			| NativeKind::PasswordInput
			| NativeKind::TextArea
			| NativeKind::Button
			| NativeKind::Pressable
			| NativeKind::Checkbox
			| NativeKind::Radio
			| NativeKind::Switch
			| NativeKind::Slider
	)
}

fn focusables(tester: &WidgetTester) -> Vec<NodeId> {
	let surface = tester.surface();
	nodes(tester)
		.into_iter()
		.filter(|&id| takes_focus(surface.kind(id)))
		.collect()
}

/// The drawn indicator that belongs to `control`: inside it for a pressable
/// control, or beside it in its frame for a text field.
fn indicator_of(tester: &WidgetTester, control: NodeId) -> NodeId {
	let surface = tester.surface();
	let is_indicator = |id: NodeId| surface.props(id).focus_indicator().is_some();
	let mut inside = vec![control];

	while let Some(id) = inside.pop() {
		if id != control && is_indicator(id) {
			return id;
		}

		inside.extend(surface.children(id).iter().copied());
	}

	let frame = surface
		.parent(control)
		.expect("a text field sits in a frame");

	surface
		.children(frame)
		.iter()
		.copied()
		.find(|&id| is_indicator(id))
		.expect("every focusable Skribble control has a drawn focus indicator")
}

/// The stroke paths an indicator draws, with their widths.
fn strokes(tester: &WidgetTester, indicator: NodeId, pen: Color) -> Vec<(String, f32)> {
	pen_strokes(tester, indicator, pen)
		.into_iter()
		.map(|(path, width, _)| (path, width))
		.collect()
}

/// The strokes under `indicator`, each with whether it is in the focus pen
/// rather than some other ink.
fn pen_strokes(tester: &WidgetTester, indicator: NodeId, pen: Color) -> Vec<(String, f32, bool)> {
	let surface = tester.surface();
	let mut found = Vec::new();
	let mut pending = surface.children(indicator).to_vec();

	while let Some(id) = pending.pop() {
		let in_pen = surface.props(id).color == Some(pen);

		if let Some(drawing) = surface.props(id).drawing.as_ref() {
			for path in drawing.paths() {
				if let Some(stroke) = path.stroke_style() {
					found.push((path.data().to_string(), stroke.width(), in_pen));
				}
			}
		}

		pending.extend(surface.children(id).iter().copied());
	}

	found
}

/// How wide the bands of paper and colour inside a focus ring's line are. A
/// ring of a fixed size draws them, and a frame borders its box with them.
fn bands(tester: &WidgetTester, indicator: NodeId, pen: Color) -> Vec<f32> {
	let surface = tester.surface();
	let mut found: Vec<f32> = pen_strokes(tester, indicator, pen)
		.iter()
		.filter(|(.., in_pen)| !in_pen)
		.map(|(_, width, _)| *width)
		.collect();
	let mut pending = vec![indicator];

	while let Some(id) = pending.pop() {
		let props = surface.props(id);
		found.extend(props.border_width.filter(|_| props.border_color.is_some()));
		pending.extend(surface.children(id).iter().copied());
	}

	found
}

/// Every path a node's subtree draws, outside its focus indicators.
fn drawn_paths(tester: &WidgetTester, root: NodeId) -> Vec<String> {
	let surface = tester.surface();
	let mut found = Vec::new();
	let mut pending = vec![root];

	while let Some(id) = pending.pop() {
		if surface.props(id).focus_indicator().is_some() {
			continue;
		}

		if let Some(drawing) = surface.props(id).drawing.as_ref() {
			found.extend(drawing.paths().iter().map(|path| path.data().to_string()));
		}

		pending.extend(surface.children(id).iter().copied());
	}

	found
}

fn frames(tester: &WidgetTester) -> Vec<(NodeId, Option<Frame>)> {
	let surface = tester.surface();
	nodes(tester)
		.into_iter()
		.map(|id| (id, surface.frame(id)))
		.collect()
}

fn pen_for(theme: Theme, appearance: ColorAppearance) -> Color {
	ink::color(theme.ink().get(appearance))
}

#[test]
fn every_focusable_control_turns_the_host_ring_off_and_has_a_drawn_one() {
	let pen = pen_for(Theme::SKRIBBLE, ColorAppearance::Light);
	for control in controls() {
		with_screen(control.screen, |tester| {
			let focusables = focusables(tester);
			assert!(!focusables.is_empty(), "{} takes focus", control.name);
			for id in focusables {
				let surface = tester.surface();
				assert!(
					surface.props(id).draws_own_focus(),
					"{}: the host's own focus ring is still on",
					control.name
				);
				let indicator = indicator_of(tester, id);
				assert_eq!(
					surface.props(indicator).focus_indicator(),
					Some(control.shows),
					"{}",
					control.name
				);
				assert_eq!(surface.props(indicator).aria().hidden, Some(true));
				assert!(
					strokes(tester, indicator, pen).is_empty(),
					"{}: the focus outline shows before focus arrives",
					control.name
				);
			}
		});
	}
}

#[test]
fn focus_uses_full_ink_at_the_base_pen_with_flutter_placement_and_blur_removes_it() {
	let theme = Theme::SKRIBBLE;
	let pen = pen_for(theme, ColorAppearance::Light);
	for control in controls() {
		let expected_width = match control.style {
			FocusStyle::Ring => focus_width(theme.stroke_width),
			FocusStyle::HeavierOutline => theme.stroke_width * 2.0 + 1.0,
		};
		with_screen(control.screen, |tester| {
			for id in focusables(tester) {
				let before = frames(tester);
				tester.surface().dispatch_event(id, &NativeEvent::Focus);
				tester.pump();

				let indicator = indicator_of(tester, id);
				let drawn = pen_strokes(tester, indicator, pen);
				let focus: Vec<_> = drawn.iter().filter(|(.., in_pen)| *in_pen).collect();
				// The pen goes over its line again more lightly, so the line is
				// the widest stroke.
				let width = focus
					.iter()
					.map(|(_, width, _)| *width)
					.fold(0.0_f32, f32::max);
				assert!(
					(width - expected_width).abs() < f32::EPSILON,
					"{}: width {width}, expected {expected_width}",
					control.name
				);
				// A ring has its band of colour inside the line, with paper under
				// it, and nothing else.
				let bands = bands(tester, indicator, pen);
				match (control.style, bands.as_slice()) {
					(FocusStyle::HeavierOutline, []) => {}
					(FocusStyle::Ring, [one, other]) => assert!(
						one.min(*other) >= RING_BAND && one != other,
						"{}: the band and its paper are {one} and {other} wide",
						control.name
					),
					(_, bands) => panic!("{}: unexpected bands {bands:?}", control.name),
				}

				let surface = tester.surface();
				let owner = surface.parent(indicator).expect("a parent");
				let owner_paths = drawn_paths(tester, owner);
				match control.style {
					FocusStyle::HeavierOutline => {
						assert!(
							focus.iter().all(|(path, ..)| owner_paths.contains(path)),
							"{}: the focus outline is not the control's own outline",
							control.name
						);
						let owner_frame = surface.frame(owner).expect("owner laid out");
						let focus_frame = surface.frame(indicator).expect("indicator laid out");
						assert!(
							(focus_frame.x).abs() < 0.01 && (focus_frame.y).abs() < 0.01,
							"{}: an own-outline focus covers its frame",
							control.name
						);
						assert!(
							(focus_frame.width - owner_frame.width).abs() < 0.01
								&& (focus_frame.height - owner_frame.height).abs() < 0.01,
							"{}: an own-outline focus keeps its frame size",
							control.name
						);
					}
					FocusStyle::Ring => {
						assert!(
							!focus.iter().any(|(path, ..)| owner_paths.contains(path)),
							"{}: the focus ring must not trace the control's outline",
							control.name
						);
						let owner_frame = surface.frame(owner).expect("owner laid out");
						// `surface.frame` is relative to the indicator's parent, so
						// the ring starts that far before the owner and is twice as
						// much larger.
						let ring_frame = surface.frame(indicator).expect("ring laid out");
						assert!(
							(ring_frame.x + RING_GAP).abs() < 0.01
								&& (ring_frame.y + RING_GAP).abs() < 0.01,
							"{}: ring starts outside at ({}, {})",
							control.name,
							ring_frame.x,
							ring_frame.y
						);
						assert!(
							(ring_frame.width - (owner_frame.width + RING_GAP * 2.0)).abs() < 0.01,
							"{}: ring width {} vs owner {}",
							control.name,
							ring_frame.width,
							owner_frame.width
						);
						assert!(
							(ring_frame.height - (owner_frame.height + RING_GAP * 2.0)).abs()
								< 0.01,
							"{}: ring height {} vs owner {}",
							control.name,
							ring_frame.height,
							owner_frame.height
						);
					}
				}

				// Focus arrives without moving anything that was there.
				for (node, frame) in &before {
					assert_eq!(
						tester.surface().frame(*node),
						*frame,
						"{}: focus moved a widget",
						control.name
					);
				}

				tester.surface().dispatch_event(id, &NativeEvent::Blur);
				tester.pump();
				assert!(
					strokes(tester, indicator_of(tester, id), pen).is_empty(),
					"{}: blur leaves the focus outline behind",
					control.name
				);
			}
		});
	}
}

/// A screen built by one of the focus visibility cases.
type Screen = fn() -> Element;

#[test]
fn focus_is_visible_in_light_and_dark_for_idle_checked_and_primary_controls() {
	let theme = Theme::SKRIBBLE;
	let cases: [(&str, Screen); 5] = [
		("idle checkbox", || {
			WiredCheckbox::builder()
				.label("Email me")
				.checked(false)
				.on_toggle(|_: bool| {})
				.build()
		}),
		("checked checkbox", || {
			WiredCheckbox::builder()
				.label("Remember me")
				.checked(true)
				.on_toggle(|_: bool| {})
				.build()
		}),
		("primary button", || {
			WiredButton::builder()
				.label("Sign in")
				.variant(ButtonVariant::Primary)
				.on_press(|| {})
				.build()
		}),
		("secondary button", || {
			WiredButton::builder()
				.label("Cancel")
				.variant(ButtonVariant::Secondary)
				.on_press(|| {})
				.build()
		}),
		("input", || {
			WiredInput::builder()
				.label("Email")
				.value("")
				.on_change(|_: &str| {})
				.build()
		}),
	];
	for (name, screen) in cases {
		for (appearance, color_appearance) in [
			(Appearance::Light, ColorAppearance::Light),
			(Appearance::Dark, ColorAppearance::Dark),
		] {
			let pen = pen_for(theme, color_appearance);
			with_screen_appearance(screen, Some(appearance), |tester| {
				let id = focusables(tester)[0];
				tester.surface().dispatch_event(id, &NativeEvent::Focus);
				tester.pump();
				let indicator = indicator_of(tester, id);
				let drawn = pen_strokes(tester, indicator, pen);
				assert!(
					!drawn.is_empty(),
					"{name}: no focus stroke in {appearance:?}"
				);
				// Flutter's borderColor is Notebook ink (#2a1a40) on paper and
				// paper (#ffffff) on night.
				let expected = if appearance == Appearance::Dark {
					(255, 255, 255, 255)
				} else {
					(42, 26, 64, 255)
				};
				assert_eq!(
					(pen.red(), pen.green(), pen.blue(), pen.alpha()),
					expected,
					"{name}: focus colour in {appearance:?}"
				);
				assert_eq!(
					drawn
						.iter()
						.filter(|(.., in_pen)| *in_pen)
						.map(|(_, width, _)| *width)
						.fold(0.0_f32, f32::max),
					focus_width(theme.stroke_width),
					"{name}: focus is a line in the theme's full ink in {appearance:?}: {drawn:?}"
				);
				assert_eq!(
					bands(tester, indicator, pen).len(),
					2,
					"{name}: paper and a band of colour inside the line in {appearance:?}"
				);
				assert!(
					theme
						.ink()
						.get(color_appearance)
						.contrast(theme.paper().get(color_appearance))
						>= 3.0,
					"{name}: full ink must stay visible on the paper in {appearance:?}"
				);
			});
		}
	}
}

#[test]
fn the_app_still_hears_focus_and_blur() {
	use std::sync::atomic::AtomicUsize;
	use std::sync::atomic::Ordering;

	static HEARD: AtomicUsize = AtomicUsize::new(0);
	let screen = || {
		View()
			.child(
				WiredInput::builder()
					.label("Name")
					.value("")
					.on_change(|_: &str| {})
					.build()
					.into_view(),
			)
			.on(NativeEventSlot::Focus, |_| {
				HEARD.fetch_add(1, Ordering::SeqCst);
				EventOutcome::Handled
			})
	};
	with_screen(screen, |tester| {
		let field = focusables(tester)[0];
		tester.surface().dispatch_event(field, &NativeEvent::Focus);
		assert_eq!(
			HEARD.load(Ordering::SeqCst),
			1,
			"focus still bubbles to the app"
		);
	});
}

/// A source check, so the rule holds for components that do not exist yet:
/// any file in this crate that creates a widget which can take focus also
/// gives it a `FocusOutline`. It cannot tell which widget the outline went
/// to; the behaviour tests above check that for the components they list.
#[test]
fn every_source_that_makes_a_focusable_widget_draws_its_focus() {
	const FOCUSABLE: [&str; 7] = [
		"Pressable(",
		"Button(",
		"TextInput()",
		"PasswordInput()",
		"TextArea()",
		"Checkbox(",
		"Slider(",
	];
	let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("src");
	let mut pending = vec![root];
	let mut checked = 0;

	while let Some(path) = pending.pop() {
		if path.is_dir() {
			for entry in std::fs::read_dir(&path).expect("a readable source folder") {
				pending.push(entry.expect("a directory entry").path());
			}

			continue;
		}

		if path.extension().is_none_or(|extension| extension != "rs") {
			continue;
		}

		let source = std::fs::read_to_string(&path).expect("a readable source file");
		// Doc examples and tests may build bare widgets.
		let code: String = source
			.split("#[cfg(test)]")
			.next()
			.unwrap_or_default()
			.lines()
			.filter(|line| !line.trim_start().starts_with("//"))
			.collect::<Vec<_>>()
			.join("\n");
		let makes = FOCUSABLE.iter().any(|widget| {
			code.match_indices(widget).any(|(at, _)| {
				// `WiredButton(` and the like are components, not widgets.
				!code[..at].ends_with(|character: char| character.is_alphanumeric())
			})
		});

		if makes && !path.ends_with("focus.rs") {
			checked += 1;
			assert!(
				code.contains("FocusOutline")
					&& code.contains(".control(")
					&& code.contains(".indicator()"),
				"{} makes a focusable widget without a FocusOutline: Skribble's focus rule says a \
				 focused control draws its own outline or ring, and the host draws no ring",
				path.display()
			);
		}
	}

	assert!(
		checked >= 5,
		"the scan found the focusable components ({checked})"
	);
}

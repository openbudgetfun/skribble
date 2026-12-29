//! Behaviour, layout, and semantics of every component, through leptoskit's
//! real renderer and layout engine.

use std::collections::BTreeSet;
use std::sync::Arc;
use std::sync::Mutex;
use std::sync::PoisonError;
use std::sync::atomic::AtomicBool;
use std::sync::atomic::AtomicUsize;
use std::sync::atomic::Ordering;

use leptoskit::native::Color;
use leptoskit::native::Drawing;
use leptoskit::native::Element;
use leptoskit::native::Frame;
use leptoskit::native::NativeKind;
use leptoskit::native::Role;
use leptoskit::native::Tristate;
use leptoskit::native::VectorScaling;
use leptoskit::prelude::*;
use leptoskit::reactive::Owner;
use leptoskit::reactive::provide_context;
use leptoskit::yoga::NodeId;
// leptoskit grew a `Theme` of its own, so the glob alone would leave the name
// ambiguous; the explicit import keeps skribble's colours.
use leptoskit_skribble::Theme;
use leptoskit_skribble::skribble_core::Ink;
use leptoskit_skribble::skribble_core::components;
use leptoskit_skribble::*;
use leptoskit_testing::Finder;
use leptoskit_testing::Widget;
use leptoskit_testing::WidgetTester;

const PHONE: (f32, f32) = (390.0, 844.0);

fn mount(render: impl FnMut() -> Element + 'static) -> WidgetTester {
	WidgetTester::new(render, PHONE.0, PHONE.1).expect("the screen mounts")
}

fn checked(widget: &Widget) -> Option<Tristate> {
	widget.props.aria().checked
}

/// The committed node with ARIA `role` and accessible name `name`.
fn node_for(tester: &WidgetTester, role: Role, name: &str) -> NodeId {
	let surface = tester.surface();
	let mut pending: Vec<NodeId> = surface.root().into_iter().collect();
	while let Some(id) = pending.pop() {
		let props = surface.props(id);
		if props.aria().effective_role(surface.kind(id)) == Some(role)
			&& props.accessible_name() == Some(name)
		{
			return id;
		}
		pending.extend(surface.children(id).iter().copied());
	}
	panic!("no {role:?} named {name}");
}

/// The resolved colours of every vector in `root`'s subtree.
fn ink_colors(tester: &WidgetTester, root: NodeId) -> Vec<Color> {
	let surface = tester.surface();
	let mut colors = Vec::new();
	let mut pending = vec![root];
	while let Some(id) = pending.pop() {
		if surface.kind(id) == NativeKind::Vector
			&& let Some(color) = surface.props(id).color
		{
			colors.push(color);
		}
		pending.extend(surface.children(id).iter().copied());
	}
	colors
}

/// The corners and edges a `WiredBox` commits at `seed`, as the native
/// renderer drew them.
fn box_ink(seed: i64) -> Vec<Drawing> {
	let tester = mount(move || {
		View().class("w-full p-4").child(
			WiredBox::builder()
				.seed(seed)
				.children(Fragment::new().with(Text("Box")))
				.build()
				.into_view(),
		)
	});
	let surface = tester.surface();
	let root = surface.root().expect("a committed root");
	let framed = surface.children(root)[0];
	let frame = surface.children(framed)[0];
	surface
		.children(frame)
		.iter()
		.map(|piece| {
			let ink = surface.children(*piece)[0];
			assert_eq!(surface.kind(ink), NativeKind::Vector, "ink is a vector");
			surface.props(ink).drawing.clone().expect("a drawing")
		})
		.collect()
}

#[test]
fn a_button_runs_its_action_when_pressed() {
	let presses = Arc::new(AtomicUsize::new(0));
	let counter = Arc::clone(&presses);
	let mut tester = mount(move || {
		let counter = Arc::clone(&counter);
		SkribblePage::builder()
			.children(
				Fragment::new().with(
					WiredButton::builder()
						.label("Save")
						.on_press(move || {
							counter.fetch_add(1, Ordering::SeqCst);
						})
						.build(),
				),
			)
			.build()
	});

	tester
		.tap(&Finder::aria_role(Role::Button, "Save"))
		.expect("the button is pressable");
	assert_eq!(presses.load(Ordering::SeqCst), 1);
}

#[test]
fn a_disabled_button_cannot_be_pressed() {
	let mut tester = mount(|| {
		WiredButton::builder()
			.label("Save")
			.disabled(true)
			.on_press(|| panic!("disabled buttons ignore presses"))
			.build()
	});
	assert!(
		tester
			.tap(&Finder::aria_role(Role::Button, "Save"))
			.is_err()
	);
}

#[test]
fn disabled_controls_report_disabled_and_use_muted_tones_without_opacity() {
	let mut tester = mount(|| {
		View()
			.class("gap-3 p-4")
			.child(
				WiredButton::builder()
					.label("Primary")
					.disabled(true)
					.on_press(|| panic!("disabled buttons ignore presses"))
					.build()
					.into_view(),
			)
			.child(
				WiredButton::builder()
					.label("Secondary")
					.variant(ButtonVariant::Secondary)
					.disabled(true)
					.on_press(|| panic!("disabled buttons ignore presses"))
					.build()
					.into_view(),
			)
			.child(
				WiredCheckbox::builder()
					.label("Check")
					.checked(true)
					.disabled(true)
					.on_toggle(|_: bool| panic!("disabled checkboxes ignore toggles"))
					.build()
					.into_view(),
			)
			.child(
				WiredRadio::builder()
					.label("Radio")
					.selected(true)
					.disabled(true)
					.on_select(|| panic!("disabled radios ignore selection"))
					.build()
					.into_view(),
			)
			.child(
				WiredSwitch::builder()
					.label("Switch")
					.on(true)
					.disabled(true)
					.on_toggle(|_: bool| panic!("disabled switches ignore toggles"))
					.build()
					.into_view(),
			)
	});
	let theme = Theme::SKRIBBLE;
	let muted = ink::color(theme.muted_ink().light);

	for (role, name, expected) in [
		(Role::Button, "Primary", muted),
		(Role::Button, "Secondary", muted),
		(Role::Checkbox, "Check", muted),
		(Role::Radio, "Radio", muted),
		(Role::Switch, "Switch", muted),
	] {
		let finder = Finder::aria_role(role, name);
		let widget = tester.find(&finder).expect("one disabled control");
		assert_eq!(widget.props.enabled, Some(false), "{name}");
		assert_eq!(
			widget.props.opacity, None,
			"{name} is not faded with opacity"
		);
		assert_eq!(widget.props.color, Some(expected), "{name}");
		assert!(
			tester.tap(&finder).is_err(),
			"{name} ignores presses while disabled"
		);
	}
}

#[test]
fn disabled_toggles_use_muted_ink_for_outlines_and_marks() {
	let tester = mount(|| {
		View()
			.class("gap-3 p-4")
			.child(
				WiredCheckbox::builder()
					.label("Check")
					.checked(true)
					.disabled(true)
					.on_toggle(|_: bool| {})
					.build()
					.into_view(),
			)
			.child(
				WiredRadio::builder()
					.label("Radio")
					.selected(true)
					.disabled(true)
					.on_select(|| {})
					.build()
					.into_view(),
			)
			.child(
				WiredSwitch::builder()
					.label("Switch")
					.on(true)
					.disabled(true)
					.on_toggle(|_: bool| {})
					.build()
					.into_view(),
			)
	});
	let theme = Theme::SKRIBBLE;
	let muted = ink::color(theme.muted_ink().light);
	let paper = ink::color(theme.paper().light);
	let active = ink::color(theme.active().light);
	let disabled_border = ink::color(colorway::Rgba::hex(0x95_8e_a3));

	let checkbox = ink_colors(&tester, node_for(&tester, Role::Checkbox, "Check"));
	assert_eq!(checkbox.len(), 2, "square and tick: {checkbox:?}");
	assert!(checkbox.iter().all(|&color| color == muted), "{checkbox:?}");

	let radio = ink_colors(&tester, node_for(&tester, Role::Radio, "Radio"));
	assert_eq!(radio.len(), 2, "ring and dot: {radio:?}");
	assert!(radio.iter().all(|&color| color == muted), "{radio:?}");

	let switch = ink_colors(&tester, node_for(&tester, Role::Switch, "Switch"));
	assert!(switch.contains(&muted), "muted track and knob: {switch:?}");
	assert!(
		switch.iter().all(|&color| color == muted || color == paper),
		"only muted ink and paper: {switch:?}"
	);
	assert!(
		!switch.contains(&active),
		"no active wash while disabled: {switch:?}"
	);
	assert!(
		!switch.contains(&disabled_border),
		"no button border tone on toggles: {switch:?}"
	);
}

#[test]
fn buttons_are_easy_to_hit_and_shrink_to_their_label() {
	let tester = mount(|| {
		View().class("w-full p-4").child(
			WiredButton::builder()
				.label("Go")
				.on_press(|| {})
				.build()
				.into_view(),
		)
	});
	let button = tester
		.find(&Finder::aria_role(Role::Button, "Go"))
		.expect("one button");
	assert!(button.frame.height >= 44.0, "{:?}", button.frame);
	assert!(button.frame.width < 200.0, "{:?}", button.frame);
}

#[test]
fn ink_covers_its_component_and_is_hidden_from_assistive_technology() {
	let tester = mount(|| {
		View().class("w-full p-4").child(
			WiredCard::builder()
				.seed(3)
				.class("h-40")
				.children(Fragment::new().with(Text("Grouped")))
				.build()
				.into_view(),
		)
	});
	let surface = tester.surface();
	let root = surface.root().expect("a committed root");
	let card = surface.children(root)[0];
	let ink = surface.children(card)[0];
	let card_frame = surface.frame(card).expect("the card is laid out");
	let ink_frame = surface.frame(ink).expect("the ink is laid out");

	// The ink is centred on the card and covers it, less the room the outline
	// leaves for its wobble.
	let right_gap = card_frame.width - ink_frame.x - ink_frame.width;
	let bottom_gap = card_frame.height - ink_frame.y - ink_frame.height;
	assert!(
		(ink_frame.x - right_gap).abs() < 0.01,
		"{ink_frame:?} in {card_frame:?}"
	);
	assert!(
		(ink_frame.y - bottom_gap).abs() < 0.01,
		"{ink_frame:?} in {card_frame:?}"
	);
	assert!(
		ink_frame.width >= card_frame.width * 0.95,
		"{ink_frame:?} in {card_frame:?}"
	);
	assert!(
		ink_frame.height >= card_frame.height * 0.95,
		"{ink_frame:?} in {card_frame:?}"
	);
	assert_eq!(surface.props(ink).aria().hidden, Some(true));
}

#[test]
fn native_ink_commits_the_rough_corners_and_edges_of_a_seed() {
	let first = box_ink(7);
	let again = box_ink(7);
	let other = box_ink(8);

	assert_eq!(first.len(), 8, "four corners and four edges");
	let corners = first
		.iter()
		.filter(|piece| piece.vector_scaling() == VectorScaling::Fit);
	assert_eq!(corners.count(), 4, "corners keep their shape");
	for piece in &first {
		let outline = piece.paths().first().expect("an outline path");
		let stroke = outline.stroke_style().expect("a stroked outline");
		assert_eq!(stroke.width(), Theme::SKRIBBLE.stroke_width);
		assert!(!outline.data().is_empty(), "the rough engine drew a path");
	}

	assert_eq!(first, again, "a seed repeats its wobble");
	assert_ne!(first, other, "another seed wobbles anew");
}

/// Where a `WiredBox` as wide and tall as `class` says lays its pieces out.
fn box_pieces(class: &'static str) -> Vec<Frame> {
	let tester = mount(move || {
		View().child(
			WiredBox::builder()
				.class(class)
				.children(Fragment::new().with(Text("Box")))
				.build(),
		)
	});
	let surface = tester.surface();
	let root = surface.root().expect("a committed root");
	let frame = surface.children(surface.children(root)[0])[0];
	surface
		.children(frame)
		.iter()
		.map(|piece| surface.frame(*piece).expect("a piece laid out"))
		.collect()
}

#[test]
fn a_frame_keeps_its_corners_at_any_size() {
	let small = box_pieces("w-[80px] h-[60px]");
	let wide = box_pieces("w-[380px] h-[60px]");
	let tall = box_pieces("w-[80px] h-[500px]");
	let corners = |pieces: &[Frame]| {
		pieces
			.iter()
			.filter(|piece| (piece.width - piece.height).abs() < 0.01)
			.map(|piece| piece.width)
			.collect::<Vec<_>>()
	};
	assert_eq!(corners(&small).len(), 4);
	assert_eq!(corners(&small), corners(&wide));
	assert_eq!(corners(&small), corners(&tall));

	let longest =
		|pieces: &[Frame], side: fn(&Frame) -> f32| pieces.iter().map(side).fold(0.0_f32, f32::max);
	let grown = longest(&wide, |piece| piece.width) - longest(&small, |piece| piece.width);
	assert!((grown - 300.0).abs() < 0.01, "an edge grew {grown}");
	let grown = longest(&tall, |piece| piece.height) - longest(&small, |piece| piece.height);
	assert!((grown - 440.0).abs() < 0.01, "an edge grew {grown}");
}

#[test]
fn text_and_password_fields_are_as_tall_as_a_button() {
	let field = |secret: bool| {
		let tester = mount(move || {
			View().child(
				WiredInput::builder()
					.label("Field")
					.value("Ada")
					.secret(secret)
					.on_change(|_: &str| {})
					.build(),
			)
		});
		let surface = tester.surface();
		let root = surface.root().expect("a committed root");
		surface
			.frame(surface.children(root)[0])
			.expect("a field laid out")
			.height
	};
	assert_eq!((field(false), field(true)), (44.0, 44.0));
}

#[test]
fn content_keeps_its_distance_from_the_ink() {
	let tester = mount(|| {
		View().class("w-full p-4").child(
			WiredBox::builder()
				.children(Fragment::new().with(Text("Breathing room")))
				.build()
				.into_view(),
		)
	});
	let text = tester
		.find(&Finder::text("Breathing room"))
		.expect("the content");
	// The box starts at 16 from the padding. Content starts 20 and 12
	// inside, which leaves 12 and 8 past the outline and its wobble.
	assert_eq!((text.frame.x, text.frame.y), (36.0, 28.0));
}

#[test]
fn button_labels_and_typed_text_keep_clear_of_the_ink() {
	let tester = mount(|| {
		View()
			.class("w-full p-4 gap-4")
			.child(
				WiredButton::builder()
					.label("Go")
					.on_press(|| {})
					.build()
					.into_view(),
			)
			.child(
				WiredInput::builder()
					.label("Name")
					.value("Ada")
					.on_change(|_: &str| {})
					.build()
					.into_view(),
			)
	});
	let button = tester
		.find(&Finder::aria_role(Role::Button, "Go"))
		.expect("one button");
	let label = tester.find(&Finder::text("Go")).expect("the label");
	// 12 above and below and 20 beside, past the outline's few pixels of
	// inset: 8 and 16 from the line itself, like skribble's buttons.
	assert!(
		label.frame.y - button.frame.y >= 12.0,
		"{label:?} in {button:?}"
	);
	assert!(
		label.frame.x - button.frame.x >= 20.0,
		"{label:?} in {button:?}"
	);
	let below = button.frame.y + button.frame.height - label.frame.y - label.frame.height;
	assert!(below >= 12.0, "{label:?} in {button:?}");

	let surface = tester.surface();
	let root = surface.root().expect("a committed root");
	// The root is the column; the field's frame is its second child.
	let frame = surface.children(root)[1];
	let frame = surface.frame(frame).expect("the field frame is laid out");
	let field = tester.find(&Finder::label("Name")).expect("the text field");
	assert!(field.frame.x - frame.x >= 16.0, "{field:?} in {frame:?}");
	assert!(field.frame.y - frame.y >= 12.0, "{field:?} in {frame:?}");
}

#[test]
fn a_checkbox_proposes_the_opposite_state_and_shows_a_tick() {
	let state = Arc::new(AtomicBool::new(false));
	let shared = Arc::clone(&state);
	let mut tester = mount(move || {
		let update = Arc::clone(&shared);
		let on = shared.load(Ordering::SeqCst);
		WiredCheckbox::builder()
			.label("Email me")
			.checked(on)
			.on_toggle(move |next: bool| update.store(next, Ordering::SeqCst))
			.build()
	});
	let finder = Finder::aria_role(Role::Checkbox, "Email me");
	assert_eq!(
		checked(&tester.find(&finder).expect("one checkbox")),
		Some(Tristate::False)
	);

	tester.tap(&finder).expect("the checkbox is pressable");
	assert!(state.load(Ordering::SeqCst));
	assert_eq!(
		checked(&tester.find(&finder).expect("one checkbox")),
		Some(Tristate::True)
	);
}

#[test]
fn checkboxes_and_radios_take_the_apps_style_and_their_own() {
	let provided = ChoiceStyle::DEFAULT
		.edge(ChoiceEdge::Solid)
		.tick_size(TickSize::Full);
	let theme = Theme::SKRIBBLE;
	let mint = theme.accent_at(3);
	// An app builds its screens under an owner, which carries the context.
	let screen = move || {
		provide_context(provided);
		View()
			.child(
				WiredCheckbox::builder()
					.label("App")
					.checked(true)
					.on_toggle(|_: bool| {})
					.build(),
			)
			.child(
				WiredCheckbox::builder()
					.label("Own")
					.checked(true)
					.fill(mint)
					.edge(ChoiceEdge::Ink)
					.tick_size(TickSize::Small)
					.on_toggle(|_: bool| {})
					.build(),
			)
			.child(
				WiredRadio::builder()
					.label("Dot")
					.selected(true)
					.fill(mint)
					.on_select(|| {})
					.build(),
			)
	};
	let tester = mount(move || Owner::new().with(screen));

	let expected = |square: Ink, mark: Tone| {
		[
			square.fill.map(|fill| fill.tone),
			square.outline,
			Some(mark),
		]
		.into_iter()
		.flatten()
		.map(|tone| ink::color(tone.light).0)
		.collect::<BTreeSet<_>>()
	};
	let drawn = |role, name| {
		ink_colors(&tester, node_for(&tester, role, name))
			.into_iter()
			.map(|color| color.0)
			.collect::<BTreeSet<_>>()
	};
	let own = provided.edge(ChoiceEdge::Ink).fill(mint);
	for (name, style) in [("App", provided), ("Own", own)] {
		let ink = components::checkbox_in(style, true, 1, theme);
		let mark = ink.tick.and_then(|tick| tick.outline).expect("a tick");
		assert_eq!(
			drawn(Role::Checkbox, name),
			expected(ink.square, mark),
			"{name}"
		);
	}
	let ink = components::radio_in(provided.fill(mint), true, 1, theme);
	let mark = ink.dot.and_then(|dot| dot.fill).expect("a dot").tone;
	assert_eq!(drawn(Role::Radio, "Dot"), expected(ink.ring, mark));
}

#[test]
fn radios_report_selection_and_select_on_press() {
	let selected = Arc::new(Mutex::new("Pencil"));
	let shared = Arc::clone(&selected);
	let mut tester = mount(move || {
		let current = *shared.lock().unwrap_or_else(PoisonError::into_inner);
		let options = ["Pencil", "Brush"].map(|name| {
			let choose = Arc::clone(&shared);
			WiredRadio::builder()
				.label(name)
				.selected(current == name)
				.on_select(move || *choose.lock().unwrap_or_else(PoisonError::into_inner) = name)
				.build()
		});
		View().children(options)
	});

	let brush = Finder::aria_role(Role::Radio, "Brush");
	assert_eq!(
		checked(&tester.find(&brush).expect("one radio")),
		Some(Tristate::False)
	);
	tester.tap(&brush).expect("the radio is pressable");
	assert_eq!(
		*selected.lock().unwrap_or_else(PoisonError::into_inner),
		"Brush"
	);
	assert_eq!(
		checked(&tester.find(&brush).expect("one radio")),
		Some(Tristate::True)
	);
}

#[test]
fn a_switch_toggles_and_slides_its_knob() {
	let state = Arc::new(AtomicBool::new(false));
	let shared = Arc::clone(&state);
	let mut tester = mount(move || {
		let update = Arc::clone(&shared);
		WiredSwitch::builder()
			.label("Dark paper")
			.on(shared.load(Ordering::SeqCst))
			.on_toggle(move |next: bool| update.store(next, Ordering::SeqCst))
			.build()
	});
	let knob_x = |tester: &WidgetTester| {
		let surface = tester.surface();
		let row = surface.root().expect("a committed root");
		let track = surface.children(row)[0];
		// The track's ink, its focus outline, then the knob.
		let knob = surface.children(track)[2];
		surface.frame(knob).expect("the knob is laid out").x
	};
	let off = knob_x(&tester);

	let finder = Finder::aria_role(Role::Switch, "Dark paper");
	tester.tap(&finder).expect("the switch is pressable");
	assert!(state.load(Ordering::SeqCst));
	assert_eq!(
		checked(&tester.find(&finder).expect("one switch")),
		Some(Tristate::True)
	);
	assert!(knob_x(&tester) > off);
}

#[test]
fn an_input_proposes_typed_text() {
	let text = Arc::new(Mutex::new(String::from("Ada")));
	let shared = Arc::clone(&text);
	let mut tester = mount(move || {
		let update = Arc::clone(&shared);
		let value = shared
			.lock()
			.unwrap_or_else(PoisonError::into_inner)
			.clone();
		WiredInput::builder()
			.label("Name")
			.value(value)
			.placeholder("Your name")
			.on_change(move |next: &str| {
				*update.lock().unwrap_or_else(PoisonError::into_inner) = next.to_owned();
			})
			.build()
	});

	tester
		.enter_text(&Finder::label("Name"), "Grace")
		.expect("the field takes text");
	assert_eq!(
		*text.lock().unwrap_or_else(PoisonError::into_inner),
		"Grace"
	);
	assert_eq!(
		tester
			.find(&Finder::label("Name"))
			.expect("one field")
			.props
			.value
			.as_deref(),
		Some("Grace")
	);
}

#[test]
fn secret_inputs_mask_their_text() {
	let tester = mount(|| {
		WiredInput::builder()
			.label("Password")
			.value("hunter2")
			.secret(true)
			.on_change(|_: &str| {})
			.build()
	});
	let field = tester.find(&Finder::label("Password")).expect("one field");
	assert_eq!(field.kind, NativeKind::PasswordInput);
}

#[test]
fn progress_reports_its_value_and_fills_that_share_of_the_track() {
	let tester = mount(|| {
		View().class("w-[300px]").child(
			WiredProgress::builder()
				.label("Uploading")
				.value(0.4)
				.build()
				.into_view(),
		)
	});
	let bar = tester
		.find(&Finder::aria_role(Role::ProgressBar, "Uploading"))
		.expect("one progress bar");
	assert_eq!(bar.props.aria().value_now, Some(40.0));
	assert_eq!(bar.frame.height, 20.0);

	let surface = tester.surface();
	let root = surface.root().expect("a committed root");
	let track = surface.children(root)[0];
	let filling = surface.children(track)[0];
	let track_width = surface.frame(track).expect("laid out").width;
	let filled_width = surface.frame(filling).expect("laid out").width;
	assert!((filled_width - track_width * 0.4).abs() < 0.5);
}

#[test]
fn progress_clamps_values_outside_zero_to_one() {
	for (value, expected) in [(-1.0, 0.0), (2.5, 100.0), (f64::NAN, 0.0)] {
		let tester = mount(move || WiredProgress::builder().label("Done").value(value).build());
		let bar = tester
			.find(&Finder::aria_role(Role::ProgressBar, "Done"))
			.expect("one progress bar");
		assert_eq!(bar.props.aria().value_now, Some(expected), "{value}");
	}
}

#[test]
fn dividers_are_separators() {
	let tester = mount(|| {
		View()
			.class("w-full")
			.child(WiredDivider::builder().build().into_view())
	});
	let surface = tester.surface();
	let root = surface.root().expect("a committed root");
	let divider = surface.children(root)[0];
	assert_eq!(surface.props(divider).aria().role, Some(Role::Separator));
	let frame = surface.frame(divider).expect("laid out");
	assert_eq!(frame.width, PHONE.0);
	assert_eq!(frame.height, 12.0);
}

#[test]
fn highlights_keep_their_text_readable() {
	for kind in [
		HighlightKind::Underline,
		HighlightKind::Circle,
		HighlightKind::Marker,
		HighlightKind::Strikethrough,
		HighlightKind::Box,
	] {
		let tester = mount(move || {
			WiredHighlight::builder()
				.kind(kind)
				.children(Fragment::new().with(Text("marked")))
				.build()
		});
		tester
			.find(&Finder::text("marked"))
			.unwrap_or_else(|error| panic!("{kind:?}: {error}"));
	}
}

#[test]
fn underline_highlights_use_twice_the_pen() {
	let custom = Theme {
		stroke_width: 3.0,
		..Theme::SKRIBBLE
	};
	for (theme, expected_width) in [(Theme::SKRIBBLE, 4.0_f32), (custom, 6.0)] {
		let tester = mount(move || {
			WiredHighlight::builder()
				.kind(HighlightKind::Underline)
				.theme(theme)
				.children(Fragment::new().with(Text("marked")))
				.build()
		});
		let surface = tester.surface();
		let root = surface.root().expect("a committed root");
		let mut pending = vec![root];
		let mut width = None;
		while let Some(id) = pending.pop() {
			if surface.kind(id) == NativeKind::Vector
				&& let Some(drawing) = surface.props(id).drawing.as_ref()
				&& let Some(stroke) = drawing.paths().iter().find_map(|path| path.stroke_style())
			{
				width = Some(stroke.width());
				break;
			}
			pending.extend(surface.children(id).iter().copied());
		}
		assert_eq!(width, Some(expected_width));
	}
}

#[test]
fn a_labelled_sketch_is_an_image_at_its_size() {
	let tester = mount(|| {
		View().class("items-start").child(
			Sketch::builder()
				.width(120.0)
				.height(60.0)
				.shapes(vec![
					Shape::line((4.0, 30.0), (116.0, 30.0)).with_arrowhead(),
				])
				.label("An arrow")
				.build()
				.into_view(),
		)
	});
	let sketch = tester
		.find(&Finder::aria_role(Role::Img, "An arrow"))
		.expect("one image");
	assert_eq!((sketch.frame.width, sketch.frame.height), (120.0, 60.0));
}

#[test]
fn an_unlabelled_sketch_is_decorative() {
	let tester = mount(|| {
		Sketch::builder()
			.width(40.0)
			.height(40.0)
			.shapes(vec![Shape::ellipse(20.0, 20.0, 32.0, 32.0)])
			.build()
	});
	let surface = tester.surface();
	let sketch = surface.root().expect("a committed root");
	assert_eq!(surface.props(sketch).aria().hidden, Some(true));
}

#[test]
fn a_sketch_draws_its_doodle_on_native() {
	let tester = mount(|| {
		View().class("items-start p-4").child(
			Sketch::builder()
				.width(120.0)
				.height(60.0)
				.seed(9)
				.shapes(vec![
					Shape::line((4.0, 30.0), (116.0, 30.0)).with_arrowhead(),
				])
				.build()
				.into_view(),
		)
	});
	let surface = tester.surface();
	let root = surface.root().expect("a committed root");
	let sketch = surface.children(root)[0];
	assert_eq!(surface.children(sketch).len(), 1, "one drawing");
	let vector = surface.children(sketch)[0];
	assert_eq!(
		surface.kind(vector),
		NativeKind::Vector,
		"the doodle is a vector"
	);
	let drawing = surface.props(vector).drawing.as_ref().expect("a drawing");
	assert_eq!(drawing.vector_scaling(), VectorScaling::Fit);
	assert!(
		!drawing.paths().is_empty(),
		"the sketch is not empty on native"
	);
	// The default INK pen shapes its tapered strokes as filled outlines, so a
	// path is drawn when it paints either way.
	assert!(
		drawing
			.paths()
			.iter()
			.all(|path| path.fill_paint().is_some() || path.stroke_style().is_some()),
		"every part of the doodle paints: {:?} paths",
		drawing.paths().len()
	);
}

#[test]
#[should_panic(expected = "a curve needs at least two points")]
fn a_sketch_rejects_a_curve_without_two_points() {
	let _ = Sketch::builder()
		.width(40.0)
		.height(40.0)
		.shapes(vec![Shape::curve([(1.0, 1.0)])])
		.build();
}

#[test]
fn every_component_builds_a_valid_tree() {
	let screen = SkribblePage::builder()
		.class("gap-4 p-4")
		.children(
			Fragment::new()
				.with(
					WiredBox::builder()
						.fill_style(FillStyle::Hachure)
						.children(Fragment::new().with(Text("Box")))
						.build(),
				)
				.with(
					WiredCard::builder()
						.fill_style(FillStyle::Dots)
						.children(Fragment::new().with(Text("Card")))
						.build(),
				)
				.with(
					WiredCircle::builder()
						.class("size-16")
						.children(Fragment::new().with(Text("1")))
						.build(),
				)
				.with(
					WiredBadge::builder()
						.children(Fragment::new().with(Text("New")))
						.build(),
				)
				.with(
					WiredButton::builder()
						.label("Primary")
						.on_press(|| {})
						.build(),
				)
				.with(
					WiredButton::builder()
						.label("Secondary")
						.variant(ButtonVariant::Secondary)
						.on_press(|| {})
						.build(),
				)
				.with(
					WiredInput::builder()
						.label("Name")
						.value("")
						.on_change(|_: &str| {})
						.build(),
				)
				.with(
					WiredCheckbox::builder()
						.label("Check")
						.checked(true)
						.on_toggle(|_: bool| {})
						.build(),
				)
				.with(
					WiredRadio::builder()
						.label("Radio")
						.selected(true)
						.on_select(|| {})
						.build(),
				)
				.with(
					WiredSwitch::builder()
						.label("Switch")
						.on(true)
						.on_toggle(|_: bool| {})
						.build(),
				)
				.with(
					WiredProgress::builder()
						.label("Progress")
						.value(0.5)
						.build(),
				)
				.with(
					WiredHighlight::builder()
						.children(Fragment::new().with(Text("Highlight")))
						.build(),
				)
				.with(WiredDivider::builder().build())
				.with(
					Sketch::builder()
						.width(20.0)
						.height(20.0)
						.shapes(vec![Shape::rectangle(2.0, 2.0, 16.0, 16.0)])
						.build(),
				),
		)
		.build();
	screen
		.validate()
		.expect("every component builds a valid tree");
}

#[test]
fn any_seed_draws_without_overflowing() {
	for seed in [i64::MIN, -1, 0, i64::MAX] {
		let screen = View()
			.child(
				WiredCheckbox::builder()
					.label("Check")
					.checked(true)
					.seed(seed)
					.on_toggle(|_: bool| {})
					.build()
					.into_view(),
			)
			.child(
				WiredRadio::builder()
					.label("Radio")
					.selected(true)
					.seed(seed)
					.on_select(|| {})
					.build()
					.into_view(),
			)
			.child(
				WiredSwitch::builder()
					.label("Switch")
					.on(true)
					.seed(seed)
					.on_toggle(|_: bool| {})
					.build()
					.into_view(),
			)
			.child(
				WiredProgress::builder()
					.label("Progress")
					.value(0.5)
					.seed(seed)
					.build()
					.into_view(),
			)
			.child(
				Sketch::builder()
					.width(20.0)
					.height(20.0)
					.seed(seed)
					.shapes(vec![Shape::ellipse(10.0, 10.0, 16.0, 16.0)])
					.build()
					.into_view(),
			);
		screen.validate().expect("every seed builds a valid tree");
	}
}

#[test]
fn empty_progress_draws_only_its_track() {
	let tester = mount(|| WiredProgress::builder().label("Waiting").value(0.0).build());
	let surface = tester.surface();
	let bar = surface.root().expect("a committed root");
	assert_eq!(surface.children(bar).len(), 1);
}

#[test]
#[should_panic(expected = "a sketch needs a positive, finite size")]
fn a_sketch_rejects_a_size_it_cannot_draw_at() {
	let _ = Sketch::builder()
		.width(f32::NAN)
		.height(40.0)
		.shapes(vec![Shape::circle(20.0, 20.0, 30.0)])
		.build();
}

/// A toolbar of three glass panes over a colourful band, mounted through the
/// native renderer.
fn glass_toolbar() -> WidgetTester {
	mount(|| {
		View().class("w-full p-4 bg-[#4dc3ff]").child(
			View()
				.class("flex-row gap-3")
				.child(
					WiredGlass::builder()
						.children(Fragment::new().with(Text("Weekend")))
						.build(),
				)
				.child(
					WiredGlass::builder()
						.variant(GlassVariant::Tinted)
						.seed(5)
						.children(Fragment::new().with(Text("Trips")))
						.build(),
				)
				.child(
					WiredGlass::builder()
						.variant(GlassVariant::Prominent)
						.seed(7)
						.children(Fragment::new().with(Text("New plan")))
						.build(),
				)
				.into_view(),
		)
	})
}

#[test]
fn glass_panes_carry_a_backdrop_behind_hidden_ink() {
	let tester = glass_toolbar();
	let surface = tester.surface();
	let root = surface.root().expect("a committed root");
	let row = surface.children(root)[0];
	let panes = surface.children(row);
	assert_eq!(panes.len(), 3, "one element per pane");

	for &pane in panes {
		let props = surface.props(pane);
		let backdrop = props.backdrop.expect("every pane asks for a backdrop");
		assert!(backdrop.blur > 0.0, "{backdrop:?}");
		assert!(backdrop.saturation > 1.0, "{backdrop:?}");
		assert!(
			props.background.is_some_and(|color| color.alpha() < 255),
			"the frost is translucent so the backdrop shows: {:?}",
			props.background
		);
		let frame = surface.frame(pane).expect("the pane is laid out");
		assert!(
			(props.corner_radius.unwrap_or(0.0)) >= frame.height / 2.0,
			"a capsule by default: {:?} for {frame:?}",
			props.corner_radius
		);

		// The rim and the two glints come first and are hidden from
		// assistive technology; the label comes last.
		let children = surface.children(pane);
		assert_eq!(children.len(), 4, "rim, two glints, label");
		for &ink in &children[..3] {
			assert_eq!(surface.props(ink).aria().hidden, Some(true));
		}
	}

	let regular = surface.props(panes[0]);
	assert_eq!(regular.backdrop.and_then(|backdrop| backdrop.tint), None);
	let tinted = surface.props(panes[1]);
	assert!(tinted.backdrop.and_then(|backdrop| backdrop.tint).is_some());
}

#[test]
fn glass_labels_stay_readable_and_clear_of_the_rim() {
	let tester = glass_toolbar();
	let surface = tester.surface();
	let root = surface.root().expect("a committed root");
	let row = surface.children(root)[0];
	for &pane in surface.children(row) {
		let pane_frame = surface.frame(pane).expect("the pane is laid out");
		let label = *surface.children(pane).last().expect("a label");
		let frame = surface.frame(label).expect("the label is laid out");
		// The ink padding: 12 at the sides and 8 above and below.
		assert!(frame.x >= 12.0 - 0.01, "{frame:?} in {pane_frame:?}");
		assert!(frame.y >= 8.0 - 0.01, "{frame:?} in {pane_frame:?}");
		assert!(
			pane_frame.width - frame.x - frame.width >= 12.0 - 0.01,
			"{frame:?} in {pane_frame:?}"
		);
	}

	let prominent = surface.children(row)[2];
	let theme = Theme::SKRIBBLE;
	let on_accent = theme.on(theme.accent()).light;
	assert!(
		surface.props(prominent).color.is_some_and(|color| (
			color.red(),
			color.green(),
			color.blue()
		) == (
			on_accent.red,
			on_accent.green,
			on_accent.blue
		)),
		"the prominent label is in the accent's on-colour: {:?}",
		surface.props(prominent).color
	);
}

#[test]
fn glass_can_be_a_rounded_panel_without_glints() {
	let tester = mount(|| {
		View().class("w-full h-full p-4").child(
			WiredGlass::builder()
				.corner_radius(24.0)
				.glint(false)
				.variant(GlassVariant::Clear)
				.class("w-60 h-80")
				.children(Fragment::new().with(Text("Inbox")).with(Text("Today")))
				.build()
				.into_view(),
		)
	});
	let surface = tester.surface();
	let root = surface.root().expect("a committed root");
	let panel = surface.children(root)[0];
	let props = surface.props(panel);
	assert_eq!(props.corner_radius, Some(24.0));
	assert_eq!(
		props.backdrop.map(|backdrop| backdrop.style),
		Some(leptoskit::native::BackdropStyle::Clear)
	);
	assert_eq!(surface.children(panel).len(), 3, "rim and two rows");
	let frame = surface.frame(panel).expect("laid out");
	assert_eq!((frame.width, frame.height), (240.0, 320.0));
}
/// Flutter-derived hex expectations for glass under Notebook:
/// regular frost is paper at 26% light, and paper with 24% of the ink mixed in
/// at 55% dark; tinted surface is
/// `Color.lerp(paper@frost, marker@max(frost,0.45), 0.5)`; rim is
/// `borderColor` at 62% alpha (100% for prominent), with no hachure strokes
/// over the surface.
#[test]
fn glass_matches_notebook_frost_rim_and_tinted_surface() {
	use leptoskit::native::Appearance;
	use leptoskit::native::Color;
	use leptoskit_skribble::skribble_core::colorway;

	fn rgba(color: Color) -> (u8, u8, u8, u8) {
		(color.red(), color.green(), color.blue(), color.alpha())
	}

	fn pane(variant: GlassVariant, appearance: Appearance) -> WidgetTester {
		WidgetTester::new(
			move || {
				View()
					.class("w-full h-full")
					.with_props(move |props| props.appearance = Some(appearance))
					.child(
						WiredGlass::builder()
							.variant(variant)
							.seed(3)
							.children(Fragment::new().with(Text("Pane")))
							.build(),
					)
			},
			PHONE.0,
			PHONE.1,
		)
		.expect("the glass mounts")
	}

	let theme = Theme::SKRIBBLE;
	for (appearance, frost, tint_hex, rim_hex) in [
		(
			Appearance::Light,
			0x42,
			(0xfd, 0xed, 0x96, 0x5b),
			(0x2a, 0x1a, 0x40, 0x9e),
		),
		(
			Appearance::Dark,
			0x8c,
			(0x89, 0x77, 0x2f, 0x8c),
			(0xff, 0xff, 0xff, 0x9e),
		),
	] {
		let tester = pane(GlassVariant::Regular, appearance);
		let surface = tester.surface();
		let root = surface.root().expect("a root");
		let regular = surface.children(root)[0];
		let background = surface.props(regular).background.expect("a frost");
		let paper = if appearance == Appearance::Dark {
			colorway::mix(theme.ink().dark, theme.paper().dark, 0.24)
		} else {
			theme.paper().light
		};
		assert_eq!(
			rgba(background),
			(paper.red, paper.green, paper.blue, frost),
			"regular frost in {appearance:?}"
		);
		let rim = surface.children(regular)[0];
		assert_eq!(
			rgba(surface.props(rim).color.expect("rim ink")),
			rim_hex,
			"regular rim in {appearance:?}"
		);

		let tester = pane(GlassVariant::Tinted, appearance);
		let surface = tester.surface();
		let root = surface.root().expect("a root");
		let tinted = surface.children(root)[0];
		assert_eq!(
			rgba(surface.props(tinted).background.expect("a tinted surface")),
			tint_hex,
			"tinted surface in {appearance:?}"
		);
		let rim = surface.children(tinted)[0];
		assert_eq!(
			rgba(surface.props(rim).color.expect("rim ink")),
			rim_hex,
			"tinted rim in {appearance:?}"
		);
		let drawing = surface.props(rim).drawing.as_ref().expect("rim drawing");
		assert_eq!(
			drawing.paths().len(),
			2,
			"a line and the lighter pass over it, with no hachure over the tint"
		);
		assert!(
			drawing
				.paths()
				.iter()
				.all(|path| path.stroke_style().is_some()),
			"the tinted rim is all line"
		);

		let tester = pane(GlassVariant::Prominent, appearance);
		let surface = tester.surface();
		let root = surface.root().expect("a root");
		let prominent = surface.children(root)[0];
		let rim = surface.children(prominent)[0];
		assert_eq!(
			rgba(surface.props(rim).color.expect("rim ink")),
			(rim_hex.0, rim_hex.1, rim_hex.2, 0xff),
			"prominent rim is full ink in {appearance:?}"
		);
	}
}

#[test]
fn a_meadows_words_stand_clear_of_its_hills() {
	for (width, hills) in [(360.0, 96.0), (800.0, 128.0), (1200.0, 160.0)] {
		let tester = WidgetTester::new(
			|| {
				View().class("w-full").child(
					WiredMeadow::builder()
						.seed(6)
						.trees(3)
						.rainbow(true)
						.rabbit(true)
						.children(Fragment::new().with(Text("Good morning, garden")))
						.build(),
				)
			},
			width,
			800.0,
		)
		.expect("the screen mounts");
		let surface = tester.surface();
		let root = surface.root().expect("a committed root");
		let meadow = surface.children(root)[0];
		let panel = surface.frame(meadow).expect("a meadow laid out");
		assert!((panel.width - width).abs() < 0.01);

		let words = tester
			.find(&Finder::text("Good morning, garden"))
			.expect("the words");
		let sky = panel.height - (words.frame.y + words.frame.height);
		assert!(sky > hills, "{sky} of sky over {hills} of hills at {width}");

		// All of the scene is decoration, and none of it is in the way.
		for decoration in &surface.children(meadow)[..2] {
			assert_eq!(surface.props(*decoration).aria().hidden, Some(true));
			assert_eq!(
				surface.frame(*decoration).expect("laid out").x.min(0.0),
				0.0
			);
		}
	}
}

#[test]
fn hills_stand_alone_at_the_foot_of_a_page() {
	let tester = mount(|| {
		View()
			.class("w-full")
			.child(WiredHills::builder().seed(17).rainbow(true).build())
	});
	let surface = tester.surface();
	let root = surface.root().expect("a committed root");
	let hills = surface.children(root)[0];
	let frame = surface.frame(hills).expect("hills laid out");
	assert_eq!((frame.width, frame.height), (390.0, 96.0));
	assert_eq!(surface.props(hills).aria().hidden, Some(true));
}

#[test]
fn a_meadow_is_painted_from_its_seed_and_its_theme() {
	let drawings = |seed: i64, theme: Theme| {
		let tester =
			mount(move || View().child(WiredHills::builder().seed(seed).theme(theme).build()));
		let surface = tester.surface();
		let mut pending = vec![surface.root().expect("a committed root")];
		let mut found = Vec::new();
		while let Some(id) = pending.pop() {
			found.extend(surface.props(id).drawing.clone());
			pending.extend(surface.children(id).iter().copied());
		}
		found
	};
	let sunny = Theme::SKRIBBLE;
	assert_eq!(drawings(4, sunny), drawings(4, sunny));
	assert_ne!(drawings(4, sunny), drawings(5, sunny));
	assert_ne!(
		drawings(4, sunny),
		drawings(4, Theme::colorway(Colorway::Berry))
	);
}

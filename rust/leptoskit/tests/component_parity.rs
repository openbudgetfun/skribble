//! Checks `leptoskit_skribble`'s rendered output against the shared component
//! parity fixture in `design/component-parity.json`.
//!
//! The fixture is recorded from Flutter's real widgets by
//! `packages/skribble/test/design/component_parity_test.dart`. This test reads
//! it at runtime from the repository root, so it never ships in the crate.

use std::collections::HashSet;
use std::fs;
use std::path::PathBuf;

use leptoskit::native::Appearance;
use leptoskit::native::Color;
use leptoskit::native::Element;
use leptoskit::native::NativeEvent;
use leptoskit::native::NativeKind;
use leptoskit::native::NativeProps;
use leptoskit::native::PathData;
use leptoskit::native::Stroke;
use leptoskit::native::remember::ScreenState;
use leptoskit::prelude::*;
use leptoskit::reactive::Owner;
use leptoskit::yoga::NodeId;
use leptoskit_skribble::Theme;
use leptoskit_skribble::focus::RING_BAND;
use leptoskit_skribble::focus::RING_GAP;
use leptoskit_skribble::skribble_core::Canvas;
use leptoskit_skribble::skribble_core::Ink;
use leptoskit_skribble::skribble_core::InkDrawing;
use leptoskit_skribble::skribble_core::InkShape;
use leptoskit_skribble::skribble_core::components;
use leptoskit_skribble::skribble_core::components::ButtonVariant;
use leptoskit_skribble::*;
use leptoskit_testing::WidgetTester;
use serde_json::Value;

/// The seed every focus ring is drawn from, which `focus.rs` keeps private.
const RING_SEED: i64 = 7;

/// One rendered component recipe in the fixture's shape.
#[derive(Debug, Clone, PartialEq, Eq)]
struct Recipe {
	outline: Option<String>,
	outline_width: String,
	fill_style: String,
	fill: Option<String>,
	radius: String,
	content: Option<String>,
	gap: Option<String>,
}

#[derive(Debug, Clone)]
struct PathInfo {
	fill: bool,
	stroke: Option<f32>,
	data: PathData,
}

#[derive(Debug, Clone)]
struct VectorInfo {
	color: String,
	paths: Vec<PathInfo>,
}

/// A documented difference between `leptoskit_skribble` and Flutter.
struct KnownDifference {
	case: &'static str,
	property: &'static str,
	current: &'static str,
	reason: &'static str,
}

const KNOWN_DIFFERENCES: &[KnownDifference] = &[
	KnownDifference {
		case: "switch_on",
		property: "radius",
		current: "11.5",
		reason: "Rust draws the switch track as a Capsule (radius 11.5 on its 52x28 canvas); Flutter uses radius 12 on its 60x24 track. Component sizes are out of scope.",
	},
	KnownDifference {
		case: "switch_disabled",
		property: "radius",
		current: "11.5",
		reason: "Rust draws the switch track as a Capsule (radius 11.5 on its 52x28 canvas); Flutter uses radius 12 on its 60x24 track. Component sizes are out of scope.",
	},
];

/// Fixture cases this platform has no component for, with the reason.
const UNSUPPORTED: &[(&str, &str)] = &[(
	"input_disabled",
	"Rust has no disabled input: WiredInput exposes no disabled prop and components::input has no disabled recipe.",
)];

/// Fixture cases checked by `skribble_core`, naming where they are checked.
const CHECKED_ELSEWHERE: &[(&str, &str)] = &[
	(
		"checkbox_solid_on",
		"checked by skribble_core recipes in rust/core/tests/component_parity.rs",
	),
	(
		"checkbox_solid_off",
		"checked by skribble_core recipes in rust/core/tests/component_parity.rs",
	),
	(
		"checkbox_ink_on",
		"checked by skribble_core recipes in rust/core/tests/component_parity.rs",
	),
	(
		"checkbox_ink_off",
		"checked by skribble_core recipes in rust/core/tests/component_parity.rs",
	),
	(
		"checkbox_tinted_on",
		"checked by skribble_core recipes in rust/core/tests/component_parity.rs",
	),
	(
		"checkbox_tinted_solid_on",
		"checked by skribble_core recipes in rust/core/tests/component_parity.rs",
	),
	(
		"radio_solid_on",
		"checked by skribble_core recipes in rust/core/tests/component_parity.rs",
	),
	(
		"radio_ink_on",
		"checked by skribble_core recipes in rust/core/tests/component_parity.rs",
	),
	(
		"radio_tinted_on",
		"checked by skribble_core recipes in rust/core/tests/component_parity.rs",
	),
	(
		"divider",
		"checked by skribble_core recipes in rust/core/tests/component_parity.rs",
	),
	(
		"radio_off",
		"checked by skribble_core recipes in rust/core/tests/component_parity.rs",
	),
	(
		"switch_off",
		"checked by skribble_core recipes in rust/core/tests/component_parity.rs",
	),
	(
		"highlight_underline",
		"checked by skribble_core recipes in rust/core/tests/component_parity.rs",
	),
	(
		"highlight_marker",
		"checked by skribble_core recipes in rust/core/tests/component_parity.rs",
	),
];

struct Checker {
	fixture: Value,
	used: HashSet<(String, String)>,
	checked_cases: HashSet<String>,
	failures: Vec<String>,
}

impl Checker {
	fn new(fixture: Value) -> Self {
		Self {
			fixture,
			used: HashSet::new(),
			checked_cases: HashSet::new(),
			failures: Vec::new(),
		}
	}

	fn check_recipe(&mut self, case: &str, appearance: &str, actual: &Recipe) {
		self.checked_cases.insert(case.to_owned());
		let expected = self.fixture["cases"][case][appearance].clone();
		assert!(
			!expected.is_null(),
			"fixture has no case {case}.{appearance}"
		);
		self.check_field(
			case,
			appearance,
			"outline",
			actual.outline.as_deref(),
			expected["outline"].as_str(),
			true,
		);
		let outline_width = number_value(&expected["outlineWidth"]);
		self.check_field(
			case,
			appearance,
			"outlineWidth",
			Some(&actual.outline_width),
			Some(&outline_width),
			false,
		);
		self.check_field(
			case,
			appearance,
			"fillStyle",
			Some(&actual.fill_style),
			expected["fillStyle"].as_str(),
			false,
		);
		self.check_field(
			case,
			appearance,
			"fill",
			actual.fill.as_deref(),
			expected["fill"].as_str(),
			true,
		);
		let radius = number_value(&expected["radius"]);
		self.check_field(
			case,
			appearance,
			"radius",
			Some(&actual.radius),
			Some(&radius),
			false,
		);
		self.check_field(
			case,
			appearance,
			"content",
			actual.content.as_deref(),
			expected["content"].as_str(),
			true,
		);
		if let Some(gap) = &actual.gap {
			let expected_gap = number_value(&expected["gap"]);
			self.check_field(
				case,
				appearance,
				"gap",
				Some(gap),
				Some(&expected_gap),
				false,
			);
		}
	}

	fn check_field(
		&mut self,
		case: &str,
		appearance: &str,
		property: &str,
		actual: Option<&str>,
		expected: Option<&str>,
		is_color: bool,
	) {
		if let Some(known) = KNOWN_DIFFERENCES
			.iter()
			.find(|known| known.case == case && known.property == property)
		{
			let actual = actual.unwrap_or("null");
			if actual != known.current {
				self.failures.push(format!(
					"{case}.{appearance} ({property}): known difference changed: \
					 platform is {actual}, expected documented current value {} ({})",
					known.current, known.reason,
				));
			}
			if actual == expected.unwrap_or("null") {
				self.failures.push(format!(
					"{case}.{appearance} ({property}): known difference is fixed; \
					 remove it from KNOWN_DIFFERENCES"
				));
			}
			self.used.insert((case.to_owned(), property.to_owned()));
			return;
		}
		match (actual, expected) {
			(Some(actual), Some(expected)) if is_color => {
				if !colors_close(actual, expected) {
					self.failures.push(format!(
						"{case}.{appearance} ({property}): rendered {actual} != fixture {expected}"
					));
				}
			}
			(actual, expected) if actual != expected => {
				self.failures.push(format!(
					"{case}.{appearance} ({property}): rendered {actual:?} != fixture {expected:?}"
				));
			}
			_ => {}
		}
	}

	fn finish(self) {
		for known in KNOWN_DIFFERENCES {
			assert!(
				self.checked_cases.contains(known.case),
				"known difference names unknown or unchecked case {}",
				known.case,
			);
			assert!(
				self.used
					.contains(&(known.case.to_owned(), known.property.to_owned())),
				"known difference {}.{} was never checked",
				known.case,
				known.property,
			);
		}
		let fixture_cases: HashSet<String> = self.fixture["cases"]
			.as_object()
			.expect("fixture cases")
			.keys()
			.cloned()
			.collect();
		for known in KNOWN_DIFFERENCES {
			assert!(
				fixture_cases.contains(known.case),
				"known difference names unknown case {}",
				known.case,
			);
		}
		for (case, _) in UNSUPPORTED {
			assert!(
				fixture_cases.contains(*case),
				"unsupported entry names unknown case {case}",
			);
			assert!(
				!self.checked_cases.contains(*case),
				"case {case} is both checked and unsupported",
			);
		}
		for (case, _) in CHECKED_ELSEWHERE {
			assert!(
				fixture_cases.contains(*case),
				"checked-elsewhere entry names unknown case {case}",
			);
			assert!(
				!self.checked_cases.contains(*case),
				"case {case} is checked here and also listed as checked elsewhere",
			);
		}
		let mut accounted: HashSet<&str> = HashSet::new();
		for case in &self.checked_cases {
			if fixture_cases.contains(case) {
				accounted.insert(case.as_str());
			}
		}
		for known in KNOWN_DIFFERENCES {
			if fixture_cases.contains(known.case) {
				accounted.insert(known.case);
			}
		}
		for (case, _) in UNSUPPORTED {
			accounted.insert(case);
		}
		for (case, _) in CHECKED_ELSEWHERE {
			accounted.insert(case);
		}
		let mut missing: Vec<&String> = fixture_cases
			.iter()
			.filter(|case| !accounted.contains(case.as_str()))
			.collect();
		missing.sort();
		assert!(
			missing.is_empty(),
			"component parity fixture cases are not accounted for as checked, known difference, unsupported, or checked elsewhere: {}",
			missing
				.iter()
				.map(|case| case.as_str())
				.collect::<Vec<_>>()
				.join(", "),
		);
		assert!(
			self.failures.is_empty(),
			"component parity failures:\n{}",
			self.failures.join("\n"),
		);
	}
}

fn main_fixture() -> Value {
	let mut dir = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
	loop {
		let candidate = dir.join("design/component-parity.json");
		if candidate.exists() {
			return serde_json::from_str(
				&fs::read_to_string(&candidate)
					.unwrap_or_else(|error| panic!("read {}: {error}", candidate.display())),
			)
			.expect("valid component parity JSON");
		}
		assert!(
			dir.pop(),
			"could not find design/component-parity.json above {}",
			env!("CARGO_MANIFEST_DIR")
		);
	}
}

fn mount(mut render: impl FnMut() -> Element + 'static, appearance: Appearance) -> WidgetTester {
	WidgetTester::new(
		move || {
			View()
				.class("w-full h-full")
				.with_props(move |props| props.appearance = Some(appearance))
				.child(render())
		},
		390.0,
		844.0,
	)
	.expect("the screen mounts")
}

fn component_root(tester: &WidgetTester) -> NodeId {
	let surface = tester.surface();
	let root = surface.root().expect("a committed root");
	surface.children(root)[0]
}

fn collect_vectors(tester: &WidgetTester, root: NodeId) -> Vec<VectorInfo> {
	let surface = tester.surface();
	let mut vectors = Vec::new();
	let mut pending = vec![root];
	while let Some(id) = pending.pop() {
		if surface.kind(id) == NativeKind::Vector {
			let props = surface.props(id);
			let drawing = props.drawing.as_ref().expect("vector has a drawing");
			let paths = drawing
				.paths()
				.iter()
				.map(|path| PathInfo {
					fill: path.fill_paint().is_some(),
					stroke: path.stroke_style().map(Stroke::width),
					data: path.data().clone(),
				})
				.collect();
			vectors.push(VectorInfo {
				color: color_hex(props.color.expect("vector has a colour")),
				paths,
			});
		}
		let children = surface.children(id);
		for child in children.iter().rev() {
			pending.push(*child);
		}
	}
	vectors
}

fn find_node(
	tester: &WidgetTester,
	root: NodeId,
	predicate: impl Fn(&NativeProps, NativeKind) -> bool,
) -> Option<NodeId> {
	let surface = tester.surface();
	let mut pending = vec![root];
	while let Some(id) = pending.pop() {
		if predicate(surface.props(id), surface.kind(id)) {
			return Some(id);
		}
		for child in surface.children(id).iter().rev() {
			pending.push(*child);
		}
	}
	None
}

/// The recipe of a component drawn by `vectors` over an optional `solid`
/// background, whose outline must be made of exactly the `expected` lines. The
/// other strokes are its hatching.
fn recipe_from_vectors(
	vectors: &[VectorInfo],
	solid: Option<String>,
	content: Option<String>,
	expected: &[PathData],
	expected_radius: &str,
) -> Recipe {
	let (outline, rest): (Vec<_>, Vec<_>) = vectors.iter().partition(|vector| {
		vector
			.paths
			.iter()
			.any(|path| path.stroke.is_some() && expected.contains(&path.data))
	});
	let lines: Vec<&PathInfo> = outline.iter().flat_map(|vector| &vector.paths).collect();
	let traced = lines.len() == expected.len()
		&& expected
			.iter()
			.all(|data| lines.iter().any(|line| line.data == *data));
	let color = outline.first().map(|vector| vector.color.clone());
	assert!(
		outline
			.iter()
			.all(|vector| Some(&vector.color) == color.as_ref()),
		"an outline is one colour"
	);
	// The pen goes over a line again more lightly, so its width is the widest.
	let width = lines
		.iter()
		.filter_map(|line| line.stroke)
		.fold(0.0_f32, f32::max);
	let painted = rest
		.iter()
		.find(|vector| vector.paths.iter().any(|path| path.fill))
		.map(|vector| vector.color.clone());
	let (fill_style, fill) = if let Some(solid) = solid.or(painted) {
		("solid".to_owned(), Some(solid))
	} else if let Some(hatching) = rest.first() {
		("hachure".to_owned(), Some(hatching.color.clone()))
	} else {
		("none".to_owned(), None)
	};
	Recipe {
		outline: color,
		outline_width: number(f64::from(width)),
		fill_style,
		fill,
		radius: if traced {
			expected_radius.to_owned()
		} else {
			"outline geometry mismatch".to_owned()
		},
		content,
		gap: None,
	}
}

/// The flat colour inside the frame that is the first child of `root`, after
/// checking that its corners turn with a line of radius `radius`.
fn solid_fill(tester: &WidgetTester, root: NodeId, radius: f64) -> Option<String> {
	let surface = tester.surface();
	let frame = surface.children(root)[0];
	let first = *surface.children(frame).first()?;
	let props = surface.props(first);
	let fill = color_hex(props.background?);
	assert_eq!(props.corner_radius, Some(radius as f32));
	Some(fill)
}

/// Every line `ink` draws, as one stretched drawing.
fn drawn_lines(ink: &Ink) -> Vec<PathData> {
	parsed(&ink.drawing())
}

/// Every line in the corners and the edges of `ink`'s frame.
fn framed_lines(ink: &Ink) -> Vec<PathData> {
	let frame = ink.frame().expect("a frame");
	assert_eq!(frame.pieces.len(), 8);
	frame
		.pieces
		.iter()
		.flat_map(|piece| parsed(&piece.drawing))
		.collect()
}

fn parsed(drawing: &InkDrawing) -> Vec<PathData> {
	drawing
		.paths
		.iter()
		.map(|path| PathData::parse(&path.data).expect("valid outline path"))
		.collect()
}

fn rounded(canvas: Canvas, radius: f64) -> Ink {
	Ink::outline(
		InkShape::RoundedRectangle { radius },
		canvas,
		1,
		Theme::SKRIBBLE,
	)
}

fn capsule_radius(canvas: Canvas) -> f64 {
	(canvas.height - canvas.inset * 2.0) / 2.0
}

fn drawing_layers(tester: &WidgetTester, root: NodeId) -> Vec<NodeId> {
	let surface = tester.surface();
	let drawing = surface.children(root)[0];
	surface.children(drawing).to_vec()
}

fn check_button_case(
	fixture: &Value,
	checker: &mut Checker,
	appearance: Appearance,
	case: &str,
	render: impl FnMut() -> Element + 'static,
) {
	let key = appearance_name(appearance);
	let radius = fixture_radius(fixture, case, key);
	let tester = mount(render, appearance);
	let root = component_root(&tester);
	let content = color_hex(
		tester
			.surface()
			.props(root)
			.color
			.expect("button label colour"),
	);
	let recipe = recipe_from_vectors(
		&collect_vectors(&tester, root),
		solid_fill(&tester, root, radius),
		Some(content),
		&framed_lines(&rounded(components::BUTTON_CANVAS, radius)),
		&number(radius),
	);
	checker.check_recipe(case, key, &recipe);
}

fn check_checkbox_case(
	fixture: &Value,
	checker: &mut Checker,
	appearance: Appearance,
	case: &str,
	render: impl FnMut() -> Element + 'static,
) {
	let key = appearance_name(appearance);
	let radius = fixture_radius(fixture, case, key);
	let tester = mount(render, appearance);
	let root = component_root(&tester);
	let layers = drawing_layers(&tester, root);
	let main = collect_vectors(&tester, layers[0]);
	let mark = layers.get(2).map(|node| collect_vectors(&tester, *node));
	let content = mark.and_then(|vectors| {
		vectors
			.into_iter()
			.find(|vector| vector.paths.iter().any(|path| path.stroke.is_some()))
			.map(|vector| vector.color)
	});
	let expected = drawn_lines(&rounded(components::MARK_CANVAS, radius));
	let recipe = recipe_from_vectors(&main, None, content, &expected, &number(radius));
	checker.check_recipe(case, key, &recipe);
}

fn check_radio_case(
	fixture: &Value,
	checker: &mut Checker,
	appearance: Appearance,
	case: &str,
	render: impl FnMut() -> Element + 'static,
) {
	let key = appearance_name(appearance);
	let radius = fixture_radius(fixture, case, key);
	let tester = mount(render, appearance);
	let root = component_root(&tester);
	let layers = drawing_layers(&tester, root);
	let main = collect_vectors(&tester, layers[0]);
	let mark = layers.get(2).map(|node| collect_vectors(&tester, *node));
	let content = mark.and_then(|vectors| {
		vectors
			.into_iter()
			.find(|vector| vector.paths.iter().any(|path| path.fill))
			.map(|vector| vector.color)
	});
	let expected = drawn_lines(&Ink::outline(
		InkShape::Ellipse,
		components::MARK_CANVAS,
		1,
		Theme::SKRIBBLE,
	));
	let recipe = recipe_from_vectors(&main, None, content, &expected, &number(radius));
	checker.check_recipe(case, key, &recipe);
}

fn check_switch_case(
	checker: &mut Checker,
	appearance: Appearance,
	case: &str,
	render: impl FnMut() -> Element + 'static,
) {
	let key = appearance_name(appearance);
	let tester = mount(render, appearance);
	let root = component_root(&tester);
	let layers = drawing_layers(&tester, root);
	let main = collect_vectors(&tester, layers[0]);
	let knob = layers.get(2).map(|node| collect_vectors(&tester, *node));
	let content = knob.and_then(|vectors| {
		vectors
			.into_iter()
			.find(|vector| vector.paths.iter().any(|path| path.fill))
			.map(|vector| vector.color)
	});
	let expected = drawn_lines(&Ink::outline(
		InkShape::Capsule,
		components::TRACK_CANVAS,
		1,
		Theme::SKRIBBLE,
	));
	let radius = number(capsule_radius(components::TRACK_CANVAS));
	let recipe = recipe_from_vectors(&main, None, content, &expected, &radius);
	checker.check_recipe(case, key, &recipe);
}

fn fixture_radius(fixture: &Value, case: &str, appearance: &str) -> f64 {
	fixture["cases"][case][appearance]["radius"]
		.as_f64()
		.unwrap_or_else(|| panic!("missing radius for {case}.{appearance}"))
}

fn appearance_name(appearance: Appearance) -> &'static str {
	match appearance {
		Appearance::Light => "light",
		Appearance::Dark => "dark",
		Appearance::System => unreachable!("tests pin light or dark"),
	}
}

fn color_hex(color: Color) -> String {
	let rgb = format!(
		"#{:02x}{:02x}{:02x}",
		color.red(),
		color.green(),
		color.blue()
	);
	if color.alpha() == 0xff {
		rgb
	} else {
		format!("{rgb}{:02x}", color.alpha())
	}
}

fn number(value: f64) -> String {
	if value.fract() == 0.0 {
		format!("{}", value as i64)
	} else {
		format!("{value}")
	}
}

fn number_value(value: &Value) -> String {
	if let Some(integer) = value.as_i64() {
		integer.to_string()
	} else if let Some(float) = value.as_f64() {
		number(float)
	} else {
		panic!("expected a number in fixture, got {value}");
	}
}

fn channels(hex: &str) -> [i16; 4] {
	let hex = hex.strip_prefix('#').expect("hex starts with #");
	let parse =
		|range: std::ops::Range<usize>| i16::from_str_radix(&hex[range], 16).expect("hex channel");
	let alpha = if hex.len() == 8 { parse(6..8) } else { 255 };
	[parse(0..2), parse(2..4), parse(4..6), alpha]
}

fn colors_close(actual: &str, expected: &str) -> bool {
	channels(actual)
		.into_iter()
		.zip(channels(expected))
		.all(|(a, b)| (a - b).abs() <= 1)
}

#[test]
fn rendered_components_match_flutter() {
	let fixture = main_fixture();
	let mut checker = Checker::new(fixture.clone());

	for appearance in [Appearance::Light, Appearance::Dark] {
		let key = appearance_name(appearance);

		// Cards: bare, washed, and hatched.
		for (case, fill_style) in [
			("card_bare", None),
			("card_washed", Some(FillStyle::Solid)),
			("card_hatched", Some(FillStyle::Hachure)),
		] {
			let radius = fixture_radius(&fixture, case, key);
			let tester = mount(
				move || match fill_style {
					Some(fill_style) => WiredCard::builder()
						.fill_style(fill_style)
						.fill(Theme::SKRIBBLE.accent_at(0))
						.children(Fragment::new().with(Text("Card")))
						.build(),
					None => WiredCard::builder()
						.children(Fragment::new().with(Text("Card")))
						.build(),
				},
				appearance,
			);
			let root = component_root(&tester);
			let content = color_hex(
				tester
					.surface()
					.props(root)
					.color
					.expect("card content colour"),
			);
			let recipe = recipe_from_vectors(
				&collect_vectors(&tester, root),
				solid_fill(&tester, root, radius),
				Some(content),
				&framed_lines(&rounded(components::CARD_CANVAS, radius)),
				&number(radius),
			);
			checker.check_recipe(case, key, &recipe);
		}

		// Buttons: primary, outlined, and disabled.
		check_button_case(&fixture, &mut checker, appearance, "button_primary", || {
			WiredButton::builder()
				.label("Save")
				.variant(ButtonVariant::Primary)
				.on_press(|| {})
				.build()
		});
		check_button_case(
			&fixture,
			&mut checker,
			appearance,
			"button_outlined",
			|| {
				WiredButton::builder()
					.label("Cancel")
					.variant(ButtonVariant::Secondary)
					.on_press(|| {})
					.build()
			},
		);
		check_button_case(
			&fixture,
			&mut checker,
			appearance,
			"button_disabled",
			|| {
				WiredButton::builder()
					.label("Save")
					.variant(ButtonVariant::Primary)
					.disabled(true)
					.on_press(|| {})
					.build()
			},
		);

		// Checkboxes: off, on, and disabled.
		check_checkbox_case(&fixture, &mut checker, appearance, "checkbox_off", || {
			WiredCheckbox::builder()
				.label("Check")
				.checked(false)
				.on_toggle(|_: bool| {})
				.build()
		});
		check_checkbox_case(&fixture, &mut checker, appearance, "checkbox_on", || {
			WiredCheckbox::builder()
				.label("Check")
				.checked(true)
				.on_toggle(|_: bool| {})
				.build()
		});
		check_checkbox_case(
			&fixture,
			&mut checker,
			appearance,
			"checkbox_disabled",
			|| {
				WiredCheckbox::builder()
					.label("Check")
					.checked(true)
					.disabled(true)
					.on_toggle(|_: bool| {})
					.build()
			},
		);

		// Radios: on and disabled.
		check_radio_case(&fixture, &mut checker, appearance, "radio_on", || {
			WiredRadio::builder()
				.label("Radio")
				.selected(true)
				.on_select(|| {})
				.build()
		});
		check_radio_case(&fixture, &mut checker, appearance, "radio_disabled", || {
			WiredRadio::builder()
				.label("Radio")
				.selected(true)
				.disabled(true)
				.on_select(|| {})
				.build()
		});

		// Switches: on and disabled.
		check_switch_case(&mut checker, appearance, "switch_on", || {
			WiredSwitch::builder()
				.label("Switch")
				.on(true)
				.on_toggle(|_: bool| {})
				.build()
		});
		check_switch_case(&mut checker, appearance, "switch_disabled", || {
			WiredSwitch::builder()
				.label("Switch")
				.on(true)
				.disabled(true)
				.on_toggle(|_: bool| {})
				.build()
		});

		// Input: idle.
		{
			let case = "input_idle";
			let radius = fixture_radius(&fixture, case, key);
			let tester = mount(
				|| {
					WiredInput::builder()
						.label("Name")
						.value("Ada")
						.on_change(|_: &str| {})
						.build()
				},
				appearance,
			);
			let root = component_root(&tester);
			let field = find_node(&tester, root, |_, kind| kind == NativeKind::TextInput)
				.expect("text input");
			let content = color_hex(
				tester
					.surface()
					.props(field)
					.color
					.expect("input text colour"),
			);
			let recipe = recipe_from_vectors(
				&collect_vectors(&tester, root),
				solid_fill(&tester, root, radius),
				Some(content),
				&framed_lines(&rounded(components::INPUT_CANVAS, radius)),
				&number(radius),
			);
			checker.check_recipe(case, key, &recipe);
		}

		// Input: focused. Focus uses a reactive Show, so mount it with the app
		// state a running app keeps between builds.
		{
			let case = "input_focused";
			let radius = fixture_radius(&fixture, case, key);
			Owner::new().with(|| {
				let state = ScreenState::new();
				state.provide();
				let mut tester = WidgetTester::new(
					move || {
						state.build(|| {
							View()
								.class("w-full h-full")
								.with_props(move |props| props.appearance = Some(appearance))
								.child(
									WiredInput::builder()
										.label("Name")
										.value("Ada")
										.on_change(|_: &str| {})
										.build(),
								)
						})
					},
					390.0,
					844.0,
				)
				.expect("the screen mounts");
				let root = component_root(&tester);
				let field = find_node(&tester, root, |_, kind| kind == NativeKind::TextInput)
					.expect("text input");
				tester.surface().dispatch_event(field, &NativeEvent::Focus);
				tester.pump();
				let field = find_node(&tester, root, |_, kind| kind == NativeKind::TextInput)
					.expect("text input");
				let content = color_hex(
					tester
						.surface()
						.props(field)
						.color
						.expect("input text colour"),
				);
				// The field keeps its own frame; the ring round it is the same one
				// `focus_ring` checks on a button.
				let indicator =
					find_node(&tester, root, |props, _| props.focus_indicator().is_some())
						.expect("focus indicator");
				let ring = collect_vectors(&tester, indicator);
				assert!(!ring.is_empty());
				let mut vectors = collect_vectors(&tester, root);
				// The ring is drawn after the frame, and the text draws none.
				vectors.truncate(vectors.len() - ring.len());
				let recipe = recipe_from_vectors(
					&vectors,
					solid_fill(&tester, root, radius),
					Some(content),
					&framed_lines(&rounded(components::INPUT_CANVAS, radius)),
					&number(radius),
				);
				checker.check_recipe(case, key, &recipe);
			});
		}

		// Progress.
		{
			let case = "progress";
			let radius = fixture_radius(&fixture, case, key);
			let tester = mount(
				|| WiredProgress::builder().label("Up").value(0.5).build(),
				appearance,
			);
			let root = component_root(&tester);
			let [filling, _track] = *tester.surface().children(root) else {
				panic!("the filled part under the track");
			};
			let recipe = recipe_from_vectors(
				&collect_vectors(&tester, root),
				solid_fill(&tester, filling, radius),
				None,
				&framed_lines(&rounded(components::PROGRESS_CANVAS, radius)),
				&number(radius),
			);
			checker.check_recipe(case, key, &recipe);
		}

		// Focus ring on the primary button. Focus uses a reactive Show, so
		// mount it with the app state a running app keeps between builds.
		{
			let case = "focus_ring";
			let radius = fixture_radius(&fixture, case, key);
			Owner::new().with(|| {
				let state = ScreenState::new();
				state.provide();
				let mut tester = WidgetTester::new(
					move || {
						state.build(|| {
							View()
								.class("w-full h-full")
								.with_props(move |props| props.appearance = Some(appearance))
								.child(
									WiredButton::builder()
										.label("Focus")
										.variant(ButtonVariant::Primary)
										.on_press(|| {})
										.build(),
								)
						})
					},
					390.0,
					844.0,
				)
				.expect("the screen mounts");
				let root = component_root(&tester);
				let focusable = find_node(&tester, root, |props, _| props.draws_own_focus())
					.expect("focusable button");
				tester
					.surface()
					.dispatch_event(focusable, &NativeEvent::Focus);
				tester.pump();
				let indicator =
					find_node(&tester, root, |props, _| props.focus_indicator().is_some())
						.expect("focus indicator");
				let surface = tester.surface();
				let mark = surface.children(indicator)[0];
				let [_paper, band, _line] = *surface.children(mark) else {
					panic!("paper, a band of colour, and a line");
				};
				// The band of colour inside the line, turning its corners with it.
				let props = surface.props(band);
				let half_pen = Theme::SKRIBBLE.stroke_width / 2.0;
				assert_eq!(props.border_width, Some(RING_BAND + half_pen));
				assert_eq!(props.corner_radius, Some(radius as f32 + half_pen));
				let band = color_hex(props.border_color.expect("a band colour"));
				let gap = f64::from(RING_GAP) * 2.0;
				let button = components::BUTTON_CANVAS;
				let ring = Ink {
					seed: RING_SEED,
					..rounded(
						Canvas {
							width: button.width + gap,
							height: button.height + gap,
							inset: 0.0,
							..button
						},
						radius,
					)
				};
				let mut recipe = recipe_from_vectors(
					&collect_vectors(&tester, indicator),
					Some(band),
					None,
					&framed_lines(&ring),
					&number(radius),
				);
				let owner = surface.parent(indicator).expect("ring owner");
				let owner_frame = surface.frame(owner).expect("owner frame");
				let ring_frame = surface.frame(indicator).expect("ring frame");
				let gap = -ring_frame.x;
				assert!(
					(ring_frame.y + gap).abs() < 0.01,
					"ring gap y {} vs x {gap}",
					ring_frame.y
				);
				assert!(
					(ring_frame.width - (owner_frame.width + gap * 2.0)).abs() < 0.01,
					"ring width {} vs owner {}",
					ring_frame.width,
					owner_frame.width
				);
				assert!(
					(ring_frame.height - (owner_frame.height + gap * 2.0)).abs() < 0.01,
					"ring height {} vs owner {}",
					ring_frame.height,
					owner_frame.height
				);
				recipe.gap = Some(number(f64::from(gap)));
				checker.check_recipe(case, key, &recipe);
			});
		}
	}

	checker.finish();
}

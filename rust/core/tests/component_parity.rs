//! Checks `skribble_core`'s public component recipes and theme colour maths
//! against the shared parity fixture in `design/component-parity.json`.
//!
//! The fixture is recorded from Flutter's real widgets by
//! `packages/skribble/test/design/component_parity_test.dart`. This test reads
//! it at runtime from the repository root, so it never ships in the crate.

use std::collections::HashSet;
use std::fs;
use std::path::PathBuf;

use serde_json::Value;
use skribble_core::Ink;
use skribble_core::InkShape;
use skribble_core::Theme;
use skribble_core::Tone;
use skribble_core::colorway::Appearance;
use skribble_core::colorway::Colorway;
use skribble_core::colorway::Rgba;
use skribble_core::colorway::mix;
use skribble_core::components;
use skribble_core::components::ButtonVariant;
use skribble_core::components::HighlightKind;
use skribble_core::components::{
	BOX_RADIUS, BUTTON_RADIUS, CARD_RADIUS, CHECKBOX_RADIUS, INPUT_RADIUS,
};

/// One component recipe in the fixture's shape.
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

impl Recipe {
	fn from_ink(ink: &Ink, appearance: Appearance, content: Option<Tone>) -> Self {
		let outline = ink.outline.map(|tone| tone.get(appearance).css_hex());
		let outline_width = if outline.is_some() {
			number(f64::from(ink.theme.stroke_width))
		} else {
			"0".to_owned()
		};
		let (fill_style, fill) = match ink.fill {
			Some(fill) => (
				fill.style.name().to_owned(),
				Some(fill.tone.get(appearance).css_hex()),
			),
			None => ("none".to_owned(), None),
		};
		let radius = match ink.shape {
			InkShape::RoundedRectangle { radius } => number(radius),
			InkShape::Capsule => {
				let inner = ink.canvas.height - ink.canvas.inset * 2.0;
				number(inner / 2.0)
			}
			_ => "0".to_owned(),
		};
		Self {
			outline,
			outline_width,
			fill_style,
			fill,
			radius,
			content: content.map(|tone| tone.get(appearance).css_hex()),
			gap: None,
		}
	}
}

/// A documented difference between Rust and Flutter.
struct KnownDifference {
	case: &'static str,
	property: &'static str,
	current: &'static str,
	reason: &'static str,
}

const KNOWN_DIFFERENCES: &[KnownDifference] = &[
	KnownDifference {
		case: "switch_off",
		property: "radius",
		current: "11.5",
		reason: "Rust draws the switch track as a Capsule (radius 11.5 on its 52x28 canvas); Flutter uses radius 12 on its 60x24 track. Component sizes are out of scope.",
	},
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
	KnownDifference {
		case: "highlight_underline",
		property: "outlineWidth",
		current: "2",
		reason: "Flutter paints underline highlights at twice the theme pen (4 px for the 2 px base pen); Rust draws the underline at the 2 px base pen.",
	},
	KnownDifference {
		case: "sunny.dark",
		property: "tintAt[0]",
		current: "#3a1256",
		reason: "Rust Theme::tint_at uses the lifted WiredPalette.nightTint on night paper; Flutter's WiredThemeData.tintAt uses a plain 30% OKLab mix into night paper.",
	},
	KnownDifference {
		case: "sunny.dark",
		property: "tintAt[1]",
		current: "#1f2163",
		reason: "Rust Theme::tint_at uses the lifted WiredPalette.nightTint on night paper; Flutter's WiredThemeData.tintAt uses a plain 30% OKLab mix into night paper.",
	},
	KnownDifference {
		case: "sunny.dark",
		property: "tintAt[2]",
		current: "#4f1d4c",
		reason: "Rust Theme::tint_at uses the lifted WiredPalette.nightTint on night paper; Flutter's WiredThemeData.tintAt uses a plain 30% OKLab mix into night paper.",
	},
	KnownDifference {
		case: "sunny.dark",
		property: "tintAt[3]",
		current: "#162c52",
		reason: "Rust Theme::tint_at uses the lifted WiredPalette.nightTint on night paper; Flutter's WiredThemeData.tintAt uses a plain 30% OKLab mix into night paper.",
	},
	KnownDifference {
		case: "sunny.dark",
		property: "tintAt[4]",
		current: "#2e0a65",
		reason: "Rust Theme::tint_at uses the lifted WiredPalette.nightTint on night paper; Flutter's WiredThemeData.tintAt uses a plain 30% OKLab mix into night paper.",
	},
	KnownDifference {
		case: "sunny.dark",
		property: "tintAt[5]",
		current: "#541433",
		reason: "Rust Theme::tint_at uses the lifted WiredPalette.nightTint on night paper; Flutter's WiredThemeData.tintAt uses a plain 30% OKLab mix into night paper.",
	},
	KnownDifference {
		case: "berry.dark",
		property: "tintAt[0]",
		current: "#3d0058",
		reason: "Rust Theme::tint_at uses the lifted WiredPalette.nightTint on night paper; Flutter's WiredThemeData.tintAt uses a plain 30% OKLab mix into night paper.",
	},
	KnownDifference {
		case: "berry.dark",
		property: "tintAt[1]",
		current: "#2e0a65",
		reason: "Rust Theme::tint_at uses the lifted WiredPalette.nightTint on night paper; Flutter's WiredThemeData.tintAt uses a plain 30% OKLab mix into night paper.",
	},
	KnownDifference {
		case: "berry.dark",
		property: "tintAt[2]",
		current: "#541433",
		reason: "Rust Theme::tint_at uses the lifted WiredPalette.nightTint on night paper; Flutter's WiredThemeData.tintAt uses a plain 30% OKLab mix into night paper.",
	},
	KnownDifference {
		case: "berry.dark",
		property: "tintAt[3]",
		current: "#192860",
		reason: "Rust Theme::tint_at uses the lifted WiredPalette.nightTint on night paper; Flutter's WiredThemeData.tintAt uses a plain 30% OKLab mix into night paper.",
	},
	KnownDifference {
		case: "berry.dark",
		property: "tintAt[4]",
		current: "#4f1d4c",
		reason: "Rust Theme::tint_at uses the lifted WiredPalette.nightTint on night paper; Flutter's WiredThemeData.tintAt uses a plain 30% OKLab mix into night paper.",
	},
	KnownDifference {
		case: "berry.dark",
		property: "tintAt[5]",
		current: "#162c52",
		reason: "Rust Theme::tint_at uses the lifted WiredPalette.nightTint on night paper; Flutter's WiredThemeData.tintAt uses a plain 30% OKLab mix into night paper.",
	},
	KnownDifference {
		case: "quiet.dark",
		property: "tintAt[0]",
		current: "#20084d",
		reason: "Rust Theme::tint_at uses the lifted WiredPalette.nightTint on night paper; Flutter's WiredThemeData.tintAt uses a plain 30% OKLab mix into night paper.",
	},
	KnownDifference {
		case: "quiet.dark",
		property: "tintAt[1]",
		current: "#20084d",
		reason: "Rust Theme::tint_at uses the lifted WiredPalette.nightTint on night paper; Flutter's WiredThemeData.tintAt uses a plain 30% OKLab mix into night paper.",
	},
	KnownDifference {
		case: "quiet.dark",
		property: "tintAt[2]",
		current: "#20084d",
		reason: "Rust Theme::tint_at uses the lifted WiredPalette.nightTint on night paper; Flutter's WiredThemeData.tintAt uses a plain 30% OKLab mix into night paper.",
	},
	KnownDifference {
		case: "quiet.dark",
		property: "tintAt[3]",
		current: "#20084d",
		reason: "Rust Theme::tint_at uses the lifted WiredPalette.nightTint on night paper; Flutter's WiredThemeData.tintAt uses a plain 30% OKLab mix into night paper.",
	},
	KnownDifference {
		case: "quiet.dark",
		property: "tintAt[4]",
		current: "#20084d",
		reason: "Rust Theme::tint_at uses the lifted WiredPalette.nightTint on night paper; Flutter's WiredThemeData.tintAt uses a plain 30% OKLab mix into night paper.",
	},
	KnownDifference {
		case: "quiet.dark",
		property: "tintAt[5]",
		current: "#20084d",
		reason: "Rust Theme::tint_at uses the lifted WiredPalette.nightTint on night paper; Flutter's WiredThemeData.tintAt uses a plain 30% OKLab mix into night paper.",
	},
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

	fn check_recipe(&mut self, case: &str, appearance: Appearance, actual: &Recipe) {
		self.checked_cases.insert(case.to_owned());
		let key = appearance_name(appearance);
		let expected = self.fixture["cases"][case][key].clone();
		assert!(!expected.is_null(), "fixture has no case {case}.{key}");
		let outline = expected["outline"].as_str().map(str::to_owned);
		let outline_width = number_value(&expected["outlineWidth"]);
		let fill_style = expected["fillStyle"].as_str().map(str::to_owned);
		let fill = expected["fill"].as_str().map(str::to_owned);
		let radius = number_value(&expected["radius"]);
		let content = expected["content"].as_str().map(str::to_owned);
		let gap = expected["gap"].as_f64().map(number);
		self.check_field(
			case,
			appearance,
			"outline",
			actual.outline.as_deref(),
			outline.as_deref(),
			true,
		);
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
			fill_style.as_deref(),
			false,
		);
		self.check_field(
			case,
			appearance,
			"fill",
			actual.fill.as_deref(),
			fill.as_deref(),
			true,
		);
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
			content.as_deref(),
			true,
		);
		if let (Some(gap), Some(expected_gap)) = (&actual.gap, gap) {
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
		appearance: Appearance,
		property: &str,
		actual: Option<&str>,
		expected: Option<&str>,
		is_color: bool,
	) {
		let known = KNOWN_DIFFERENCES
			.iter()
			.find(|known| known.case == case && known.property == property);
		if let Some(known) = known {
			let actual = actual.unwrap_or("null");
			if actual != known.current {
				self.failures.push(format!(
					"{case}.{} ({property}): known difference changed: \
					 platform is {actual}, expected documented current value {} \
					 ({})",
					appearance_name(appearance),
					known.current,
					known.reason,
				));
			}
			if actual == expected.unwrap_or("null") {
				self.failures.push(format!(
					"{case}.{} ({property}): known difference is fixed; \
					 remove it from KNOWN_DIFFERENCES",
					appearance_name(appearance),
				));
			}
			self.used.insert((case.to_owned(), property.to_owned()));
			return;
		}
		match (actual, expected) {
			(Some(actual), Some(expected)) if is_color => {
				if !colors_close(actual, expected) {
					self.failures.push(format!(
						"{case}.{} ({property}): Rust {actual} != fixture {expected}",
						appearance_name(appearance),
					));
				}
			}
			(actual, expected) if actual != expected => {
				self.failures.push(format!(
					"{case}.{} ({property}): Rust {:?} != fixture {:?}",
					appearance_name(appearance),
					actual,
					expected,
				));
			}
			_ => {}
		}
	}

	fn check_color_value(&mut self, case: &str, property: &str, actual: &str, expected: &str) {
		self.checked_cases.insert(case.to_owned());
		if let Some(known) = KNOWN_DIFFERENCES
			.iter()
			.find(|known| known.case == case && known.property == property)
		{
			if !colors_close(actual, known.current) {
				self.failures.push(format!(
					"{case}.{property}: known difference changed: platform is \
					 {actual}, expected documented current value {} ({})",
					known.current, known.reason,
				));
			}
			if colors_close(actual, expected) {
				self.failures.push(format!(
					"{case}.{property}: known difference is fixed; remove it \
					 from KNOWN_DIFFERENCES"
				));
			}
			self.used.insert((case.to_owned(), property.to_owned()));
			return;
		}
		if !colors_close(actual, expected) {
			self.failures.push(format!(
				"{case}.{property}: Rust {actual} != fixture {expected}"
			));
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
			env!("CARGO_MANIFEST_DIR"),
		);
	}
}

#[test]
fn component_recipes_and_theme_match_flutter() {
	let fixture = main_fixture();
	let mut checker = Checker::new(fixture);
	let theme = Theme::SKRIBBLE;

	for appearance in Appearance::ALL {
		// Cards.
		let bare = components::card(1, skribble_core::FillStyle::None, None, theme);
		checker.check_recipe(
			"card_bare",
			appearance,
			&Recipe::from_ink(&bare, appearance, Some(bare.content_tone())),
		);
		let wash = theme.accent_at(0);
		let washed = components::card(1, skribble_core::FillStyle::Solid, Some(wash), theme);
		checker.check_recipe(
			"card_washed",
			appearance,
			&Recipe::from_ink(&washed, appearance, Some(washed.content_tone())),
		);
		let hatched = components::card(1, skribble_core::FillStyle::Hachure, Some(wash), theme);
		checker.check_recipe(
			"card_hatched",
			appearance,
			&Recipe::from_ink(&hatched, appearance, Some(hatched.content_tone())),
		);
		assert_eq!(CARD_RADIUS, 16.0);
		assert_eq!(BOX_RADIUS, 12.0);

		// Divider.
		let divider = components::divider(1, theme);
		checker.check_recipe(
			"divider",
			appearance,
			&Recipe::from_ink(&divider, appearance, None),
		);

		// Buttons.
		let primary = components::button(ButtonVariant::Primary, 1, theme);
		checker.check_recipe(
			"button_primary",
			appearance,
			&Recipe::from_ink(&primary, appearance, Some(primary.content_tone())),
		);
		let outlined = components::button(ButtonVariant::Secondary, 1, theme);
		checker.check_recipe(
			"button_outlined",
			appearance,
			&Recipe::from_ink(&outlined, appearance, Some(outlined.content_tone())),
		);
		assert_eq!(BUTTON_RADIUS, 10.0);
		check_disabled_button(&mut checker, appearance, theme);

		// Input.
		let input = components::input(1, theme);
		checker.check_recipe(
			"input_idle",
			appearance,
			&Recipe::from_ink(&input, appearance, Some(input.content_tone())),
		);
		assert_eq!(INPUT_RADIUS, 12.0);
		check_input_focus_and_disabled(&mut checker, appearance, theme);

		// Checkbox.
		let off = components::checkbox(false, 1, theme);
		checker.check_recipe(
			"checkbox_off",
			appearance,
			&Recipe::from_ink(&off.square, appearance, None),
		);
		let on = components::checkbox(true, 1, theme);
		let tick = on.tick.expect("a tick");
		checker.check_recipe(
			"checkbox_on",
			appearance,
			&Recipe::from_ink(&on.square, appearance, tick.outline),
		);
		assert_eq!(CHECKBOX_RADIUS, 6.0);
		check_disabled_toggle(
			&mut checker,
			appearance,
			"checkbox_disabled",
			theme.muted_ink(),
			Some(theme.muted_ink()),
			&on.square,
			theme,
		);

		// Radio.
		let unselected = components::radio(false, 1, theme);
		checker.check_recipe(
			"radio_off",
			appearance,
			&Recipe::from_ink(&unselected.ring, appearance, None),
		);
		let selected = components::radio(true, 1, theme);
		let dot = selected.dot.expect("a dot");
		checker.check_recipe(
			"radio_on",
			appearance,
			&Recipe::from_ink(&selected.ring, appearance, dot.fill.map(|fill| fill.tone)),
		);
		check_disabled_toggle(
			&mut checker,
			appearance,
			"radio_disabled",
			theme.muted_ink(),
			Some(theme.muted_ink()),
			&selected.ring,
			theme,
		);

		// Switch.
		let switch_off = components::switch(false, 1, theme);
		checker.check_recipe(
			"switch_off",
			appearance,
			&Recipe::from_ink(
				&switch_off.track,
				appearance,
				switch_off.knob.fill.map(|fill| fill.tone),
			),
		);
		let switch_on = components::switch(true, 1, theme);
		checker.check_recipe(
			"switch_on",
			appearance,
			&Recipe::from_ink(
				&switch_on.track,
				appearance,
				switch_on.knob.fill.map(|fill| fill.tone),
			),
		);
		check_disabled_toggle(
			&mut checker,
			appearance,
			"switch_disabled",
			theme.muted_ink(),
			Some(theme.paper()),
			&switch_on.track,
			theme,
		);

		// Progress.
		let progress = components::progress(0.5, 1, theme);
		let filling = progress.filling.expect("a filling");
		let mut progress_recipe = Recipe::from_ink(&progress.track, appearance, None);
		progress_recipe.fill_style = "solid".to_owned();
		progress_recipe.fill = filling.fill.map(|fill| fill.tone.get(appearance).css_hex());
		checker.check_recipe("progress", appearance, &progress_recipe);

		// Highlights.
		let underline = components::highlight(HighlightKind::Underline, None, 1, theme);
		checker.check_recipe(
			"highlight_underline",
			appearance,
			&Recipe::from_ink(&underline.ink, appearance, Some(underline.text)),
		);
		let marker = components::highlight(HighlightKind::Marker, None, 1, theme);
		checker.check_recipe(
			"highlight_marker",
			appearance,
			&Recipe::from_ink(&marker.ink, appearance, Some(marker.text)),
		);
	}

	// Colourway samples: tintAt, mix, and onColor for sunny, berry, and quiet.
	for (name, colorway) in [
		("sunny", Colorway::Sunny),
		("berry", Colorway::Berry),
		("quiet", Colorway::Quiet),
	] {
		let theme = Theme::colorway(colorway);
		for appearance in Appearance::ALL {
			let key = appearance_name(appearance);
			let expected = checker.fixture["colorways"][name][key].clone();
			let colorway_case = format!("{name}.{key}");
			for index in 0..6 {
				let actual = theme.tint_at(index).get(appearance).css_hex();
				let expected = expected["tintAt"][index].as_str().expect("tintAt hex");
				checker.check_color_value(
					&colorway_case,
					&format!("tintAt[{index}]"),
					&actual,
					expected,
				);
			}
			let paper = theme.paper().get(appearance);
			let accent = theme.accent().get(appearance);
			let marker = theme.marker().get(appearance);
			let active = theme.active().get(appearance);
			let wash0 = theme.accent_at(0).get(appearance);
			for (sample, actual) in [
				("accentIntoFill30", mix(accent, paper, 0.3)),
				("markerIntoFill46", mix(marker, paper, 0.46)),
				("activeIntoFill70", mix(active, paper, 0.7)),
				("wash0IntoFill85", mix(wash0, paper, 0.85)),
			] {
				checker.check_color_value(
					&colorway_case,
					&format!("mix.{sample}"),
					&actual.css_hex(),
					expected["mix"][sample].as_str().expect("mix hex"),
				);
			}
			for (sample, tone) in [
				("marker", theme.marker()),
				("accent", theme.accent()),
				("active", theme.active()),
			] {
				checker.check_color_value(
					&colorway_case,
					&format!("onColor.{sample}"),
					&theme.on(tone).get(appearance).css_hex(),
					expected["onColor"][sample].as_str().expect("onColor hex"),
				);
			}
			for index in 0..6 {
				checker.check_color_value(
					&colorway_case,
					&format!("onColor.wash{index}"),
					&theme.on(theme.accent_at(index)).get(appearance).css_hex(),
					expected["onColor"][format!("wash{index}")]
						.as_str()
						.expect("onColor wash hex"),
				);
			}
		}
	}

	checker.finish();
}

fn check_disabled_button(checker: &mut Checker, appearance: Appearance, theme: Theme) {
	let paper = theme.paper();
	let accent = theme.accent();
	let fill = Tone {
		light: mix(accent.light, paper.light, 0.3),
		dark: mix(accent.dark, paper.dark, 0.3),
	};
	let label = theme.on(fill);
	let label = Tone {
		light: Rgba {
			alpha: 0xbf,
			..label.light
		},
		dark: Rgba {
			alpha: 0xbf,
			..label.dark
		},
	};
	let recipe = Recipe {
		outline: Some(theme.disabled_border().get(appearance).css_hex()),
		outline_width: number(f64::from(theme.stroke_width)),
		fill_style: "solid".to_owned(),
		fill: Some(fill.get(appearance).css_hex()),
		radius: number(BUTTON_RADIUS),
		content: Some(label.get(appearance).css_hex()),
		gap: None,
	};
	checker.check_recipe("button_disabled", appearance, &recipe);
}

fn check_input_focus_and_disabled(checker: &mut Checker, appearance: Appearance, theme: Theme) {
	let control_width = components::input(1, theme).theme.stroke_width;
	let focused = Recipe {
		outline: Some(theme.ink().get(appearance).css_hex()),
		outline_width: number(f64::from(theme.stroke_width)),
		fill_style: "none".to_owned(),
		fill: None,
		radius: number(INPUT_RADIUS),
		content: Some(theme.ink().get(appearance).css_hex()),
		gap: None,
	};
	checker.check_recipe("input_focused", appearance, &focused);
	let disabled = Recipe {
		outline: Some(theme.disabled_border().get(appearance).css_hex()),
		outline_width: number(f64::from(control_width)),
		fill_style: "none".to_owned(),
		fill: None,
		radius: number(INPUT_RADIUS),
		content: Some(theme.ink().get(appearance).css_hex()),
		gap: None,
	};
	checker.check_recipe("input_disabled", appearance, &disabled);
}

fn check_disabled_toggle(
	checker: &mut Checker,
	appearance: Appearance,
	case: &str,
	outline: Tone,
	content: Option<Tone>,
	base: &Ink,
	_theme: Theme,
) {
	let recipe = Recipe {
		outline: Some(outline.get(appearance).css_hex()),
		outline_width: number(f64::from(base.theme.stroke_width)),
		fill_style: "none".to_owned(),
		fill: None,
		radius: match base.shape {
			InkShape::RoundedRectangle { radius } => number(radius),
			InkShape::Capsule => number((base.canvas.height - base.canvas.inset * 2.0) / 2.0),
			_ => "0".to_owned(),
		},
		content: content.map(|tone| tone.get(appearance).css_hex()),
		gap: None,
	};
	checker.check_recipe(case, appearance, &recipe);
}

fn appearance_name(appearance: Appearance) -> &'static str {
	match appearance {
		Appearance::Light => "light",
		Appearance::Dark => "dark",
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

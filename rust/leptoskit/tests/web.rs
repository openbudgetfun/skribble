//! What the components server-render on the web, where leptoskit draws their
//! ink as inline SVG.

use leptoskit::prelude::*;
use leptoskit_skribble::Theme;
use leptoskit_skribble::*;
use leptoskit_web::render_element_to_string;

fn html(element: Element) -> String {
	render_element_to_string(element)
}

/// A frame is drawn by four corners and four edges.
const FRAME: usize = 8;

/// Every inline ink drawing in `html`, as its `<svg>` markup.
fn ink_svgs(html: &str) -> Vec<&str> {
	html.match_indices("<svg ")
		.map(|(start, _)| {
			let end = start + html[start..].find("</svg>").expect("a closed svg") + 6;
			&html[start..end]
		})
		.collect()
}

#[test]
fn a_button_is_a_real_button_with_decorative_ink() {
	let html = html(WiredButton::builder().label("Save").on_press(|| {}).build());
	assert!(html.contains("<button"), "{html}");
	assert!(html.contains("aria-label=\"Save\""), "{html}");

	let svgs = ink_svgs(&html);
	assert_eq!(svgs.len(), FRAME, "an outline: {html}");
	for svg in &svgs {
		assert!(svg.contains("aria-hidden=\"true\""), "{svg}");
		assert!(svg.contains("stroke=\"currentColor\""), "{svg}");
	}
	let stretched = svgs
		.iter()
		.filter(|svg| svg.contains("preserveAspectRatio=\"none\""));
	assert_eq!(stretched.count(), 4, "only the edges stretch: {html}");
	assert!(
		html.contains("bg-[#fb6a50]"),
		"the primary button is filled with the tomato accent: {html}"
	);
}

#[test]
fn ink_follows_dark_mode_through_its_text_colour() {
	let html = html(
		WiredBox::builder()
			.children(Fragment::new().with(Text("Box")))
			.build(),
	);
	assert!(ink_svgs(&html)[0].contains("currentColor"), "{html}");
	// The box's text and its ink both keep the full indigo ink and paper ink.
	assert_eq!(html.matches("text-[#2a1a40]").count(), 1 + FRAME, "{html}");
	assert!(
		html.contains("dark:text-[#ffffff]"),
		"paper ink on night: {html}"
	);
	assert!(
		!html.contains("text-[#958ea3]"),
		"boxes keep full ink: {html}"
	);
}

/// Whether `html` carries `light` in the light appearance and `dark` at night,
/// as the two sorted Tailwind classes `text-[#…]` and `dark:text-[#…]`.
fn has_tone(html: &str, light: &str, dark: &str) -> bool {
	html.contains(&format!("text-[{light}]")) && html.contains(&format!("dark:text-[{dark}]"))
}

#[test]
fn cards_and_dividers_soften_to_the_surface_tone() {
	for html in [
		html(
			WiredCard::builder()
				.children(Fragment::new().with(Text("Card")))
				.build(),
		),
		html(WiredDivider::builder().build()),
	] {
		assert!(
			has_tone(&html, "#958ea3", "#77768b"),
			"46% ink passes 3:1 on both papers: {html}"
		);
	}
}

#[test]
fn buttons_keep_primary_ink_and_use_softened_disabled_styling() {
	let primary = html(WiredButton::builder().label("Save").on_press(|| {}).build());
	assert_eq!(
		primary.matches("text-[#2a1a40]").count(),
		1 + FRAME,
		"the label and outline keep full ink: {primary}"
	);
	assert!(primary.contains("dark:text-[#ffffff]"), "{primary}");
	assert!(!primary.contains("text-[#45385b]"), "{primary}");

	let secondary = html(
		WiredButton::builder()
			.label("Cancel")
			.variant(ButtonVariant::Secondary)
			.on_press(|| {})
			.build(),
	);
	assert!(
		has_tone(&secondary, "#45385b", "#d7d7de"),
		"85% ink outline: {secondary}"
	);

	let disabled_primary = html(
		WiredButton::builder()
			.label("Saving")
			.disabled(true)
			.on_press(|| {})
			.build(),
	);
	assert!(disabled_primary.contains("disabled"), "{disabled_primary}");
	assert!(
		has_tone(&disabled_primary, "#958ea3", "#77768b"),
		"46% disabled outline: {disabled_primary}"
	);
	assert!(
		!disabled_primary.contains("#fb6a50"),
		"no accent wash: {disabled_primary}"
	);
	assert!(
		has_tone(&disabled_primary, "#6c5984", "#bcb1d3"),
		"muted label: {disabled_primary}"
	);
	assert!(
		!disabled_primary.contains("opacity-50"),
		"{disabled_primary}"
	);

	let disabled_secondary = html(
		WiredButton::builder()
			.label("Later")
			.variant(ButtonVariant::Secondary)
			.disabled(true)
			.on_press(|| {})
			.build(),
	);
	assert!(
		disabled_secondary.contains("disabled"),
		"{disabled_secondary}"
	);
	assert!(
		has_tone(&disabled_secondary, "#958ea3", "#77768b"),
		"46% disabled outline: {disabled_secondary}"
	);
	assert!(
		has_tone(&disabled_secondary, "#6c5984", "#bcb1d3"),
		"muted label: {disabled_secondary}"
	);
	assert!(
		!disabled_secondary.contains("opacity-50"),
		"{disabled_secondary}"
	);
}

#[test]
fn idle_toggles_soften_and_disabled_toggles_use_muted_content() {
	for idle in [
		html(
			WiredCheckbox::builder()
				.label("Email")
				.checked(false)
				.on_toggle(|_: bool| {})
				.build(),
		),
		html(
			WiredRadio::builder()
				.label("Pencil")
				.selected(false)
				.on_select(|| {})
				.build(),
		),
		html(
			WiredSwitch::builder()
				.label("Dark paper")
				.on(false)
				.on_toggle(|_: bool| {})
				.build(),
		),
	] {
		assert!(
			has_tone(&idle, "#635876", "#b1b0bd"),
			"70% ink idle outline: {idle}"
		);
	}

	for disabled in [
		html(
			WiredCheckbox::builder()
				.label("Email")
				.checked(true)
				.disabled(true)
				.on_toggle(|_: bool| {})
				.build(),
		),
		html(
			WiredRadio::builder()
				.label("Pencil")
				.selected(true)
				.disabled(true)
				.on_select(|| {})
				.build(),
		),
		html(
			WiredSwitch::builder()
				.label("Dark paper")
				.on(true)
				.disabled(true)
				.on_toggle(|_: bool| {})
				.build(),
		),
	] {
		assert!(
			has_tone(&disabled, "#6c5984", "#bcb1d3"),
			"muted outline and mark: {disabled}"
		);
		assert!(
			!disabled.contains("text-[#958ea3]") && !disabled.contains("text-[#77768b]"),
			"disabled toggles do not use the 46% button outline: {disabled}"
		);
		assert!(
			!disabled.contains("text-[#60ccfc]"),
			"disabled toggles keep no active wash: {disabled}"
		);
		assert!(!disabled.contains("opacity-50"), "{disabled}");
	}
}

#[test]
fn the_page_is_clean_paper_and_an_indigo_night() {
	let html = html(
		SkribblePage::builder()
			.children(Fragment::new().with(Text("Hi")))
			.build(),
	);
	assert!(
		html.contains(&format!("bg-[{}]", Theme::SKRIBBLE.light.paper.css_hex())),
		"{html}"
	);
	assert!(html.contains("dark:bg-[#181232]"), "{html}");
}

#[test]
fn a_primary_label_flips_to_dark_on_the_accent_at_night() {
	let html = html(WiredButton::builder().label("Go").on_press(|| {}).build());
	assert!(
		html.contains("text-[#2a1a40]") && html.contains("dark:text-[#181232]"),
		"indigo on tomato by day, night on tomato after dark: {html}"
	);
}

#[test]
fn a_marker_runs_past_the_words_it_covers() {
	let html = html(
		WiredHighlight::builder()
			.kind(HighlightKind::Marker)
			.children(Fragment::new().with(Text("Hi")))
			.build(),
	);
	assert!(html.contains("-left-1.5"), "{html}");
	assert!(html.contains("-right-1.5"), "{html}");
}

#[test]
fn marks_use_the_sunshine_marker_and_controls_use_the_sky_active_colour() {
	for element in [
		WiredHighlight::builder()
			.kind(HighlightKind::Marker)
			.children(Fragment::new().with(Text("Hi")))
			.build(),
		WiredBox::builder()
			.fill_style(FillStyle::Hachure)
			.children(Fragment::new().with(Text("Box")))
			.build(),
	] {
		let html = html(element);
		assert!(html.contains("text-[#fadb2c]"), "{html}");
	}
	for element in [
		WiredCheckbox::builder()
			.label("Check")
			.checked(true)
			.on_toggle(|_: bool| {})
			.build(),
		WiredRadio::builder()
			.label("Radio")
			.selected(true)
			.on_select(|| {})
			.build(),
		WiredSwitch::builder()
			.label("On")
			.on(true)
			.on_toggle(|_: bool| {})
			.build(),
	] {
		let html = html(element);
		assert!(html.contains("text-[#60ccfc]"), "{html}");
	}
	let progress = html(WiredProgress::builder().label("Half").value(0.5).build());
	assert!(progress.contains("bg-[#60ccfc]"), "{progress}");
}

#[test]
fn colour_coded_cards_take_their_wash_and_readable_ink() {
	let theme = Theme::SKRIBBLE;
	let washes: Vec<String> = (0..6)
		.map(|index| {
			html(
				WiredCard::builder()
					.seed(index as i64)
					.fill_style(FillStyle::Solid)
					.fill(theme.accent_at(index))
					.children(Fragment::new().with(Text("Card")))
					.build(),
			)
		})
		.collect();
	for (index, html) in washes.iter().enumerate() {
		let wash = theme.accent_at(index).light;
		let hex = format!("bg-[#{:02x}{:02x}{:02x}]", wash.red, wash.green, wash.blue);
		assert!(
			html.contains(&hex),
			"card {index} is washed with {hex}: {html}"
		);
		assert!(
			html.contains("dark:text-[#181232]"),
			"dark labels on a vivid wash at night: {html}"
		);
	}
}

#[test]
fn another_colourway_recolours_every_component() {
	let theme = Theme::colorway(Colorway::Ocean);
	let html = html(
		WiredButton::builder()
			.label("Dive")
			.on_press(|| {})
			.theme(theme)
			.build(),
	);
	assert!(html.contains("bg-[#5497fa]"), "a cobalt primary: {html}");
	let html = self::html(
		WiredHighlight::builder()
			.kind(HighlightKind::Marker)
			.theme(theme)
			.children(Fragment::new().with(Text("Sea")))
			.build(),
	);
	assert!(html.contains("text-[#4fe2ee]"), "an aqua marker: {html}");
}

#[test]
fn controls_render_their_aria_roles_and_states() {
	let html = html(
		View()
			.child(
				WiredCheckbox::builder()
					.label("Email me")
					.checked(true)
					.on_toggle(|_: bool| {})
					.build()
					.into_view(),
			)
			.child(
				WiredSwitch::builder()
					.label("Dark paper")
					.on(false)
					.on_toggle(|_: bool| {})
					.build()
					.into_view(),
			)
			.child(
				WiredRadio::builder()
					.label("Pencil")
					.selected(true)
					.on_select(|| {})
					.build()
					.into_view(),
			)
			.child(
				WiredProgress::builder()
					.label("Uploading")
					.value(0.25)
					.build()
					.into_view(),
			),
	);
	for expected in [
		"role=\"checkbox\"",
		"role=\"switch\"",
		"role=\"radio\"",
		"aria-checked=\"true\"",
		"aria-checked=\"false\"",
		"role=\"progressbar\"",
		"aria-valuenow=\"25\"",
	] {
		assert!(html.contains(expected), "missing {expected} in {html}");
	}
}

#[test]
fn a_ticked_checkbox_draws_the_active_fill_and_tick_as_ink() {
	let unticked = html(
		WiredCheckbox::builder()
			.label("A")
			.checked(false)
			.on_toggle(|_: bool| {})
			.build(),
	);
	let ticked = html(
		WiredCheckbox::builder()
			.label("A")
			.checked(true)
			.on_toggle(|_: bool| {})
			.build(),
	);
	assert_eq!(
		ink_svgs(&unticked).len(),
		2,
		"paper and square outline: {unticked}"
	);
	let svgs = ink_svgs(&ticked);
	assert_eq!(
		svgs.len(),
		3,
		"active fill, square outline, and tick: {ticked}"
	);
	assert!(svgs[0].contains("fill=\"currentColor\""), "{}", svgs[0]);
	assert!(ticked.contains("text-[#60ccfc]"), "active fill: {ticked}");
	assert!(
		has_tone(&ticked, "#2a1a40", "#181232"),
		"tick uses on_active: {ticked}"
	);
	assert!(!ticked.contains('✓'));
}

#[test]
fn a_selected_radio_fills_active_with_an_on_active_dot() {
	let unselected = html(
		WiredRadio::builder()
			.label("Pencil")
			.selected(false)
			.on_select(|| {})
			.build(),
	);
	let selected = html(
		WiredRadio::builder()
			.label("Pencil")
			.selected(true)
			.on_select(|| {})
			.build(),
	);
	assert_eq!(
		ink_svgs(&unselected).len(),
		2,
		"paper and ring outline: {unselected}"
	);
	let svgs = ink_svgs(&selected);
	assert_eq!(
		svgs.len(),
		3,
		"active fill, ring outline, and dot: {selected}"
	);
	assert!(svgs[0].contains("fill=\"currentColor\""), "{}", svgs[0]);
	assert!(
		selected.contains("text-[#60ccfc]"),
		"active fill: {selected}"
	);
	assert!(
		has_tone(&selected, "#2a1a40", "#181232"),
		"dot uses on_active: {selected}"
	);
}

#[test]
fn a_sketch_keeps_its_own_size_and_pen_ink() {
	let html = html(
		Sketch::builder()
			.width(120.0)
			.height(60.0)
			.shapes(vec![
				Shape::curve([(4.0, 50.0), (40.0, 10.0), (116.0, 12.0)]).with_arrowhead(),
			])
			.label("An arrow")
			.build(),
	);
	assert!(html.contains("aria-label=\"An arrow\""), "{html}");
	let svg = ink_svgs(&html)[0];
	assert!(svg.contains("viewBox=\"0 0 120 60\""), "{svg}");
	// Pen ink is filled outlines rather than strokes, drawn at its own size.
	assert!(svg.contains("fill=\"currentColor\""), "{svg}");
	assert!(!svg.contains("preserveAspectRatio=\"none\""), "{svg}");
}

#[test]
fn server_rendering_is_byte_stable() {
	let screen = || {
		SkribblePage::builder()
			.class("gap-4 p-4")
			.children(
				Fragment::new()
					.with(
						WiredCard::builder()
							.seed(3)
							.fill_style(FillStyle::Hachure)
							.children(Fragment::new().with(Text("Card")))
							.build(),
					)
					.with(
						WiredButton::builder()
							.label("Go")
							.seed(4)
							.on_press(|| {})
							.build(),
					)
					.with(WiredDivider::builder().seed(5).build()),
			)
			.build()
	};
	assert_eq!(html(screen()), html(screen()));
}

#[test]
fn progress_fills_solid_at_its_share_of_the_track() {
	let quarter = html(WiredProgress::builder().label("Upload").value(0.25).build());
	// The filling is flat colour under the track's line.
	assert_eq!(ink_svgs(&quarter).len(), FRAME, "a track: {quarter}");
	assert!(quarter.contains("width:25%"), "{quarter}");
	let filling = quarter.find("bg-[#60ccfc] ").expect("a sky filling");
	assert!(
		filling < quarter.find("<svg ").expect("a track"),
		"{quarter}"
	);

	let empty = html(WiredProgress::builder().label("Upload").value(0.0).build());
	assert!(!empty.contains("bg-[#60ccfc]"), "{empty}");
}

#[test]
fn the_browser_draws_no_focus_outline_and_the_frame_draws_its_own() {
	let field = html(
		WiredInput::builder()
			.label("Email")
			.value("")
			.on_change(|_: &str| {})
			.build(),
	);
	let input = &field[field.find("<input").expect("a real input")..];
	let input = &input[..input.find('>').expect("a closed tag")];
	assert!(input.contains("data-lk-focus-ring=\"drawn\""), "{input}");
	assert!(
		field.contains("data-lk-focus-indicator=\"focused\""),
		"the frame holds the outline that shows while the field is focused: {field}"
	);
	assert!(
		field.contains("[data-lk-focus-ring=drawn]") && field.contains("outline:none!important"),
		"the page turns the browser's outline off: {field}"
	);

	let button = html(WiredButton::builder().label("Save").on_press(|| {}).build());
	let tag = &button[button.find("<button").expect("a real button")..];
	let tag = &tag[..tag.find('>').expect("a closed tag")];
	assert!(tag.contains("data-lk-focus-ring=\"drawn\""), "{tag}");
	assert!(
		button.contains("data-lk-focus-indicator=\"focus-visible\""),
		"a click leaves no ring; keyboard focus shows one: {button}"
	);
}

#[test]
fn glass_blurs_what_is_behind_it_on_the_web() {
	let html = html(
		WiredGlass::builder()
			.children(Fragment::new().with(Text("Weekend")))
			.build(),
	);
	assert!(
		html.contains("backdrop-filter:blur(12px) saturate(1.7);"),
		"{html}"
	);
	assert!(
		html.contains("-webkit-backdrop-filter:blur(12px) saturate(1.7);"),
		"{html}"
	);
	let svgs = ink_svgs(&html);
	assert_eq!(svgs.len(), 3, "a rim and two glints: {html}");
	for svg in &svgs {
		assert!(svg.contains("aria-hidden=\"true\""), "{svg}");
	}
	assert!(html.contains("Weekend"), "{html}");
}

#[test]
fn a_meadow_paints_a_day_and_a_night_behind_its_words() {
	let html = html(
		WiredMeadow::builder()
			.seed(6)
			.rabbit(true)
			.children(Fragment::new().with(Heading(1, "Good morning")))
			.build(),
	);
	assert!(html.contains("dark:hidden"), "a day: {html}");
	assert!(html.contains("dark:flex h-full hidden"), "a night: {html}");
	assert!(html.contains("<h1"), "{html}");
	for svg in ink_svgs(&html) {
		assert!(svg.contains("aria-hidden=\"true\""), "{svg}");
	}
	let hills = "preserveAspectRatio=\"xMidYMax slice\"";
	assert!(html.contains(hills), "the hills stand on the foot: {html}");
}

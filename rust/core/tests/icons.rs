//! The Lucide icons carried over from the Flutter catalog.

#![cfg(feature = "icons-lucide")]

use skribble_core::InkPaint;
use skribble_core::Theme;
use skribble_core::colorway::Appearance;
use skribble_core::icons::lucide;

#[test]
fn names_every_icon_once_in_order() {
	assert_eq!(lucide::NAMES.len(), 2056);
	assert!(lucide::NAMES.windows(2).all(|pair| pair[0] < pair[1]));
	for name in lucide::NAMES {
		let icon = lucide::by_name(name).expect("every listed name resolves");
		assert_eq!(icon.name, *name);
		assert!(!icon.paths.is_empty(), "{name} has paths");
		assert!((icon.width - 24.0).abs() < f32::EPSILON);
	}
}

#[test]
fn looks_up_constants_by_name() {
	assert_eq!(lucide::by_name("house"), Some(&lucide::HOUSE));
	assert_eq!(
		lucide::by_name("arrow-down-0-1"),
		Some(&lucide::ARROW_DOWN_0_1)
	);
	assert_eq!(
		lucide::by_name("arrow-down-01"),
		Some(&lucide::ARROW_DOWN_01)
	);
	assert_eq!(lucide::by_name("not-an-icon"), None);
}

#[test]
fn draws_strokes_in_the_given_tone() {
	let ink = Theme::SKRIBBLE.ink();
	let drawing = lucide::HOUSE.drawing(ink);
	assert_eq!(drawing.paths.len(), lucide::HOUSE.paths.len());
	assert!(drawing.paths.iter().all(|path| path.paint
		== InkPaint::Stroke {
			tone: ink,
			width: 2.0
		}));
	assert!(drawing.to_svg(Appearance::Dark).contains("<path"));

	let thin = lucide::HOUSE.drawing_with_stroke(ink, 1.0);
	assert!(thin.paths.iter().all(|path| path.paint
		== InkPaint::Stroke {
			tone: ink,
			width: 1.0
		}));
}

#[test]
fn fills_the_paths_lucide_fills() {
	let ink = Theme::SKRIBBLE.ink();
	let scatter = lucide::CHART_SCATTER.drawing(ink);
	assert!(
		scatter
			.paths
			.iter()
			.any(|path| path.paint == InkPaint::Fill(ink))
	);
}

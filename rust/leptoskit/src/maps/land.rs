//! The land under a map, drawn once for every camera close by.

use std::cell::RefCell;
use std::sync::Arc;

use leptoskit::native::Drawing;
use leptoskit::native::Element;
use leptoskit::prelude::*;
use leptoskit::yoga::Dimension;
use leptoskit::yoga::PositionType;
use skribble_core::maps::Basemap;
use skribble_core::maps::BasemapSheet;
use skribble_core::maps::Camera;
use skribble_core::maps::PIN_HEIGHT;
use skribble_core::maps::PIN_LABEL_GAP;
use skribble_core::maps::PIN_LABEL_WIDTH;
use skribble_core::maps::PIN_WIDTH;
use skribble_core::maps::basemap_drawing;
use skribble_core::maps::basemap_labels;
use skribble_core::maps::pin_origin;

use super::MapPin;
use crate::Theme;
use crate::ink::build_runs;
use crate::ink::layer_from_runs;
use crate::ink::tone_class;

/// How many sheets to keep: each side of a zoom step for two maps.
const KEPT: usize = 4;

struct Sheet {
	/// Held, so no other land can take its address.
	land: Arc<Basemap>,
	camera: Camera,
	size: (f32, f32),
	theme: Theme,
	runs: Arc<[(String, Drawing)]>,
}

thread_local! {
	static SHEETS: RefCell<Vec<Sheet>> = const { RefCell::new(Vec::new()) };
}

/// The land, laid under a `width` by `height` map that shows `camera`.
pub(crate) fn sheet(
	land: &Arc<Basemap>,
	camera: Camera,
	width: f32,
	height: f32,
	theme: Theme,
) -> Element {
	let sheet = BasemapSheet::new(camera, width, height);
	// The ink covers its parent, so the parent is what reaches past the map.
	let ink = layer_from_runs(&runs(land, &sheet, theme));
	View().aria_hidden(true).child(ink).with_style(|style| {
		style.position = PositionType::Absolute;
		style.width = Dimension::Points(sheet.size.0 * sheet.scale);
		style.height = Dimension::Points(sheet.size.1 * sheet.scale);
		style.inset.left = Dimension::Points(sheet.offset.0);
		style.inset.top = Dimension::Points(sheet.offset.1);
	})
}

fn runs(land: &Arc<Basemap>, sheet: &BasemapSheet, theme: Theme) -> Arc<[(String, Drawing)]> {
	SHEETS.with_borrow_mut(|sheets| {
		let same = |kept: &Sheet| {
			Arc::ptr_eq(&kept.land, land)
				&& kept.camera == sheet.camera
				&& kept.size == sheet.size
				&& kept.theme == theme
		};
		if let Some(at) = sheets.iter().position(same) {
			// The one used last goes last.
			let kept = sheets.remove(at);
			let runs = Arc::clone(&kept.runs);
			sheets.push(kept);
			return runs;
		}
		let (width, height) = sheet.size;
		let runs = build_runs(&basemap_drawing(sheet.camera, width, height, land, theme));
		if sheets.len() == KEPT {
			sheets.remove(0);
		}
		sheets.push(Sheet {
			land: Arc::clone(land),
			camera: sheet.camera,
			size: sheet.size,
			theme,
			runs: Arc::clone(&runs),
		});
		runs
	})
}

/// The names of the land that fit between `pins`.
pub(crate) fn names(
	land: &Basemap,
	camera: Camera,
	width: f32,
	height: f32,
	pins: &[MapPin],
	theme: Theme,
) -> Vec<Element> {
	/// The height of a pin's label.
	const LABEL: f32 = 18.0;
	/// Room for the widest letters of one.
	const LETTER: f32 = 7.6;
	let mut taken: Vec<[f32; 4]> = Vec::new();
	for pin in pins {
		let Some((left, top)) = pin_origin(camera, pin.position, width, height) else {
			continue;
		};
		let point = top + PIN_HEIGHT;
		taken.push([left, top, left + PIN_WIDTH, point]);
		if !pin.label.is_empty() {
			let middle = left + PIN_WIDTH / 2.0;
			let written = pin.label.chars().count() as f32 * LETTER;
			let reach = written.min(PIN_LABEL_WIDTH) / 2.0;
			let bottom = point + PIN_LABEL_GAP + LABEL;
			taken.push([middle - reach, point, middle + reach, bottom]);
		}
	}
	basemap_labels(camera, width, height, land, &taken)
		.into_iter()
		.map(|label| {
			let (wide, tall) = label.size;
			let text = if label.large {
				"text-sm font-bold"
			} else {
				"text-xs"
			};
			View()
				.class("items-center justify-center")
				.child(
					Text(label.name)
						.class("leading-tight text-center")
						.class(text)
						.class(tone_class("text", theme.ink())),
				)
				.with_style(|style| {
					style.position = PositionType::Absolute;
					style.width = Dimension::Points(wide);
					style.height = Dimension::Points(tall);
					style.inset.left = Dimension::Points(label.center.0 - wide / 2.0);
					style.inset.top = Dimension::Points(label.center.1 - tall / 2.0);
				})
		})
		.collect()
}

//! Outline colours for the built-in pens, resolved separately for day and night.

use skribble_core::Ink;
use skribble_core::Palette;
use skribble_core::Theme;
use skribble_core::Tone;
use skribble_core::colorway::Rgba;

/// How much ink a surface or disabled outline mixes into its paper.
const SURFACE_WEIGHT: f64 = 0.46;
/// The readable ink mixed into paper for idle controls.
const CONTROL_WEIGHT: f64 = 0.7;
/// The readable ink mixed into paper for outline-only secondary buttons.
const SECONDARY_WEIGHT: f64 = 0.85;
/// How much of a disabled filled button's accent stays in its paper wash.
const DISABLED_FILL_WEIGHT: f64 = 0.3;
/// How opaque a disabled filled button's label is.
const DISABLED_LABEL_ALPHA: f64 = 0.75;

pub(crate) fn surface(ink: Ink) -> Ink {
	let wash = ink
		.fill
		.filter(|_| ink.is_solid())
		.map_or(ink.theme.paper(), |fill| fill.tone);
	ink.outlined(surface_tone(ink.theme, wash))
}

pub(crate) fn surface_tone(theme: Theme, wash: Tone) -> Tone {
	border(theme, wash, SURFACE_WEIGHT)
}

/// The softened outline of a disabled control, on paper.
pub(crate) fn disabled_tone(theme: Theme) -> Tone {
	border(theme, theme.paper(), SURFACE_WEIGHT)
}

/// The outline of a toggle: full ink when checked, selected, or on; the idle
/// control tone otherwise; and muted ink when disabled, following Flutter's
/// checkbox disabled policy.
pub(crate) fn toggle(theme: Theme, active: bool, disabled: bool) -> Tone {
	if disabled {
		theme.muted_ink()
	} else if active {
		theme.ink()
	} else {
		control(theme, None, false)
	}
}

/// The pale paper wash of a disabled filled button: 30% of `wash` mixed into
/// paper in `OKLab`.
pub(crate) fn disabled_fill(theme: Theme, wash: Tone) -> Tone {
	Tone {
		light: mix(wash.light, theme.light.paper, DISABLED_FILL_WEIGHT),
		dark: mix(wash.dark, theme.dark.paper, DISABLED_FILL_WEIGHT),
	}
}

/// The label of a disabled filled button: the readable ink on its pale wash,
/// at 75% opacity.
pub(crate) fn disabled_filled_label(theme: Theme) -> Tone {
	let fill = disabled_fill(theme, theme.accent());
	let alpha = (DISABLED_LABEL_ALPHA * 255.0).round() as u8;
	let label = |palette: Palette, fill: Rgba| {
		let chosen = if fill.contrast(palette.ink) >= fill.contrast(palette.paper) {
			palette.ink
		} else {
			palette.paper
		};
		Rgba { alpha, ..chosen }
	};
	Tone {
		light: label(theme.light, fill.light),
		dark: label(theme.dark, fill.dark),
	}
}

pub(crate) fn control(
	theme: Theme,
	variant: Option<skribble_core::components::ButtonVariant>,
	disabled: bool,
) -> Tone {
	if disabled {
		return disabled_tone(theme);
	}
	match variant {
		Some(skribble_core::components::ButtonVariant::Primary) => theme.ink(),
		Some(skribble_core::components::ButtonVariant::Secondary) => {
			border(theme, theme.paper(), SECONDARY_WEIGHT)
		}
		None => border(theme, theme.paper(), CONTROL_WEIGHT),
	}
}

fn border(theme: Theme, wash: Tone, weight: f64) -> Tone {
	let resolve = |palette: Palette, default: Palette, wash: Rgba| {
		if palette.ink != default.ink {
			return palette.ink;
		}
		let base = over_paper(wash, palette.paper);
		mix(palette.on(base), base, weight)
	};
	Tone {
		light: resolve(theme.light, Palette::LIGHT, wash.light),
		dark: resolve(theme.dark, Palette::DARK, wash.dark),
	}
}

fn over_paper(wash: Rgba, paper: Rgba) -> Rgba {
	let alpha = f64::from(wash.alpha) / 255.0;
	let blend = |top: u8, bottom: u8| {
		(f64::from(top) * alpha + f64::from(bottom) * (1.0 - alpha)).round() as u8
	};
	Rgba::new(
		blend(wash.red, paper.red),
		blend(wash.green, paper.green),
		blend(wash.blue, paper.blue),
		255,
	)
}

// `OKLab` is a linear transform of cube-root LMS. Interpolating here cancels
// the forward and inverse transforms without changing the blend.
fn cones(color: Rgba) -> [f64; 3] {
	let [red, green, blue] = [color.red, color.green, color.blue].map(|value| {
		let c = f64::from(value) / 255.0;
		if c <= 0.04045 {
			c / 12.92
		} else {
			((c + 0.055) / 1.055).powf(2.4)
		}
	});
	[
		0.412_221_470_8 * red + 0.536_332_536_3 * green + 0.051_445_992_9 * blue,
		0.211_903_498_2 * red + 0.680_699_545_1 * green + 0.107_396_956_6 * blue,
		0.088_302_461_9 * red + 0.281_718_837_6 * green + 0.629_978_700_5 * blue,
	]
	.map(f64::cbrt)
}

fn mix(ink: Rgba, base: Rgba, weight: f64) -> Rgba {
	let pen = cones(ink);
	let surface = cones(base);
	let [long, medium, short] =
		[0, 1, 2].map(|i| (pen[i] * weight + surface[i] * (1.0 - weight)).powi(3));
	let channel = |c: f64| {
		let value = if c <= 0.003_130_8 {
			c * 12.92
		} else {
			1.055 * c.powf(1.0 / 2.4) - 0.055
		};
		(value.clamp(0.0, 1.0) * 255.0).round() as u8
	};
	Rgba::new(
		channel(4.076_741_662_1 * long - 3.307_711_591_3 * medium + 0.230_969_929_2 * short),
		channel(-1.268_438_004_6 * long + 2.609_757_401_1 * medium - 0.341_319_396_5 * short),
		channel(-0.004_196_086_3 * long - 0.703_418_614_7 * medium + 1.707_614_701 * short),
		255,
	)
}

#[cfg(test)]
mod tests {
	use super::*;
	use skribble_core::FillStyle;
	use skribble_core::colorway::Appearance;
	use skribble_core::components;
	use skribble_core::components::ButtonVariant;

	#[test]
	fn outlines_follow_the_wash_in_both_appearances() {
		let theme = Theme::SKRIBBLE;
		let wash = Tone::fixed(Rgba::hex(0x60_cc_fc));
		let card = components::card(1, FillStyle::Solid, Some(wash), theme);
		let edge = Tone {
			light: Rgba::hex(0x4e_75_a0),
			dark: Rgba::hex(0x41_70_99),
		};
		assert_eq!(surface(card), card.outlined(edge));
		let patterned = card.filled(FillStyle::Hachure, wash);
		let paper = Tone {
			light: Rgba::hex(0x95_8e_a3),
			dark: Rgba::hex(0x77_76_8b),
		};
		assert_eq!(surface(patterned), patterned.outlined(paper));
		assert_eq!(control(theme, Some(ButtonVariant::Secondary), true), paper);
	}

	#[test]
	fn controls_keep_their_hierarchy_and_custom_ink() {
		let mut theme = Theme::SKRIBBLE;
		let idle = Tone {
			light: Rgba::hex(0x63_58_76),
			dark: Rgba::hex(0xb1_b0_bd),
		};
		let secondary = Tone {
			light: Rgba::hex(0x45_38_5b),
			dark: Rgba::hex(0xd7_d7_de),
		};
		assert_eq!(control(theme, None, false), idle);
		assert_eq!(
			control(theme, Some(ButtonVariant::Primary), false),
			theme.ink()
		);
		assert_eq!(
			control(theme, Some(ButtonVariant::Primary), false).light,
			Rgba::hex(0x2a_1a_40)
		);
		assert_eq!(
			control(theme, Some(ButtonVariant::Primary), false).dark,
			Rgba::hex(0xff_ff_ff)
		);
		assert_eq!(
			control(theme, Some(ButtonVariant::Secondary), false),
			secondary
		);
		assert_eq!(
			control(theme, Some(ButtonVariant::Secondary), false).light,
			mix(theme.light.ink, theme.light.paper, 0.85)
		);
		theme.light.ink = Rgba::hex(0x12_34_56);
		assert_eq!(control(theme, None, false).light, theme.light.ink);
		assert_eq!(surface_tone(theme, theme.marker()).light, theme.light.ink);
	}

	#[test]
	fn surface_tones_read_against_paper_and_disabled_outlines_match_them() {
		let theme = Theme::SKRIBBLE;
		let surface = surface_tone(theme, theme.paper());
		assert_eq!(surface.light, Rgba::hex(0x95_8e_a3));
		assert_eq!(surface.dark, Rgba::hex(0x77_76_8b));
		assert_eq!(disabled_tone(theme), surface);
		for appearance in Appearance::ALL {
			let paper = theme.paper().get(appearance);
			let edge = surface.get(appearance);
			let ratio = edge.contrast(paper);
			assert!(ratio >= 3.0, "{appearance:?}: {ratio}");
		}
	}

	#[test]
	fn toggles_keep_full_ink_when_active_and_soften_when_idle_or_disabled() {
		let theme = Theme::SKRIBBLE;
		assert_eq!(toggle(theme, false, false).light, Rgba::hex(0x63_58_76));
		assert_eq!(toggle(theme, true, false), theme.ink());
		assert_eq!(toggle(theme, false, true), theme.muted_ink());
		assert_eq!(toggle(theme, true, true), theme.muted_ink());
		assert_eq!(toggle(theme, false, true).light, Rgba::hex(0x6c_59_84));
		assert_eq!(toggle(theme, true, true).dark, Rgba::hex(0xbc_b1_d3));
	}

	#[test]
	fn disabled_filled_buttons_mix_their_wash_and_soften_their_label() {
		let theme = Theme::SKRIBBLE;
		let fill = disabled_fill(theme, theme.accent());
		assert_eq!(fill.light, mix(theme.light.accent, theme.light.paper, 0.3));
		assert_eq!(fill.dark, mix(theme.dark.accent, theme.dark.paper, 0.3));
		let label = disabled_filled_label(theme);
		assert_eq!(label.light, Rgba::new(0x2a, 0x1a, 0x40, 0xbf));
		assert_eq!(label.dark, Rgba::new(0xff, 0xff, 0xff, 0xbf));
	}
}

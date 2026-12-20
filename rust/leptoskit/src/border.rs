//! Outline colours for the built-in pens, resolved separately for day and night.

use skribble_core::Ink;
use skribble_core::Palette;
use skribble_core::Theme;
use skribble_core::Tone;
use skribble_core::colorway::Rgba;

pub(crate) fn surface(ink: Ink) -> Ink {
	let wash = ink
		.fill
		.filter(|_| ink.is_solid())
		.map_or(ink.theme.paper(), |fill| fill.tone);
	ink.outlined(surface_tone(ink.theme, wash))
}

pub(crate) fn surface_tone(theme: Theme, wash: Tone) -> Tone {
	border(theme, wash, 0.4)
}

pub(crate) fn control(
	theme: Theme,
	variant: Option<skribble_core::components::ButtonVariant>,
	disabled: bool,
) -> Tone {
	border(
		theme,
		theme.paper(),
		if disabled {
			0.4
		} else if variant == Some(skribble_core::components::ButtonVariant::Secondary) {
			0.85
		} else {
			0.7
		},
	)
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

// OKLab is a linear transform of cube-root LMS. Interpolating here cancels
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
	use skribble_core::components;
	use skribble_core::components::ButtonVariant;

	#[test]
	fn outlines_follow_the_wash_in_both_appearances() {
		let theme = Theme::SKRIBBLE;
		let wash = Tone::fixed(Rgba::hex(0x60_cc_fc));
		let card = components::card(1, FillStyle::Solid, Some(wash), theme);
		let edge = Tone {
			light: Rgba::hex(0x51_80_ac),
			dark: Rgba::hex(0x45_7b_a5),
		};
		assert_eq!(surface(card), card.outlined(edge));
		let patterned = card.filled(FillStyle::Hachure, wash);
		let paper = Tone {
			light: Rgba::hex(0xa2_9c_af),
			dark: Rgba::hex(0x69_68_7f),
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
		assert_eq!(control(theme, None, false), idle);
		assert_eq!(control(theme, Some(ButtonVariant::Primary), false), idle);
		assert_eq!(
			control(theme, Some(ButtonVariant::Secondary), false).light,
			mix(theme.light.ink, theme.light.paper, 0.85)
		);
		theme.light.ink = Rgba::hex(0x12_34_56);
		assert_eq!(control(theme, None, false).light, theme.light.ink);
		assert_eq!(surface_tone(theme, theme.marker()).light, theme.light.ink);
	}
}

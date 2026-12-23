//! The colours, line weight, and wobble everything draws with.

use crate::colorway::Appearance;
use crate::colorway::Colorway;
use crate::colorway::ROUGHNESS;
use crate::colorway::Rgba;
use crate::colorway::STROKE_WIDTH;
use crate::colorway::alpha_blend;
use crate::colorway::hue;
use crate::colorway::mix;
use crate::colorway::nearest_hue;
use crate::colorway::night_tint;
use crate::colorway::readable_on;
use crate::tokens;

/// The colours of one appearance, light or dark.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Palette {
	/// Outlines, running text, and pen marks.
	pub ink: Rgba,
	/// The page behind everything.
	pub paper: Rgba,
	/// Disabled labels.
	pub muted_ink: Rgba,
	/// Errors, such as invalid inputs and error messages.
	pub error: Rgba,
	/// The highlighter under selected things: marker highlights and default
	/// box fills.
	pub marker: Rgba,
	/// The fill of the one primary action on a screen.
	pub accent: Rgba,
	/// The fill of switched-on and filled controls: switch tracks and
	/// progress fills.
	pub active: Rgba,
	/// The washes for colour-coding cards, chips, and series, in order.
	/// Never empty.
	pub washes: &'static [Rgba],
}

impl Palette {
	/// `colorway` in `appearance`: indigo ink on clean paper, or paper ink on
	/// a deep indigo night, with the colourway's marker, accent, active
	/// colour, and washes.
	pub const fn colorway(colorway: Colorway, appearance: Appearance) -> Self {
		Self {
			ink: appearance.ink(),
			paper: appearance.paper(),
			muted_ink: appearance.muted_ink(),
			error: appearance.error(),
			marker: colorway.marker(appearance),
			accent: colorway.accent(appearance),
			active: colorway.active(appearance),
			washes: colorway.washes(appearance),
		}
	}

	/// skribble's light palette: the sunny colourway on clean paper.
	pub const LIGHT: Self = Self::colorway(Colorway::Sunny, Appearance::Light);

	/// skribble's dark palette: the sunny colourway on a deep indigo night.
	pub const DARK: Self = Self::colorway(Colorway::Sunny, Appearance::Dark);

	/// The wash for item `index`, cycling through [`Self::washes`].
	pub const fn wash(&self, index: usize) -> Rgba {
		self.washes[index % self.washes.len()]
	}

	/// Whichever of this palette's ink and paper reads better on
	/// `background`.
	pub fn on(&self, background: Rgba) -> Rgba {
		readable_on(background, self.ink, self.paper)
	}

	/// Whether the paper is dark, so tints are lifted rather than mixed.
	pub(crate) fn is_night(&self) -> bool {
		self.paper.luminance() < 0.2
	}

	/// A soft tint of `wash` on this palette's paper, for a large surface.
	///
	/// On light paper this mixes 38% of the wash into the paper in `OKLab`. On
	/// dark paper it is Flutter's `WiredPalette.nightTint`: a 24% mix with
	/// 1.8× chroma lift and warm-hue remapping, so a tinted surface stays
	/// colourful while light ink keeps its contrast.
	pub fn tint(&self, wash: Rgba) -> Rgba {
		if self.is_night() {
			night_tint(wash, self.paper, tokens::NIGHT_TINT_AMOUNT)
		} else {
			mix(wash, self.paper, tokens::TINT_AMOUNT)
		}
	}
}

/// One colour role in both appearances.
///
/// Everything paints with tones rather than single colours so it follows dark
/// mode. A renderer picks the side that matches the host's appearance: on the
/// web a `prefers-color-scheme` rule or a `dark:` class, and on native
/// platforms the system appearance.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct Tone {
	/// The colour in the light appearance.
	pub light: Rgba,
	/// The colour in the dark appearance.
	pub dark: Rgba,
}

impl Tone {
	/// The same colour in both appearances.
	pub const fn fixed(color: Rgba) -> Self {
		Self {
			light: color,
			dark: color,
		}
	}

	/// `color` in the light appearance and nothing in the dark one, for a part
	/// of a drawing that only shows by day.
	pub const fn by_day(color: Rgba) -> Self {
		Self {
			light: color,
			dark: Rgba::CLEAR,
		}
	}

	/// `color` in the dark appearance and nothing in the light one, for a part
	/// of a drawing that only shows by night.
	pub const fn by_night(color: Rgba) -> Self {
		Self {
			light: Rgba::CLEAR,
			dark: color,
		}
	}

	/// The colour in `appearance`.
	pub const fn get(self, appearance: Appearance) -> Rgba {
		match appearance {
			Appearance::Light => self.light,
			Appearance::Dark => self.dark,
		}
	}

	/// Whether both appearances use the same colour.
	pub fn is_fixed(self) -> bool {
		self.light == self.dark
	}
}

impl From<Rgba> for Tone {
	fn from(color: Rgba) -> Self {
		Self::fixed(color)
	}
}

/// How skribble draws: its colours, line weight, and wobble.
///
/// Start from a colourway, [`Theme::SKRIBBLE`] (the sunny one) or
/// [`Theme::colorway`], and replace the parts you need:
///
/// ```
/// use skribble_core::Palette;
/// use skribble_core::Theme;
/// use skribble_core::colorway::Colorway;
/// use skribble_core::colorway::swatch;
///
/// pub const MINTY: Theme = Theme {
/// 	light: Palette {
/// 		accent: swatch::MINT,
/// 		..Palette::LIGHT
/// 	},
/// 	..Theme::SKRIBBLE
/// };
/// assert_eq!(MINTY.stroke_width, 2.0);
/// assert_eq!(Theme::colorway(Colorway::Ocean).accent().light, swatch::COBALT);
/// ```
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Theme {
	/// The colours in the light appearance.
	pub light: Palette,
	/// The colours in the dark appearance.
	pub dark: Palette,
	/// Outline width, in logical pixels, at every size.
	pub stroke_width: f32,
	/// How far the hand wanders from a straight line; zero is ruler-straight.
	pub roughness: f64,
}

impl Theme {
	/// `colorway` in both appearances, with skribble's default pen.
	pub const fn colorway(colorway: Colorway) -> Self {
		Self {
			light: Palette::colorway(colorway, Appearance::Light),
			dark: Palette::colorway(colorway, Appearance::Dark),
			stroke_width: STROKE_WIDTH,
			roughness: ROUGHNESS,
		}
	}

	/// skribble's own look: the sunny colourway.
	pub const SKRIBBLE: Self = Self::colorway(Colorway::Sunny);

	/// The palette for `appearance`.
	pub const fn palette(&self, appearance: Appearance) -> &Palette {
		match appearance {
			Appearance::Light => &self.light,
			Appearance::Dark => &self.dark,
		}
	}

	/// The ink tone, for outlines and running text.
	pub const fn ink(&self) -> Tone {
		Tone {
			light: self.light.ink,
			dark: self.dark.ink,
		}
	}

	/// The paper tone, behind everything.
	pub const fn paper(&self) -> Tone {
		Tone {
			light: self.light.paper,
			dark: self.dark.paper,
		}
	}

	/// The muted ink tone, for disabled labels.
	pub const fn muted_ink(&self) -> Tone {
		Tone {
			light: self.light.muted_ink,
			dark: self.dark.muted_ink,
		}
	}

	/// The error tone: cherry red on light paper and glowing cherry on night.
	pub const fn error(&self) -> Tone {
		Tone {
			light: self.light.error,
			dark: self.dark.error,
		}
	}

	/// The marker tone, the highlighter under selected things.
	pub const fn marker(&self) -> Tone {
		Tone {
			light: self.light.marker,
			dark: self.dark.marker,
		}
	}

	/// The accent tone, for the one primary action on a screen.
	pub const fn accent(&self) -> Tone {
		Tone {
			light: self.light.accent,
			dark: self.dark.accent,
		}
	}

	/// The active tone, for switched-on and filled controls.
	pub const fn active(&self) -> Tone {
		Tone {
			light: self.light.active,
			dark: self.dark.active,
		}
	}

	/// The wash for item `index`, cycling through the colourway's washes, so
	/// five cards get five colours.
	pub const fn accent_at(&self, index: usize) -> Tone {
		Tone {
			light: self.light.wash(index),
			dark: self.dark.wash(index),
		}
	}

	/// The theme's own colour nearest in hue to `color`, for a drawing that
	/// needs a yellow sun or a green leaf whatever colourway it is in. It looks
	/// through the washes, the marker, the accent, and the active colour, as
	/// Flutter's `WiredThemeData.accentLike` does.
	///
	/// ```
	/// use skribble_core::Theme;
	/// use skribble_core::colorway::Rgba;
	/// use skribble_core::colorway::swatch;
	///
	/// let sea_green = Rgba::hex(0x2e_8b_57);
	/// let leaf = Theme::SKRIBBLE.accent_like(sea_green);
	/// assert_eq!(leaf.light, swatch::MINT);
	/// ```
	pub fn accent_like(&self, color: Rgba) -> Tone {
		let hue = hue(color);
		let nearest = |palette: &Palette| {
			let mut washes = palette.washes.to_vec();
			washes.extend([palette.marker, palette.accent, palette.active]);
			nearest_hue(&washes, hue)
		};
		Tone {
			light: nearest(&self.light),
			dark: nearest(&self.dark),
		}
	}

	/// A soft tint of [`Self::accent_at`] for large surfaces such as page
	/// sections, panels, and banners, matching Flutter's
	/// `WiredThemeData.tintAt`. [`Self::tint`] says how it is mixed.
	pub fn tint_at(&self, index: usize) -> Tone {
		self.tint(self.accent_at(index))
	}

	/// A soft tint of any `wash` for a large surface, mixed into the paper of
	/// each appearance by [`Palette::tint`].
	pub fn tint(&self, wash: Tone) -> Tone {
		Tone {
			light: self.light.tint(wash.light),
			dark: self.dark.tint(wash.dark),
		}
	}

	/// Quiet ink for rules, cards, and other surfaces: 46% of the readable ink
	/// mixed into `wash` (or paper when `wash` is `None`) in `OKLab`, matching
	/// Flutter's `WiredThemeData.surfaceBorderColor`. In the dark appearance
	/// the rim is always light, so a colourful card glows on night paper.
	///
	/// Custom ink colours (different from Notebook's default ink in that
	/// appearance) stay at full strength.
	pub fn surface_border(&self, wash: Option<Tone>) -> Tone {
		self.surface_border_with(wash, tokens::OUTLINE_SURFACE)
	}

	fn surface_border_with(&self, wash: Option<Tone>, weight: f64) -> Tone {
		let resolve = |palette: Palette, appearance: Appearance, wash: Option<Rgba>| {
			if palette.ink != appearance.ink() {
				return palette.ink;
			}
			let base = match wash {
				Some(wash) => alpha_blend(wash, palette.paper),
				None => palette.paper,
			};
			// On night paper a coloured surface keeps a light rim. A darker
			// one would melt into the page and leave the wash looking nibbled.
			let ink = if appearance == Appearance::Dark {
				palette.ink
			} else {
				palette.on(base)
			};
			mix(ink, base, weight)
		};
		Tone {
			light: resolve(self.light, Appearance::Light, wash.map(|tone| tone.light)),
			dark: resolve(self.dark, Appearance::Dark, wash.map(|tone| tone.dark)),
		}
	}

	/// A stronger outline for idle controls (fields and unselected toggles):
	/// 70% ink mixed into paper in `OKLab`, matching Flutter's
	/// `WiredThemeData.controlBorderColor`.
	///
	/// Focus, selection, and primary actions keep the full [`Self::ink`].
	/// Custom ink colours stay at full strength.
	pub fn control_border(&self) -> Tone {
		let resolve = |palette: Palette, appearance: Appearance| {
			if palette.ink != appearance.ink() {
				return palette.ink;
			}
			mix(palette.ink, palette.paper, tokens::OUTLINE_CONTROL)
		};
		Tone {
			light: resolve(self.light, Appearance::Light),
			dark: resolve(self.dark, Appearance::Dark),
		}
	}

	/// Opaque softened ink for enabled secondary/outlined buttons: 85% ink
	/// mixed into paper in `OKLab`, matching Flutter's
	/// `WiredThemeData.outlinedButtonBorderColor`.
	///
	/// Custom ink colours stay at full strength.
	pub fn outlined_button_border(&self) -> Tone {
		let resolve = |palette: Palette, appearance: Appearance| {
			if palette.ink != appearance.ink() {
				return palette.ink;
			}
			let mixed = mix(palette.ink, palette.paper, tokens::OUTLINE_OUTLINED_BUTTON);
			Rgba {
				alpha: 0xff,
				..mixed
			}
		};
		Tone {
			light: resolve(self.light, Appearance::Light),
			dark: resolve(self.dark, Appearance::Dark),
		}
	}

	/// Disabled outlines recede to surface ink on paper (46%), matching
	/// Flutter's `WiredThemeData.disabledBorderColor`.
	pub fn disabled_border(&self) -> Tone {
		self.surface_border_with(None, tokens::OUTLINE_DISABLED)
	}

	/// The ink or paper that reads better on `wash` in each appearance: the
	/// tone for a label, icon, or number drawn on it.
	pub fn on(&self, wash: Tone) -> Tone {
		Tone {
			light: self.light.on(wash.light),
			dark: self.dark.on(wash.dark),
		}
	}

	/// The tone for marks on the accent.
	pub fn on_accent(&self) -> Tone {
		self.on(self.accent())
	}

	/// The tone for marks on the marker.
	pub fn on_marker(&self) -> Tone {
		self.on(self.marker())
	}

	/// The tone for marks on the active colour.
	pub fn on_active(&self) -> Tone {
		self.on(self.active())
	}

	/// The tone for marks on the error colour.
	pub fn on_error(&self) -> Tone {
		self.on(self.error())
	}
}

impl Default for Theme {
	fn default() -> Self {
		Self::SKRIBBLE
	}
}

#[cfg(test)]
mod tests {
	use super::*;
	use crate::colorway::swatch;

	#[test]
	fn the_default_theme_is_sunny() {
		let theme = Theme::default();
		assert_eq!(theme, Theme::colorway(Colorway::Sunny));
		assert_eq!(theme.marker().light, swatch::SUNSHINE);
		assert_eq!(theme.accent().light, swatch::TOMATO);
		assert_eq!(theme.active().light, swatch::SKY);
		assert_eq!(theme.ink().light, swatch::INK);
		assert_eq!(theme.paper().dark, swatch::NIGHT);
	}

	#[test]
	fn washes_cycle_by_index() {
		let theme = Theme::SKRIBBLE;
		assert_eq!(theme.accent_at(0).light, swatch::BUBBLEGUM);
		assert_eq!(theme.accent_at(1).light, swatch::SKY);
		assert_eq!(theme.accent_at(6), theme.accent_at(0));
		let quiet = Theme::colorway(Colorway::Quiet);
		assert_eq!(quiet.accent_at(5).dark, swatch::PEACH);
	}

	#[test]
	fn labels_on_a_wash_stay_readable_in_both_appearances() {
		for colorway in Colorway::ALL {
			let theme = Theme::colorway(colorway);
			for index in 0..6 {
				let wash = theme.accent_at(index);
				let label = theme.on(wash);
				for appearance in Appearance::ALL {
					assert!(wash.get(appearance).contrast(label.get(appearance)) >= 4.5);
				}
			}
		}
	}

	#[test]
	fn tones_know_when_they_are_fixed() {
		assert!(Tone::fixed(swatch::SKY).is_fixed());
		assert!(!Theme::SKRIBBLE.ink().is_fixed());
		assert_eq!(Tone::from(swatch::SKY), Tone::fixed(swatch::SKY));
		assert_eq!(Theme::SKRIBBLE.ink().get(Appearance::Dark), swatch::PAPER);
	}

	#[test]
	fn error_role_matches_flutter_cherry_swatches() {
		let theme = Theme::SKRIBBLE;
		assert_eq!(theme.error().light, swatch::CHERRY);
		assert_eq!(theme.error().dark, swatch::CHERRY_GLOW);
		assert_eq!(theme.on_error().light, swatch::PAPER);
		assert_eq!(theme.on_error().dark, swatch::NIGHT);
	}

	#[test]
	fn border_tones_match_flutter_and_preserve_custom_ink() {
		let theme = Theme::SKRIBBLE;

		let surface = theme.surface_border(None);
		assert_eq!(surface.light, Rgba::hex(0x95_8e_a3));
		assert_eq!(surface.dark, Rgba::hex(0x77_76_8b));
		assert_eq!(theme.disabled_border(), surface);

		let sky_surface = theme.surface_border(Some(Tone::fixed(swatch::SKY)));
		assert_eq!(sky_surface.light, Rgba::hex(0x4e_75_a0));
		assert_eq!(sky_surface.dark, Rgba::hex(0xb0_e4_fe));

		let control = theme.control_border();
		assert_eq!(control.light, Rgba::hex(0x63_58_76));
		assert_eq!(control.dark, Rgba::hex(0xb1_b0_bd));

		let outlined = theme.outlined_button_border();
		assert_eq!(outlined.light, Rgba::hex(0x45_38_5b));
		assert_eq!(outlined.dark, Rgba::hex(0xd7_d7_de));
		assert_eq!(outlined.light.alpha, 0xff);
		assert_eq!(outlined.dark.alpha, 0xff);

		for appearance in Appearance::ALL {
			let paper = theme.paper().get(appearance);
			let s = surface.get(appearance).contrast(paper);
			let c = control.get(appearance).contrast(paper);
			let o = outlined.get(appearance).contrast(paper);
			let full = theme.ink().get(appearance).contrast(paper);
			assert!(s >= 3.0, "{appearance:?} surface contrast {s}");
			assert!(
				s < c && c < o && o < full,
				"{appearance:?}: {s} < {c} < {o} < {full}"
			);
		}

		let mut custom = theme;
		custom.light.ink = Rgba::hex(0x12_34_56);
		assert_eq!(custom.surface_border(None).light, custom.light.ink);
		assert_eq!(
			custom.surface_border(Some(theme.marker())).light,
			custom.light.ink
		);
		assert_eq!(custom.control_border().light, custom.light.ink);
		assert_eq!(custom.outlined_button_border().light, custom.light.ink);
		assert_eq!(custom.disabled_border().light, custom.light.ink);
		// Dark side keeps default ink, so it still softens.
		assert_eq!(custom.control_border().dark, Rgba::hex(0xb1_b0_bd));
	}

	#[test]
	fn tint_at_matches_flutter_for_sunny_berry_and_quiet() {
		let sunny = Theme::colorway(Colorway::Sunny);
		let expected_sunny = [
			(0xff_cf_e2, 0x53_19_61), // bubblegum
			(0xc8_ec_ff, 0x1f_34_78), // sky
			(0xfd_f3_c0, 0x40_2c_86), // sunshine (warm -> deep indigo)
			(0xc4_fa_db, 0x01_44_5a), // mint
			(0xdc_ce_ff, 0x3c_0f_7c), // grape
			(0xff_dd_c3, 0x64_18_3f), // tangerine (warm -> berry red)
		];
		for (index, (light, dark)) in expected_sunny.into_iter().enumerate() {
			let tint = sunny.tint_at(index);
			assert_eq!(
				tint.light,
				Rgba::hex(light),
				"sunny[{index}] light: {}",
				tint.light.css_hex()
			);
			assert_eq!(
				tint.dark,
				Rgba::hex(dark),
				"sunny[{index}] dark: {}",
				tint.dark.css_hex()
			);
		}
		assert_eq!(sunny.tint_at(6), sunny.tint_at(0));

		let berry = Theme::colorway(Colorway::Berry);
		let expected_berry = [
			(0xff_c4_e7, 0x54_00_67), // magenta
			(0xdc_ce_ff, 0x3c_0f_7c), // grape
			(0xff_dd_c3, 0x64_18_3f), // tangerine
			(0xc7_f5_f9, 0x15_3c_72), // aqua
			(0xfd_f3_c0, 0x40_2c_86), // sunshine
			(0xc4_fa_db, 0x01_44_5a), // mint
		];
		for (index, (light, dark)) in expected_berry.into_iter().enumerate() {
			let tint = berry.tint_at(index);
			assert_eq!(
				tint.light,
				Rgba::hex(light),
				"berry[{index}] light: {}",
				tint.light.css_hex()
			);
			assert_eq!(
				tint.dark,
				Rgba::hex(dark),
				"berry[{index}] dark: {}",
				tint.dark.css_hex()
			);
		}

		let quiet = Theme::colorway(Colorway::Quiet);
		let expected_quiet = [
			(0xef_ea_fd, 0x41_30_74), // lilac
			(0xfe_ed_e5, 0x62_2b_43), // peach (a pastel -> rosy berry, not brown)
			(0xe2_f3_de, 0x00_48_5d), // sage
			(0xfd_f4_d8, 0x46_37_6a), // butter
		];
		for (index, (light, dark)) in expected_quiet.into_iter().enumerate() {
			let tint = quiet.tint_at(index);
			assert_eq!(tint.light, Rgba::hex(light), "quiet[{index}] light");
			assert_eq!(tint.dark, Rgba::hex(dark), "quiet[{index}] dark");
		}

		// Running ink stays readable on every tint in every colourway.
		for colorway in Colorway::ALL {
			let theme = Theme::colorway(colorway);
			for index in 0..6 {
				let tint = theme.tint_at(index);
				for appearance in Appearance::ALL {
					let ratio = tint.get(appearance).contrast(theme.ink().get(appearance));
					assert!(
						ratio >= 4.5,
						"{colorway:?} {appearance:?} tint[{index}]: {ratio}"
					);
				}
			}
		}
	}
}

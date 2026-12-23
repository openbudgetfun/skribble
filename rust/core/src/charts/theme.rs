//! The colours and line weight charts draw with.

use crate::Tone;
use crate::colorway::Rgba;
use crate::colorway::mix;
use crate::colorway::swatch;

/// The inks a chart draws with, in light and dark appearances.
///
/// Start from [`ChartTheme::SKRIBBLE`], Notebook's palette, or build one from
/// a [`Theme`](crate::Theme) with [`ChartTheme::from_theme`], and replace the
/// roles you need. Rising and falling candles, the grid, and indicator lines
/// each carry two [`Tone`]s so they follow the host's appearance without any
/// JavaScript.
///
/// ```
/// use skribble_core::Theme;
/// use skribble_core::Tone;
/// use skribble_core::charts::ChartTheme;
/// use skribble_core::colorway::Rgba;
///
/// pub const MINT: ChartTheme = ChartTheme {
/// 	rise: Tone {
/// 		light: Rgba::new(0x26, 0x77, 0x55, 0xff),
/// 		dark: Rgba::new(0x8c, 0xe9, 0xc2, 0xff),
/// 	},
/// 	..ChartTheme::SKRIBBLE
/// };
/// assert_eq!(ChartTheme::from_theme(Theme::SKRIBBLE).background, ChartTheme::SKRIBBLE.background);
/// ```
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct ChartTheme {
	/// The paper behind the plot.
	pub background: Tone,
	/// Axis text and annotation ink.
	pub foreground: Tone,
	/// Subtle horizontal grid lines.
	pub grid: Tone,
	/// Candles and bars that close at or above their open.
	pub rise: Tone,
	/// Candles and bars that close below their open.
	pub fall: Tone,
	/// The marker inside rising candles and bars that are roomy enough for an
	/// [`Self::outline`].
	pub rise_wash: Tone,
	/// The marker inside falling candles and bars that are roomy enough for an
	/// [`Self::outline`].
	pub fall_wash: Tone,
	/// The ink around candles and bars at least six pixels wide, so they read
	/// as coloured-in drawings like every other skribble surface. Narrower
	/// ones, and every candle when this is `None`, draw their lines in
	/// [`Self::rise`] and [`Self::fall`] instead.
	pub outline: Option<Tone>,
	/// Tones cycled across overlay lines.
	pub indicator_colors: [Tone; 4],
	/// How far decorative strokes wander, in logical pixels.
	pub roughness: f64,
	/// Outline width, in logical pixels.
	pub stroke_width: f32,
}

/// The chart colours for one appearance, before pairing light and dark.
#[derive(Clone, Copy)]
struct AppearanceColors {
	background: Rgba,
	foreground: Rgba,
	grid: Rgba,
	rise: Rgba,
	fall: Rgba,
	indicators: [Rgba; 4],
}

/// Matches `WiredChartStyle.fromTheme` for one appearance of `palette`.
fn appearance_colors(palette: crate::Palette) -> AppearanceColors {
	let dark = palette.paper.luminance() < 0.18;
	let (rise, fall, indicators) = if dark {
		(
			swatch::MINT,
			swatch::CHERRY_GLOW,
			[
				swatch::GRAPE,
				swatch::SKY,
				swatch::SUNSHINE,
				swatch::TANGERINE,
			],
		)
	} else {
		(
			Rgba::hex(0x0e_9f_6e),
			Rgba::hex(0xd8_1b_60),
			[
				Rgba::hex(0x7c_4d_db),
				Rgba::hex(0x1c_7e_d6),
				Rgba::hex(0xd9_73_1a),
				Rgba::hex(0xcf_17_48),
			],
		)
	};
	AppearanceColors {
		background: palette.paper,
		foreground: palette.ink,
		// Ruled in lilac, like the lines of a notebook.
		grid: mix(swatch::GRAPE, palette.paper, 0.5),
		rise,
		fall,
		indicators,
	}
}

impl ChartTheme {
	/// Notebook's chart palette, matching Flutter's `WiredChartStyle.fromTheme`:
	/// white paper and indigo ink by day, night paper and paper ink after dark,
	/// vivid mint and cherry marks, candles coloured in with mint and bubblegum
	/// marker between ink outlines, and a grid ruled in lilac.
	pub const SKRIBBLE: Self = Self {
		background: Tone {
			light: swatch::PAPER,
			dark: swatch::NIGHT,
		},
		foreground: Tone {
			light: swatch::INK,
			dark: swatch::PAPER,
		},
		grid: Tone {
			light: Rgba::new(0xd2, 0xbe, 0xff, 0xff),
			dark: Rgba::new(0x5b, 0x42, 0x8f, 0xff),
		},
		rise: Tone {
			light: Rgba::new(0x0e, 0x9f, 0x6e, 0xff),
			dark: swatch::MINT,
		},
		fall: Tone {
			light: Rgba::new(0xd8, 0x1b, 0x60, 0xff),
			dark: swatch::CHERRY_GLOW,
		},
		rise_wash: Tone::fixed(swatch::MINT),
		fall_wash: Tone::fixed(swatch::BUBBLEGUM),
		outline: Some(Tone {
			light: swatch::INK,
			dark: swatch::PAPER,
		}),
		indicator_colors: [
			Tone {
				light: Rgba::new(0x7c, 0x4d, 0xdb, 0xff),
				dark: swatch::GRAPE,
			},
			Tone {
				light: Rgba::new(0x1c, 0x7e, 0xd6, 0xff),
				dark: swatch::SKY,
			},
			Tone {
				light: Rgba::new(0xd9, 0x73, 0x1a, 0xff),
				dark: swatch::SUNSHINE,
			},
			Tone {
				light: Rgba::new(0xcf, 0x17, 0x48, 0xff),
				dark: swatch::TANGERINE,
			},
		],
		roughness: 0.35,
		stroke_width: 1.0,
	};

	/// Builds the chart palette for `theme`, matching Flutter's
	/// `WiredChartStyle.fromTheme`: paper and ink come from the theme's paper
	/// and ink, the grid mixes grape into the paper, and rising, falling, and
	/// indicator inks pick deeper tones on day paper or skribble's vivid washes
	/// on night paper, keeping at least 3:1 against the paper either way.
	pub fn from_theme(theme: crate::Theme) -> Self {
		let light = appearance_colors(theme.light);
		let dark = appearance_colors(theme.dark);
		let pair = |light: Rgba, dark: Rgba| Tone { light, dark };
		Self {
			background: pair(light.background, dark.background),
			foreground: pair(light.foreground, dark.foreground),
			grid: pair(light.grid, dark.grid),
			rise: pair(light.rise, dark.rise),
			fall: pair(light.fall, dark.fall),
			rise_wash: Tone::fixed(swatch::MINT),
			fall_wash: Tone::fixed(swatch::BUBBLEGUM),
			outline: Some(pair(light.foreground, dark.foreground)),
			indicator_colors: [
				pair(light.indicators[0], dark.indicators[0]),
				pair(light.indicators[1], dark.indicators[1]),
				pair(light.indicators[2], dark.indicators[2]),
				pair(light.indicators[3], dark.indicators[3]),
			],
			roughness: 0.35,
			stroke_width: 1.0,
		}
	}

	/// The tone for the indicator at `index`, cycling through
	/// [`Self::indicator_colors`].
	pub const fn indicator(&self, index: usize) -> Tone {
		self.indicator_colors[index % self.indicator_colors.len()]
	}
}

impl Default for ChartTheme {
	fn default() -> Self {
		Self::SKRIBBLE
	}
}

#[cfg(test)]
mod tests {
	use super::*;

	#[test]
	fn indicator_tones_cycle() {
		let theme = ChartTheme::SKRIBBLE;
		assert_eq!(theme.indicator(0), theme.indicator(4));
		assert_ne!(theme.indicator(0), theme.indicator(1));
	}

	/// The expected values come from Flutter's `WiredChartStyle.fromTheme`
	/// with Notebook's `fillColor` (#ffffff / #181232) and `textColor`
	/// (#2a1a40 / #ffffff): `WiredPalette.mix(grape, fill, 0.5)` for the grid, and the
	/// theme's vivid or deep rise, fall, and indicator constants.
	#[test]
	fn the_default_palette_is_notebook_from_theme() {
		let theme = ChartTheme::SKRIBBLE;
		assert_eq!(theme, ChartTheme::from_theme(crate::Theme::SKRIBBLE));
		assert_eq!(theme.background.light, Rgba::hex(0xff_ff_ff));
		assert_eq!(theme.background.dark, Rgba::new(0x18, 0x12, 0x32, 0xff));
		assert_eq!(theme.foreground.light, Rgba::hex(0x2a_1a_40));
		assert_eq!(theme.foreground.dark, Rgba::hex(0xff_ff_ff));
		assert_eq!(theme.grid.light, Rgba::hex(0xd2_be_ff));
		assert_eq!(theme.grid.dark, Rgba::hex(0x5b_42_8f));
		assert_eq!(theme.rise.light, Rgba::hex(0x0e_9f_6e));
		assert_eq!(theme.rise.dark, Rgba::hex(0x2f_ed_a1));
		assert_eq!(theme.fall.light, Rgba::hex(0xd8_1b_60));
		assert_eq!(theme.fall.dark, Rgba::hex(0xfb_71_88));
		assert_eq!(theme.rise_wash, Tone::fixed(swatch::MINT));
		assert_eq!(theme.fall_wash, Tone::fixed(swatch::BUBBLEGUM));
		assert_eq!(theme.outline, Some(theme.foreground));
		let light_indicators = [0x7c_4d_db, 0x1c_7e_d6, 0xd9_73_1a, 0xcf_17_48];
		let dark_indicators = [0xa8_79_fa, 0x60_cc_fc, 0xfa_db_2c, 0xfc_a3_5a];
		for (index, (light, dark)) in light_indicators
			.into_iter()
			.zip(dark_indicators)
			.enumerate()
		{
			assert_eq!(theme.indicator_colors[index].light, Rgba::hex(light));
			assert_eq!(theme.indicator_colors[index].dark, Rgba::hex(dark));
		}
	}

	#[test]
	fn from_theme_follows_a_custom_palette() {
		let theme = crate::Theme {
			light: crate::Palette {
				paper: Rgba::hex(0x11_22_33),
				ink: Rgba::hex(0xee_dd_cc),
				..crate::Palette::LIGHT
			},
			dark: crate::Palette {
				paper: Rgba::hex(0xff_ff_ff),
				ink: Rgba::hex(0x20_10_30),
				..crate::Palette::DARK
			},
			..crate::Theme::SKRIBBLE
		};
		let chart = ChartTheme::from_theme(theme);
		// The light half has dark paper, so it picks the vivid night inks and
		// still uses the light palette's own paper and ink.
		assert_eq!(chart.background.light, theme.light.paper);
		assert_eq!(chart.foreground.light, theme.light.ink);
		assert_eq!(chart.rise.light, swatch::MINT);
		assert_eq!(chart.grid.light, mix(swatch::GRAPE, theme.light.paper, 0.5));
		// The dark half has light paper, so it picks day inks.
		assert_eq!(chart.background.dark, Rgba::hex(0xff_ff_ff));
		assert_eq!(chart.foreground.dark, Rgba::hex(0x20_10_30));
		assert_eq!(chart.rise.dark, Rgba::hex(0x0e_9f_6e));
	}
}

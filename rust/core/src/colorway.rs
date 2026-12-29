//! skribble's colours and default pen, free of any UI framework.
//!
//! Everything here is plain data: an [`Rgba`] colour type, the named
//! [`swatch`]es, the five [`Colorway`]s, and the contrast maths that picks a
//! readable ink for a wash. It mirrors `WiredPalette` and `WiredColorway` in
//! the Flutter package and the sunny stylesheet in `skribble_jaspr`, so every
//! skribble target draws the same colours.
//!
//! ```
//! use skribble_core::colorway::Appearance;
//! use skribble_core::colorway::Colorway;
//! use skribble_core::colorway::swatch;
//!
//! let sunny = Colorway::default();
//! assert_eq!(sunny.marker(Appearance::Light), swatch::SUNSHINE);
//! assert_eq!(sunny.accent(Appearance::Light), swatch::TOMATO);
//! assert_eq!(sunny.active(Appearance::Light), swatch::SKY);
//! assert_eq!(sunny.wash(Appearance::Light, 1), swatch::SKY);
//! assert_eq!(sunny.wash(Appearance::Light, 6), swatch::BUBBLEGUM);
//! assert_eq!(swatch::SUNSHINE.css_hex(), "#fadb2c");
//! ```

use crate::tokens;

/// The outline width, in logical pixels, skribble draws with by default.
pub const STROKE_WIDTH: f32 = tokens::STROKE_WIDTH;

/// How far the hand wanders by default: skribble's playful roughness.
pub const ROUGHNESS: f64 = tokens::ROUGHNESS;

/// An sRGB colour with 8 bits per channel and straight alpha.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct Rgba {
	/// Red, from 0 to 255.
	pub red: u8,
	/// Green, from 0 to 255.
	pub green: u8,
	/// Blue, from 0 to 255.
	pub blue: u8,
	/// Opacity, from 0 (clear) to 255 (opaque).
	pub alpha: u8,
}

impl Rgba {
	/// No colour at all.
	pub const CLEAR: Self = Self::new(0, 0, 0, 0);

	/// A colour from its four channels.
	pub const fn new(red: u8, green: u8, blue: u8, alpha: u8) -> Self {
		Self {
			red,
			green,
			blue,
			alpha,
		}
	}

	/// An opaque colour from a `0xRR_GG_BB` literal, such as
	/// `Rgba::hex(0xff_d4_3b)`.
	pub const fn hex(rgb: u32) -> Self {
		Self::new((rgb >> 16) as u8, (rgb >> 8) as u8, rgb as u8, 0xff)
	}

	/// This colour as a CSS hex colour, such as `#fadb2c`, with an alpha pair
	/// only when it is translucent.
	pub fn css_hex(self) -> String {
		let rgb = format!("#{:02x}{:02x}{:02x}", self.red, self.green, self.blue);
		match self.alpha {
			0xff => rgb,
			alpha => format!("{rgb}{alpha:02x}"),
		}
	}

	/// The WCAG relative luminance, from 0 (black) to 1 (white). Alpha is
	/// ignored.
	pub fn luminance(self) -> f64 {
		fn linear(channel: u8) -> f64 {
			let srgb = f64::from(channel) / 255.0;
			if srgb <= 0.040_45 {
				srgb / 12.92
			} else {
				((srgb + 0.055) / 1.055).powf(2.4)
			}
		}
		0.2126 * linear(self.red) + 0.7152 * linear(self.green) + 0.0722 * linear(self.blue)
	}

	/// The WCAG contrast ratio between this colour and `other`, from 1 to 21.
	pub fn contrast(self, other: Self) -> f64 {
		let (a, b) = (self.luminance(), other.luminance());
		let (light, dark) = if a > b { (a, b) } else { (b, a) };
		(light + 0.05) / (dark + 0.05)
	}
}

/// The linear sRGB component of an 8-bit channel.
fn to_linear(channel: u8) -> f64 {
	let srgb = f64::from(channel) / 255.0;
	if srgb <= 0.040_45 {
		srgb / 12.92
	} else {
		((srgb + 0.055) / 1.055).powf(2.4)
	}
}

/// The sRGB gamma-encoded component, clamped to 0..=1.
fn to_gamma(linear: f64) -> f64 {
	let value = if linear <= 0.003_130_8 {
		12.92 * linear
	} else {
		1.055 * linear.powf(1.0 / 2.4) - 0.055
	};
	value.clamp(0.0, 1.0)
}

/// Converts an sRGB colour to `OKLab` `(L, a, b)`.
fn to_oklab(color: Rgba) -> (f64, f64, f64) {
	let r = to_linear(color.red);
	let g = to_linear(color.green);
	let b = to_linear(color.blue);
	let l = (0.412_221_470_8 * r + 0.536_332_536_3 * g + 0.051_445_992_9 * b).cbrt();
	let m = (0.211_903_498_2 * r + 0.680_699_545_1 * g + 0.107_396_956_6 * b).cbrt();
	let s = (0.088_302_461_9 * r + 0.281_718_837_6 * g + 0.629_978_700_5 * b).cbrt();
	(
		0.210_454_255_3 * l + 0.793_617_785_0 * m - 0.004_072_046_8 * s,
		1.977_998_495_1 * l - 2.428_592_205_0 * m + 0.450_593_709_9 * s,
		0.025_904_037_1 * l + 0.782_771_766_2 * m - 0.808_675_766_0 * s,
	)
}

/// Converts `OKLab` `(L, a, b)` and straight alpha (0..=1) back to 8-bit sRGB.
fn from_oklab(lightness: f64, a: f64, b: f64, alpha: f64) -> Rgba {
	let l = (lightness + 0.396_337_777_4 * a + 0.215_803_757_3 * b).powi(3);
	let m = (lightness - 0.105_561_345_8 * a - 0.063_854_172_8 * b).powi(3);
	let s = (lightness - 0.089_484_177_5 * a - 1.291_485_548_0 * b).powi(3);
	let channel = |value: f64| (value * 255.0).round() as u8;
	Rgba::new(
		channel(to_gamma(
			4.076_741_662_1 * l - 3.307_711_591_3 * m + 0.230_969_929_2 * s,
		)),
		channel(to_gamma(
			-1.268_438_004_6 * l + 2.609_757_401_1 * m - 0.341_319_396_5 * s,
		)),
		channel(to_gamma(
			-0.004_196_086_3 * l - 0.703_418_614_7 * m + 1.707_614_701_0 * s,
		)),
		channel(alpha.clamp(0.0, 1.0)),
	)
}

/// Composites `foreground` over `background` using straight Porter-Duff
/// source-over alpha blending, matching Flutter's `Color.alphaBlend`.
pub(crate) fn alpha_blend(foreground: Rgba, background: Rgba) -> Rgba {
	let fg_a = f64::from(foreground.alpha) / 255.0;
	if foreground.alpha == 0 {
		return background;
	}
	if foreground.alpha == 0xff {
		return foreground;
	}
	let bg_a = f64::from(background.alpha) / 255.0;
	let out_a = fg_a + bg_a * (1.0 - fg_a);
	if out_a <= 0.0 {
		return Rgba::new(0, 0, 0, 0);
	}
	let blend = |top: u8, bottom: u8| {
		let value = (f64::from(top) * fg_a + f64::from(bottom) * bg_a * (1.0 - fg_a)) / out_a;
		value.round().clamp(0.0, 255.0) as u8
	};
	Rgba::new(
		blend(foreground.red, background.red),
		blend(foreground.green, background.green),
		blend(foreground.blue, background.blue),
		(out_a * 255.0).round().clamp(0.0, 255.0) as u8,
	)
}

/// `amount` of `color` mixed into `base` in the `OKLab` colour space: the same
/// colour as Flutter's `WiredPalette.mix` and CSS
/// `color-mix(in oklab, color amount, base)`.
///
/// `amount` is clamped to `0.0` (all `base`) through `1.0` (all `color`);
/// `NaN` counts as `0.0`. Alpha blends linearly, and channels round to 8 bits.
pub fn mix(color: Rgba, base: Rgba, amount: f64) -> Rgba {
	let t = if amount.is_nan() {
		0.0
	} else {
		amount.clamp(0.0, 1.0)
	};
	if t == 0.0 {
		return base;
	}
	if t == 1.0 {
		return color;
	}
	let (la, aa, ba) = to_oklab(color);
	let (lb, ab, bb) = to_oklab(base);
	let alpha_a = f64::from(color.alpha) / 255.0;
	let alpha_b = f64::from(base.alpha) / 255.0;
	from_oklab(
		lb + (la - lb) * t,
		ab + (aa - ab) * t,
		bb + (ba - bb) * t,
		alpha_b + (alpha_a - alpha_b) * t,
	)
}

/// `color` deepened on light `paper`, or brightened on dark, until its contrast
/// with it is [`tokens::CHOICE_EDGE_CONTRAST`]. It keeps its hue and its
/// strength, so a pink edge is raspberry and not brown.
///
/// It moves at least `step` in `OKLab` lightness, or not at all where that is
/// zero and `color` stands out already. Flutter's `wiredShade` is the same.
pub(crate) fn shade(color: Rgba, paper: Rgba, step: f64) -> Rgba {
	let (from, a, b) = to_oklab(color);
	let way = if paper.luminance() > 0.2 { -1.0 } else { 1.0 };
	let mut shade = color;
	let mut moved = step;
	while moved == step || shade.contrast(paper) < tokens::CHOICE_EDGE_CONTRAST {
		let lightness = from + way * moved;
		if lightness <= 0.0 || lightness >= 1.0 {
			break;
		}
		if moved > 0.0 {
			shade = from_oklab(lightness, a, b, f64::from(color.alpha) / 255.0);
		}
		moved += 0.01;
	}
	shade
}

/// A tint of `wash` for a large surface on dark paper (`night`), matching
/// Flutter's `WiredPalette.nightTint`: `amount` of `wash` mixed into `night`
/// in `OKLab` with chroma lifted 1.8×, remapping warm washes (OKLCH hue 20° to
/// 140°) to the evening sky, a deep indigo for yellows and a berry red for
/// oranges, instead of turning olive or grey-mauve.
pub fn night_tint(wash: Rgba, night: Rgba, amount: f64) -> Rgba {
	let t = if amount.is_nan() {
		0.0
	} else {
		amount.clamp(0.0, 1.0)
	};
	if t == 0.0 {
		return night;
	}
	let (la, aa, ba) = to_oklab(wash);
	let (lb, ab, bb) = to_oklab(night);
	let lightness = lb + (la - lb) * t;
	let wash_chroma = aa.hypot(ba);
	let wash_hue = ba.atan2(aa).to_degrees().rem_euclid(360.0);
	let night_alpha = f64::from(night.alpha) / 255.0;
	if (tokens::NIGHT_TINT_WARM_HUE_MIN..=tokens::NIGHT_TINT_WARM_HUE_MAX).contains(&wash_hue)
		&& wash_chroma > tokens::NIGHT_TINT_WARM_CHROMA_MIN
	{
		let hue = (tokens::NIGHT_TINT_WARM_HUE_TO
			- (wash_hue - tokens::NIGHT_TINT_WARM_HUE_FROM).max(0.0)
				* tokens::NIGHT_TINT_WARM_HUE_SCALE)
			.to_radians();
		// A pastel stays gentle, but not so faint that a peach comes out brown.
		let pastel = tokens::NIGHT_TINT_WARM_PASTEL_STRENGTH
			* (wash_chroma / tokens::NIGHT_TINT_WARM_PASTEL_CHROMA).min(1.0);
		let strength = (wash_chroma / tokens::NIGHT_TINT_WARM_CHROMA_DIVISOR)
			.min(1.0)
			.max(pastel)
			* (t / tokens::NIGHT_TINT_AMOUNT).min(1.0);
		let chroma = tokens::NIGHT_TINT_WARM_CHROMA * strength;
		return from_oklab(
			lightness + tokens::NIGHT_TINT_WARM_LIGHTNESS_LIFT * strength,
			chroma * hue.cos(),
			chroma * hue.sin(),
			night_alpha,
		);
	}
	from_oklab(
		lightness,
		(ab + (aa - ab) * t) * tokens::NIGHT_TINT_LIFT,
		(bb + (ba - bb) * t) * tokens::NIGHT_TINT_LIFT,
		night_alpha,
	)
}

/// The hue and the saturation of `color`, as Flutter's `HSVColor` measures
/// them: degrees round the colour wheel, and a share from 0 to 1.
fn hue_and_saturation(color: Rgba) -> (f64, f64) {
	let [red, green, blue] =
		[color.red, color.green, color.blue].map(|channel| f64::from(channel) / 255.0);
	let most = red.max(green).max(blue);
	let spread = most - red.min(green).min(blue);
	if spread == 0.0 {
		return (0.0, 0.0);
	}
	let turn = if most == red {
		((green - blue) / spread).rem_euclid(6.0)
	} else if most == green {
		(blue - red) / spread + 2.0
	} else {
		(red - green) / spread + 4.0
	};
	(turn * 60.0, spread / most)
}

/// How strong the hue of `color` is, from 0, a grey, to 1.
pub(crate) fn saturation(color: Rgba) -> f64 {
	hue_and_saturation(color).1
}

/// The hue of `color`, in degrees round the colour wheel.
pub(crate) fn hue(color: Rgba) -> f64 {
	hue_and_saturation(color).0
}

/// How far `color` is from `degrees` round the colour wheel.
pub(crate) fn hue_gap(color: Rgba, degrees: f64) -> f64 {
	let gap = (hue(color) - degrees).abs() % 360.0;
	gap.min(360.0 - gap)
}

/// The one of `washes` nearest to `degrees` round the colour wheel, so a
/// drawing finds its own yellow or green in any colourway. The first wins a
/// tie.
pub(crate) fn nearest_hue(washes: &[Rgba], degrees: f64) -> Rgba {
	let mut nearest = washes[0];
	for wash in &washes[1..] {
		if hue_gap(*wash, degrees) < hue_gap(nearest, degrees) {
			nearest = *wash;
		}
	}
	nearest
}

/// Whichever of `ink` and `paper` reads better on `background`: the colour
/// for a label, icon, or number drawn on a wash. Ties go to `ink`.
///
/// ```
/// use skribble_core::colorway::readable_on;
/// use skribble_core::colorway::swatch;
///
/// // Indigo ink reads on sunshine in the light appearance…
/// assert_eq!(readable_on(swatch::SUNSHINE, swatch::INK, swatch::PAPER), swatch::INK);
/// // …and on night paper the label flips to the dark paper colour.
/// assert_eq!(readable_on(swatch::SUNSHINE, swatch::PAPER, swatch::NIGHT), swatch::NIGHT);
/// ```
pub fn readable_on(background: Rgba, ink: Rgba, paper: Rgba) -> Rgba {
	if background.contrast(ink) >= background.contrast(paper) {
		ink
	} else {
		paper
	}
}

/// skribble's named colours, the same values as Flutter's `WiredPalette`.
///
/// The vivid colours ([`SUNSHINE`](swatch::SUNSHINE) through [`CHERRY_GLOW`](swatch::CHERRY_GLOW)) are the markers,
/// accents, and washes of the [`Colorway`]s. Each sits at the edge of the sRGB gamut for its lightness, defined in
/// OKLCH as in the `skribble_jaspr` stylesheet, and reads with indigo [`INK`](swatch::INK) or
/// with [`NIGHT`](swatch::NIGHT) text at 4.5:1 or better.
pub mod swatch {
	use super::Rgba;
	use crate::tokens;

	/// Notebook white, the light page and the dark appearance's ink.
	pub const PAPER: Rgba = Rgba::hex(tokens::SWATCH_PAPER);
	/// A deep indigo night, `oklch(21% 0.06 288)`: the dark page.
	pub const NIGHT: Rgba = Rgba::hex(tokens::SWATCH_NIGHT);
	/// Deep indigo ink, `oklch(26% 0.07 300)`: outlines and running text on paper.
	pub const INK: Rgba = Rgba::hex(tokens::SWATCH_INK);
	/// Faded indigo ink, for disabled labels on paper.
	pub const MUTED_INK: Rgba = Rgba::hex(tokens::SWATCH_MUTED_INK);
	/// Faded paper, for disabled labels on night.
	pub const MUTED_PAPER: Rgba = Rgba::hex(tokens::SWATCH_MUTED_PAPER);

	/// A pale purple wash: the quiet colourway's marker.
	pub const LILAC: Rgba = Rgba::hex(tokens::SWATCH_LILAC);
	/// A pale peach wash.
	pub const PEACH: Rgba = Rgba::hex(tokens::SWATCH_PEACH);
	/// A pale sage wash.
	pub const SAGE: Rgba = Rgba::hex(tokens::SWATCH_SAGE);
	/// A pale butter wash.
	pub const BUTTER: Rgba = Rgba::hex(tokens::SWATCH_BUTTER);
	/// A deep violet, a little lighter than night, for a wash that keeps
	/// paper ink.
	pub const DUSK: Rgba = Rgba::hex(tokens::SWATCH_DUSK);
	/// A soft coral.
	pub const CORAL: Rgba = Rgba::hex(tokens::SWATCH_CORAL);
	/// A soft blush pink.
	pub const BLUSH: Rgba = Rgba::hex(tokens::SWATCH_BLUSH);

	/// Highlighter yellow: the default marker.
	pub const SUNSHINE: Rgba = Rgba::hex(tokens::SWATCH_SUNSHINE);
	/// A juicy tomato red: the default accent on primary actions.
	pub const TOMATO: Rgba = Rgba::hex(tokens::SWATCH_TOMATO);
	/// A bright tangerine orange.
	pub const TANGERINE: Rgba = Rgba::hex(tokens::SWATCH_TANGERINE);
	/// A clear sky blue.
	pub const SKY: Rgba = Rgba::hex(tokens::SWATCH_SKY);
	/// A clear aqua, like shallow water.
	pub const AQUA: Rgba = Rgba::hex(tokens::SWATCH_AQUA);
	/// A fresh mint green.
	pub const MINT: Rgba = Rgba::hex(tokens::SWATCH_MINT);
	/// A zesty lime.
	pub const LIME: Rgba = Rgba::hex(tokens::SWATCH_LIME);
	/// A bubblegum pink.
	pub const BUBBLEGUM: Rgba = Rgba::hex(tokens::SWATCH_BUBBLEGUM);
	/// A hot magenta: the loudest colour.
	pub const MAGENTA: Rgba = Rgba::hex(tokens::SWATCH_MAGENTA);
	/// A grape violet.
	pub const GRAPE: Rgba = Rgba::hex(tokens::SWATCH_GRAPE);
	/// A cornflower cobalt blue.
	pub const COBALT: Rgba = Rgba::hex(tokens::SWATCH_COBALT);
	/// A cherry red for errors on paper.
	pub const CHERRY: Rgba = Rgba::hex(tokens::SWATCH_CHERRY);
	/// A glowing cherry for errors on night.
	pub const CHERRY_GLOW: Rgba = Rgba::hex(tokens::SWATCH_CHERRY_GLOW);
}

/// Light or dark: which page a colour is drawn on.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, Default)]
pub enum Appearance {
	/// Indigo ink on clean paper.
	#[default]
	Light,
	/// Paper-coloured ink on a deep indigo night.
	Dark,
}

impl Appearance {
	/// Both appearances, light first.
	pub const ALL: [Self; 2] = [Self::Light, Self::Dark];

	/// The ink for outlines and running text.
	pub const fn ink(self) -> Rgba {
		match self {
			Self::Light => swatch::INK,
			Self::Dark => swatch::PAPER,
		}
	}

	/// The page behind everything.
	pub const fn paper(self) -> Rgba {
		match self {
			Self::Light => swatch::PAPER,
			Self::Dark => swatch::NIGHT,
		}
	}

	/// The ink for disabled labels.
	pub const fn muted_ink(self) -> Rgba {
		match self {
			Self::Light => swatch::MUTED_INK,
			Self::Dark => swatch::MUTED_PAPER,
		}
	}

	/// The ink for errors: cherry red on paper and glowing cherry on night.
	pub const fn error(self) -> Rgba {
		match self {
			Self::Light => swatch::CHERRY,
			Self::Dark => swatch::CHERRY_GLOW,
		}
	}

	/// Whichever of this appearance's ink and paper reads better on `wash`.
	pub fn ink_on(self, wash: Rgba) -> Rgba {
		readable_on(wash, self.ink(), self.paper())
	}
}

const fn rgba_array<const N: usize>(values: [u32; N]) -> [Rgba; N] {
	let mut out = [Rgba::new(0, 0, 0, 0); N];
	let mut index = 0;
	while index < N {
		out[index] = Rgba::hex(values[index]);
		index += 1;
	}
	out
}

const SUNNY_LIGHT: [Rgba; 6] = rgba_array(tokens::COLORWAY_SUNNY_WASHES_LIGHT);
const SUNNY_DARK: [Rgba; 6] = rgba_array(tokens::COLORWAY_SUNNY_WASHES_DARK);
const BERRY_LIGHT: [Rgba; 6] = rgba_array(tokens::COLORWAY_BERRY_WASHES_LIGHT);
const BERRY_DARK: [Rgba; 6] = rgba_array(tokens::COLORWAY_BERRY_WASHES_DARK);
const OCEAN_LIGHT: [Rgba; 6] = rgba_array(tokens::COLORWAY_OCEAN_WASHES_LIGHT);
const OCEAN_DARK: [Rgba; 6] = rgba_array(tokens::COLORWAY_OCEAN_WASHES_DARK);
const CITRUS_LIGHT: [Rgba; 6] = rgba_array(tokens::COLORWAY_CITRUS_WASHES_LIGHT);
const CITRUS_DARK: [Rgba; 6] = rgba_array(tokens::COLORWAY_CITRUS_WASHES_DARK);
const QUIET_LIGHT: [Rgba; 4] = rgba_array(tokens::COLORWAY_QUIET_WASHES_LIGHT);
const QUIET_DARK: [Rgba; 4] = rgba_array(tokens::COLORWAY_QUIET_WASHES_DARK);

const fn appearance_color(light: u32, dark: u32, appearance: Appearance) -> Rgba {
	let value = match appearance {
		Appearance::Light => light,
		Appearance::Dark => dark,
	};
	Rgba::hex(value)
}

/// A named set of vivid colours: the marker under selected things, the accent
/// on the one primary action, the active colour of switched-on controls, and
/// a run of washes for colour-coding content.
///
/// Every colourway keeps indigo ink on clean paper (or paper ink on night) and
/// changes only the colour. [`Colorway::Sunny`] is the default;
/// [`Colorway::Quiet`] is the calm lilac look for briefs that ask for one.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, Default)]
pub enum Colorway {
	/// Highlighter yellow, tomato red, and sky blue, with bubblegum, mint,
	/// grape, and tangerine washes. The default.
	#[default]
	Sunny,
	/// Bubblegum pink, grape violet, and clear aqua, with magenta,
	/// tangerine, and sunshine.
	Berry,
	/// Clear aqua, cobalt blue, and mint, with sunshine, grape, and a
	/// tangerine spark.
	Ocean,
	/// Zesty lime, juicy tangerine, and hot magenta, with sunshine, bubblegum,
	/// and sky.
	Citrus,
	/// Lilac, peach, sage, and butter washes, for apps that want to whisper.
	Quiet,
}

impl Colorway {
	/// Every colourway, the default first.
	pub const ALL: [Self; 5] = [
		Self::Sunny,
		Self::Berry,
		Self::Ocean,
		Self::Citrus,
		Self::Quiet,
	];

	/// The highlighter under selected and active things. It glows the same on
	/// night.
	pub const fn marker(self, appearance: Appearance) -> Rgba {
		match self {
			Self::Sunny => appearance_color(
				tokens::COLORWAY_SUNNY_MARKER_LIGHT,
				tokens::COLORWAY_SUNNY_MARKER_DARK,
				appearance,
			),
			Self::Berry => appearance_color(
				tokens::COLORWAY_BERRY_MARKER_LIGHT,
				tokens::COLORWAY_BERRY_MARKER_DARK,
				appearance,
			),
			Self::Ocean => appearance_color(
				tokens::COLORWAY_OCEAN_MARKER_LIGHT,
				tokens::COLORWAY_OCEAN_MARKER_DARK,
				appearance,
			),
			Self::Citrus => appearance_color(
				tokens::COLORWAY_CITRUS_MARKER_LIGHT,
				tokens::COLORWAY_CITRUS_MARKER_DARK,
				appearance,
			),
			Self::Quiet => appearance_color(
				tokens::COLORWAY_QUIET_MARKER_LIGHT,
				tokens::COLORWAY_QUIET_MARKER_DARK,
				appearance,
			),
		}
	}

	/// The fill of the one primary action on a screen.
	pub const fn accent(self, appearance: Appearance) -> Rgba {
		match self {
			Self::Sunny => appearance_color(
				tokens::COLORWAY_SUNNY_ACCENT_LIGHT,
				tokens::COLORWAY_SUNNY_ACCENT_DARK,
				appearance,
			),
			Self::Berry => appearance_color(
				tokens::COLORWAY_BERRY_ACCENT_LIGHT,
				tokens::COLORWAY_BERRY_ACCENT_DARK,
				appearance,
			),
			Self::Ocean => appearance_color(
				tokens::COLORWAY_OCEAN_ACCENT_LIGHT,
				tokens::COLORWAY_OCEAN_ACCENT_DARK,
				appearance,
			),
			Self::Citrus => appearance_color(
				tokens::COLORWAY_CITRUS_ACCENT_LIGHT,
				tokens::COLORWAY_CITRUS_ACCENT_DARK,
				appearance,
			),
			Self::Quiet => appearance_color(
				tokens::COLORWAY_QUIET_ACCENT_LIGHT,
				tokens::COLORWAY_QUIET_ACCENT_DARK,
				appearance,
			),
		}
	}

	/// The fill of switched-on and filled controls: switch tracks, slider and
	/// progress fills, checked boxes, and completed steps. It differs from the
	/// marker and the accent, so a screen shows three colours, not one.
	pub const fn active(self, appearance: Appearance) -> Rgba {
		match self {
			Self::Sunny => appearance_color(
				tokens::COLORWAY_SUNNY_ACTIVE_LIGHT,
				tokens::COLORWAY_SUNNY_ACTIVE_DARK,
				appearance,
			),
			Self::Berry => appearance_color(
				tokens::COLORWAY_BERRY_ACTIVE_LIGHT,
				tokens::COLORWAY_BERRY_ACTIVE_DARK,
				appearance,
			),
			Self::Ocean => appearance_color(
				tokens::COLORWAY_OCEAN_ACTIVE_LIGHT,
				tokens::COLORWAY_OCEAN_ACTIVE_DARK,
				appearance,
			),
			Self::Citrus => appearance_color(
				tokens::COLORWAY_CITRUS_ACTIVE_LIGHT,
				tokens::COLORWAY_CITRUS_ACTIVE_DARK,
				appearance,
			),
			Self::Quiet => appearance_color(
				tokens::COLORWAY_QUIET_ACTIVE_LIGHT,
				tokens::COLORWAY_QUIET_ACTIVE_DARK,
				appearance,
			),
		}
	}
	/// The washes for colour-coding cards, chips, and series, in order. Never
	/// empty.
	pub const fn washes(self, appearance: Appearance) -> &'static [Rgba] {
		match (self, appearance) {
			(Self::Sunny, Appearance::Light) => &SUNNY_LIGHT,
			(Self::Sunny, Appearance::Dark) => &SUNNY_DARK,
			(Self::Berry, Appearance::Light) => &BERRY_LIGHT,
			(Self::Berry, Appearance::Dark) => &BERRY_DARK,
			(Self::Ocean, Appearance::Light) => &OCEAN_LIGHT,
			(Self::Ocean, Appearance::Dark) => &OCEAN_DARK,
			(Self::Citrus, Appearance::Light) => &CITRUS_LIGHT,
			(Self::Citrus, Appearance::Dark) => &CITRUS_DARK,
			(Self::Quiet, Appearance::Light) => &QUIET_LIGHT,
			(Self::Quiet, Appearance::Dark) => &QUIET_DARK,
		}
	}

	/// The wash for item `index`, cycling through [`Self::washes`], so five
	/// cards get five colours.
	pub const fn wash(self, appearance: Appearance, index: usize) -> Rgba {
		let washes = self.washes(appearance);
		washes[index % washes.len()]
	}
}

#[cfg(test)]
mod tests {
	use super::*;

	#[test]
	fn hex_unpacks_channels() {
		assert_eq!(swatch::TOMATO, Rgba::new(0xfb, 0x6a, 0x50, 0xff));
		assert_eq!(Rgba::new(1, 2, 3, 0x80).css_hex(), "#01020380");
		assert_eq!(swatch::INK.css_hex(), "#2a1a40");
	}

	#[test]
	fn contrast_matches_wcag() {
		let black = Rgba::hex(0);
		let white = Rgba::hex(0xff_ff_ff);
		assert!((black.contrast(white) - 21.0).abs() < 1e-9);
		assert!((white.contrast(white) - 1.0).abs() < 1e-9);
		assert_eq!(black.contrast(white), white.contrast(black));
	}

	#[test]
	fn every_wash_keeps_readable_ink_in_both_appearances() {
		for colorway in Colorway::ALL {
			for appearance in Appearance::ALL {
				let marks = [
					colorway.marker(appearance),
					colorway.accent(appearance),
					colorway.active(appearance),
				];
				for wash in colorway.washes(appearance).iter().chain(&marks) {
					let ink = appearance.ink_on(*wash);
					assert!(
						wash.contrast(ink) >= 4.5,
						"{colorway:?} {appearance:?} {} on {} is {:.2}:1",
						ink.css_hex(),
						wash.css_hex(),
						wash.contrast(ink)
					);
				}
			}
		}
	}

	#[test]
	fn vivid_washes_take_dark_labels_on_night() {
		for wash in Colorway::Sunny.washes(Appearance::Dark) {
			assert_eq!(Appearance::Dark.ink_on(*wash), swatch::NIGHT);
		}
		assert_eq!(Appearance::Dark.ink_on(swatch::DUSK), swatch::PAPER);
	}

	#[test]
	fn washes_cycle() {
		let sunny = Colorway::Sunny;
		assert_eq!(sunny.wash(Appearance::Light, 0), swatch::BUBBLEGUM);
		assert_eq!(sunny.wash(Appearance::Light, 7), swatch::SKY);
		assert_eq!(Colorway::Quiet.wash(Appearance::Dark, 4), swatch::LILAC);
		for colorway in Colorway::ALL {
			for appearance in Appearance::ALL {
				assert!(!colorway.washes(appearance).is_empty());
			}
		}
	}

	#[test]
	fn running_text_reads_on_the_page() {
		for appearance in Appearance::ALL {
			assert!(appearance.ink().contrast(appearance.paper()) >= 7.0);
			assert!(appearance.muted_ink().contrast(appearance.paper()) >= 4.5);
			assert!(appearance.error().contrast(appearance.paper()) >= 4.5);
		}
	}

	#[test]
	fn oklab_mix_and_night_tint_match_flutter() {
		assert_eq!(mix(swatch::SKY, swatch::PAPER, 0.0), swatch::PAPER);
		assert_eq!(mix(swatch::SKY, swatch::PAPER, 1.0), swatch::SKY);
		assert_eq!(mix(swatch::SKY, swatch::PAPER, f64::NAN), swatch::PAPER);
		assert_eq!(mix(swatch::INK, swatch::PAPER, 0.46), Rgba::hex(0x95_8e_a3));
		assert_eq!(
			mix(swatch::PAPER, swatch::NIGHT, 0.46),
			Rgba::hex(0x77_76_8b)
		);
		assert_eq!(mix(swatch::INK, swatch::PAPER, 0.70), Rgba::hex(0x63_58_76));
		assert_eq!(
			mix(swatch::PAPER, swatch::NIGHT, 0.70),
			Rgba::hex(0xb1_b0_bd)
		);
		assert_eq!(mix(swatch::INK, swatch::PAPER, 0.85), Rgba::hex(0x45_38_5b));
		assert_eq!(
			mix(swatch::PAPER, swatch::NIGHT, 0.85),
			Rgba::hex(0xd7_d7_de)
		);
		assert_eq!(
			night_tint(swatch::SUNSHINE, swatch::NIGHT, 0.24),
			Rgba::hex(0x40_2c_86)
		);
		assert_eq!(
			night_tint(swatch::SKY, swatch::NIGHT, 0.24),
			Rgba::hex(0x1f_34_78)
		);
		assert_eq!(night_tint(swatch::SKY, swatch::NIGHT, 0.0), swatch::NIGHT);
	}
}

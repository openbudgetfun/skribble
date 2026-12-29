//! How checkboxes and radios are drawn: their fill, the edge round it, and the
//! size of the tick.

use crate::Palette;
use crate::Theme;
use crate::Tone;
use crate::colorway::Appearance;
use crate::colorway::mix;
use crate::colorway::shade;
use crate::tokens;

/// The line round a checkbox or a radio.
///
/// Every edge follows the control's fill, so it works with the theme's active
/// colour and with a colour of your own, in both appearances.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, Default)]
pub enum ChoiceEdge {
	/// A deeper shade of the fill by day, and light ink by night.
	///
	/// The fill stays as bright as it is given. An empty control has a softer
	/// outline by day, even in a theme with an ink of its own. The default.
	#[default]
	Shaded,
	/// The same colour as the fill, so a chosen control is one solid shape.
	///
	/// By day a bright fill deepens until it stands out from the paper, and
	/// its tick or dot turns light. An empty control has a softer outline.
	Solid,
	/// The theme's own ink, chosen or empty: dark by day and light by night.
	Ink,
}

/// How big a checkbox's tick is.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, Default)]
pub enum TickSize {
	/// Clear of the edge all round. The default.
	#[default]
	Small,
	/// Long enough to reach the edge.
	Full,
}

/// The look of an app's checkboxes and radios, beside its [`Theme`].
///
/// Start from [`ChoiceStyle::DEFAULT`], change what you need, and keep it in a
/// constant next to your theme:
///
/// ```
/// use skribble_core::ChoiceEdge;
/// use skribble_core::ChoiceStyle;
/// use skribble_core::Theme;
/// use skribble_core::TickSize;
/// use skribble_core::components;
///
/// const CHOICES: ChoiceStyle = ChoiceStyle::DEFAULT
/// 	.edge(ChoiceEdge::Ink)
/// 	.tick_size(TickSize::Full);
///
/// let theme = Theme::SKRIBBLE;
/// let mint = theme.accent_at(3);
/// let ink = components::checkbox_in(CHOICES.fill(mint), true, 1, theme);
/// assert_eq!(ink.square.outline, Some(theme.ink()));
/// assert_eq!(ink.square.content_tone(), theme.on(mint));
/// ```
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, Default)]
#[non_exhaustive]
pub struct ChoiceStyle {
	/// The line round the control.
	pub edge: ChoiceEdge,
	/// The size of a checkbox's tick. Radios ignore it.
	pub tick_size: TickSize,
	/// The fill of a chosen control, or `None` for [`Theme::active`].
	pub fill: Option<Tone>,
}

/// The tones of one control.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(crate) struct ChoiceTones {
	pub fill: Tone,
	pub edge: Tone,
	/// The tick or the dot.
	pub mark: Tone,
}

impl ChoiceStyle {
	/// A shaded edge, a small tick, and the theme's active colour.
	pub const DEFAULT: Self = Self {
		edge: ChoiceEdge::Shaded,
		tick_size: TickSize::Small,
		fill: None,
	};

	/// This style with `edge` round the control.
	#[must_use]
	pub const fn edge(self, edge: ChoiceEdge) -> Self {
		Self { edge, ..self }
	}

	/// This style with ticks of `tick_size`.
	#[must_use]
	pub const fn tick_size(self, tick_size: TickSize) -> Self {
		Self { tick_size, ..self }
	}

	/// This style filled with `fill` when chosen, such as a category's own
	/// colour. The edge and the mark follow it.
	#[must_use]
	pub const fn fill(self, fill: Tone) -> Self {
		Self {
			fill: Some(fill),
			..self
		}
	}

	/// The tones of a control that is `chosen` or empty.
	pub(crate) fn tones(self, chosen: bool, theme: &Theme) -> ChoiceTones {
		if chosen {
			self.chosen(theme)
		} else {
			ChoiceTones {
				fill: theme.paper(),
				edge: self.empty_edge(theme),
				mark: theme.ink(),
			}
		}
	}

	fn chosen(self, theme: &Theme) -> ChoiceTones {
		let color = self.fill.unwrap_or(theme.active());
		let deepened = |step: f64| Tone {
			light: shade(color.light, theme.light.paper, step),
			dark: shade(color.dark, theme.dark.paper, step),
		};
		let (fill, edge) = match self.edge {
			ChoiceEdge::Shaded => {
				let edge = Tone {
					light: deepened(tokens::CHOICE_EDGE_STEP).light,
					dark: theme.dark.ink,
				};
				(color, edge)
			}
			ChoiceEdge::Solid => {
				let fill = deepened(0.0);
				(fill, fill)
			}
			ChoiceEdge::Ink => (color, theme.ink()),
		};
		ChoiceTones {
			fill,
			edge,
			mark: theme.on(fill),
		}
	}

	fn empty_edge(self, theme: &Theme) -> Tone {
		// Unlike `Theme::control_border`, a theme's own ink softens too: next
		// to a coloured edge, a full-strength empty one is the loudest of all.
		let soft = |palette: &Palette| mix(palette.ink, palette.paper, tokens::OUTLINE_CONTROL);
		match self.edge {
			ChoiceEdge::Shaded => Tone {
				light: soft(&theme.light),
				dark: theme.control_border().get(Appearance::Dark),
			},
			ChoiceEdge::Solid => Tone {
				light: soft(&theme.light),
				dark: soft(&theme.dark),
			},
			ChoiceEdge::Ink => theme.ink(),
		}
	}
}

#[cfg(test)]
mod tests {
	use super::*;
	use crate::InkPaint;
	use crate::colorway::Colorway;
	use crate::colorway::Rgba;
	use crate::components::checkbox_in;
	use crate::components::radio_in;

	const EDGES: [ChoiceEdge; 3] = [ChoiceEdge::Shaded, ChoiceEdge::Solid, ChoiceEdge::Ink];
	const VIOLET: Tone = Tone::fixed(Rgba::hex(0xa4_8b_ff));

	/// Every built-in theme, with the grounds a control stands on: the paper
	/// and each tint.
	fn themes() -> impl Iterator<Item = (Theme, Vec<Tone>)> {
		Colorway::ALL.into_iter().map(|colorway| {
			let theme = Theme::colorway(colorway);
			let grounds = std::iter::once(theme.paper()).chain((0..6).map(|i| theme.tint_at(i)));
			(theme, grounds.collect())
		})
	}

	#[test]
	fn marks_and_edges_stand_out_in_every_built_in_theme() {
		for (theme, grounds) in themes() {
			let washes = (0..6).map(|index| theme.accent_at(index));
			for fill in washes.chain([theme.active(), VIOLET]) {
				for edge in EDGES {
					let style = ChoiceStyle::DEFAULT.edge(edge).fill(fill);
					let [chosen, empty] = [true, false].map(|chosen| style.tones(chosen, &theme));
					for appearance in Appearance::ALL {
						let what = format!("{edge:?} {appearance:?} {}", fill.light.css_hex());
						let ratio =
							|a: Tone, b: Tone| a.get(appearance).contrast(b.get(appearance));
						let mark = ratio(chosen.mark, chosen.fill);
						assert!(mark >= 4.5, "{what} mark: {mark}");
						for &ground in &grounds {
							for tones in [chosen, empty] {
								let line = ratio(tones.edge, ground);
								assert!(line >= 3.0, "{what} edge: {line}");
							}
						}
					}
				}
			}
		}
	}

	#[test]
	fn any_colour_of_your_own_stands_out() {
		let theme = Theme::SKRIBBLE;
		for hex in [0xf7_f2_ff, 0x1a_15_30, 0x5b_3f_e0, 0x77_77_77, 0x00_64_00] {
			for edge in EDGES {
				let style = ChoiceStyle::DEFAULT.edge(edge).fill(Rgba::hex(hex).into());
				let tones = style.tones(true, &theme);
				for appearance in Appearance::ALL {
					let paper = theme.paper().get(appearance);
					let ratio = tones.edge.get(appearance).contrast(paper);
					assert!(ratio >= 3.0, "{edge:?} {appearance:?} {hex:06x}: {ratio}");
				}
			}
		}
	}

	#[test]
	fn a_shaded_edge_is_always_deeper_than_its_fill() {
		let theme = Theme::SKRIBBLE;
		for hex in [0xa4_8b_ff, 0x5b_3f_e0, 0xff_5c_9e] {
			let tones = ChoiceStyle::DEFAULT
				.fill(Rgba::hex(hex).into())
				.tones(true, &theme);
			assert_eq!(tones.fill.light, Rgba::hex(hex));
			assert!(tones.edge.light.luminance() < tones.fill.light.luminance() * 0.7);
			assert_eq!(tones.edge.dark, theme.ink().dark);
		}
		// One solid shape keeps a colour that stands out already.
		let deep = Tone::fixed(Rgba::hex(0x5b_3f_e0));
		let solid = ChoiceStyle::DEFAULT
			.edge(ChoiceEdge::Solid)
			.fill(deep)
			.tones(true, &theme);
		assert_eq!(
			(solid.fill.light, solid.edge.light),
			(deep.light, deep.light)
		);
		assert_eq!(solid.mark.light, theme.paper().light);
	}

	#[test]
	fn an_empty_control_is_softer_even_in_ink_of_your_own() {
		let mut theme = Theme::SKRIBBLE;
		theme.light.ink = Rgba::hex(0x1f_1a_2e);
		theme.dark.ink = Rgba::hex(0xf7_f2_ff);
		let empty = |edge| ChoiceStyle::DEFAULT.edge(edge).tones(false, &theme).edge;
		let paper = theme.paper();

		let shaded = empty(ChoiceEdge::Shaded);
		assert!(shaded.light.contrast(paper.light) < theme.ink().light.contrast(paper.light));
		assert_eq!(shaded.dark, theme.ink().dark);
		let solid = empty(ChoiceEdge::Solid);
		assert_eq!(solid.light, shaded.light);
		assert!(solid.dark.contrast(paper.dark) < theme.ink().dark.contrast(paper.dark));
		assert_eq!(empty(ChoiceEdge::Ink), theme.ink());
	}

	#[test]
	fn a_tick_is_small_or_full_whatever_the_edge() {
		let theme = Theme::SKRIBBLE;
		for edge in EDGES {
			let span = |tick_size| {
				let style = ChoiceStyle::DEFAULT.edge(edge).tick_size(tick_size);
				let tick = checkbox_in(style, true, 1, theme).tick.expect("a tick");
				let drawing = tick.drawing();
				assert_eq!((drawing.width, drawing.height), (24.0, 24.0));
				let half_pen = drawing
					.paths
					.iter()
					.map(|path| match path.paint {
						InkPaint::Stroke { width, .. } => f64::from(width) / 2.0,
						InkPaint::Fill(_) => 0.0,
					})
					.fold(0.0, f64::max);
				let (mut least, mut most) = (f64::MAX, f64::MIN);
				for path in &drawing.paths {
					let numbers = path.data.split(|c: char| !(c.is_ascii_digit() || c == '.'));
					for number in numbers.filter_map(|number| number.parse::<f64>().ok()) {
						least = least.min(number);
						most = most.max(number);
					}
				}
				(least - half_pen, most + half_pen)
			};
			// The inside of the edge: its ideal line is 2.5 in, with half a pen.
			let clear = 2.5 + 1.0 + 0.75;
			let (least, most) = span(TickSize::Small);
			assert!(least > clear && most < 24.0 - clear, "{least} to {most}");
			let (least, most) = span(TickSize::Full);
			assert!(least < clear || most > 24.0 - clear, "{least} to {most}");
		}
	}

	#[test]
	fn a_radio_is_the_checkbox_s_pair() {
		let theme = Theme::SKRIBBLE;
		for edge in EDGES {
			for chosen in [true, false] {
				let style = ChoiceStyle::DEFAULT.edge(edge).fill(VIOLET);
				let checkbox = checkbox_in(style, chosen, 1, theme);
				let radio = radio_in(style, chosen, 1, theme);
				assert_eq!(radio.ring.outline, checkbox.square.outline);
				assert_eq!(radio.ring.fill, checkbox.square.fill);
				let dot = radio.dot.and_then(|dot| dot.fill).map(|fill| fill.tone);
				assert_eq!(dot, checkbox.tick.and_then(|tick| tick.outline));
				let full = style.tick_size(TickSize::Full);
				assert_eq!(radio_in(full, chosen, 1, theme), radio);
			}
		}
	}
}

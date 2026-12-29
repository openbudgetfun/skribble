//! The ink of each skribble component, ready for a framework to lay out.
//!
//! A recipe answers "what does this component draw?" and leaves layout,
//! events, and accessibility to the framework adapter: a button recipe gives
//! the rough rectangle and its fill, and the adapter puts it behind a real,
//! labelled button. Every adapter that uses these recipes draws the same
//! component the same way, from the same seed.
//!
//! ```
//! use skribble_core::Theme;
//! use skribble_core::components;
//! use skribble_core::components::ButtonVariant;
//!
//! let theme = Theme::SKRIBBLE;
//! let save = components::button(ButtonVariant::Primary, 1, theme);
//! assert_eq!(save.content_tone(), theme.on_accent());
//! let drawing = save.drawing();
//! assert!(!drawing.is_empty());
//! ```

use skribble_rough::FillStyle;

use crate::Canvas;
use crate::ChoiceStyle;
use crate::Ink;
use crate::InkShape;
use crate::Meadow;
use crate::Theme;
use crate::TickSize;
use crate::Tone;
use crate::tokens;

/// The canvas a button's border is drawn on.
pub const BUTTON_CANVAS: Canvas = Canvas::new(160.0, 48.0).inset(2.5);
/// The canvas a box's border is drawn on.
pub const BOX_CANVAS: Canvas = Canvas::new(240.0, 120.0);
/// The canvas a card's border is drawn on. Its hatching is 7 units apart, the
/// gap Flutter's `WiredCard` draws in logical pixels.
pub const CARD_CANVAS: Canvas = Canvas::new(320.0, 200.0).gap(tokens::HACHURE_GAP_CARD);
/// The canvas a circle is drawn on.
pub const CIRCLE_CANVAS: Canvas = Canvas::new(120.0, 120.0).inset(4.0);
/// The canvas a badge's capsule is drawn on.
pub const BADGE_CANVAS: Canvas = Canvas::new(96.0, 28.0).inset(2.5).gap(5.0);
/// The canvas a text field's frame is drawn on.
pub const INPUT_CANVAS: Canvas = Canvas::new(280.0, 44.0).inset(2.5);
/// The canvas a divider is drawn on.
pub const DIVIDER_CANVAS: Canvas = Canvas::new(600.0, 12.0).inset(2.0);
/// The canvas a checkbox's square and tick, and a radio's ring, are drawn on.
pub const MARK_CANVAS: Canvas = Canvas::new(24.0, 24.0).inset(2.5).gap(4.0);
/// The canvas a [small](TickSize::Small) tick is drawn on. It covers the same
/// box as [`MARK_CANVAS`], and its deeper inset keeps the tick clear of the edge.
pub const SMALL_TICK_CANVAS: Canvas = Canvas::new(24.0, 24.0).inset(SMALL_TICK_INSET);
const SMALL_TICK_INSET: f64 = 12.0 - (12.0 - Canvas::DEFAULT_INSET) * tokens::CHOICE_SMALL_TICK;
/// The canvas a radio's dot is drawn on.
pub const DOT_CANVAS: Canvas = Canvas::new(24.0, 24.0).inset(7.0);
/// The canvas a switch's track is drawn on.
pub const TRACK_CANVAS: Canvas = Canvas::new(52.0, 28.0).inset(2.5).gap(5.0);
/// The canvas a switch's knob is drawn on.
pub const KNOB_CANVAS: Canvas = Canvas::new(20.0, 20.0).inset(2.0);
/// The canvas a 20 px progress bar's track is drawn on.
pub const PROGRESS_CANVAS: Canvas = Canvas::new(240.0, 20.0).inset(2.5).gap(6.0);
/// The canvas an underline or strike is drawn on.
pub const LINE_CANVAS: Canvas = Canvas::new(100.0, 10.0).inset(2.0);
/// The short strip an underline highlight is drawn on, near its box bottom.
///
/// Its height matches a 16 px text line's highlight box, so stretching it to
/// typical text keeps the cubic's rise, bow and jitter near their real size.
const UNDERLINE_CANVAS: Canvas = Canvas::new(100.0, 32.0).inset(2.0);
/// The canvas a circle, box, or marker around text is drawn on.
pub const LOOP_CANVAS: Canvas = Canvas::new(100.0, 40.0).inset(2.0);

/// The width of a switch, in logical pixels.
pub const SWITCH_WIDTH: f32 = 52.0;
/// The height of a switch, in logical pixels.
pub const SWITCH_HEIGHT: f32 = 28.0;
/// The width and height of a switch's knob, in logical pixels.
pub const KNOB_SIZE: f32 = 20.0;
/// The distance from the top of a switch to its knob, in logical pixels.
pub const KNOB_TOP: f32 = 4.0;

/// Corner radius for a card, in nominal canvas units, matching Flutter's `WiredCard`.
pub const CARD_RADIUS: f64 = tokens::RADIUS_CARD;
/// Corner radius for a box, in nominal canvas units, matching `skribble_jaspr`'s `WiredBox`.
pub const BOX_RADIUS: f64 = tokens::RADIUS_BOX;
/// Corner radius for a text field, in nominal canvas units, matching Flutter's `WiredInput`.
pub const INPUT_RADIUS: f64 = tokens::RADIUS_INPUT;
/// Corner radius for a button, in nominal canvas units, matching Flutter's buttons.
pub const BUTTON_RADIUS: f64 = tokens::RADIUS_BUTTON;
/// Corner radius for a checkbox, in nominal canvas units, matching Flutter's `WiredCheckbox`.
pub const CHECKBOX_RADIUS: f64 = tokens::RADIUS_CHECKBOX;
/// Corner radius for a progress bar, in nominal canvas units, matching Flutter's `WiredProgress`.
pub const PROGRESS_RADIUS: f64 = 6.0;

/// How much a button stands out.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub enum ButtonVariant {
	/// Filled with the accent: the one action a screen is about.
	#[default]
	Primary,
	/// An outline round bare paper, for every other action.
	Secondary,
}

// Keep fills and labels intact while scaling outlines with the caller's pen.
const fn surface(theme: Theme) -> Theme {
	Theme {
		stroke_width: theme.stroke_width * tokens::PEN_SURFACE,
		..theme
	}
}

const fn control(theme: Theme, selected: bool) -> Theme {
	if selected {
		theme
	} else {
		Theme {
			stroke_width: theme.stroke_width * tokens::PEN_CONTROL,
			..theme
		}
	}
}

// A stroke this short needs a steadier hand, or its two passes fork, and a
// slightly fuller pen, to stay as clear as a full one.
fn small_tick(theme: Theme) -> Theme {
	Theme {
		stroke_width: theme.stroke_width * 1.125,
		roughness: theme.roughness * 0.5,
		..theme
	}
}

/// A button's border: a rough rounded rectangle, filled with the accent when
/// it is the primary action and with bare paper when it is not, so it stands
/// off a tinted page. Draw its label in [`Ink::content_tone`].
pub fn button(variant: ButtonVariant, seed: i64, theme: Theme) -> Ink {
	let (fill, outline) = match variant {
		ButtonVariant::Primary => (theme.accent(), theme.ink()),
		ButtonVariant::Secondary => (theme.paper(), theme.outlined_button_border()),
	};
	Ink::outline(
		InkShape::RoundedRectangle {
			radius: BUTTON_RADIUS,
		},
		BUTTON_CANVAS,
		seed,
		control(theme, variant == ButtonVariant::Primary),
	)
	.outlined(outline)
	.filled(FillStyle::Solid, fill)
}

/// A box's border, optionally filled; the fill defaults to the marker.
pub fn boxed(seed: i64, fill_style: FillStyle, fill: Option<Tone>, theme: Theme) -> Ink {
	Ink::outline(
		InkShape::RoundedRectangle { radius: BOX_RADIUS },
		BOX_CANVAS,
		seed,
		theme,
	)
	.filled(fill_style, fill.unwrap_or(theme.marker()))
}

/// A card's border, optionally filled; the fill defaults to the marker.
///
/// Colour-code a run of cards with [`Theme::accent_at`]. The outline softens
/// into the wash whether the card is solid or hatched; a bare card keeps the
/// plain paper outline. A hatched card is coloured in as Flutter's is: with
/// the theme's full pen under the lighter surface outline, in lines 7 units
/// apart on [`CARD_CANVAS`]. The hatching stretches with the card, so its
/// lines spread further apart on a card much wider or taller than that canvas.
pub fn card(seed: i64, fill_style: FillStyle, fill: Option<Tone>, theme: Theme) -> Ink {
	let wash = fill.unwrap_or(theme.marker());
	let bordered_wash = (fill_style != FillStyle::None).then_some(wash);
	Ink::outline(
		InkShape::RoundedRectangle {
			radius: CARD_RADIUS,
		},
		CARD_CANVAS,
		seed,
		surface(theme),
	)
	.outlined(theme.surface_border(bordered_wash))
	.filled(fill_style, wash)
	// The outline uses the surface pen; the hatching keeps the full one.
	.sketched(1.0 / tokens::PEN_SURFACE)
}

/// The frame of a panel with a [`Meadow`] in it: a card's, in the ink of the
/// sky. The meadow is its fill, inside the line.
pub fn meadow_frame(meadow: &Meadow) -> Ink {
	Ink::outline(
		InkShape::RoundedRectangle {
			radius: CARD_RADIUS,
		},
		CARD_CANVAS,
		meadow.seed,
		surface(meadow.theme),
	)
	.outlined(meadow.theme.surface_border(Some(meadow.sky())))
}

/// A rough ellipse around content, optionally filled; the fill defaults to
/// the marker.
pub fn circle(seed: i64, fill_style: FillStyle, fill: Option<Tone>, theme: Theme) -> Ink {
	Ink::outline(InkShape::Ellipse, CIRCLE_CANVAS, seed, theme)
		.filled(fill_style, fill.unwrap_or(theme.marker()))
}

/// A badge's capsule, filled like a sticker; the fill defaults to the first
/// of the content accents, because a count is news and not an action.
pub fn badge(seed: i64, fill_style: FillStyle, fill: Option<Tone>, theme: Theme) -> Ink {
	Ink::outline(InkShape::Capsule, BADGE_CANVAS, seed, theme)
		.filled(fill_style, fill.unwrap_or(theme.accent_at(0)))
}

/// A text field's frame: a sheet of paper, so the field stands out on a
/// tinted panel.
pub fn input(seed: i64, theme: Theme) -> Ink {
	Ink::outline(
		InkShape::RoundedRectangle {
			radius: INPUT_RADIUS,
		},
		INPUT_CANVAS,
		seed,
		control(theme, false),
	)
	.outlined(theme.control_border())
	.filled(FillStyle::Solid, theme.paper())
}

/// A rough horizontal rule.
pub fn divider(seed: i64, theme: Theme) -> Ink {
	Ink::outline(InkShape::Rule, DIVIDER_CANVAS, seed, surface(theme))
		.outlined(theme.surface_border(None))
}

/// The ink of a checkbox.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct CheckboxInk {
	/// The rough rounded square, filled with the active colour when checked
	/// and with paper when not.
	pub square: Ink,
	/// The tick, when checked, in the ink or paper that reads on the fill. It
	/// covers the square's whole box, whatever its size, and draws over it.
	pub tick: Option<Ink>,
}

/// A checkbox in the default [`ChoiceStyle`]: a rough rounded square that fills
/// with the active colour and gets a tick when `checked`.
pub fn checkbox(checked: bool, seed: i64, theme: Theme) -> CheckboxInk {
	checkbox_in(ChoiceStyle::DEFAULT, checked, seed, theme)
}

/// A [`checkbox`] in `style`, which has its edge, its tick, and its fill.
pub fn checkbox_in(style: ChoiceStyle, checked: bool, seed: i64, theme: Theme) -> CheckboxInk {
	let tones = style.tones(checked, &theme);
	CheckboxInk {
		square: Ink::outline(
			InkShape::RoundedRectangle {
				radius: CHECKBOX_RADIUS,
			},
			MARK_CANVAS,
			seed,
			control(theme, checked),
		)
		.outlined(tones.edge)
		.filled(FillStyle::Solid, tones.fill),
		tick: checked.then(|| {
			let (canvas, theme) = match style.tick_size {
				TickSize::Small => (SMALL_TICK_CANVAS, small_tick(theme)),
				TickSize::Full => (MARK_CANVAS, theme),
			};
			Ink::outline(InkShape::Check, canvas, seed.wrapping_add(1), theme).outlined(tones.mark)
		}),
	}
}

/// The ink of a radio button.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct RadioInk {
	/// The rough circle, filled with the active colour when selected and with
	/// paper when not.
	pub ring: Ink,
	/// The dot, when selected, in the ink or paper that reads on the fill. It
	/// draws over the ring.
	pub dot: Option<Ink>,
}

/// A radio button in the default [`ChoiceStyle`]: a rough circle that fills
/// with the active colour and gets a dot when `selected`.
pub fn radio(selected: bool, seed: i64, theme: Theme) -> RadioInk {
	radio_in(ChoiceStyle::DEFAULT, selected, seed, theme)
}

/// A [`radio`] in `style`, which has its edge and its fill.
pub fn radio_in(style: ChoiceStyle, selected: bool, seed: i64, theme: Theme) -> RadioInk {
	let tones = style.tones(selected, &theme);
	RadioInk {
		ring: Ink::outline(
			InkShape::Ellipse,
			MARK_CANVAS,
			seed,
			control(theme, selected),
		)
		.outlined(tones.edge)
		.filled(FillStyle::Solid, tones.fill),
		dot: selected.then(|| {
			Ink::outline(InkShape::Ellipse, DOT_CANVAS, seed.wrapping_add(1), theme)
				.without_outline()
				.filled(FillStyle::Solid, tones.mark)
		}),
	}
}

/// The ink of a switch.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct SwitchInk {
	/// The rough capsule, filled with the active colour when on and with paper
	/// when off. It is [`SWITCH_WIDTH`] by [`SWITCH_HEIGHT`].
	pub track: Ink,
	/// The paper knob, [`KNOB_SIZE`] square, drawn over the track.
	pub knob: Ink,
	/// The knob's distance from the track's left edge, in logical pixels: at
	/// the end when on, at the start when off.
	pub knob_left: f32,
}

/// A switch: a rough capsule that fills with the active colour, and a knob that
/// slides to the end when `on`.
pub fn switch(on: bool, seed: i64, theme: Theme) -> SwitchInk {
	let (fill, outline) = if on {
		(theme.active(), theme.ink())
	} else {
		(theme.paper(), theme.control_border())
	};
	SwitchInk {
		track: Ink::outline(InkShape::Capsule, TRACK_CANVAS, seed, control(theme, on))
			.outlined(outline)
			.filled(FillStyle::Solid, fill),
		knob: Ink::outline(InkShape::Ellipse, KNOB_CANVAS, seed.wrapping_add(1), theme)
			.filled(FillStyle::Solid, theme.paper()),
		knob_left: if on {
			SWITCH_WIDTH - KNOB_SIZE - KNOB_TOP
		} else {
			KNOB_TOP
		},
	}
}

/// The ink of a progress bar.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct ProgressInk {
	/// The rough track, drawn over the filling.
	pub track: Ink,
	/// The solid active filling, when anything is done. It covers the share of
	/// the track's width given by [`Self::done`].
	pub filling: Option<Ink>,
	/// The share done, from 0 to 1. NaN counts as nothing done.
	pub done: f64,
	/// The share done as a whole percentage, for assistive technology.
	pub percent: f64,
}

/// A 20 px progress bar at `value`, clamped to 0 through 1.
pub fn progress(value: f64, seed: i64, theme: Theme) -> ProgressInk {
	let done = if value.is_nan() {
		0.0
	} else {
		value.clamp(0.0, 1.0)
	};
	// Adding zero turns a clamped `-0.0` into `0`.
	let percent = (done * 100.0).round() + 0.0;
	let shape = InkShape::RoundedRectangle {
		radius: PROGRESS_RADIUS,
	};
	let filling = (done > 0.0).then(|| {
		let canvas = Canvas {
			width: PROGRESS_CANVAS.width * done,
			..PROGRESS_CANVAS
		};
		Ink::outline(shape, canvas, seed.wrapping_add(1), theme)
			.without_outline()
			.filled(FillStyle::Solid, theme.active())
	});
	ProgressInk {
		track: Ink::outline(shape, PROGRESS_CANVAS, seed, theme),
		filling,
		done,
		percent,
	}
}

/// The mark a highlight draws around text.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub enum HighlightKind {
	/// A rough line under the text.
	#[default]
	Underline,
	/// A rough loop around the text, like a circled word.
	Circle,
	/// A highlighter stroke behind the text.
	Marker,
	/// A rough line through the text.
	Strikethrough,
	/// A rough rectangle around the text.
	Box,
}

/// The ink of a highlight.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct HighlightInk {
	/// The mark.
	pub ink: Ink,
	/// The tone of the marked text.
	pub text: Tone,
	/// Whether the mark paints over the text, as a strike does, rather than
	/// behind it.
	pub over_text: bool,
}

/// A pen mark around text. `color` defaults to the accent for an underline,
/// the ink for the other pen marks, and the marker for [`HighlightKind::Marker`].
///
/// An underline draws at twice [`Theme::stroke_width`], matching Flutter's
/// `WiredHighlight`, and scales with a custom pen. Its cubic rises and bows
/// through a short canvas near the box bottom, keeping the hand visible at
/// typical text sizes without clipping; the strike and the other pen marks
/// keep the base pen. The 8%-of-height floor Flutter applies to an underline
/// is not available here because an [`Ink`] stretches to a box whose final
/// height the recipe does not know.
pub fn highlight(
	kind: HighlightKind,
	color: Option<Tone>,
	seed: i64,
	theme: Theme,
) -> HighlightInk {
	let pen = |default: Tone| color.unwrap_or(default);
	let outline = |shape: InkShape, canvas: Canvas, tone: Tone, theme: Theme| {
		Ink::outline(shape, canvas, seed, theme).outlined(tone)
	};
	// Flutter paints underline highlights at twice the theme pen.
	let underline_theme = Theme {
		stroke_width: theme.stroke_width * 2.0,
		..theme
	};
	let (ink, text) = match kind {
		HighlightKind::Underline => (
			outline(
				InkShape::Underline,
				UNDERLINE_CANVAS,
				pen(theme.accent()),
				underline_theme,
			),
			theme.ink(),
		),
		HighlightKind::Strikethrough => (
			outline(InkShape::Rule, LINE_CANVAS, pen(theme.ink()), theme),
			theme.ink(),
		),
		HighlightKind::Circle => (
			outline(InkShape::Ellipse, LOOP_CANVAS, pen(theme.ink()), theme),
			theme.ink(),
		),
		HighlightKind::Box => (
			outline(InkShape::Rectangle, LOOP_CANVAS, pen(theme.ink()), theme),
			theme.ink(),
		),
		HighlightKind::Marker => {
			let wash = pen(theme.marker());
			(
				Ink::outline(InkShape::Marker, LOOP_CANVAS, seed, theme)
					.without_outline()
					.filled(FillStyle::Solid, wash),
				theme.on(wash),
			)
		}
	};
	HighlightInk {
		ink,
		text,
		over_text: kind == HighlightKind::Strikethrough,
	}
}

#[cfg(test)]
mod tests {
	use super::*;
	use crate::InkPaint;
	use crate::Palette;
	use crate::colorway::swatch;

	const THEME: Theme = Theme::SKRIBBLE;

	#[test]
	fn the_primary_button_is_the_loud_one() {
		let primary = button(ButtonVariant::Primary, 1, THEME);
		assert_eq!(
			primary.shape,
			InkShape::RoundedRectangle {
				radius: BUTTON_RADIUS
			}
		);
		assert!(primary.is_solid());
		assert_eq!(primary.outline, Some(THEME.ink()));
		assert_eq!(primary.fill.map(|fill| fill.tone), Some(THEME.accent()));
		assert_eq!(primary.content_tone(), THEME.on_accent());
		let secondary = button(ButtonVariant::Secondary, 1, THEME);
		assert_eq!(
			secondary.shape,
			InkShape::RoundedRectangle {
				radius: BUTTON_RADIUS
			}
		);
		assert_eq!(secondary.fill.map(|fill| fill.tone), Some(THEME.paper()));
		assert_eq!(secondary.outline, Some(THEME.outlined_button_border()));
		assert_eq!(secondary.content_tone(), THEME.ink());
	}

	#[test]
	fn containers_default_to_the_marker_and_take_any_wash() {
		let plain = boxed(1, FillStyle::Hachure, None, THEME);
		assert_eq!(
			plain.shape,
			InkShape::RoundedRectangle { radius: BOX_RADIUS }
		);
		assert_eq!(plain.outline, Some(THEME.ink()));
		assert_eq!(plain.fill.map(|fill| fill.tone), Some(THEME.marker()));
		let coded = card(2, FillStyle::Solid, Some(THEME.accent_at(1)), THEME);
		assert_eq!(
			coded.shape,
			InkShape::RoundedRectangle {
				radius: CARD_RADIUS
			}
		);
		assert_eq!(
			coded.outline,
			Some(THEME.surface_border(Some(THEME.accent_at(1))))
		);
		assert_eq!(coded.content_tone(), THEME.on(THEME.accent_at(1)));
		let bare_card = card(2, FillStyle::None, None, THEME);
		assert_eq!(bare_card.outline, Some(THEME.surface_border(None)));
		let hatched_card = card(2, FillStyle::Hachure, Some(THEME.accent_at(1)), THEME);
		assert_eq!(
			hatched_card.outline,
			Some(THEME.surface_border(Some(THEME.accent_at(1))))
		);
		let marker_hatched = card(2, FillStyle::Hachure, None, THEME);
		assert_eq!(
			marker_hatched.outline,
			Some(THEME.surface_border(Some(THEME.marker())))
		);
		assert_eq!(
			circle(3, FillStyle::None, None, THEME).shape,
			InkShape::Ellipse
		);
		let sticker = badge(4, FillStyle::Solid, None, THEME);
		assert_eq!(sticker.shape, InkShape::Capsule);
		assert_eq!(sticker.fill.map(|fill| fill.tone), Some(THEME.accent_at(0)));
	}

	#[test]
	fn toggles_fill_active_and_add_their_mark_only_when_on() {
		let unchecked = checkbox(false, 1, THEME);
		assert_eq!(
			unchecked.square.shape,
			InkShape::RoundedRectangle {
				radius: CHECKBOX_RADIUS
			}
		);
		assert_eq!(
			unchecked.square.fill.map(|fill| fill.tone),
			Some(THEME.paper())
		);
		assert_eq!(unchecked.square.outline, Some(THEME.control_border()));
		assert!(unchecked.tick.is_none());

		let checked = checkbox(true, 1, THEME);
		assert_eq!(
			checked.square.shape,
			InkShape::RoundedRectangle {
				radius: CHECKBOX_RADIUS
			}
		);
		assert!(checked.square.is_solid());
		assert_eq!(
			checked.square.fill.map(|fill| fill.tone),
			Some(THEME.active())
		);
		let edge = checked.square.outline.expect("an edge");
		assert_ne!(edge.light, THEME.ink().light);
		assert_eq!(edge.dark, THEME.ink().dark);
		let tick = checked.tick.expect("a tick");
		assert_eq!(tick.shape, InkShape::Check);
		assert_eq!(tick.outline, Some(THEME.on_active()));
		assert_ne!(tick.seed, checked.square.seed);
		assert_eq!(
			checked.square.drawing().paths[0].paint,
			InkPaint::Fill(THEME.active())
		);

		let unselected = radio(false, 1, THEME);
		assert_eq!(
			unselected.ring.fill.map(|fill| fill.tone),
			Some(THEME.paper())
		);
		assert_eq!(unselected.ring.outline, Some(THEME.control_border()));
		assert!(unselected.dot.is_none());

		let selected = radio(true, 1, THEME);
		assert!(selected.ring.is_solid());
		assert_eq!(
			selected.ring.fill.map(|fill| fill.tone),
			Some(THEME.active())
		);
		assert_eq!(selected.ring.outline, Some(edge));
		assert_eq!(
			selected.ring.drawing().paths[0].paint,
			InkPaint::Fill(THEME.active())
		);
		let dot = selected.dot.expect("a dot");
		assert!(dot.outline.is_none());
		assert!(dot.is_solid());
		assert_eq!(dot.fill.map(|fill| fill.tone), Some(THEME.on_active()));
	}

	#[test]
	fn a_switch_slides_its_knob_and_fills_its_track() {
		let off = switch(false, 1, THEME);
		let on = switch(true, 1, THEME);
		assert_eq!(off.track.fill.map(|fill| fill.tone), Some(THEME.paper()));
		assert_eq!(off.track.outline, Some(THEME.control_border()));
		assert_eq!(on.track.outline, Some(THEME.ink()));
		assert_eq!(on.track.fill.map(|fill| fill.tone), Some(THEME.active()));
		assert_eq!(off.knob_left, 4.0);
		assert_eq!(on.knob_left, 28.0);
		assert_eq!(on.knob.fill.map(|fill| fill.tone), Some(THEME.paper()));
	}

	#[test]
	fn progress_clamps_rounds_and_fills_solid() {
		assert_eq!(progress(0.426, 1, THEME).percent, 43.0);
		assert_eq!(
			progress(-1.0, 1, THEME).percent.to_bits(),
			0.0_f64.to_bits()
		);
		assert!(progress(f64::NAN, 1, THEME).filling.is_none());
		let full = progress(4.0, 1, THEME);
		assert_eq!(full.done, 1.0);
		assert_eq!(full.track.canvas.height, 20.0);
		assert_eq!(full.track.canvas.width, PROGRESS_CANVAS.width);
		let half = progress(0.5, 1, THEME).filling.expect("a filling");
		assert_eq!(half.canvas.width, PROGRESS_CANVAS.width / 2.0);
		assert!(half.outline.is_none());
		assert!(half.is_solid());
		assert_eq!(half.fill.map(|fill| fill.tone), Some(THEME.active()));
		let drawing = half.drawing();
		assert_eq!(drawing.paths.len(), 1);
		assert_eq!(drawing.paths[0].paint, InkPaint::Fill(THEME.active()));
	}

	#[test]
	fn underline_highlights_use_twice_the_pen_and_fit_their_box() {
		let thick = Theme {
			stroke_width: 3.0,
			..THEME
		};
		let underline = highlight(HighlightKind::Underline, None, 1, thick);
		let drawing = underline.ink.drawing();
		let InkPaint::Stroke { width, tone } = drawing.paths[0].paint else {
			panic!("an underline is a stroke");
		};
		assert_eq!(width, 6.0);
		assert_eq!(tone, thick.accent());
		for kind in [
			HighlightKind::Strikethrough,
			HighlightKind::Circle,
			HighlightKind::Box,
		] {
			let drawing = highlight(kind, None, 1, thick).ink.drawing();
			let InkPaint::Stroke { width, .. } = drawing.paths[0].paint else {
				panic!("{kind:?} is a stroke");
			};
			assert_eq!(width, 3.0, "{kind:?}");
		}

		let custom = Theme {
			light: Palette {
				accent: swatch::MINT,
				..Palette::LIGHT
			},
			dark: Palette {
				accent: swatch::LIME,
				..Palette::DARK
			},
			..THEME
		};
		assert_eq!(
			highlight(HighlightKind::Underline, None, 1, custom)
				.ink
				.outline,
			Some(custom.accent())
		);
		assert_eq!(
			highlight(
				HighlightKind::Underline,
				Some(Tone::fixed(swatch::GRAPE)),
				1,
				custom,
			)
			.ink
			.outline,
			Some(Tone::fixed(swatch::GRAPE))
		);

		// Scale each 50-seed underline to a 200x32 highlight box, matching a
		// 16 px text line and the 8 px bottom padding. It must keep the hand's
		// rise and bow and stay inside the box after stroke width is added.
		let mut lines = std::collections::HashSet::new();
		for seed in 1..=50 {
			let drawing = highlight(HighlightKind::Underline, None, seed, THEME)
				.ink
				.drawing();
			let InkPaint::Stroke { width, .. } = drawing.paths[0].paint else {
				panic!("an underline is a stroke");
			};
			let half = f64::from(width) / 2.0;
			let mut values = Vec::new();
			let mut value = String::new();
			for character in drawing.paths[0].data.chars().chain([' ']) {
				if character.is_ascii_digit() || character == '.' || character == '-' {
					value.push(character);
				} else if !value.is_empty() {
					values.push(value.parse::<f64>().expect("a path number"));
					value.clear();
				}
			}
			assert_eq!(values.len(), 8, "seed {seed}: one move and one cubic");
			let scale_x = 200.0 / drawing.width;
			let scale_y = 32.0 / drawing.height;
			let points: Vec<(f64, f64)> = values
				.chunks_exact(2)
				.map(|point| (point[0] * scale_x, point[1] * scale_y))
				.collect();
			let rise = points[0].1 - points[3].1;
			assert!(
				(2.0..=4.0).contains(&rise),
				"seed {seed}: rise {rise:.2} is outside 2..4 px"
			);
			let (mut min_y, mut max_y) = (f64::MAX, f64::MIN);
			let (mut min_x, mut max_x) = (f64::MAX, f64::MIN);
			for step in 0..=200 {
				let t = f64::from(step) / 200.0;
				let u = 1.0 - t;
				let y = u * u * u * points[0].1
					+ 3.0 * u * u * t * points[1].1
					+ 3.0 * u * t * t * points[2].1
					+ t * t * t * points[3].1;
				let x = u * u * u * points[0].0
					+ 3.0 * u * u * t * points[1].0
					+ 3.0 * u * t * t * points[2].0
					+ t * t * t * points[3].0;
				min_y = min_y.min(y);
				max_y = max_y.max(y);
				min_x = min_x.min(x);
				max_x = max_x.max(x);
			}
			let range = max_y - min_y;
			assert!(
				(2.0..=8.0).contains(&range),
				"seed {seed}: vertical range {range:.2} is not hand-drawn"
			);
			assert!(
				min_y - half >= 0.0 && max_y + half <= 32.0,
				"seed {seed}: stroke {min_y}..{max_y} clips the 32 px box"
			);
			assert!(
				min_x - half >= 0.0 && max_x + half <= 200.0,
				"seed {seed}: stroke {min_x}..{max_x} clips the 200 px box"
			);
			lines.insert(drawing.paths[0].data.clone());
		}
		assert!(
			lines.len() >= 45,
			"seeds should draw visibly different underlines, got {}",
			lines.len()
		);
	}

	#[test]
	fn highlights_mark_text_the_way_a_pen_would() {
		let strike = highlight(HighlightKind::Strikethrough, None, 1, THEME);
		assert!(strike.over_text);
		assert_eq!(strike.ink.shape, InkShape::Rule);
		let circled = highlight(HighlightKind::Circle, Some(THEME.accent()), 1, THEME);
		assert!(!circled.over_text);
		assert_eq!(circled.ink.outline, Some(THEME.accent()));
		let marker = highlight(HighlightKind::Marker, None, 1, THEME);
		assert!(marker.ink.outline.is_none());
		assert_eq!(marker.text, THEME.on_marker());
		let drawing = marker.ink.drawing();
		assert_eq!(drawing.paths[0].paint, InkPaint::Fill(THEME.marker()));
		let underline = highlight(HighlightKind::Underline, None, 1, THEME);
		assert_eq!(underline.ink.shape, InkShape::Underline);
		assert_eq!(underline.ink.outline, Some(THEME.accent()));
		assert_eq!(
			underline.ink.outline.expect("an accent").light,
			swatch::TOMATO
		);
		assert_eq!(underline.text, THEME.ink());
		assert_eq!(
			highlight(HighlightKind::Box, None, 1, THEME).ink.shape,
			InkShape::Rectangle
		);
	}

	#[test]
	fn rules_and_frames_are_outlines() {
		let theme = Theme {
			stroke_width: 4.0,
			..THEME
		};
		assert_eq!(divider(1, theme).theme.stroke_width, 2.0);
		assert_eq!(
			card(1, FillStyle::None, None, theme).theme.stroke_width,
			2.0
		);
		assert_eq!(input(1, theme).theme.stroke_width, 3.0);
		assert_eq!(
			button(ButtonVariant::Secondary, 1, theme)
				.theme
				.stroke_width,
			3.0
		);
		assert_eq!(
			button(ButtonVariant::Primary, 1, theme).theme.stroke_width,
			4.0
		);
		assert_eq!(checkbox(true, 1, theme).square.theme.stroke_width, 4.0);
		assert_eq!(divider(1, THEME).shape, InkShape::Rule);
		assert_eq!(divider(1, THEME).outline, Some(THEME.surface_border(None)));
		let field = input(1, THEME);
		assert_eq!(
			field.shape,
			InkShape::RoundedRectangle {
				radius: INPUT_RADIUS
			}
		);
		assert_eq!(field.outline, Some(THEME.control_border()));
		let fill = field.fill.expect("a sheet of paper");
		assert_eq!((fill.style, fill.tone), (FillStyle::Solid, THEME.paper()));

		// Rounded recipes emit distinct rounded contours rather than square paths.
		for ink in [
			button(ButtonVariant::Primary, 1, THEME),
			boxed(1, FillStyle::None, None, THEME),
			card(1, FillStyle::None, None, THEME),
			input(1, THEME),
			checkbox(false, 1, THEME).square,
		] {
			let square = Ink {
				shape: InkShape::Rectangle,
				..ink
			};
			assert_ne!(
				ink.drawing().paths.last().map(|p| &p.data),
				square.drawing().paths.last().map(|p| &p.data),
				"expected rounded outline for {:?}",
				ink.shape
			);
		}
	}

	/// Where each stroke of `data`, absolute `M`, `L`, and `C` path data,
	/// starts and ends.
	fn strokes(data: &str) -> Vec<[(f64, f64); 2]> {
		let spaced: String = data
			.chars()
			.flat_map(|c| {
				if c.is_ascii_alphabetic() {
					vec![' ', c, ' ']
				} else {
					vec![c]
				}
			})
			.collect();
		let mut strokes: Vec<[(f64, f64); 2]> = Vec::new();
		let mut command = ' ';
		let mut numbers = Vec::new();
		for token in spaced.split_whitespace() {
			if let Ok(number) = token.parse::<f64>() {
				numbers.push(number);
			} else {
				command = token.chars().next().expect("a command");
				continue;
			}
			match (command, numbers.as_slice()) {
				('M', &[x, y]) => strokes.push([(x, y); 2]),
				('L', &[x, y]) | ('C', &[_, _, _, _, x, y]) => {
					strokes.last_mut().expect("a stroke")[1] = (x, y);
				}
				('M' | 'L' | 'C', _) => continue,
				_ => panic!("unexpected command {command}"),
			}
			numbers.clear();
		}
		strokes
	}

	/// The distance across neighbouring lines of the hatching in `data`, from
	/// the middle of one line to the middle of the next. The pen goes over each
	/// line twice, so passes closer than half a gap are one line.
	fn hatch_gaps(data: &str) -> Vec<f64> {
		let strokes: Vec<_> = strokes(data)
			.into_iter()
			.filter(|[(x1, y1), (x2, y2)]| (x2 - x1).hypot(y2 - y1) >= 2.0)
			.collect();
		let (mut along_x, mut along_y) = (0.0, 0.0);
		for [(x1, y1), (x2, y2)] in &strokes {
			let (dx, dy) = if x2 < x1 {
				(x1 - x2, y1 - y2)
			} else {
				(x2 - x1, y2 - y1)
			};
			let length = dx.hypot(dy);
			along_x += dx / length;
			along_y += dy / length;
		}
		let length = f64::hypot(along_x, along_y);
		let (across_x, across_y) = (-along_y / length, along_x / length);
		let mut offsets: Vec<f64> = strokes
			.iter()
			.map(|[(x1, y1), (x2, y2)]| across_x * (x1 + x2) / 2.0 + across_y * (y1 + y2) / 2.0)
			.collect();
		offsets.sort_by(f64::total_cmp);
		let span = offsets[offsets.len() - 1] - offsets[0];
		let rough_gap = span / (offsets.len() as f64 / 2.0 - 1.0);
		let mut lines: Vec<Vec<f64>> = Vec::new();
		for offset in offsets {
			match lines.last_mut() {
				Some(line) if offset - line[0] <= rough_gap * 0.45 => line.push(offset),
				_ => lines.push(vec![offset]),
			}
		}
		let middles: Vec<f64> = lines
			.iter()
			.map(|line| line.iter().sum::<f64>() / line.len() as f64)
			.collect();
		middles.windows(2).map(|pair| pair[1] - pair[0]).collect()
	}

	fn median(values: &[f64]) -> f64 {
		let mut sorted = values.to_vec();
		sorted.sort_by(f64::total_cmp);
		sorted[sorted.len() / 2]
	}

	#[test]
	fn a_hatched_card_is_coloured_in_like_flutters() {
		// Flutter's WiredCard hatches 7 logical pixels apart with its full 2 px
		// pen, under a 1 px surface outline.
		let wash = THEME.accent_at(0);
		let hatched = card(1, FillStyle::Hachure, Some(wash), THEME);
		assert_eq!(CARD_CANVAS.gap, 7.0);
		let frame = hatched.frame().expect("a card has corners");
		let sketch = frame.sketch.expect("a hatched card is sketched");
		// The hatching fills the card inside its line, at the canvas's scale.
		assert_eq!(
			(sketch.width, sketch.height),
			(
				CARD_CANVAS.width - CARD_CANVAS.inset * 2.0,
				CARD_CANVAS.height - CARD_CANVAS.inset * 2.0
			)
		);
		let [hatching] = sketch.paths.as_slice() else {
			panic!("one path of hatching: {:?}", sketch.paths);
		};
		assert_eq!(
			hatching.paint,
			InkPaint::Stroke {
				tone: wash,
				width: THEME.stroke_width,
			}
		);
		let gaps = hatch_gaps(&hatching.data);
		assert!(gaps.len() > 40, "{gaps:?}");
		assert!((median(&gaps) - 7.0).abs() < 0.25, "{gaps:?}");
		let mean = gaps.iter().sum::<f64>() / gaps.len() as f64;
		assert!((mean - 7.0).abs() < 0.1, "{gaps:?}");

		// The line round it keeps the lighter surface pen.
		for piece in &frame.pieces {
			for path in &piece.drawing.paths {
				let InkPaint::Stroke { width, .. } = path.paint else {
					panic!("a frame's line is stroked");
				};
				assert!(width <= THEME.stroke_width * tokens::PEN_SURFACE);
			}
		}

		// The stretched drawing colours the card in with the same pen.
		let drawing = hatched.drawing();
		assert_eq!(
			drawing.paths[0].paint,
			InkPaint::Stroke {
				tone: wash,
				width: THEME.stroke_width,
			}
		);

		// A larger pen colours it in more heavily too.
		let heavy = Theme {
			stroke_width: 3.0,
			..THEME
		};
		let sketch = card(1, FillStyle::Hachure, Some(wash), heavy)
			.frame()
			.and_then(|frame| frame.sketch)
			.expect("a hatched card is sketched");
		assert_eq!(
			sketch.paths[0].paint,
			InkPaint::Stroke {
				tone: wash,
				width: 3.0,
			}
		);
	}

	#[test]
	fn only_cards_change_their_hatching() {
		let plain = boxed(1, FillStyle::Hachure, None, THEME);
		let sketch = plain
			.frame()
			.and_then(|frame| frame.sketch)
			.expect("a hatched box is sketched");
		assert_eq!(
			sketch.paths[0].paint,
			InkPaint::Stroke {
				tone: THEME.marker(),
				width: THEME.stroke_width * 0.75,
			}
		);
		let gaps = hatch_gaps(&sketch.paths[0].data);
		assert!((median(&gaps) - BOX_CANVAS.gap).abs() < 0.25, "{gaps:?}");
		for ink in [
			circle(1, FillStyle::Hachure, None, THEME),
			badge(1, FillStyle::Hachure, None, THEME),
		] {
			assert_eq!(ink.fill.map(|fill| fill.weight), Some(0.75));
		}
		// A card without a pattern has no hatching to weigh.
		assert!(card(1, FillStyle::None, None, THEME).fill.is_none());
	}
}

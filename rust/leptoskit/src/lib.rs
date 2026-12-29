//! <!-- {=skribbleSummary|trim|linePrefix:"//! ":true} -->
//! It turns the drawings of [skribble](https://openbudgetfun.github.io/skribble/), a hand-drawn design system, into leptoskit components. `skribble_core` decides what to draw; this crate lays the ink out as `Vector` elements, so the same rough strokes render on the web and every native backend.
//! <!-- {/skribbleSummary} -->
//!
//! Rough borders, sketched fills, pen marks, doodles, charts, and maps for
//! apps written once with leptoskit. Every drawing comes from
//! [`skribble_core`], the framework-free Rust port of skribble, so the same
//! seed draws the same wobble as skribble's Flutter widgets. This crate owns
//! everything that is leptoskit's: elements, Tailwind classes, layout, events,
//! and accessibility.
//!
//! ```
//! use leptoskit::prelude::*;
//! use leptoskit_skribble::*;
//!
//! pub fn welcome(on_start: impl Fn() + Send + Sync + 'static) -> Element {
//! 	let title = View()
//! 		.class("flex-row items-center gap-1")
//! 		.child(Text("Draw it").class("text-2xl font-bold"))
//! 		.child(
//! 			WiredHighlight::builder()
//! 				.kind(HighlightKind::Circle)
//! 				.seed(5)
//! 				.children(Fragment::new().with(Text("differently").class("text-2xl font-bold")))
//! 				.build()
//! 				.into_view(),
//! 		);
//! 	let card = WiredCard::builder()
//! 		.seed(3)
//! 		.class("gap-4")
//! 		.children(
//! 			Fragment::new().with(title).with(
//! 				WiredButton::builder()
//! 					.label("Start sketching")
//! 					.on_press(on_start)
//! 					.build(),
//! 			),
//! 		)
//! 		.build();
//!
//! 	SkribblePage::builder()
//! 		.class("items-center gap-6 p-6")
//! 		.children(Fragment::new().with(card))
//! 		.build()
//! }
//! # let _ = welcome(|| {});
//! ```
//!
//! # Components
//!
//! | Component                             | Draws                                                             |
//! | ------------------------------------- | ----------------------------------------------------------------- |
//! | [`SkribblePage`](fn@SkribblePage)     | The theme's paper and ink behind a screen                         |
//! | [`WiredBox`](fn@WiredBox)             | A rough rectangle around content, optionally filled               |
//! | [`WiredCard`](fn@WiredCard)           | A roomy box for grouped content                                   |
//! | [`WiredCircle`](fn@WiredCircle)       | A rough ellipse around content, for stickers and step numbers     |
//! | [`WiredBadge`](fn@WiredBadge)         | A small filled capsule for a status or count                      |
//! | [`WiredButton`](fn@WiredButton)       | A button with a rough border, filled when it is the primary one   |
//! | [`WiredInput`](fn@WiredInput)         | A platform text field inside a rough frame                        |
//! | [`WiredCheckbox`](fn@WiredCheckbox)   | A rough square that gets a tick                                   |
//! | [`WiredRadio`](fn@WiredRadio)         | A rough circle that gets a dot                                    |
//! | [`WiredSwitch`](fn@WiredSwitch)       | A rough capsule with a sliding knob                               |
//! | [`WiredProgress`](fn@WiredProgress)   | A rough track that fills solid in the active colour               |
//! | [`WiredHighlight`](fn@WiredHighlight) | An underline, circle, box, strike, or marker around text          |
//! | [`WiredDivider`](fn@WiredDivider)     | A rough horizontal rule                                           |
//! | [`WiredMeadow`](fn@WiredMeadow)       | A spring day with rolling hills behind a screen's focal place     |
//! | [`WiredHills`](fn@WiredHills)         | The meadow's hills alone, for the foot of a page                  |
//! | [`Sketch`](fn@Sketch)                 | Any [`Shape`] at an explicit size: arrows, scribbles, annotations |
//! | [`WiredGlass`](fn@WiredGlass)         | A pane of glass with a rough rim, for bars and floating controls  |
//!
//! [`charts`] has candlestick, line, and bar charts, and [`maps`] has a
//! hand-drawn map with pins and zoom controls.
//!
//! Every component takes a `seed` (give neighbours different ones so their
//! wobbles differ), an optional [`Theme`], and extra Tailwind `class`es.
//! Controls follow leptoskit's controlled pattern: they show a value and
//! propose changes through a callback, and you rebuild with the accepted
//! value.
//!
//! # Colour
//!
//! The default [`Theme`] is skribble's sunny colourway. Colour-code cards
//! with [`Theme::accent_at`], keep [`ButtonVariant::Primary`] for the one loud
//! action, and pick another colourway with
//! `Theme::colorway(Colorway::Berry)`.
//!
//! # Focus
//!
//! <!-- {=skribbleFocusRule|trim|linePrefix:"//! ":true} -->
//! A focused skribble control shows focus in the theme's full ink at the base pen: text fields, buttons, toggles, pressable map pins, and map zoom buttons keep their own outline and gain a separate hand-drawn ring 4 px outside them, with a band of the theme's active colour inside its line. No host-drawn or rectangular focus ring ever appears on a skribble control, on any host.
//! <!-- {/skribbleFocusRule} -->
//!
//! Every control here that can take focus follows that rule: text fields show
//! their ring while they hold focus, and buttons, toggles, pressable map pins,
//! and map zoom buttons when the keyboard brought focus there. A control you
//! draw yourself follows it with a [`FocusOutline`]; [`focus`] explains how.
//!
//! # Your own drawings
//!
//! Anything [`skribble_core`] draws is an [`InkDrawing`]. [`ink::layer`] and
//! [`ink::vectors`] turn one into leptoskit elements, so a drawing the core
//! gains later works here without waiting for a component.
//!
//! # Platforms
//!
//! The ink is drawn as leptoskit `Vector` elements, which the web renderer
//! shows as inline SVG and every native backend (macOS, iOS, Android,
//! Windows, Linux) draws through its own path API. Ink paints with the
//! element's text colour, so dark mode follows leptoskit's `dark:` classes
//! everywhere, and no feature needs turning on.

#![allow(non_snake_case)]

mod button;
pub mod charts;
mod container;
mod divider;
pub mod focus;
mod glass;
mod highlight;
pub mod ink;
mod input;
pub mod maps;
mod meadow;
mod progress;
mod sketch;
mod toggle;

pub use button::WiredButton;
pub use container::SkribblePage;
pub use container::WiredBadge;
pub use container::WiredBox;
pub use container::WiredCard;
pub use container::WiredCircle;
pub use divider::WiredDivider;
pub use focus::FocusOutline;
pub use glass::GlassVariant;
pub use glass::WiredGlass;
pub use highlight::WiredHighlight;
pub use input::WiredInput;
pub use leptoskit::native::FocusIndicator;
pub use meadow::WiredHills;
pub use meadow::WiredMeadow;
pub use progress::WiredProgress;
pub use sketch::Sketch;
pub use skribble_core;
pub use skribble_core::ChoiceEdge;
pub use skribble_core::ChoiceStyle;
pub use skribble_core::FillStyle;
pub use skribble_core::InkDrawing;
pub use skribble_core::Palette;
pub use skribble_core::Point;
pub use skribble_core::RoughPen;
pub use skribble_core::Shape;
pub use skribble_core::Theme;
pub use skribble_core::TickSize;
pub use skribble_core::Tone;
pub use skribble_core::colorway;
pub use skribble_core::colorway::Colorway;
pub use skribble_core::components::ButtonVariant;
pub use skribble_core::components::HighlightKind;
pub use skribble_core::rough;
pub use skribble_core::web_font;
pub use toggle::WiredCheckbox;
pub use toggle::WiredRadio;
pub use toggle::WiredSwitch;

/// Compiles the code in the README, so its examples stay right.
#[cfg(doctest)]
#[doc = include_str!("../README.md")]
struct Readme;

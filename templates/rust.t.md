<!-- Shared text for the Rust crates in rust/: their READMEs and the Rust
     guide on the docs site. Edit it here, then run `mdt update`. -->

<!-- {@rustInkRoom} -->

Buttons and controls are at least 44 pixels tall and grow with their text. Content keeps at least 12 pixels from the ink at the sides and 8 above and below. The padding also covers the few pixels the outline sits inside its component, so a box or a button pads 20 at the sides and 12 above and below, and a field pads 16 at the sides.

<!-- {/rustInkRoom} -->

<!-- {@skribbleSummary} -->

It turns the drawings of [skribble](https://openbudgetfun.github.io/skribble/), a hand-drawn design system, into leptoskit components. `skribble_core` decides what to draw; this crate lays the ink out as `Vector` elements, so the same rough strokes render on the web and every native backend.

<!-- {/skribbleSummary} -->

<!-- {@skribbleFocusRule} -->

A focused skribble control shows focus in the theme's full ink at the base pen: text fields, buttons, toggles, and pressable map pins keep their own outline and gain a separate hand-drawn ring 4 px outside them, with a band of the theme's active colour inside its line, and map zoom buttons thicken their own outline in the same ink. No host-drawn or rectangular focus ring ever appears on a skribble control, on any host.

<!-- {/skribbleFocusRule} -->

<!-- {@leptoskitWelcome} -->

```rust
use leptoskit::prelude::*;
// leptoskit's prelude has a `Theme` of its own, so name skribble's.
use leptoskit_skribble::Theme;
use leptoskit_skribble::*;

pub fn welcome(on_start: impl Fn() + Send + Sync + 'static) -> Element {
	let theme = Theme::SKRIBBLE;
	let title = Heading(1, "Draw it differently").class("text-2xl font-bold");
	let meadow = WiredMeadow::builder()
		.seed(6)
		.rabbit(true)
		.children(Fragment::new().with(title))
		.build();
	let start = WiredButton::builder()
		.label("Start sketching")
		.on_press(on_start)
		.build();
	let card = WiredCard::builder()
		.seed(3)
		.fill_style(FillStyle::Solid)
		.fill(theme.tint_at(1))
		.class("gap-4")
		.children(
			Fragment::new()
				.with(Text("Your sketchbook is empty."))
				.with(start),
		)
		.build();

	SkribblePage::builder()
		.class("gap-6 p-6")
		.children(Fragment::new().with(meadow).with(card))
		.build()
}
```

<!-- {/leptoskitWelcome} -->

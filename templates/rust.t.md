<!-- Shared text for the Rust crates in rust/: their READMEs and the Rust
     guide on the docs site. Edit it here, then run `mdt update`. -->

<!-- {@rustInkRoom} -->

Buttons and controls are at least 44 pixels tall and grow with their text. Content keeps at least 12 pixels from the ink at the sides and 8 above and below. The padding also covers the few pixels the outline sits inside its component, which grow as the ink stretches, so a box pads 20 at the sides and 12 above and below, and buttons and fields pad 12 above and below.

<!-- {/rustInkRoom} -->

<!-- {@skribbleSummary} -->

It turns the drawings of [skribble](https://openbudgetfun.github.io/skribble/), a hand-drawn design system, into leptoskit components. `skribble_core` decides what to draw; this crate lays the ink out as `Vector` elements, so the same rough strokes render on the web and every native backend.

<!-- {/skribbleSummary} -->

<!-- {@skribbleFocusRule} -->

A focused skribble control shows focus in the theme's full ink at the base pen: text fields, buttons, toggles, and pressable map pins keep their own outline and gain a separate hand-drawn ring 4 px outside them, with a band of the theme's active colour inside its line, and map zoom buttons thicken their own outline in the same ink. No host-drawn or rectangular focus ring ever appears on a skribble control, on any host.

<!-- {/skribbleFocusRule} -->

---
skribble_jaspr: patch
skribble_core: major
leptoskit_skribble: major
---

# Colour hatched cards in as Flutter does

A hatched card in `skribble_jaspr`, `skribble_core`, and `leptoskit_skribble` now matches Flutter's `WiredCard`: its lines are 7 px apart on the 320 by 200 card canvas, down from 10, and drawn with the full 2 px pen under the 1 px outline. Jaspr drew them at 1.5 px and the Rust core at 0.75 px. The gap comes from a new `hachureGap.card` entry in `design/tokens.json` (`kSkribbleHachureGapCard` in Flutter and Jaspr), so all three draw with one value. Flutter's card looks the same as before.

Only cards change. Boxes, circles, badges, and other hatched controls keep their gaps and their three-quarter pen.

The web and Rust hatching still stretches with the card. The lines are 7 px apart on a 320 by 200 card, as in Flutter, but about 10 px apart on a 960 by 200 card and about 9 px apart on a 320 by 560 one, where Flutter keeps 7.

## Upgrading from skribble_core 0.2 and leptoskit_skribble 0.5

`skribble_core`'s `InkFill` has a new public field, `weight`: how wide a sketched pattern's lines are, as a share of the theme's pen. `Ink::sketched(weight)` sets it, and `Ink::filled` keeps the three-quarter weight, so ink built with `Ink::filled` draws as before. `InkFill` is not `#[non_exhaustive]`, so two kinds of code stop compiling:

- A struct literal needs the new field. Write `InkFill { style, tone, weight: 0.75 }` to keep the old look, or let `ink.filled(style, tone)` build the fill and change its weight with `.sketched(...)`.
- A pattern that names every field needs `..` or `weight`. Write `let InkFill { style, tone, .. } = fill;`, and do the same in `match` arms.

```rust
// Before
let fill = InkFill { style, tone };
let InkFill { style, tone } = fill;

// After
let fill = InkFill { style, tone, weight: 0.75 };
let InkFill { style, tone, .. } = fill;
```

Before 1.0, Cargo treats a minor bump as breaking, so this is `skribble_core` 0.3. `leptoskit_skribble` bumps a minor version with it because it re-exports `skribble_core` (`leptoskit_skribble::skribble_core`) and many of its types, including `Theme`, `Tone`, `FillStyle`, and `InkDrawing`. A 0.5.x patch that moved to `skribble_core` 0.3 would break 0.5 apps: those that also depend on `skribble_core` 0.2 would pass it types that no longer match the re-exported ones, and those that name `InkFill` through the re-export would hit the errors above. Upgrade the two crates together.

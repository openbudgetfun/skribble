---
skribble: minor
skribble_jaspr: minor
skribble_core: minor
---

# Brighter, more colourful skribble in light and dark

skribble looked faded: everything sat on cream paper, every selected or switched-on control was the same sunshine yellow, and dark mode was a grey plum. The palette and how the widgets use it are revamped so a screen is bright and multi-coloured by default.

- **Clean paper and a deep night.** `WiredPalette.paper` is clean white with a whisper of pink (`#fffafe`) instead of cream, `ink` is a deeper indigo (`#2a1a40`), and `night` is a deep indigo (`#181232`) instead of grey plum. `paperBackgroundColor` no longer lifts dark paper toward white, which greyed it out.
- **Vivid colours at the edge of the gamut.** Every vivid swatch is defined in OKLCH and sits at the edge of sRGB for its lightness. `WiredPalette.magenta` is new. Each still reads with indigo or night lettering at 4.5:1 or better.
- **Each role has its own colour.** `WiredThemeData.activeColor` (sky blue in sunny) fills switched-on switches, checked checkboxes, selected radios, slider and progress fills, and completed steps; `markerColor` stays the highlighter for selection, and `accentColor` the primary action. Every `WiredColorway` gains `active` and `activeFor`, and `onActiveColor` gives the ink for marks on it. The sunny washes now start with bubblegum, so the first card is no longer yellow.
- **Tints.** `theme.tintAt(index)` mixes a wash into the paper for big surfaces, and `WiredPalette.mix` blends any two colours in OKLab, the same as CSS `color-mix(in oklab, …)`.

`skribble_jaspr`'s stylesheet uses modern CSS colour: hex values that upgrade to wider-gamut `oklch()` on Display P3 screens, `light-dark()` pairs that follow `color-scheme` (so `color-scheme: dark` pins a subtree to night paper), `--skribble-active` and `--skribble-on-wash`, text on solid washes that stays readable in dark mode, and `skribble-tint-1` to `skribble-tint-6` classes mixed with `color-mix(in oklab, …)`. Highlights draw at full strength instead of 90% opacity, which turned muddy on night paper.

`skribble_core` follows the same values. `Colorway::active`, `Theme::active`, and `Theme::on_active` are new, and switches and progress bars fill with the active colour. `Palette` gains a public `active` field, so code that builds a `Palette` with a struct literal must set it.

Apps that relied on the old values can pin them: pass `fillColor`, `textColor`, `borderColor`, and `activeColor: theme.markerColor` to `WiredThemeData`, or pick `WiredColorway.quiet` for the calm look.

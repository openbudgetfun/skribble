---
skribble_jaspr: patch
skribble_core: patch
leptoskit_skribble: patch
skribble_site: patch
---

# Match Flutter underlines, disabled buttons and focus corners

Fix the remaining cross-platform parity differences: underline highlights draw at twice the theme pen in `skribble_core` and `skribble_jaspr` (4 px at the default 2 px pen) while strikethrough, circle, box and marker highlights keep the base pen. Jaspr disabled buttons now swap to Flutter's disabled colours instead of fading with opacity, covering both `:disabled` and `aria-disabled="true"` and using `GrayText` under forced colours. Jaspr's button focus ring follows a 12 px border radius at its 4 px offset. The landing page uses the current Flutter pen presets and tangerine night tint, and the JavaScript and Rust guide examples use the sunshine swatch.

---
skribble_jaspr: minor
---

# Match Flutter's paper controls and evening tints in Jaspr

Secondary buttons fill with paper, so they stand off a tinted section, and disabled labels fade to 66%. Highlights draw an opaque marker swipe with softer ends, and the night tints use the same 24% mix, dusky indigo, and coral plum as Flutter's `WiredPalette.nightTint`. Existing markup keeps working; only the drawing changes.

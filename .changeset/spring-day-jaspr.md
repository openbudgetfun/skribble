---
skribble_jaspr: minor
---

# Match Flutter's paper controls and evening tints in Jaspr

Secondary buttons fill with paper, so they stand off a tinted section, and a disabled button gives up its fill and writes its label in the muted ink. Highlights draw an opaque marker swipe with softer ends. Tints mix 38% of a wash by day, and the night tints use the same 24% mix, deep indigo, and berry red as Flutter's `WiredPalette.nightTint`. Outlines are as light as Flutter's: the pen's second pass is a path of its own, `skribble-ink-repeat`, at half the width. Existing markup keeps working; only the drawing changes.

---
dart:skribble_rough: minor
skribble: minor
skribble_emoji: minor
skribble_emoji_gen: minor
---

# Speed up icons and emoji, compact emoji art, and add tree-shakeable emoji constants

- **`skribble_rough`**: Added `InkStroke.fromPoints` to sample polyline contours directly without intermediate `Op`/`PointD` allocations.
- **`skribble`**: Added pure-Dart `waverSvgPath`, `waverOval`, and `WaveredContour.toInkStroke`, bypassing Skia `PathMetric` FFI round-trips; hoisted `_WaverField` boundary trig; cached `WiredSvgIconData.hashCode` and `WiredSvgPathPrimitive.hashCode`; split colour-independent `WiredSvgIconGeometry` from `WiredSvgIconPainter` so ink and marker colour changes reuse prepared geometry; and switched icon hachures to fast rough centrelines.
- **`skribble_emoji` & `skribble_emoji_gen`**: Compacted generated emoji SVG paths with `compactSvgPath`, hoisted repeated path constants, and added tree-shakeable `SkribbleEmojis`, `SkribbleEmojiArt`, `WiredEmoji.entry`, `WiredEmoji.art`, and `emojiDrawingForArt` so apps that name their emoji drop unused catalog entries and artwork in release builds; replaced per-entry `RegExp` calls in `EmojiEntry.identifier` with a single-pass code-unit loop; deduplicated contour wavering and cached per-shape `Paint` objects in `EmojiDrawing`; and tightened the `skribble_emoji` compressed package-size budget.

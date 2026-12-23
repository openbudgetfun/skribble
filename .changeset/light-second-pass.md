---
dart:skribble_rough: minor
---

# Split an outline's second pass from its first

`RoughSvg.fromDrawable(drawable, lightRepeats: true)` puts the second pass of a rough outline in the new `RoughSvg.repeat`, and `toPathElements()` strokes it at half the outline's width. Plain SVG strokes then look as light as the ink Flutter paints. Nothing changes unless you ask for it.

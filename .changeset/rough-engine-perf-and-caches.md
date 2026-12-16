---
dart:skribble_rough: minor
skribble: minor
---

# Simplify rough ink outlines and cache decorations, glass, and boil frames

Rough pen outlines now simplify collinear points within a sub-pixel tolerance (cutting quadratic curves on a card by over 12x), `CompactSvgInkOutline` adds compact RDP-simplified SVG export to Dart, and number formatting and scanline hatching avoid per-coordinate `RegExp` and per-scanline list allocations.

In Flutter, `RoughDrawing` defaults sketched fills to fast rough centrelines (with `inkSketch: true` available when variable-width hatch strokes are wanted), adds `RoughDrawing.layers` for multi-layer cached painters (`WiredGlassInkBase` and the search magnifier), compares `RoughBoxDecoration.filler` by value with a shared bounded LRU cache, and gives `WiredCanvas` a per-element LRU cache so `WiredBoil` recycles prepared drawings with zero steady-state regenerations.

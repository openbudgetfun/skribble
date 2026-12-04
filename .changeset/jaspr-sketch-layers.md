---
skribble_jaspr: minor
---

# Draw multi-colour scenes with `WiredSketch.layers`

Sites built with `skribble_jaspr` drew each doodle as its own `WiredSketch`, one shape and one ink colour per `<svg>`, so a small illustration meant stacking positioned sketches or hand-writing SVG paths. `WiredSketch.layers` draws several `SketchLayer` shapes (rectangle, ellipse, line, polygon, curve) in one `<svg>`, bottom first. Each layer is a `<g class="skribble-sketch-layer">` with its own `color`, `fill`, `fillStyle`, `seed`, `roughness`, and `classes`, so `skribble-wash-1` to `skribble-wash-6` colour-code it from the stylesheet.


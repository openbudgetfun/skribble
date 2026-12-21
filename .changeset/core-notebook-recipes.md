---
skribble_core: minor
leptoskit_skribble: patch
---

# Match Flutter Notebook shapes, fills, and outline tones in skribble_core

Move OKLab `mix`, `night_tint`, and Notebook's softened outline tones (`surface_border`, `control_border`, `outlined_button_border`, `disabled_border`), `tint_at`, and `error` into `skribble_core` so every Rust renderer shares them directly. Add `InkShape::RoundedRectangle` so cards, boxes, buttons, inputs, and checkboxes draw with Notebook's rounded corners, fill checked checkboxes and selected radios solidly with the active colour (with `on_active` ticks and dots), and fill progress bars solidly instead of with hachure. Update `leptoskit_skribble` to consume the new core recipes directly and remove its private border maths.

---
skribble: patch
skribble_jaspr: patch
skribble_core: patch
---

# Generate platform design constants from one token file

Add `design/tokens.json` as the single authored source for the shared swatches, colourways, pen widths, outline weights, tint parameters, roughness presets, default font family, corner radii, padding, and motion durations. `tool/sync_design_tokens.dart` validates the file and writes the constants used by `skribble`, `skribble_jaspr`, and `skribble_core`; `fix:tokens` and `lint:tokens` run the generator and its stale-output check through `fix:all` and `lint:all`.

All rendered output stays unchanged in this PR. Values unique to one platform or deliberately different between platforms remain hand-written beside that platform's code.

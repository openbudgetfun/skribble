---
skribble_maps: minor
skribble_core: minor
leptoskit_skribble: minor
---

# Draw maps in the theme's own colours

A `WiredMap` with no `style` now draws a town in your theme's colours: mint parks, sky-blue water, painted houses, and streets between two pen lines. In a dark theme the same town lies under a deep indigo night. It works with every colourway and reads OpenFreeMap's vector tiles, which need no API key. On the web the names are lettered in skribble Noto. Call `WiredMapStyle.themed(theme, tiles: …, glyphs: …)` to use your own tiles and fonts.

- `WiredMap.style` is now nullable and used to default to `WiredMapStyle.paper`. Pass `WiredMapStyle.paper` or `WiredMapStyle.night` to keep the quiet grey map.
- Pins wear the theme's bright washes instead of pastels, with a white paper edge.
- Routes use the theme's accent colour, held in by a line of ink and a rim of paper, so they stand off the streets, in Flutter and in Rust. `MapFeature::route` used to default to ink. Areas are hatched in the marker colour over a thin wash of it.
- Zoom buttons and the attribution badge answer like other skribble buttons, with a wash under the mouse and a focus band for the keyboard. In Rust, zoom buttons draw the same focus ring as other controls.
- The heading fan of `WiredMapLocation` is easier to see, and its dot has an ink outline.
- In Rust, each pin now carries a drawing of what it marks. `PinCategory::fill()` is replaced by `PinCategory::wash(theme)`, so pins follow the colourway.

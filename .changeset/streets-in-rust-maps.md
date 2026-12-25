---
skribble_core: minor
leptoskit_skribble: minor
---

# Put streets under a Rust map, and move it by hand

`WiredMap` in `leptoskit_skribble` draws water, parks, streets, and place names under your pins when you pass a `basemap`. The names keep clear of the pins and of each other. The map data is yours to bring: nothing here makes a network request.

- `on_camera` receives the camera that a drag, a pinch, or the wheel with Ctrl or Command proposes. `WiredMapPanControls` moves the map with four buttons, for the keyboard, assistive technology, and hosts that send no pointers.
- `marks` lays elements of your own over the pins, and a drag that starts on one still moves the map.
- The new `geojson` feature reads GeoJSON, such as PostGIS writes: `geojson::basemap` for the land, and `geojson::features` for shapes of your own.
- `attribution` credits the map data in the corner.
- `WiredMapZoomControls` takes `labels`, so its buttons can be named in any language.
- An area can have holes with `MapFeature::with_hole`. `MapFeature::Area` has a new `holes` field, so add `..` to a pattern that names its fields, and use `MapFeature::area` to build one.
- In `skribble_core`, `Basemap`, `basemap_drawing`, `basemap_labels`, `BasemapSheet`, `features_over_land_drawing`, `CameraGesture`, `PanDirection`, `pan_button_drawing`, `Camera::bounds`, `Camera::dragged`, and `Camera::zoomed_at` do the same for any renderer.
- An area or route that reaches far past the map is only inked near it, so a country at street level draws as fast as a park.
- `MIN_ZOOM` is now -2, so places on opposite sides of the world fit on a phone. `Camera::default()` still shows the world at zoom 0.

---
skribble_core: patch
leptoskit_skribble: patch
---

# Finish the details of moving a Rust map

- Turning the wheel in the middle of a drag keeps the new zoom, and the drag goes on if the app refuses it. It jumped back at the next movement. `CameraGesture::show` tells a drag about a camera that came from somewhere else.
- `Camera::fit` shows the whole world for bounds from -180 to 180. It zoomed in on the antimeridian instead.
- A place name keeps clear of a pin label that wraps, or breaks, onto a second line.
- A mouse drag that starts on the empty paper just above or under a pin's label, or that ends outside the map, no longer swallows the next press from the keyboard.
- `geojson::basemap` leaves out a place name longer than 80 characters, which no map has room for.
- `WiredMapPanControls` refuses a step that isn't a positive number, as the zoom controls do.

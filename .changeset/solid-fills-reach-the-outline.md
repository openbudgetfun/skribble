---
dart:skribble_rough: minor
rust:skribble_rough: minor
"@skribble.dev/rough": minor
---

# Fill shapes with a steadier hand

Solid fills drift by hand every 24 pixels and glide in between, so a corner gets a nudge of its own while a curve stays round. Circles and ellipses fill along the new `ellipsePolygon`, whose points stray no more than a tenth of a pixel inside the curve, so the colour reaches the outline all the way round. The pen closes a shape more neatly: `closureDrift` defaults to 0.45 instead of 0.9. The Dart, TypeScript, and Rust engines still draw the same ink from the same seed.

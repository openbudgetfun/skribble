---
leptoskit_skribble: patch
---

# Draw charts with a lot of hatching in native leptoskit apps

A native leptoskit app stops when one element has more than 64 KiB of properties, and the hatching of a chart with thirty bars is a single path several times that size. `layer` and the charts now share such a drawing out over several elements, one on top of the other, and cut a long hatching path between its lines. A browser shows the same picture as before.

---
skribble_core: minor
skribble_emoji_gen: minor
---

# Draw Lucide icons from Rust

`skribble_core` gains an `icons` module and an `icons-lucide` feature with the 2,056 Lucide outline icons as hand-drawn path data, the same geometry as the Flutter `skribble_icons_lucide` package. Each icon is a constant (`icons::lucide::HOUSE`), so the linker keeps only the icons an app names, and `Icon::drawing(tone)` turns one into an `InkDrawing` any renderer can paint. `lucide::by_name` and `lucide::NAMES` cover names chosen at runtime. Rust apps no longer need to parse the Dart catalog to vendor icon paths.

The module is generated from the Dart catalog by the new `generate_rust_icon_set.dart` in `skribble_emoji_gen`, and `scripts/generate_iconify_sets.sh --check` fails when the two differ.

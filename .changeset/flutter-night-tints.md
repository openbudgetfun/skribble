---
skribble: minor
---

# Tint night paper with `nightTint` by default

On night paper, `WiredThemeData.tintAt(index)` now returns `WiredPalette.nightTint(accentAt(index), fillColor)`, the colour skribble's Rust, Jaspr, and JavaScript themes already use. A dark panel glows faintly in its wash's own hue instead of greying out, and sunshine and tangerine take the deep indigo and berry red of an evening sky instead of turning olive or brown. Light paper is unchanged: 38% of the wash mixed in OKLab.

The paper counts as night when the theme's `textColor` is lighter than its `fillColor`, so custom dark themes and the themes `inkOn` returns follow it too.

`amount` is now nullable. Passing it still mixes exactly that much of the wash into the paper, by day and by night, so `tintAt(i, amount: .5)` is unchanged. For the old night colours, pass `amount: .38`.

If you extend `WiredThemeData` and override `tintAt`, make the parameter nullable: `Color tintAt(int index, {double? amount})`. An override that still takes `double amount` stops compiling.

Widgets that tint with `tintAt(1)` follow it at night: the row under the pointer or the keyboard in every menu skribble opens, such as those of `WiredCombo`, `WiredPopupMenuButton`, `WiredContextMenu`, `WiredAutocomplete`, and `WiredMenuBar`, and the `surfaceContainerHighest` colour and time picker dial of the Material theme built from a `WiredThemeData`.

---
skribble: minor
skribble_emoji: patch
skribble_core: minor
---

# Make every colourway as lively as sunny

Berry, ocean, citrus, and quiet now get the care the sunny colourway had.

- **Quiet is a real pastel colourway, by night too.** Its lilac, peach, sage, and butter are fresher, and its primary action is peach instead of the same lilac as its marker. On night paper it keeps those colours, where the marker, the accent, the active colour, and every card used to turn the same dusk violet.
- **Ocean has a sunshine wash** in place of lime, so its meadows have a yellow sun, and its skies are blue instead of aqua.
- **Aqua, lime, and magenta are a little softer**, so they no longer glare beside the other washes.
- `WiredMeadow` and `WiredMeadowFriend` paint by hue: the sun is yellow, the grass is green, and a squirrel is orange in every colourway that has those colours. So is the sun beside `WiredTimePicker`, whose clock face is paler, to stand out on a panel.
- `WiredLogo` draws a dark smile on a bright face at night.
- `WiredPalette.nightTint` and Rust's `night_tint` turn a peach into a rosy berry instead of brown.

The new `WiredThemeData.accentLike` gives your own drawings the same help:

```dart
final sun = theme.accentLike(WiredPalette.sunshine);
```

If you compare colours in tests, `WiredColorway.quiet` no longer uses `WiredPalette.dusk`, and Rust's `COLORWAY_QUIET_WASHES_DARK` has four washes instead of one. `dusk` is still in the palette.

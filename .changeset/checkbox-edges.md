---
skribble: minor
skribble_core: minor
leptoskit_skribble: minor
---

# Give checkboxes and radios a shaded edge, a small tick, and options for both

A checked checkbox now has a small tick, clear of its edge all round. By day its edge is a deeper shade of the fill's own colour instead of dark ink; by night it stays light ink. A selected radio's ring follows the same rule. Empty, disabled, and focused controls keep their colours, sizes, and tap areas. In Rust, an empty checkbox or radio in a theme with its own ink takes the softer outline by day that built-in themes already had.

Choose another look for one control or for a whole theme:

- **Edge**: `shaded` (the default), `solid` for one colour throughout, or `ink` for dark ink by day and light ink by night. With `solid`, a bright fill deepens by day until it reads on the paper.
- **Tick**: `small` (the default) or `full`, the size it was.
- **Fill**: any colour, such as a category's own. The edge and the tick follow it.

In Flutter, `WiredCheckbox` and `WiredCheckboxListTile` take `edge`, `tickSize`, and `activeColor`; `WiredRadio` and `WiredRadioListTile` take `edge` and `activeColor`. `WiredThemeData.choiceEdge` and `WiredThemeData.tickSize` set them for a whole theme. `inkOn(wash)` changes the edge to ink where a shaded or solid one would not reach 3:1 on that wash.

```dart
WiredCheckbox(
  value: done,
  onChanged: onDone,
  activeColor: theme.accentAt(3),
  edge: WiredChoiceEdge.solid,
)
```

In Rust, `ChoiceStyle` holds the three, and `components::checkbox_in` and `components::radio_in` draw with it. A leptoskit app provides one with `provide_context(ChoiceStyle::DEFAULT.edge(ChoiceEdge::Ink))`, and `WiredCheckbox` and `WiredRadio` take `edge` and `fill` of their own, with `tick_size` on the checkbox.

To keep the look from before, use the `ink` edge with the `full` tick: `WiredThemeData(choiceEdge: WiredChoiceEdge.ink, tickSize: WiredTickSize.full)`, or `ChoiceStyle::DEFAULT.edge(ChoiceEdge::Ink).tick_size(TickSize::Full)`. An empty control then has a full ink outline, too.

If you draw `InkShape::Check` yourself on a canvas with an inset deeper than the default 3, the tick now shrinks with that inset. It ignored the inset before.

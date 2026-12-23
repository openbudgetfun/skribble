---
skribble: minor
---

# Give every control the same answer to a mouse, a finger, and the keyboard

Hovering, holding, tabbing to, or switching off a control now looks the same across the whole library, where it used to be a mix of Material's grey splashes, square outlines, and nothing at all.

- **Under the mouse and when held**, a control colours in: a splash of the theme's `activeColor` on bare paper, a deeper shade of its own colour on a wash. Text fields, chips, segments, rows, sliders, tabs, and calendar days do it too.
- **Reached by keyboard**, every control wears one hand-drawn ring that follows its shape, with a band of the `activeColor` inside it and a sliver of paper round the control, so it reads on a coloured card. The slider, the dropdowns, and the search bar used to have none, or one that was hard to see.
- **Switched off**, a control has no fill, a faded line, and muted words. A chosen one keeps a heavier line and its tick, its dot, or a faint wash of ink.
- **A field with a mistake** blushes, and its icon is as red as its line. The message has 2 more pixels of room above it.
- **With large text**, checkboxes, radios, switches, slider thumbs, navigation pills, and the icons beside words grow along.

New in the API:

- `WiredThemeData.pressedColor([fill])` and `errorPaper`, for controls of your own.
- `WiredCanvas.washColor`, and `wash` and `washColor` on `RoughBoxDecoration`, which colour ink in as a control is used.
- `WiredTextArea.enabled` and `WiredListTile.enabled`.

`WiredCheckbox`, `WiredRadio`, `WiredListTile`, `WiredExpansionTile`, `WiredDataTable`, and `WiredGridTile` no longer build a Material `Checkbox`, `Radio`, or `InkWell`, and work without a `Material` ancestor. If your widget tests look one of those up, look for the skribble widget or its text instead.

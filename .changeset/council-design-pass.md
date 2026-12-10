---
skribble: minor
skribble_charts: minor
skribble_jaspr: minor
---

# A design pass: clearer selection, readable controls, and glowing night panels

A council of five design reviewers (visual, accessibility, typography, system, and craft) scored skribble's storybook, example app, and landing page from screenshots over several rounds. These are the widget changes that came out of it.

- **Night tints.** `WiredPalette.nightTint(wash, night)` mixes a wash into night paper in OKLab and lifts its colourfulness, so dark panels glow in the wash's own hue instead of turning grey, olive, or brown. `WiredMaterialBanner` uses it on night paper, with the marker drawing the outline.
- **One selection mark.** `WiredCupertinoTabBar` puts the selected icon on a marker pill, like the other navigation controls. It gains `indicatorColor`, `activeColor` and `inactiveColor` now default to the theme, and its least `height` is 70 (was 50) so the pill keeps the ink padding around the icon. A selected `WiredInputChip` fills with the `markerColor` and writes in `onMarkerColor`, like choice and filter chips.
- **Switched-on colour.** `WiredRangeSlider` washes the chosen range in the `activeColor`, and `WiredCircularProgress` draws a broad arc in it (`strokeWidth` now defaults to 6).
- **Readable labels.** Chip labels are 14 pixels. `WiredFilledButton` sets its label at weight 600, and a disabled one keeps a pale trace of its wash. `WiredTextButton` draws a hand-drawn underline. Label badges sit on the child's corner instead of covering the icon, and `WiredBottomNavigationBar` labels share a baseline.
- **Icons.** `WiredIcon` and `WiredSvgIcon` take a `markerColor` for the `marker` fill style.
- **Time picker.** The clock face is a soft sky tint with hour ticks, and the minute hand is the accent colour.
- **Glass labels.** Each `WiredGlass` variant picks its label ink and halo for what shows through it, so tinted and clear panes keep their contrast.

`skribble_charts`: when hand-drawn, falling candles are solid and rising ones hatched, volume bars follow the same rule with rough sides, and indicator lines are 2.2 pixels wide with round caps.

`skribble_jaspr`: `WiredButton`, `WiredBox`, and `WiredCard` draw rounded rectangles like the Flutter widgets (`InkShape.roundedRectangle` with `InkCanvas.radius`), and `WiredBox` pads `0.8rem 1.25rem` so content keeps 8 pixels from the ink.

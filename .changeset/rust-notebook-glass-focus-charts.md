---
skribble_core: minor
leptoskit_skribble: patch
---

# Match Flutter Notebook glass, focus, chart and map styling in Rust

`leptoskit_skribble` now matches Flutter's Notebook focus: full ink at the 2 px base pen, with inputs, buttons, toggles, and map pins drawing a separate hand-drawn ring 4 px outside so focus stays visible on idle, checked, selected, and primary controls in light and dark. Glass raises dark frost to 55% and lights it from the moon, removes hachure strokes over tinted panes, draws rims at Flutter's 62% alpha, and rules prominent panes in full ink. Progress bars are 20 px tall instead of 24 px, and underline highlights default to the accent colour.

`skribble_core` adds `ChartTheme::from_theme(Theme)` matching `WiredChartStyle.fromTheme`; the default chart palette uses Notebook paper and ink, map defaults use Notebook paper and ink, and hatched cards outline in their wash's surface tone like solid cards.

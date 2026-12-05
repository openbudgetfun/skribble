---
skribble: minor
---

# Add WiredGlass, hand-drawn glass for bars, sidebars, and floating controls

`WiredGlass` draws a pane of frosted glass with skribble's ink: it blurs and brightens whatever scrolls behind it, edges it with a rough rim, and catches the light with two brush-stroke glints, in the spirit of Apple's Liquid Glass. Pick a `WiredGlassVariant` (`regular`, `clear`, `tinted`, or `prominent` for the one loud action), group neighbouring panes in a `WiredGlassGroup` so they share one backdrop read, and tune every pane below a `WiredGlassTheme` with a `WiredGlassStyle`. `reduceTransparency` swaps the blur for an almost-opaque frosted fill, and high-contrast mode draws a solid, heavier rim. Keep glass on the navigation layer (toolbars, sidebars, tab bars, floating buttons) and never stack glass on glass. The storybook has a Glass page and the docs a Glass widget page.

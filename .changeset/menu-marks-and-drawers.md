---
skribble: patch
---

# Colour menu marks, drawers, and the Cupertino slider

- `WiredCheckboxMenuButton` and `WiredRadioMenuButton` fill their mark with the theme's `activeColor` when chosen, as `WiredCheckbox` and `WiredRadio` do. An idle mark uses the control pen, and a disabled one is muted. The checkbox has tighter corners, so it no longer reads as a radio button, and both marks are 24 pixels wide.
- `WiredDrawer` and `WiredNavigationDrawer` open on the theme's paper instead of Material's grey.
- The chosen part of `WiredCupertinoSlider` fills with the active colour, as thick as `WiredSlider`'s, instead of showing only an outline.

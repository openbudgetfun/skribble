---
skribble: minor
---

# Draw ordinary Material widgets with skribble's pen

An app that is part way through moving to skribble no longer looks like two apps. `WiredMaterialApp`, `WiredMaterialTheme`, and `WiredThemeData.toThemeData()` now give Material's own buttons, fields, chips, switches, sliders, cards, tabs, menus, dialogs, sheets, snack bars, and date and time pickers skribble's outlines, colours, lettering, and focus rings.

Two bugs go with it. Menus and pickers opened white on pale grey when an app only had a dark skribble theme: `toThemeData()` and `toColorScheme()` now follow the paper, and still take a `brightness`. And `IconButton.filled` drew its icon in the colour of the button, which hid it.

Things to check when you upgrade:

- To change a component back, use `copyWith` on the result of `toThemeData()`. Skribble's own widgets ignore these component themes.
- `toThemeData()` and `toColorScheme()` moved from `WiredThemeData` to an extension, `WiredMaterialThemeData`, which `package:skribble/skribble.dart` exports. Code that hides extensions or calls them dynamically has to import it.
- `inputDecorationTheme` now uses `RoughInputBorder` instead of `OutlineInputBorder`.

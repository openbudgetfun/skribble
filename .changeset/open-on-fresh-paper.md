---
skribble: minor
---

# Open dialogs, menus, sheets, and pickers on the same fresh paper

Everything that opens over the page now shares one sheet of paper, with a rounded hand-drawn edge in the control pen, and the page behind it dims to a thin veil of the theme's ink instead of Material's grey. It reads by day and by night, also when it is opened from a coloured card.

- `WiredDialog` takes `art`, a `title`, and `actions`, and lays them out as a note. The new `showWiredDialog` springs it in. Its default padding grows from 20 to 24 pixels.
- `showWiredSnackBar` and `WiredSnackBarContent` take a `leading` drawing and a `color`, and a `SnackBarAction` is drawn as a `WiredTextButton`.
- `WiredPopupMenuItem` takes `isDestructive`, which writes it in red under a line of its own.
- `WiredTimePicker` hangs a sun or a moon beside the time. Press it to move the time by twelve hours.
- Calendars and date pickers head their columns with `Sun` to `Sat` instead of initials.
- A finger that selects text gets slim pins instead of heavy handles, and selected words are washed in the ink around them, so they stay readable on coloured cards.
- `WiredThemeData.scrimColor` and `WiredThemeScope.paperOf(context)` are there for overlays of your own.

If your widget tests look up Material's `PopupMenuItem`, `SnackBarAction`, or `TextButton` inside these widgets, look for the text on them instead.

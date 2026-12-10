---
skribble: minor
---

# Bigger tap targets, larger button labels, and one calendar look

Round 7 of the design council.

- **48 pixel tap targets.** `WiredChoiceChip`, `WiredFilterChip`, `WiredInputChip`, `WiredActionChip`, and `WiredIconButton` take taps across at least 48x48 (`kWiredMinTapTarget`) through `WiredTapTarget`, with the drawing unchanged and centred. Chips therefore lay out 48 pixels tall while drawing 36, and their semantics cover the whole target. The input chip's close button draws an 18-pixel cross in a 32x32 target.
- **Button labels.** Rectangular buttons set their label at 16 pixels, medium weight, where they inherited 14. A label's own `TextStyle` still wins, and `labelWeight` still sets the weight.
- **One calendar look.** `WiredCalendarDatePicker` marks the picked day and year with the same highlighter swipe as `WiredCalendar`, in place of a filled circle, sets the month, arrows, and weekday initials in full ink, and no longer rings today.

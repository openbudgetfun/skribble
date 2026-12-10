---
skribble: patch
---

# WiredCalendar marks the selected day with the highlighter

`WiredCalendar` marked the selected day with a circle that left too little room around a two-digit day in a phone-width cell, so from the 10th of any month its ink crowded the number. The selected day now sits on a highlighter swipe in the theme's `markerColor` that hugs the number, like every skribble selection. The month arrows in `WiredCalendar` and `WiredDateRangePickerDialog` are pen-drawn chevrons in 48-pixel tap targets instead of `<<` and `>>` text.

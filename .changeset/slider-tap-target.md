---
skribble: minor
---

# Give a slider room for a finger

In a column, a `WiredSlider` used to be only as tall as its track, 4 pixels. Its thumb hung over whatever stood above and below, its line could run through its own label, and only a touch on the line itself moved it. It is now 48 pixels tall (`kWiredMinTapTarget`), like the other controls. If you had put space round it by hand, take that space out, or wrap the slider in a shorter `SizedBox` in a dense layout.

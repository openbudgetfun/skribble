---
leptoskit_skribble: minor
---

# Fill the focus ring with a band of sky

The focus ring round a leptoskit control now matches Flutter's: inside its line runs a band of the theme's active colour, `RING_BAND` wide, and inside that a sliver of paper, so the ring stands out on a coloured card. It follows the control's shape: a circle round a radio, a pill round a switch.

A checkbox, radio, or switch that is off and not chosen now fades to the 46% outline. A chosen one keeps its muted ink.

`focus_ring` and `ring_drawing` return three paths where they returned one: the paper, the band, and the line, which is last.

---
skribble_jaspr: minor
---

# Colour buttons in under the mouse, and ring them in ink and sky

`WiredButton` now answers a visitor the way Flutter's does. Under the mouse it colours in half way to its pressed colour, and all the way when it is held. Keyboard focus draws a ring of ink 4 px outside the button, with a band of `--skribble-active` inside it and a sliver of paper round the button, so the ring stays clear on a coloured card.

Under `forced-colors: active` a button keeps the system's colours and leaves the splash out.

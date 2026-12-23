---
skribble_jaspr: minor
---

# Bring the spring meadow to the web, and keep corners round

`WiredMeadow` gives a Jaspr page the focal place Flutter's screens have: rolling hills with flowers, clouds, a sun, and a butterfly behind its header, and a moon, stars, and fireflies by night. `rabbit`, `rainbow`, and `trees` add more to find, and `WiredMeadow.hills` draws the hills alone for the foot of a page. It needs no JavaScript, takes its colours from the page's washes, and keeps still when the reader asks for less motion. Size and recolour it with the new `--skribble-meadow-*` properties.

The frame of a `WiredBox`, `WiredCard`, or `WiredButton` now keeps its corners round and its line 3px inside the element at any size. Wide, low cards used to squash them into flat ovals. The frame is drawn from `<path>` and `<line>` strokes inside a group, so a stylesheet or a script of yours that looks for a single `path.skribble-ink-outline` should look for `.skribble-ink-outline`. Hatching stays inside the frame.

Other fixes:

- A `WiredButton` with an `href` is as tall as one without. It used to be 24px taller.
- A tinted card or box is coloured up to its drawn line, instead of poking out of its round corners.
- A sketch, a button, or a divider on a solid wash keeps dark lines and white paper by night, like Flutter's `inkOn`. `--skribble-wash-paper` is new.
- A `WiredCircle` around one digit is round.
- In loosely set text, a highlight keeps to the words instead of growing with the line height. An underline sits closer to its words, and a boxed word has 0.5em of room at each side.

`example/main.dart` is a garden journal that uses every component, and writes to the file you name.

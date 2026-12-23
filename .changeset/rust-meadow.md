---
skribble_core: minor
leptoskit_skribble: minor
rust:skribble_rough: minor
---

# Bring the spring meadow to Rust, and keep corners round

`WiredMeadow` gives a leptoskit screen the focal place skribble's Flutter and web pages have: rolling hills with flowers, clouds, a sun, and a butterfly behind its header, and a moon, stars, and fireflies by night. `rabbit`, `rainbow`, `trees`, and `clearing` change what grows there, and `WiredHills` draws the hills alone for the foot of a page. `skribble_core::Meadow` draws the same scene for any renderer, and grows the same flowers from a seed as `skribble_jaspr` does.

Boxes, cards, buttons, fields, badges, progress bars, and focus rings keep the shape of their corners at any size. Wide, low cards used to squash them into flat ovals. They are drawn with the new `ink::frame`, from `skribble_core`'s `Ink::frame`, as four corners and four edges. A solid fill is now the background of an element inside the line, so a test that looks for a filled `<svg>` path should look for a `bg-[…]` class.

Charts and maps:

- Candles and bars with room are coloured in with mint and bubblegum between ink outlines, and rising ones are hatched. Charts are ruled in lilac, like Flutter's. `ChartTheme` has the new fields `rise_wash`, `fall_wash`, and `outline`.
- A line chart marks each value where there is room, and an area is tinted under its hatching.
- A chart shrinks whole on a narrow screen instead of running off it, and a map is cut off at its frame.
- `MapStyle::tinted` puts a map on coloured land. Areas are tinted under their hatching, and pin labels and zoom buttons stand on paper.
- Pins further south stand in front, so no label covers the head of its neighbour. Keyboard and reading order still follow your list.

Other fixes:

- The pen goes over a line again more lightly, as it does in Flutter. A `drawing()` now has a second, thinner path for that pass, after the outline.
- Password fields are as tall as text fields, and both are as tall as a button.
- Radios and switch knobs are round.
- Badges, highlights, toggles, and circles follow `self-center` and `self-stretch`.
- A marker highlight covers its words with two strokes of a broad pen that run past them at both ends, and an underline no longer lifts its words out of line.

New in `skribble_core`: `InkScaling::Cover`, `InkShape::Marker`, `InkDrawing::painted`, `Theme::tint`, `Theme::accent_like`, `Tone::by_day`, and `Tone::by_night`. A `match` on `InkScaling` or `InkShape`, or a `ChartTheme` written out in full, needs the new cases. `skribble_rough` gains `Randomizer::next_int`.

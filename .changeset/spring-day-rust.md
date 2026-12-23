---
skribble_core: minor
leptoskit_skribble: minor
---

# Match Flutter's paper controls and evening tints in Rust

Idle controls fill with paper: secondary buttons, fields, unchecked checkboxes and radios, and switches that are off now stand off a tinted page. Progress bars have rounded ends (`PROGRESS_RADIUS`). Night tints mix 24% of a wash, with sunshine turning to a deep indigo and tangerine to a berry red, day tints 38%, and a coloured card keeps a light rim at night. `leptoskit_skribble` draws with the new recipes. A disabled button gives up its wash or its paper, and a focused text field keeps its own outline and wears the same ring as a button (`focus::INPUT_RING_RADIUS`).

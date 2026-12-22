---
skribble: patch
skribble_jaspr: patch
skribble_core: patch
leptoskit_skribble: patch
---

# Hold every platform to one component parity fixture

Record Flutter's real component recipes in `design/component-parity.json` and check Jaspr and Rust against it. Each parity test lists known differences with their current values, so a visual change fails until every platform matches or the difference is documented.

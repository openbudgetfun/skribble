---
leptoskit_skribble: patch
---

# Build against leptoskit 0.5.2

`leptoskit_skribble` now needs leptoskit 0.5.2 or later. That release letters a server-rendered page's first frame in the fonts you declare under `[theme.fonts]`, so skribble Noto needs no `<head>` content of your own, and it lays out right-to-left languages from the root. Run `cargo update -p leptoskit` when you upgrade.

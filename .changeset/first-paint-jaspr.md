---
skribble_jaspr: minor
---

# Letter the first frame of a Jaspr page

`SkribbleHead` goes in a document's `<head>` and gives the page everything its first frame needs: the stylesheet, the Latin core of skribble Noto embedded in the page, and a fallback font of the same size. Text is never missing or drawn in a system font first, and it doesn't move.

```dart
Document(
  head: [const SkribbleHead(fontUrl: '/fonts/SkribbleNoto-Regular.ttf')],
  body: App(),
)
```

`fontUrl` is optional and serves the characters outside the core. Use `SkribbleFonts` on its own if your site links `skribbleCss` as a file, and `skribbleInlineFontScript` to embed a small font of your own. `skribbleCss` now declares `SkribbleNoto Fallback` and lists it in `--skribble-font`; add it to your own stack if you override that property.

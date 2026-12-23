---
skribble_emoji: minor
---

# Keep dark emoji in sight on night paper

Emoji drawn in dark ink, such as 🫥, 🖤, 🕸️, and 🐈‍⬛, no longer vanish on a dark theme. A line drawn straight onto the page takes the theme's light ink, and a dark shape that meets the page keeps its colour and gets a thin light rim. Emoji with colours of their own look the same as before.

`WiredEmoji`, `WiredAnimatedEmoji`, and `WiredEmojiText` do this by themselves. If you paint an `EmojiDrawing` or export an `EmojiVector` for a dark page, pass `palette: EmojiPalette.skribble.on(theme)`, or choose the light pen with the new `EmojiPalette.bareInk`.

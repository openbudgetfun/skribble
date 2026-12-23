---
skribble_core: minor
leptoskit_skribble: minor
---

# Letter the first frame of a server-rendered page

`web_font::head_html` returns `<head>` content that draws a page's first frame in skribble Noto: the font's Latin core, embedded in the page, and a fallback font of the same size. Text is never missing or drawn in a system font first, and it doesn't move. `leptoskit_skribble` re-exports the module, so a leptoskit app adds it where it sets the document's title:

```rust
if let Some(meta) = MetaContext::current() {
	meta.add_head_node(RawHtml::trusted(web_font::head_html(None, None)));
}
```

Set `font-family` to `web_font::FONT_STACK`, and pass a font URL to serve the characters outside the core.

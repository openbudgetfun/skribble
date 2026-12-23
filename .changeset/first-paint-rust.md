---
skribble_core: minor
leptoskit_skribble: minor
---

# Letter the first frame of a server-rendered page

`web_font::head_html` returns `<head>` content that draws a page's first frame in skribble Noto: the font's Latin core, embedded in the page, and a fallback font of the same size. Text is never missing or drawn in a system font first, and it doesn't move. `leptoskit_skribble` re-exports the module.

Set `font-family` to `web_font::FONT_STACK`, and pass a font URL to serve the characters outside the core.

A leptoskit app on a release after 0.5.1 doesn't need it. Declare the font under `[theme.fonts]`, and leptoskit's build puts its letters in every page. On 0.5.1 and earlier, add the content where your app sets the document's title:

```rust
if let Some(meta) = MetaContext::current() {
	meta.add_head_node(RawHtml::trusted(web_font::head_html(None, None)));
}
```

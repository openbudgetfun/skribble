---
title: No flash on first load
description: Letter and ink the first frame of a server-rendered page with skribble on Jaspr, React, Vue, Svelte, Rust, and leptoskit, and what Flutter and React Native do instead.
---

# No flash on first load

A page should look finished the first time you see it. skribble's drawings already do: every web package draws while the server renders, from a fixed seed, so the ink is in the HTML and hydration finds the same markup. Dark mode is CSS, so it needs no script either.

The lettering is what used to flash. A browser downloads a web font only after it has laid out the page, so text was missing at first, or drawn in a system font, and then moved when skribble Noto's wider letters arrived. Two things now travel in the page's `<head>` to stop that:

- **The letters themselves.** An inline script holds the Latin core of skribble Noto (a 14 KB WOFF2: ASCII, curly quotes, dashes, and a few symbols) and hands it to the browser with [`FontFace`](https://developer.mozilla.org/en-US/docs/Web/API/FontFace/FontFace) before the body is parsed. The first frame is drawn in skribble's lettering, with nothing to download.
- **A fallback of the same size.** `"SkribbleNoto Fallback"` is the reader's own Arial, Helvetica, Liberation Sans, or Roboto, scaled with [`size-adjust`](https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/At-rules/@font-face/size-adjust) and the line height overrides to take up the room skribble Noto does. It shows without JavaScript, or when a content policy blocks the script, and text keeps its place.

Each page carries about 19 KB more HTML, and saves the request for the font. Every package reads the same generated constants, so they all letter alike.

| Platform     | Add                                                      | First frame                                                       |
| ------------ | -------------------------------------------------------- | ----------------------------------------------------------------- |
| Jaspr        | `SkribbleHead()`                                         | Inked and lettered                                                |
| React        | `<SkribbleFonts />` in `<head>`                          | Inked and lettered                                                |
| Vue and Nuxt | `useHead(skribbleFontHeadTags())`                        | Inked and lettered                                                |
| Svelte       | `<SkribbleFonts />` in the root layout                   | Inked and lettered                                                |
| Plain HTML   | `skribbleFontHead()` in `<head>`                         | Inked and lettered                                                |
| Rust         | `web_font::head_html(None, None)` in `<head>`            | Inked and lettered                                                |
| leptoskit    | The font under `[theme.fonts]`                           | Inked and lettered                                                |
| React Native | Nothing for the ink; hold the splash screen for the font | Inked and lettered once the splash screen lifts                   |
| Flutter web  | The same `<head>` content, for your loading screen       | Your loading screen, until Flutter's engine draws its first frame |

## Characters outside the core

Pass the address of the full `SkribbleNoto-Regular.ttf`, or a WOFF2 of it, on your own server. The browser downloads it only when a page shows a character the core lacks, such as ü or ł. Until it arrives, those characters use the fallback.

## Jaspr

```dart
// Static example: setup
Document(
  title: 'Sketchbook',
  head: [const SkribbleHead(fontUrl: '/fonts/SkribbleNoto-Regular.ttf')],
  body: App(),
)
```

`SkribbleHead` inlines `skribbleCss` too. If your site serves the stylesheet another way, use `SkribbleFonts` alone. `skribbleInlineFontScript` does the same for a small font of your own, such as a Latin subset of a code face. See [Using skribble on Jaspr](jaspr).

## React

Render `SkribbleFonts` inside `<head>`, which is the root layout in Next.js:

```jsx
import { SkribbleFonts, skribbleFontStack } from "@skribble.dev/react";

export default function RootLayout({ children }) {
  return (
    <html lang="en">
      <head>
        <SkribbleFonts fontUrl="/fonts/SkribbleNoto-Regular.ttf" />
      </head>
      <body style={{ fontFamily: skribbleFontStack }}>{children}</body>
    </html>
  );
}
```

React doesn't run a `<script>` that it creates in the browser. An app with no server rendering puts the head content in its `index.html` instead, as in [Plain HTML](#plain-html).

## Vue and Svelte

```js
// Vue and Nuxt
import { skribbleFontHeadTags } from "@skribble.dev/vue";

useHead(skribbleFontHeadTags({ fontUrl: "/fonts/SkribbleNoto-Regular.ttf" }));
```

```svelte
<!-- Svelte and SvelteKit, in the root layout -->
<script>
  import { SkribbleFonts } from "@skribble.dev/svelte";
</script>

<SkribbleFonts fontUrl="/fonts/SkribbleNoto-Regular.ttf" />
```

Letter text with `skribbleFontStack`, which both packages export.

## Plain HTML

`skribbleFontHead()` returns the content as a string. A build step can write it into `index.html`, such as this Vite plugin:

```js
import { skribbleFontHead } from "@skribble.dev/rough/font";

export default {
  plugins: [
    {
      name: "skribble-fonts",
      transformIndexHtml: (html) => html.replace("</head>", () => `${skribbleFontHead()}</head>`),
    },
  ],
};
```

## Rust and leptoskit

`skribble_core::web_font::head_html` returns the same HTML for any Rust server, and `FONT_STACK` is the `font-family` list to use with it.

A leptoskit app has no code to add. Declare the font, and leptoskit's build puts its letters in every page, sizes a fallback for the rest, and installs the file in the native apps:

```toml
[theme.fonts.hand]
family = "SkribbleNoto"
faces = [{ file = "fonts/SkribbleNoto-Regular.ttf" }]
```

`font-[var(--hand)]` draws text in it. The browser fetches the file only for characters outside Western European languages. leptoskit does this for [any font you declare](https://leptoskit.dev/docs/guide/42-fonts.html), not only skribble's.

This needs a leptoskit release after 0.5.1. On 0.5.1 and earlier, add the `<head>` content yourself, in the function that renders the document, and take it out when you upgrade:

```rust
use leptoskit::web::{MetaContext, RawHtml};
use leptoskit_skribble::web_font;

if let Some(meta) = MetaContext::current() {
	meta.add_head_node(RawHtml::trusted(web_font::head_html(None, None)));
}
```

## Frames that fit their content

Don't measure an element in an effect to size its frame: the frame would be missing from the first paint. Jaspr's and Rust's components stretch one drawing to any size with CSS. In the JavaScript packages, draw centrelines and let the SVG stretch:

```jsx
<div className="note">
  <Sketch
    className="note-frame"
    ink={false}
    width={320}
    height={160}
    preserveAspectRatio="none"
    shape={{ type: "roundedRectangle", x: 4, y: 4, width: 312, height: 152, radius: 12 }}
  />
  <p>As long as you like.</p>
</div>
```

```css
.note {
  position: relative;
  padding: 1.25rem 1.5rem;
}

.note-frame {
  position: absolute;
  inset: 0;
  width: 100%;
  height: 100%;
}

.note-frame path {
  vector-effect: non-scaling-stroke;
}
```

## React Native

There is no server render, and `Sketch` paints on its first render, because it measures nothing. Load the font before the first screen shows, with [`expo-splash-screen`](https://docs.expo.dev/versions/latest/sdk/splash-screen/) or your own native splash screen, or embed it in the app.

## Flutter on the web

Flutter draws to a canvas after its engine and your app have loaded, so the server can't send its first frame. What it can send is a loading screen that already looks like skribble. The head content above works in `web/index.html`; this documentation site and the [storybook](https://openbudgetfun.github.io/skribble/storybook/) letter theirs that way. Flutter apps bundle their fonts and load them before the first frame, so nothing flashes after that.

To use the same loading screen, a smile that sketches itself while the sun comes up (or the moon at night), copy the two blocks marked `skribble loading screen` from [the documentation's `index.html`](https://github.com/openbudgetfun/skribble/blob/main/docs/site/web/index.html): the styles go in your `<head>`, and the drawing goes first in your `<body>`. It is plain HTML and CSS, stands still for readers who ask for reduced motion, and fades out on Flutter's `flutter-first-frame` event. Put your own logo in place of the `mark` drawing.

If a page has to be readable at once, such as a landing page or an article, write it in Jaspr and link to the Flutter app.

## Check your own page

Slow the font down and watch the first second. In Chrome's DevTools, open the Performance panel, throttle the network, and record a reload: the film strip should show your lettering in the first frame that has text, and the Layout Shifts track should be empty. [Cumulative Layout Shift](https://web.dev/articles/cls) puts a number on it. A page that never moves scores 0.

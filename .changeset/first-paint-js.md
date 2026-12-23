---
"@skribble.dev/rough": minor
"@skribble.dev/react": minor
"@skribble.dev/vue": minor
"@skribble.dev/svelte": minor
---

# Letter the first frame of a server-rendered page

Sketches were already in the server's HTML. The lettering can be too: these add the Latin core of skribble Noto and a fallback font of the same size to a page's `<head>`, so text is never missing or drawn in a system font first, and it doesn't move.

- React and Svelte: render `<SkribbleFonts />`, in `<head>` and in the root layout.
- Vue and Nuxt: `useHead(skribbleFontHeadTags())`.
- Anything else, including an app without server rendering: put `skribbleFontHead()` from `@skribble.dev/rough/font` in the page's `<head>`.

Set `font-family` to `skribbleFontStack`, and pass `fontUrl` to serve the characters outside the core.

# skribble_site

The skribble.dev landing page. It is a [Jaspr](https://jaspr.site) app that renders to static HTML, drawn with [`skribble_jaspr`](../../packages/skribble_jaspr) and the pure-Dart rough engine [`skribble_rough`](../../packages/skribble_rough). Every line on the page is a seeded SVG path generated at build time, so it ships no client framework and the same build always produces the same markup.

## Build and preview

From the repository root, inside `devenv shell`:

```bash
site:serve                          # build, then serve on http://localhost:8080/
site:build                          # build into apps/skribble_site/build/web
site:build --base-path=/skribble/   # build for a sub-path
```

Without devenv, run the build script directly:

```bash
dart run apps/skribble_site/bin/build.dart \
  --output=build/web \
  --base-path=/ \
  --site-url=https://skribble.dev
```

The build writes `index.html`, `404.html`, `site.js`, `fills.html` (the fill gallery's extra seeds, which `site.js` fetches as the gallery comes near), the favicon, the fonts, and the featured emoji (from `packages/skribble_emoji/art`, with palette tokens resolved). `web/site.css` is minified and inlined into each page, so the first paint waits on no stylesheet request.

Fonts come from the font packages: the Recursive families from `packages/skribble_font_recursive`, and skribble Noto at each level from `packages/skribble_font_noto`, `skribble_font_noto_sketch`, and `skribble_font_noto_lively`. A family is left out until its package is in the workspace. Each face is written as four WOFF2 slices (`WebFontSubset` in `lib/src/assets.dart`: ASCII and common punctuation, other symbols, accented Latin-1 letters, and Latin Extended-A), with `pyftsubset` from [fontTools](https://fonttools.readthedocs.io/en/latest/subset/) (in `devenv shell`, or `pip install fonttools brotli`). Each slice has its own `@font-face` with a [`unicode-range`](https://developer.mozilla.org/en-US/docs/Web/CSS/@font-face/unicode-range), so English copy downloads only the core slice: 27 KB for Noto Sketch, against 73 KB for the whole range as WOFF. Only the OpenType features browsers apply by default are kept.

The page preloads the core slices of the faces it uses above the fold (`criticalFaces` in `lib/src/assets.dart`) and stays hidden until they load, for at most 3 seconds, so it never paints in a fallback font and then reflows. Without JavaScript, nothing is hidden. The font tester's other families load only as the tester comes near.

Sections below the hero use [`content-visibility: auto`](https://developer.mozilla.org/en-US/docs/Web/CSS/content-visibility), so the browser skips their layout, paint, and looping animations until they come near the viewport.

The homepage uses plain skribble Noto for everyday text. A short note and the underlined phrase use Sketch. Recursive Mono is reserved for code. The notebook has three native checkboxes. Each checkbox gives one brief motion cue on hover. A single `WiredGuide.butterfly` follows the first open item, returns to the count when the list is complete and settles immediately with reduced motion. The full phone demo lives in the pen comparison. Undoing a task sends the butterfly back to that row if it becomes the first open item.

## The hills between sections

A section on a coloured band ends in a strip of lawn, seeded so that no two roll alike. Its flowers are the hero's own: `MeadowBlooms` draws the six of them once, out of sight, and each edge plants them with SVG `<use>`, so the page carries one set of petals. Pass `visitor` or `footVisitor` to `pageSection` to put a `BandVisitor` on a lawn: ducks, toadstools, a fence, or a snail. Use each once, so the way down the page always has something new on it. The flowers leave the visitor room. A phone shows only the middle 360 units of an edge, so everyone but the fence stands there.

## Link previews

Every page carries Open Graph and Twitter card tags (`summary_large_image`) with its title and description. The image is `docs/share-card.png`, which the docs build renders from `docs/site/lib/src/share_card.dart` in Noto, so it never goes stale and is never committed. Check a preview after a deploy with a card validator such as [opengraph.xyz](https://www.opengraph.xyz/).

## How it fits together

| Path                      | What it holds                                                                           |
| ------------------------- | --------------------------------------------------------------------------------------- |
| `lib/src/page.dart`       | The document shell, header, footer, landing page, and not-found page                    |
| `lib/src/sections/`       | One file per group of page sections; `companions.dart` draws the chart and map examples |
| `lib/src/meadow.dart`     | The hero's and the footer's meadow, and `MeadowBlooms`, its flowers for others to plant |
| `lib/src/band_edge.dart`  | The hills between sections; `band_visitor.dart` draws who is out on them                |
| `lib/src/ink.dart`        | `doodle()` and `penDoodle()`: seeded rough SVG that can draw itself on                  |
| `lib/src/controls.dart`   | Hand-drawn checkboxes, switches, radios, chips, fields, and sliders over native inputs  |
| `lib/src/build.dart`      | Reads workspace assets and writes the static site                                       |
| `web/site.css`, `site.js` | Layout, both palettes, motion, and progressive enhancement                              |

Controls are real `<input>` elements, so they work with a keyboard, a screen reader, and without JavaScript; CSS draws their state. `site.js` adds scroll reveals, the theme toggle, copy buttons, live slider values, the phone's pen switch, and seed shuffling. All motion stops under `prefers-reduced-motion: reduce`.

## Deployment

The `Docs Pages` workflow publishes one GitHub Pages site: this page at the root, the Flutter documentation under `docs/`, and the storybook under `docs/storybook/`. It reads the base path and URL from the repository's Pages settings, so the same workflow serves `https://openbudgetfun.github.io/skribble/` and, once the custom domain is set, `https://skribble.dev/`.

The website deploys with releases, not with every push to `main`. This package is in `monochange.toml` with publishing turned off: a release tags it `skribble_site/v<version>` and gives it a GitHub release, and every release (of the website or the packages) dispatches the deploy. Describe changes here with a changeset. `feat` and `fix` go to this package's `CHANGELOG.md`, and `user_feat` and `user_fix` go to the `user` stream, which monochange writes to the docs' [What's new](../../docs/site/content/reference/whats-new.md) page, linked from the footer. See [Releasing](../../docs/site/content/reference/releasing.md#the-website).

GitHub Pages serves only the root `404.html`. Before this page existed the documentation lived at the root, so the not-found page first retries a missing path under `docs/`, and sends links from the old skribble.dev font shop (`/monospace`, `/downloads`, and so on) to the lettering section.

## Tests

Run `node docs/design/ink-study/capture.cjs --notebook` after building to [test flights in Chromium](../../docs/design/ink-study/README.md#rebuild-the-comparison).

```bash
cd apps/skribble_site && dart test
```

The suite checks the page structure and accessibility attributes, that every relative link respects the base path, that every `docs/...` link has a page in `docs/site/content`, that builds are byte-stable, and that the workspace assets resolve.

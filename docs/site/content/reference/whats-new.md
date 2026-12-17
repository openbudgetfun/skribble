---
title: What's new
description: What changed on skribble.dev, release by release.
---

# What's new

What changed on skribble.dev, newest first. These notes come from the website's user-facing changesets and are added when the website is released. The packages keep their own changelogs: see the [releases on GitHub](https://github.com/openbudgetfun/skribble/releases).

## [2.3.0](https://github.com/openbudgetfun/skribble/releases/tag/skribble_site/v2.3.0) (2026-12-17)

### Features

- **Follow the butterfly through the sketchbook.** Check a task on the homepage and the butterfly guides you to the next one. Undo a task to send it back, even in mid-flight. The highlighted task and progress count stay visible with reduced motion. The interactive phone is still available in the pen comparison. Checkboxes, chips and fill samples give one short response on hover. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #327](https://github.com/openbudgetfun/skribble/pull/327)

## [2.1.0](https://github.com/openbudgetfun/skribble/releases/tag/skribble_site/v2.1.0) (2026-12-12)

### Features

- **Try the buttons in the storybook.** The Buttons gallery now shows and announces which example you pressed. The latest press replaces the previous message, even when you tap quickly. The demos leave your data alone, disabled buttons stay quiet, and toggles still show their own state. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #312](https://github.com/openbudgetfun/skribble/pull/312)
- **Keep more of the storybook in view on phones.** Switch between Day and Night in one tap. Open Ink & type to change the ink style or typeface on any page. Wide screens show all three groups together. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #313](https://github.com/openbudgetfun/skribble/pull/313)
- **Make a sticker in the skribble storybook.** The storybook opens with a live sticker maker beside the introduction on wide screens and below it on phones. Change the design, size and sparkles, then stamp up to four recent designs to compare them above the category gallery. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #313](https://github.com/openbudgetfun/skribble/pull/313)

### Fixes

- **Keep button feedback compact in the storybook.** The Buttons gallery now confirms each press on a small hand-drawn note in the theme’s marker colour. It leaves more of the gallery visible and keeps the examples in place. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #318](https://github.com/openbudgetfun/skribble/pull/318)
- **Storybook headings wrap on narrow screens.** Long class names such as `WiredFloatingActionButton` wrap between words at large text sizes. Screen readers still announce the full name. In night mode, softer section outlines keep the bright heading and demo controls in focus. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #314](https://github.com/openbudgetfun/skribble/pull/314)
- **Keep the sketchbook in sync with the storybook toolbar.** The sketchbook opens with the selected paper, typeface and pen. Changing them keeps both the saved idea and the current draft intact. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #316](https://github.com/openbudgetfun/skribble/pull/316)

## [2.0.0](https://github.com/openbudgetfun/skribble/releases/tag/skribble_site/v2.0.0) (2026-12-10)

### Features

- **A brighter skribble.dev in light and dark.** skribble.dev now sits on clean paper by day and a deep indigo night in dark mode, with skribble's vivid colours pushed into the wider Display P3 gamut on screens that can show it. Highlights no longer fade on the dark page. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #303](https://github.com/openbudgetfun/skribble/pull/303)
- **A more polished skribble.dev.** skribble.dev's cards and buttons have rounded hand-drawn corners, sections alternate soft colour bands, dark-mode cards glow in their own colours instead of going grey, and the hero headline, install line, and phone preview fit cleanly on small screens. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #306](https://github.com/openbudgetfun/skribble/pull/306)
- **Warmer dark mode and tidier details on skribble.dev.** In dark mode, the sunshine and tangerine cards now glow as deep berries instead of going brown, and the logo is visible on night paper. The hero's full stop stays inside its highlight, the Copy button has a solid outline, and the emoji and icon grids fill every row. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #308](https://github.com/openbudgetfun/skribble/pull/308)
- **Widget names wear a highlighter swipe on skribble.dev.** Each widget card on skribble.dev now marks its name with a highlighter swipe in the card's own colour, the way the storybook marks every section title, in place of a tilted sticker. The charts and maps cards match. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #309](https://github.com/openbudgetfun/skribble/pull/309)

## [1.1.0](https://github.com/openbudgetfun/skribble/releases/tag/skribble_site/v1.1.0) (2026-11-25)

### Features

- **skribble.dev is brighter and moves.** The landing page uses the new sunny colours: sticker-chip section labels, a highlighter-yellow marquee and closing, and colour-coded cards. The hero copy springs in line by line, hand-drawn confetti boils around the headline and drifts with the pointer, and cards lift on hover. Everything stays still when your device asks for reduced motion. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #283](https://github.com/openbudgetfun/skribble/pull/283)

### Fixes

#### skribble.dev and its docs load much faster

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #290](https://github.com/openbudgetfun/skribble/pull/290)

The landing page now downloads about a fifth of what it did on a first visit: 182 KB instead of 850 KB, in 8 requests instead of 13. Fonts arrive as small WOFF2 slices that hold only the characters the page shows, the stylesheet is part of the page, the sketches are written more compactly, and drawings and fonts further down the page wait until you scroll near them. On a mid-range phone the page appears in about 1.4 seconds instead of 4.8.

The docs load less up front as well. They no longer fetch a 380 KB symbols font for the arrows in their links, ship only the icons they use, load the gentle and expressive pens' code fonts only when you pick one, trim every font to the scripts the docs show, and read only the page you open. The first page now appears in about 24 seconds instead of 41 on a slow phone connection, and the first load transfers about 3.9 MB instead of 7.8 MB.

## [1.0.0](https://github.com/openbudgetfun/skribble/releases/tag/skribble_site/v1.0.0) (2026-11-07)

### Features

#### Use skribble in Rust and leptoskit apps

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #270](https://github.com/openbudgetfun/skribble/pull/270)

A new guide, [Using skribble with leptoskit](https://openbudgetfun.github.io/skribble/guides/leptoskit), introduces two Rust crates in the repository's `rust/` folder. `skribble_rough` is a Rust port of the rough engine that draws byte-identical SVG to the Dart engine. `skribble_leptoskit` builds hand-drawn components on it for [leptoskit](https://github.com/leptoskit/leptoskit) apps: boxes, cards, circles, badges, buttons, text fields, checkboxes, radios, switches, progress bars, highlights, dividers, and doodles.

On the web the components draw rough ink that follows dark mode. On macOS, iOS, Android, Windows, and Linux they keep the same layout, colours, and line weight with straight lines, because leptoskit cannot draw paths natively yet. Until leptoskit is published, both crates install from Git.

- **skribble.dev shows the chart and map packages.** The landing page has a new "Charts and maps" section. It shows a hand-drawn candlestick chart from `skribble_charts` and a map with sketched pins, a route, and an area from `skribble_maps`, and links to the live examples in the docs. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #272](https://github.com/openbudgetfun/skribble/pull/272)
- **skribble.dev is lettered in Noto Sketch and shares as a picture.** The landing page and the documentation now use Skribble Noto Sketch, skribble's default typeface, for their text and headings. Links to skribble.dev or any docs page now preview as a large card with the page's own title and description and a hand-drawn image of skribble. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #262](https://github.com/openbudgetfun/skribble/pull/262)
- **See what changed on skribble.dev.** The footer of skribble.dev now links to a What's new page in the documentation. Every website release adds a short note there about what visitors can now see or try, newest first, starting with this first numbered release of skribble.dev. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #259](https://github.com/openbudgetfun/skribble/pull/259)

---
title: Live Showcase
description: Preview every hand-drawn widget, icon, emoji, and font glyph live in the browser — no install required.
---

# Live Showcase

The complete skribble storybook runs as a web build on this site. Every widget category, all 8,800+ roughened Material icons, the curated icon sets, the 3,963 hand-drawn emoji, and the letters of every bundled font are interactive in your browser — no install required.

## Open the live storybook

**[▶ Open the interactive storybook](../../storybook/)**

Make a sticker on the opening screen. Pick **Next design** to swap the drawing, slide **Size** and switch **Sparkles** on or off. Press **Stamp it!** to keep a print. The last four stay side by side for comparison, newest first.

Every page opens on a meadow of its own, with its own sky and its own animal. On a wide window, each card under **Widgets** is a postcard of the page it opens.

| Section                   | Link                                               | Who lives there                  |
| ------------------------- | -------------------------------------------------- | -------------------------------- |
| Buttons                   | [Live preview →](../../storybook/#/buttons)        | A rabbit under a rainbow         |
| Inputs                    | [Live preview →](../../storybook/#/inputs)         | A mailbox outside a cottage      |
| Navigation                | [Live preview →](../../storybook/#/navigation)     | A snail setting out along a path |
| Selection                 | [Live preview →](../../storybook/#/selection)      | A squirrel by the pines          |
| Feedback                  | [Live preview →](../../storybook/#/feedback)       | A chick, and a balloon overhead  |
| Layout                    | [Live preview →](../../storybook/#/layout)         | A hedgehog by a windmill         |
| Glass                     | [Live preview →](../../storybook/#/glass)          | A frog by its pond               |
| Data display              | [Live preview →](../../storybook/#/data-display)   | Sheep behind a fence             |
| Loading and skeletons     | [Live preview →](../../storybook/#/loading)        | A tortoise in no hurry           |
| Doodles and fills         | [Live preview →](../../storybook/#/drawing)        | A peacock after the rain         |
| Emoji (3,963)             | [Live preview →](../../storybook/#/emoji)          | A cat outside its cottage        |
| skribble icons (six sets) | [Live preview →](../../storybook/#/skribble-icons) | An owl among the pines           |
| Rough icons (8,800+)      | [Live preview →](../../storybook/#/rough-icons)    | A rooster at the windmill        |
| Ink in motion             | [Live preview →](../../storybook/#/motion)         | A horse at a gallop              |
| Font specimen             | [Live preview →](../../storybook/#/font-specimen)  | A flamingo by the pond           |
| Variable fonts            | [Live preview →](../../storybook/#/variable-fonts) | A giraffe looking over a fence   |
| Financial charts          | [Live preview →](../../storybook/#/charts)         | A bull at the market             |
| Maps                      | [Live preview →](../../storybook/#/maps)           | A dog out for a wander           |

## Embed the storybook

Paste this into any page to embed the live preview:

```html
<iframe
  src="../../storybook/"
  style="width: 100%; height: 720px; border: 1px dashed #a39aad; border-radius: 8px;"
  title="Skribble Storybook">
</iframe>
```

## Try it interactively

The live note above uses the actual Wired components. Toggle its checkbox, save an idea, and replay its ink. Open the full storybook for the complete catalog.

## Screenshot galleries

Static screenshots of every widget are captured by the integration-test pipeline (`.screenshots/`) and uploaded to external object storage after each release. Run `melos run screenshot` locally, then `scripts/upload_screenshots.sh` with Backblaze B2 credentials to publish a versioned gallery.

## The sketchbook

Open **The sketchbook** on the storybook home page (`/#/studio` on web). This working notebook combines the theme's lettering (skribble Noto by default), ink borders, colored emoji, and curated icons. Try entering an idea, marking a task, resetting the page, and switching to evening ink. Its scrollable layout is tested at 320–1,440 pixels. The palette switch preserves your note.

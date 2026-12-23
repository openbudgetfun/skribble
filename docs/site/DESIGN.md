---
name: skribble documentation
description: Clean paper, deep indigo ink, vivid washes, and working hand-drawn Flutter components.
colors:
  paper: "#ffffff"
  ink: "#2a1a40"
  quiet-ink: "#4a3861"
  link-ink: "#973181"
  code-ink: "#7250ab"
  coral: "#fb6a50"
  selected-paper: "#fadb2c"
  code-paper: "#f2edff"
  quote-paper: "#dafce8"
  rule: "#d4d1da"
  bubblegum-panel: "#ffe1ec"
  sky-panel: "#ddf3ff"
  sunshine-panel: "#fdf4c6"
  mint-panel: "#dafce8"
  grape-panel: "#e9e0ff"
  tangerine-panel: "#ffe1c9"
  syntax-keyword: "#8a2f86"
  syntax-string: "#1d6a45"
  syntax-number: "#a83d1c"
  syntax-comment: "#6c5984"
  syntax-type: "#1f5f99"
  night-paper: "#181232"
  night-ink: "#ffffff"
  night-quiet-ink: "#ddd8e9"
  night-link-ink: "#ffb3d1"
  night-code-ink: "#d2beff"
  night-rule: "#53516b"
  night-bubblegum-panel: "#531961"
  night-sky-panel: "#1f3478"
  night-sunshine-panel: "#402c86"
  night-mint-panel: "#01445a"
  night-grape-panel: "#3c0f7c"
  night-tangerine-panel: "#64183f"
  night-code-paper: "#291456"
typography:
  headline:
    fontFamily: SkribbleNoto
    fontSize: "42px"
    fontWeight: 700
    lineHeight: 1.25
  section:
    fontFamily: SkribbleNoto
    fontSize: "29px"
    fontWeight: 700
    lineHeight: 1.25
  subsection:
    fontFamily: SkribbleNoto
    fontSize: "23px"
    fontWeight: 700
    lineHeight: 1.25
  body:
    fontFamily: SkribbleNoto
    fontSize: "16px"
    lineHeight: 1.65
  navigation:
    fontFamily: SkribbleNoto
    fontSize: "14px"
  label:
    fontFamily: SkribbleNoto
    fontSize: "13px"
  code:
    fontFamily: SkribbleMonoPlayful
    fontSize: "14px"
    lineHeight: 1.7
rounded:
  code: "8px"
  frame: "12px"
spacing:
  small: "8px"
  control-gap: "12px"
  paragraph: "16px"
  inset: "20px"
  roomy: "24px"
  section: "32px"
components:
  button-filled:
    backgroundColor: "{colors.coral}"
    textColor: "{colors.ink}"
  button-outline:
    textColor: "{colors.ink}"
  button-text:
    textColor: "{colors.ink}"
  search:
    textColor: "{colors.ink}"
    padding: "14px 12px"
  navigation-selected:
    backgroundColor: "{colors.selected-paper}"
    textColor: "{colors.ink}"
    typography: "{typography.navigation}"
  code-block:
    backgroundColor: "{colors.code-paper}"
    typography: "{typography.code}"
    rounded: "{rounded.code}"
    padding: "18px"
  quotation:
    backgroundColor: "{colors.quote-paper}"
    padding: "{spacing.inset}"
  example-frame:
    rounded: "{rounded.frame}"
    padding: "6px"
  example-stage:
    backgroundColor: "{colors.bubblegum-panel}"
    rounded: "{rounded.code}"
  table-header:
    backgroundColor: "{colors.sky-panel}"
  pager-card:
    rounded: "{rounded.frame}"
---

# Design System: skribble documentation

## Overview

**Creative North Star: "A little ink. A lot of possibility."**

The documentation is a working expression of the Wired identity: clean paper, hand-lettered indigo text, rough outlines, vivid washes, and coloured hatching. Playful is the default. The Pen picker offers Gentle, Playful, and Expressive, changing the rough geometry and code lettering throughout the site; prose stays in Noto.

Every page opens on a small meadow with an animal of its own, by day or by night, and ends on a lawn. Reading space stays calm between them. Examples use real Wired controls, and decorative movement leaves text and layout available. The binding product constraints are readable, selectable documentation on phones and desktops, keyboard navigation, accessible controls, and reduced-motion support; see [PRODUCT.md](PRODUCT.md).

**Key Characteristics:**

- Clean paper and deep indigo ink by day; white ink on a deep indigo night.
- A meadow at the head of every page and a colour for every section.
- Plain skribble Noto and seed-stable rough geometry.
- Colour and hatching on working examples.
- Open reading space with compact navigation.
- Ink motion that preserves content and state.

This file records the implemented documentation system. Values in frontmatter describe the default preset; logical Flutter pixels are expressed as pixels for portable tooling. Sources are `lib/src/app.dart`, `lib/src/article.dart`, `lib/src/docs_surface.dart`, `lib/src/docs_scene.dart`, `lib/src/storybook_postcards.dart`, `lib/src/code_view.dart`, `lib/src/font_comparison.dart`, `lib/src/examples/example.dart`, and the library's Wired implementations. The sidecar's HTML previews illustrate Flutter components; they do not replace the library's seeded painters. Its synthesized tonal ramps are panel visualizations, not additional application colour tokens.

## Colors

Use white paper for reading and indigo ink for text. Use tomato on the main action, sky for active controls and sunshine on the selected navigation item. At night the same roles sit on indigo paper with white ink. The page follows the reader's device until they press the sun or the moon in the header.

Every colour is read from the surrounding `WiredTheme`; the hex values above are what the default theme gives. `docsPanel(index)` in `docs_surface.dart` is a panel in one of the six washes, pale by day and deep at night, and is the only way to tint a surface here.

### Primary

- **Indigo ink** (`ink`) carries body text, navigation, and the standard rough outline.
- **Link ink** (`link-ink`) accompanies underlining in article links.

### Secondary

- **Coral marker** (`coral`) fills the live action while retaining indigo foreground text.

### Neutral

- **Clean paper** (`paper`) is the documentation canvas.
- **Quiet ink** (`quiet-ink`) identifies secondary copy, navigation groups, breadcrumbs, and the search hint.
- **Selected paper** (`selected-paper`) identifies the current navigation item.
- **Code paper**, a faint grape, sets source apart from the prose around it. **Code ink** colours names from code in running text, without a box, unless they are a link.
- **Quote paper** separates block quotations through a pale green field.
- **Rule** draws the hairlines between the rows of a table and beside the contents. `DocsRule` draws the longer lines, under the header and around the menu, with the surface pen.

### Sections

`DocsSection` gives each part of the documentation a name, a wash, and a drawing. They show in the menu, above the page's title, in the sky of its meadow, in the heads of its tables, and on the card that leads to it. A new part of the site needs its own entry there.

Live previews take the bubblegum, sky, mint, or tangerine panel, picked by the example's id, with a 16-pixel dot grid. The grape panel stays with source.

Syntax colours distinguish keywords and literals in purple, strings in green, numbers in rust, comments in muted purple, and types and titles in blue. Unclassified source retains the surrounding ink colour.

**The Opaque Label Rule.** Filled actions keep an opaque backing under their text throughout decorative redraw.

## Typography

SkribbleNoto is the bundled default. Use the plain face for navigation, paragraphs, data and labels. Reserve Sketch for short annotations and Recursive Mono for code.

The frontmatter records the recurring article hierarchy. Lower heading levels continue at 20 and 18 logical pixels. Heading line height is compact; paragraph line height is more open. Selection separators are supplied by the selection delegate, not extra blank lines in rendered text.

The introductory display is a surface-specific expression: 46 logical pixels on larger screens and 30 below the narrow breakpoint, weight 800, line height 1.12. It does not set the heading size for every documentation page.

## Layout

A 72-pixel header sits above the scrollable content. The brand takes the free space on the left, so the actions always end at the far edge; the tagline joins it from 1200 pixels. At 1050 logical pixels the Pen picker (Gentle, Playful, Expressive) moves into the header, separated from Find and GitHub by a short hairline; below that it is a centred row under the header. The sun or moon beside it turns the page to day or night. Large text scales the header actions down instead of pushing them past the edge. At 1050 pixels navigation also becomes a persistent left column, 254 pixels wide; below that, the Explore action opens navigation in the content area. The page search stays at the top of the menu while the pages scroll under it. The menu lists pages in reading order, shows the current one when it opens, and stays where it is when another is picked. At 1440 pixels, articles with section headings gain a 240-pixel right table of contents.

The reading column is constrained to 820 pixels, which banners, tables, code, and live examples fill. Paragraphs and lists stop at 720, for a line that is easy to follow. Horizontal document padding is 46 pixels with persistent navigation and 22 otherwise; top and bottom padding are 28, and a lawn fills the foot of the page. These are observed shell dimensions, not universal component sizes.

Paragraphs end with the paragraph spacing token. Subsequent headings receive section spacing above and 14 pixels below. Lists retain visible item spacing. Tables fill the reading column when every column can have 150 pixels and no word has to break. Names keep to one line, and columns of prose share the rest by the square root of their length. A table that is slightly too wide takes 13.5-pixel text; one that is still too wide, or a phone's, stacks each row under the name in its first cell. A table never scrolls sideways. Code does, fades at the edge while there is more of it, and has a bar under it that shows which part is in view. Keep the current article mounted so ordinary selection can cross viewport boundaries.

**The Reading Space Rule.** Preserve reading width, selectable text, and visible focus when adapting the shell to another viewport.

## Elevation & Depth

The documentation uses flat paper fields, coloured hatching, and rough outlines. Cards have transparent underlying Material surfaces and shadows; code blocks and quotations use tonal separation. Do not introduce a shadow scale from the theme's compatibility colour scheme: it is not the site's depth vocabulary.

## Shapes

Notebook uses a 1px surface pen, a 1.5px control pen and a 2px emphasis pen. Roughness is independent. The roughness, maximum offset and wobble values are 0.9, 1 and 0 for Gentle, 1.1, 1.2 and 0.35 for Playful, and 1.8, 2 and 1 for Expressive. Changing roughness leaves plain Noto unchanged.

Solid fills retain slight seeded marker overlap. The user approved this restraint: preserve the pixel-sized irregularity without restoring the long-edge spline bulge. Selected, hovered, and focused documentation actions, code panels, and quotations share a rough rounded rectangle with an 8-pixel radius. That radius is not a global card or button radius.

## Components

### Meadows

`DocsBanner` puts the title of a page in the sky of a `WiredMeadow`, with one of the package's `MeadowFriend`s in the grass. `docsFriend` picks the animal: the storybook's own for a widget page, and always the same one for any other. `DocsHero` is the taller one on the home page and on the page for an address that doesn't exist. `DocsLawn` ends every page. Keep each to one, and keep words clear of the hills.

### Postcards

A table whose rows each link to a page of the storybook becomes `StorybookPostcards`: a card for each page, with a picture of its meadow, its name, and its note. The Markdown stays a plain table, so _Copy page_ and other readers get one. Give a new storybook page its animal in `storybookFriend`; a test fails until you do.

### Buttons

A paragraph that is only a link in bold, such as `**[Open the interactive storybook](…)**`, becomes the page's filled button. Use it once on a page, if at all.

Use real Wired controls. A filled action has a tomato wash, an indigo label and a 2px outline. A secondary action uses the 1.5px control pen. A text action has an underline. Keyboard focus adds a solid ring without changing layout.

Pressure is the theme's default interaction. The live save action explicitly uses redraw. Keyboard focus remains visible. Disabled states and activation semantics belong to the Wired implementation.

### Cards / Containers

WiredCard uses a rough rectangle with optional hachure fill. Words never sit on hachure: give them a piece of paper of their own, as the ink motion example does. The home page's cards take their height from content and have a 20-pixel content inset. Fixed-height cards also exist in the library and the motion example; do not turn the note's sizing into a universal card rule.

### Inputs / Fields

Search uses one rough rectangle and the search padding token. Its quiet-ink hint has an explicit colour override. Focus increases the line from 1.5 to 2 logical pixels; it does not add a second rounded border. Provide a semantic label independently of the placeholder.

### Navigation

Navigation groups are bold beside the drawing of their section; page links use the navigation text role. Selected items receive selected-paper, a full-pen outline, a semibold label, and selected semantics, and take no more room than any other. Brand and table-of-contents links have keyboard activation, link semantics with their visible label, and a rough two-pixel focus outline. Narrow layouts expose Explore and Close menu actions.

Page links, copy actions, and toolbar choices use DocsAction without a permanent underline. Standard actions have a minimum height of 44 pixels and 9-pixel vertical, 12-pixel horizontal padding. Dense actions — sidebar page links and the Pen picker on a wide window, code-panel copy actions, and example choices — use 36 pixels with 8-pixel vertical, 12-pixel horizontal padding, so more of the catalog fits without dropping below a comfortable pointer target. On a phone, the menu and the Pen picker use the standard height. Hover adds the sky panel; selection takes precedence with selected-paper. Keyboard focus adds a 2 px hand-drawn outline in the current ink colour, or a second one around a selected action. Keep article-link underlining distinct from these quiet controls.

The table of contents lists section headings in semibold and subsections in regular weight, indented behind a rule-coloured guide. The section being read takes selected-paper, ink text, and selected semantics; it follows scrolling and settles on the last heading at the end of a page.

Every article ends with Previous and Next cards that follow the sidebar's reading order. Each is a rough frame, in the colour of the section it leads to, around a link carrying a quiet direction label and the page's navigation title; the first and last pages omit the missing side.

### Articles and source panels

Article links are underlined. Code panels open with a header line: the fence language (or "text") in quiet ink and a dense Copy code action. Horizontally scrollable, syntax-coloured source follows; the fence's closing newline is not rendered as an empty line, but Copy code still copies it. Supported fences include Dart, Bash, CSS, JavaScript, JSON, Swift, XML, and YAML; unknown languages retain plain readable text. Copy exact source; exclude the action label from selection. Copy page supplements ordinary selection. Heading semantics track Markdown levels.

### Live examples

Each example is one rough frame (surface pen, 12-pixel radius, 6-pixel inset) holding a stage, its typed parameter controls, and the matching source. The stage is a panel in one of the washes with a dot grid and a quiet "Live · try it" label; previews have a minimum height of 120 pixels with 12-pixel horizontal and 36-pixel top, 28-pixel bottom padding, which keeps narrow previews at least as wide as before the frame existed. Controls wrap with 16-pixel spacing and 12-pixel run spacing. Show only parameters used by the example, using Wired inputs or quiet choices. Valid edits update both the preview and copyable source; invalid numeric or colour input shows a nearby error and retains the last valid preview.

### Font comparison

Pair Sans Casual and Sans Linear at equal size, weight, and style in Original, Gentle, Playful, and Expressive rows. A labelled multiline WiredTextArea accepts two to four visible lines; changes update every specimen. Size choices are 14, 16, 24, 48, and 72 pixels, with 24 selected initially. Bold and Italic apply across the comparison. Pairs stack below 560 pixels of available width. Specimens retain their explicit families when the toolbar changes the surrounding site.

### Ink replay

WiredDraw draws over 650 milliseconds with Flutter's easeInOutCubic. Button pressure uses 120 milliseconds; redraw uses 360 milliseconds with easeOutCubic. Anchor scrolling uses 220 milliseconds. Platform reduced motion overrides decoration; the motion example also offers an explicit opt-out. Replay retains the note's checkbox and saved states.

**The Content Stays Rule.** Re-inking must not reset local choices, remove readable content, or change layout.

## Do's and Don'ts

### Do:

- **Do** use the selected preset's bundled lettering and Wired painters together, starting with Playful.
- **Do** retain slight marker overlap and coloured hatching where the component uses them.
- **Do** keep filled action text backed by opaque colour during redraw.
- **Do** preserve ordinary selection, accessible labels, keyboard focus, and reduced-motion behavior.
- **Do** take every colour from the theme, in examples too, so it works by day and by night.

### Don't:

- **Don't** replace the Wired identity with generic rounded controls or an invented shadow scale.
- **Don't** hardcode a colour or fade a wash: use `docsPanel`, `accentAt`, or `WiredPalette`.
- **Don't** create extra rendered blank lines to separate copied paragraphs.
- **Don't** reset interactive choices when replaying decorative ink.

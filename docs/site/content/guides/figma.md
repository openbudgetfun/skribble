---
title: Figma workflow
description: Use the live Notebook design system, bring the fonts and pen specimens into Figma, and compare a handoff with Flutter.
---

# Figma workflow

Start in the [live Notebook library](https://www.figma.com/design/pjRi0rh4NWkGRROPlWLLBo/Skribble-Design-System). On [Foundations](https://www.figma.com/design/pjRi0rh4NWkGRROPlWLLBo/Skribble-Design-System?node-id=1806-3), compare the white and night palettes and check the lettering against the outline specimen drawn from plain skribble Noto.

Use the [generated design kit](../reference/design-kit) for the fonts, pen geometry, and tokens that match your code. The [released Figma file](https://github.com/openbudgetfun/skribble/releases/latest/download/skribble-design-system.fig) captures a particular release. The live library can contain newer changes.

## Use skribble Noto in Figma

Install [the Regular TTF](https://raw.githubusercontent.com/openbudgetfun/skribble/main/packages/skribble_font_noto/assets/fonts/SkribbleNoto-Regular.ttf). The design kit includes a desktop helper for applying it to a selection or the active library. Follow [the editable text instructions](../reference/design-kit#apply-the-font-to-editable-text) to choose the right scope or make the font available to a remote agent.

## Generate the design kit

Run this from the repository root at the revision your design targets.

```bash
devenv shell dart run packages/skribble/tool/design_kit.dart
```

The kit lands in `build/design-kit/` and contains:

- 39 TTF files — skribble Noto (the default), skribble Noto Sketch, and skribble Noto Lively, plus the Casual, Linear, and Mono families at all three roughness levels, four styles each — with `fonts/OFL.txt` and `fonts/OFL-Noto.txt`
- `figma-noto/manifest.json` and `figma-noto/code.js` for applying the installed face
- 18 editable SVG pen specimens — six per roughness level
- `manifest.json` listing every font, specimen, layout frame, and the motion timings
- `README.md` (a copy of the [design kit](../reference/design-kit) page), `LICENSE`, and an offline `index.html` preview

Regenerate the kit after changing fonts, theme tokens, or the rough engine. For released apps, use the matching release tag.

## The agent design workflow

Work the steps in order. The deliverable is a handover bundle another person or agent can consume without asking questions.

### Step 1: Anchor the design in the theme

Start from the theme, never from invented values. Pick the roughness preset (Gentle, Playful, or Expressive), the type family, and the ink and paper colors from `WiredThemeData` defaults or the consuming app's overrides. Every color, stroke width, and corner radius in the design must trace back to a token in the [pen and type reference](../reference/design-kit). Keep geometry stable: one seed per drawing, fixed across states.

### Step 2: Draft the screen with Wired widgets

Build the screen in the storybook app first. The widget library is the source of truth — a Figma design is only as good as its ability to be expressed in code. Compose the layout from real `Wired` widgets and record every gap where the design needs something the library does not offer. Gaps become follow-up issues; they are findings, not failures.

### Step 3: Generate the kit from the matching tag

Run the kit command above against the release you are designing for. Note the roughness preset each screen uses — specimens come in all three levels, and the preset decides which specimen file a Figma component should import.

### Step 4: Capture rendered evidence

Screenshot the storybook screen so reviewers can compare the Flutter render against the Figma rebuild:

```bash
melos run screenshot
```

Screenshots land in `.screenshots/<category>/<screen>.png` and are gitignored — bundle them, do not commit them. Check the rendered glyphs and the settled first frame before bundling, per the [screenshot guidance](screenshots).

### Step 5: Assemble the handover bundle

Collect everything a Figma user needs into one directory under `build/designs/<name>/`:

```
build/designs/checkout-flow/
├── manifest.json
├── README.md
├── fonts/            # copied from build/design-kit/fonts
├── svg/              # kit specimens plus per-screen exports
└── screenshots/      # rendered storybook evidence
```

Write the manifest so the bundle is self-describing:

```json
{
  "name": "checkout-flow",
  "skribbleVersion": "<release-version>",
  "sourceFiles": ["apps/skribble_storybook/lib/pages/checkout_page.dart"],
  "screens": [
    {
      "title": "Checkout",
      "svg": "svg/checkout.svg",
      "capture": "screenshots/checkout.png",
      "width": 390,
      "height": 844
    }
  ],
  "widgetsUsed": ["WiredAppBar", "WiredButton", "WiredInput"],
  "gaps": ["No WiredBadge — tracked in #<issue>"]
}
```

Keep this shape so bundles stay predictable across agents. Copy the kit's `README.md` (the design kit guide) into the bundle so the token tables travel with the assets. Share the whole directory as a zip when the recipient is outside the repository.

### Step 6: Load the results into Figma

1. Install `SkribbleNoto-Regular.ttf` and make it available in the Figma environment you use for editing. Plain skribble Noto has one weight. Each optional Recursive family has four styles. See [fonts for Figma](../reference/design-kit#fonts-for-figma).
2. Import specimen SVGs from `svg/`. Each file carries an editable `ink` group and an invisible `layout-bounds` rectangle; size the frame from the root SVG dimensions, and never shrink a hit region to the visible stroke.
3. Keep labels editable. The shared library uses Noto Sans when the custom font is unavailable. For exact handoff, apply skribble Noto Regular and check line breaks against Flutter.
4. Create the variables and text styles from the token table below, then build components from the specimens.

### Step 7: Point at the results

Close the loop by stating where everything lives. A results pointer names the bundle, the kit it came from, and the preview to open, for example: "Checkout flow design: `build/designs/checkout-flow/` (manifest lists sources and gaps), rendered evidence in `screenshots/checkout.png`, tokens in the bundled design kit README. Generated from skribble `<version>`." Paste the pointer into the pull request, issue, or handoff note so the next person starts from files, not from memory.

## Tokens as Figma variables

Mirror the theme in Figma so both sides stay in sync:

| skribble token                      | Figma home                                                                                       |
| ----------------------------------- | ------------------------------------------------------------------------------------------------ |
| White paper and indigo night        | `color/paper` switches from `#FFFFFF` to `#181232`                                               |
| Indigo text and strong outlines     | `color/ink` switches from `#2A1A40` to `#FFFFFF`                                                 |
| Fine and medium lines               | `color/surface`, `color/control` and `color/outline`                                             |
| Primary, active and selected states | `color/accent`, `color/active` and `color/marker`                                                |
| Resting outline widths              | `stroke/surface` (1 px), `stroke/control` (1.5 px) and `stroke/ink` (2 px)                       |
| Typeface families and styles        | `Skribble/Display`, `Skribble/Heading`, `Skribble/Body`, `Skribble/Label` and `Skribble/Caption` |

Choose the roughness preset when importing a pen specimen. The geometry already includes pressure, wobble and room for ink at the edges. Keep the SVG at its original size to preserve the stroke width.

## Motion in a static file

The motion contract survives export as static references: the resting specimen shows the completed ink, the pressed specimen shows the 120 ms pressure response at its stronger pen width, and reduced-motion designs reuse the resting specimen unchanged. Keep label position, layout, and hit regions fixed across states, and do not add scale, bounce, or fresh randomness in prototypes. The full table is in the [design kit motion section](../reference/design-kit#motion-and-reduced-motion).

## Back from Figma to code

When a Figma file comes back for implementation, check parity before writing widgets:

- Every frame maps to real `Wired` widgets; anything unmappable is a recorded gap, not a custom one-off.
- Colors, stroke widths, and roughness come from the theme — hardcoded values from the Figma file are translated into `WiredThemeData` overrides, never literals.
- Hit regions match the layout frames, including the 48 px button target; visible ink is not the touch target.
- Clear space respects the preset bleed (3.7 / 4.6 / 5.8 px per edge).
- Selected and focus treatments stay distinguishable with motion disabled.
- Text uses the installed skribble faces. Check line heights, wrapping and fallbacks against the Flutter render.

## Where released assets live

The editable Figma file is published as `skribble-design-system.fig` on the latest GitHub release; download it at `releases/latest/download/skribble-design-system.fig`. Each main-group release also attaches per-family font zips. Match the `skribble` version you implement against to the release you designed from — fonts and geometry evolve together with the code. [Releasing](../reference/releasing) documents the publish step and its rules.

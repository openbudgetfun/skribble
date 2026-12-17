---
title: Design kit
description: Fonts, editable SVG pen specimens, design tokens, and the ink motion contract for design handoff.
---

# Design kit

Use the same fonts and rough geometry in a design file that skribble uses in Flutter. Generate the kit from the repository root:

```bash
devenv shell dart run packages/skribble/tool/design_kit.dart
```

Open `build/design-kit/index.html` to compare all bundled fonts and pen specimens. The directory contains actual TTF files, their OFL notice, editable SVGs, a JSON manifest with dimensions and font names, and this guide. It works offline. To share the complete kit:

```bash
cd build
zip -r skribble-design-kit.zip design-kit
```

The exporter copies the committed fonts without modifying or regenerating them. Regenerate the kit after changing the source fonts or rough engine, and generate it from the release tag that matches the `skribble` version you are designing for — never from `main`. It uses the engine's drawing operations directly and requires no Figma account or Material widget runtime. For the end-to-end handover workflow — the published `.fig` file, per-design bundles, and pointing reviewers at the results — see the [Figma workflow guide](../guides/figma).

## Notebook defaults

The preview and manifest use the same resting pen widths as the widgets. A card uses the 1px surface pen, an idle field uses the 1.5px control pen, and the primary button and focus ring use the 2px emphasis pen. Pressing a button reinforces the same outline without changing its layout.

`manifest.json` includes the day and night paper, ink, accent, active and marker colours in `colors`. The `strokeWidths` map is keyed by pen role. Each specimen names its `pen` and `strokeWidth`. Keep roughness independent of those values.

## Fonts for Figma

[Foundations](https://www.figma.com/design/pjRi0rh4NWkGRROPlWLLBo/Skribble-Design-System?node-id=1806-3) includes an outline specimen from plain skribble Noto. Editable text uses its upstream Noto Sans face when the custom font is unavailable. Install `fonts/SkribbleNoto-Regular.ttf` from the kit to use the production face.

The default family is `SkribbleNoto` (installed name "Skribble Noto", PostScript name `SkribbleNoto-Regular`), Google Noto redrawn with a round marker pen. It and the other skribble Noto levels, `SkribbleNotoSketch` (Sketch) and `SkribbleNotoLively`, have one Regular face each and keep the same lettering at every roughness level; let Figma synthesise bold. They cover Latin, Greek, and Cyrillic. For other scripts, install files from the Skribble Noto font kit on the [GitHub release](https://github.com/openbudgetfun/skribble/releases/latest), such as `SkribbleNotoSketchJP-Regular.ttf`. Their notice is `fonts/OFL-Noto.txt`.

The Recursive families include these four real styles:

| Style       | Filename suffix   | Weight | PostScript name for Expressive Casual |
| ----------- | ----------------- | ------ | ------------------------------------- |
| Regular     | `-Regular.ttf`    | 400    | `Skribble-Regular`                    |
| Bold        | `-Bold.ttf`       | 700    | `Skribble-Bold`                       |
| Italic      | `-Italic.ttf`     | 400    | `Skribble-Italic`                     |
| Bold Italic | `-BoldItalic.ttf` | 700    | `Skribble-BoldItalic`                 |

The kit includes 39 files: the three Noto levels, plus the Casual, Linear, and Mono families at all three roughness levels. Install all four styles of each Recursive family you use. Do not simulate bold or italic from a Recursive regular face.

| Typeface | Gentle                 | Playful                 | Expressive                 |
| -------- | ---------------------- | ----------------------- | -------------------------- |
| Casual   | `SkribbleGentle`       | `SkribblePlayful`       | `Skribble`                 |
| Linear   | `SkribbleLinearGentle` | `SkribbleLinearPlayful` | `SkribbleLinearExpressive` |
| Mono     | `SkribbleMonoGentle`   | `SkribbleMonoPlayful`   | `SkribbleMonoExpressive`   |

### Apply the font to editable text

[Download skribble Noto Regular](https://raw.githubusercontent.com/openbudgetfun/skribble/main/packages/skribble_font_noto/assets/fonts/SkribbleNoto-Regular.ttf) or use `fonts/SkribbleNoto-Regular.ttf` in the kit. In the Figma font picker look for **Skribble Noto** and **Regular**. The family named **Skribble** is a different typeface.

**Desktop.** Install the TTF in Font Book on macOS or Fonts on Windows and restart Figma. Select a text layer and choose the face in the font picker. To apply it to many labels, open **Plugins → Development → Import plugin from manifest** and choose `figma-noto/manifest.json` from the kit.

- **Apply to selected labels** converts unstyled Noto Sans Regular and Bold text in your selection. It leaves mixed fonts, locked layers, instances and text linked to styles alone.
- **Apply to the Notebook library** updates the five local `Skribble/` styles and eligible unlinked labels on the active library pages. This command changes the whole library. Run it in a copy for your own project. The helper skips archived pages and checks for all required fonts before writing. It runs offline.

**Browser and agents.** Browser editing with local fonts requires the [Figma font helper](https://help.figma.com/hc/en-us/articles/360039956894-Add-a-font-to-Figma). For the [Figma MCP server](https://help.figma.com/hc/en-us/articles/39252411778583-Figma-MCP-server-FAQs), open your avatar menu in the file browser, then **Settings → Account → Your uploaded fonts → Upload fonts**. Select the TTF, confirm the licence and verify the uploaded family in the picker. A local installation alone cannot supply an agent with the font.

Plain Noto has one weight. The helper maps both source weights to Regular while preserving sizes, colours and text. Check wrapping and hierarchy in the smallest field, a long menu item and a heading. Compare `Café, piñata, £12.50, €42` with the kit preview.

## Pen and type reference

One SVG unit corresponds to one Flutter logical pixel. These are defaults, not restrictions on custom themes.

| Token                   | Value or rule                                                                                                 |
| ----------------------- | ------------------------------------------------------------------------------------------------------------- |
| Pen                     | 1, 1.5 and 2 px with round caps and joins                                                                     |
| Default outline         | `#958EA3` on surfaces, `#635876` on fields and `#2A1A40` for emphasis                                         |
| Default fill            | `#FFFFFF` paper. Unfilled specimen interiors stay transparent                                                 |
| Default text            | `#2A1A40` by day and `#FFFFFF` at night                                                                       |
| Stable geometry         | Seed 1; reset the generator for each drawing. Keep seed and bounds fixed across repaints and press states     |
| Gentle                  | Roughness 0.9; offset 1; line wobble 0; Recursive font deformation strength 12 at 1,000 units/em              |
| Playful, default        | Roughness 1.1; offset 1.2; line wobble 0.35; Recursive font deformation strength 20 at 1,000 units/em         |
| Expressive              | Roughness 1.8; offset 2; line wobble 1; Recursive font deformation strength 28 at 1,000 units/em              |
| Reserved bleed per edge | `strokeWidth * pen.reach + 1 + maxRandomnessOffset * roughness` gives 2.94 / 3.46 / 5.88 px for the 2 px pen  |
| Divider ink extent      | Twice the full pen bleed gives 5.88 / 6.92 / 11.76 px. The divider draws with the fine pen inside that space. |
| Lettering               | Plain Noto stays fixed; Recursive follows roughness with repeated letters retaining one shape                 |

See the [theme system](https://openbudgetfun.github.io/skribble/core/theme-system) for overrides and the [motion guide](https://openbudgetfun.github.io/skribble/core/motion) for animation ownership.

## Editable specimens and layout

Import SVGs from `specimens/`. Each file has an `ink` group containing editable paths and a separate, invisible `layout-bounds` rectangle. Some importers discard invisible geometry. Use the root SVG size or `manifest.json` to recreate the layout frame. Do not shrink the hit region to the visible stroke bounds.

| Specimen            | Layout frame   | Ink box before bleed     | Meaning                                                                          |
| ------------------- | -------------- | ------------------------ | -------------------------------------------------------------------------------- |
| Button              | 160 × 48       | 160 × 42, y = 3          | Current 42 px button ink height and 6 px corners inside a suggested 48 px target |
| Button pressed      | Same as button | Same geometry and seed   | Pen width reaches 3 px, or 125 percent                                           |
| Field               | 280 × 56       | Full frame               | Square field outline; actual input height depends on content                     |
| Card                | 280 × 130      | Full frame               | Unfilled card outline at its current default height                              |
| Focus ring          | 168 × 56       | Full frame, 8 px corners | Suggested outer ring around the button frame; custom design treatment            |
| Selected navigation | 72 × 80        | 56 × 28 at x = 8, y = 17 | Current destination and indicator sizes, 14 px corners, hatching with gap 2      |

These are pen specimens, not complete widget exports. They contain no text, icons, semantics, or layout engine. Field width, button width, the 48 px button target, and focus ring placement are handoff choices. The current `WiredButton` does not automatically enlarge its hit region to 48 px. Add adequate target space in the consuming layout. Focus treatment is a proposal for custom controls, not a new library-wide focus API.

Add labels as editable text after loading the fonts. Preserve the ink's aspect ratio; rerun the generator with revised specimen dimensions when a different size is needed. Stretching an exported path also stretches its pen and wobble.

## Motion and reduced motion

| State                             | Contract                                                                | Static equivalent                                                  |
| --------------------------------- | ----------------------------------------------------------------------- | ------------------------------------------------------------------ |
| Rest                              | Completed ink with stable seed                                          | `*-button.svg`                                                     |
| Press                             | 120 ms ink pressure response; up to 25 percent stronger pen             | `*-button-pressed.svg`                                             |
| Entry reveal                      | `WiredDraw` defaults to a 650 ms draw on entry; replay must be explicit | Completed specimen for that control                                |
| Reduced motion or disabled motion | Completed ink with decorative pressure suppressed                       | Same resting SVG; `reducedMotionFile` in the manifest points to it |

Keep label position, layout, and hit regions fixed. Do not add scale, bounce, or a fresh random seed on press. Reveal applies to outlines and patterned fills; labels, semantics, and solid backgrounds remain available. Focus and selected state must remain distinguishable when decorative motion is disabled. A reduced-motion specimen deliberately reuses the resting paths rather than maintaining another copy.

## Notices

The Noto and Recursive faces use the SIL Open Font License 1.1. Keep `fonts/OFL-Noto.txt` with Noto and `fonts/OFL.txt` with Recursive when redistributing the fonts.

## Screenshot selection

Use the current documentation font comparison and newly verified notebook captures as visual references. Archived `.screenshots/inputs/` captures may predate the font fixes and show missing-glyph boxes. They are local historical artifacts, not public documentation assets. Check the rendered glyphs, theme, viewport, and settled first frame before publishing a screenshot. See [screenshot guidance](https://openbudgetfun.github.io/skribble/guides/screenshots).

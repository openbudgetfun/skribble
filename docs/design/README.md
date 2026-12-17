# skribble design kit

The [editable Figma file](https://www.figma.com/design/pjRi0rh4NWkGRROPlWLLBo/Skribble-Design-System) uses Notebook across its active pages. [Foundations](https://www.figma.com/design/pjRi0rh4NWkGRROPlWLLBo/Skribble-Design-System?node-id=1806-3) pairs white paper with indigo ink, shows the night palette and includes an exact lettering specimen from skribble Noto Regular. The archive keeps the older studies.

The [released Figma export](https://github.com/openbudgetfun/skribble/releases/latest/download/skribble-design-system.fig) is a snapshot and can lag behind the editable file. For current work use the linked Figma library and generate the local kit. Keep Figma exports out of Git.

## Editable Notebook lettering

[Download the plain font](https://raw.githubusercontent.com/openbudgetfun/skribble/main/packages/skribble_font_noto/assets/fonts/SkribbleNoto-Regular.ttf) and follow the [desktop and account setup guide](../site/content/reference/design-kit.md#apply-the-font-to-editable-text). The local plugin in [figma-noto](figma-noto) also ships with the generated design kit. It uses the installed font and requires no network access. Run `node --test docs/design/figma-noto/code.test.cjs` to check both commands and the missing-font behaviour.

## How the file is organized

Start on `✨ Start here`. It explains the reading order and includes three reusable guide components: `📌 Component anatomy`, `💡 Usage callout`, and `🌿 Flourish tile`. The working pages then follow a short path:

1. `🎨 Foundations` — paper, ink, palette, type, spacing, and roughness.
2. `📌 Brand` — the bracketed smile, light and dark marks, and logo usage.
3. `🌿 Flourishes` — all nineteen kinds, each shown with three seeded variants.
4. The `· Wired` pages — reusable component sets grouped by interaction and surface.

The `🗂️ Archive · …` pages come last and preserve the older explorations without competing with the current guide. Social-media boards use a spaced grid. Overlap within original illustrations and brainstorming compositions is preserved.

Long notes use fixed reading widths and height-based text resizing. This keeps guidance visible at normal zoom and prevents copy from sitting on top of examples.

The component sets live inside paper-backed guide frames. Auto layout keeps headings, examples and masters apart. Tomato marks a primary action, sky marks an active control, and sunshine marks a selection. The Brand page contains both logo masters and their size examples.

## Publishing a Figma export

Save a local copy from Figma to a directory outside the checkout, named `skribble-design-system.fig`. Upload it to the release marked Latest:

```sh
gh release view --repo openbudgetfun/skribble --json tagName,url
gh release upload <latest-tag> /absolute/path/skribble-design-system.fig --repo openbudgetfun/skribble --clobber
```

Verify the uploaded asset size and SHA-256 digest before sharing the download link. Keep the same filename so the latest-release URL stays stable. When publishing a new release, attach the current export to that release too. The ignore rule prevents accidental staging; CI rejects tracked `.fig` files even if force-added.

## Brand and flourishes

The bracketed smile pairs indigo ink with a sunshine face on white. A violet face keeps the white eyes and smile legible on night paper. The cheeks and seeded curves come from the Flutter drawing. The lilac variant stays available for coloured surfaces.

Nineteen flourishes have three exported seed samples each. Flutter accepts any integer seed. The same pure Dart cubic geometry produces both the widget paths and the SVG artwork. Scribbles vary their angle and loop count with the seed; the other marks keep their silhouette while receiving a smooth, repeatable ink wobble:

```sh
devenv shell dart run packages/skribble/tool/export_design_assets.dart
```

The [editable geometry](geometry.json) records the outline, fill path, pen role and resting width for each shape and roughness. `button` describes the secondary outline, and `filled-button` carries full ink. The same role definitions feed the [portable kit](../site/content/reference/design-kit.md). Generate it with `dart run packages/skribble/tool/design_kit.dart` and open `build/design-kit/index.html`.

The production face is `SkribbleNoto-Regular.ttf`. Figma uses the upstream Noto Sans family for editable styles where the custom font is unavailable. Install plain skribble Noto from the kit and apply it to the five local type styles and any unlinked text before final handoff. Keep code examples in Recursive Mono.

For the web experiments, see [the ink and navigation study](ink-study/README.md). It compares the former homepage with Notebook and two other directions and shows how the butterfly and a scroll-linked line can guide a task.

## Theme and component feedback

The default `WiredThemeData()` and `WiredThemeData.cuddly()` use sunny colours with Notebook ink. Figma's `stroke/surface`, `stroke/control` and `stroke/ink` correspond to 1, 1.5 and 2 logical pixels. Use `Brightness.dark` for night paper.

Inputs, checkboxes, and cards now have rounded ink corners by default, with configurable `borderRadius`. Use `BorderRadius.zero` for square corners. The three roughness settings remain independent of color.

Flourishes ignore pointer events, remain seed-stable, and are silent to assistive technology unless they have an explicit label. They use the existing cached ink renderer and reduced-motion policy.

## Attribution and license

The original logo and reference sketches were designed by Ifiok Jr. The refined brand and new generated flourishes are part of skribble under the repository's MIT license. Recursive fonts retain their bundled OFL license.

## Map location exploration

The [location comparison](https://github.com/user-attachments/assets/a2c463e1-2300-4579-8f79-8009e8bb1a74) shows the Flutter blue dot with wash, pencil hatching, and combined heading fans on light and dark map backgrounds. This is a GitHub PR attachment. The interactive version lives in the [Maps catalog](../site/content/widgets/maps.md).

Location pixel tests render in memory and check transparency, stable seeded ink, heading, and contrast against light and dark backgrounds. Catalog widget tests check wrapping and heading controls. Keep review images in external storage or PR attachments as required by the repository's agent rules.

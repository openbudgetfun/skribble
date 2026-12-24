<p align="center">
  <a href="https://openbudgetfun.github.io/skribble/">
    <picture>
      <source
        media="(prefers-color-scheme: dark)"
        srcset="assets/brand/skribble-dark-transparent.svg"
      >
      <img
        src="assets/brand/skribble-light-transparent.svg"
        alt="skribble: a little smile in square brackets"
        width="240"
        height="240"
      >
    </picture>
  </a>
</p>

<h1 align="center">skribble</h1>

<p align="center">
  Sketchy, hand-drawn UI components for <em>Flutter</em>.
</p>

<br />

<p align="center">
  <a href="https://openbudgetfun.github.io/skribble/getting-started/installation"><strong>Getting Started</strong></a> ·
  <a href="https://openbudgetfun.github.io/skribble/widgets/buttons"><strong>Widgets</strong></a> ·
  <a href="https://openbudgetfun.github.io/skribble/storybook/"><strong>Live Demo</strong></a> ·
  <a href="https://openbudgetfun.github.io/skribble/showcase/overview"><strong>Showcase</strong></a> ·
  <a href="https://openbudgetfun.github.io/skribble"><strong>Documentation</strong></a> ·
  <a href="CONTRIBUTING.md"><strong>Contributing</strong></a>
</p>

<br />

<p align="center">
  <a href="https://github.com/openbudgetfun/skribble/actions/workflows/ci.yml"><img src="https://github.com/openbudgetfun/skribble/actions/workflows/ci.yml/badge.svg" alt="Continuous integration status"></a>
  <a href="https://openbudgetfun.github.io/skribble/"><img src="https://img.shields.io/badge/docs-openbudgetfun.github.io%2Fskribble-violet" alt="Documentation"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-yellow.svg" alt="License: MIT"></a>
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-%E2%89%A53.47-blue?logo=flutter" alt="Flutter"></a>
</p>

<br />

<p align="center">
  <picture>
    <source
      media="(max-width: 600px) and (prefers-color-scheme: dark)"
      srcset="https://github.com/user-attachments/assets/c612a927-a75e-4807-a34d-a79a287e2f02"
    >
    <source
      media="(max-width: 600px)"
      srcset="https://github.com/user-attachments/assets/69b19bd3-dd44-431f-8bbb-7774172874ff"
    >
    <source
      media="(prefers-color-scheme: dark)"
      srcset="https://github.com/user-attachments/assets/c6f7288d-62a4-48a3-ba18-d973b045c8e8"
    >
    <img
      src="https://github.com/user-attachments/assets/8301369f-4c24-4f8f-8d21-fce15ef6f506"
      alt="skribble widgets on a spring meadow: a to-do list in four colours, a sticker maker, and a calendar"
      width="1000"
    >
  </picture>
</p>

<br />

A hand-drawn design system for Flutter. skribble gives your app a unique, informal aesthetic, with widget APIs that feel familiar if you know Material and Cupertino.

## Get started

<!-- {=docsRequirements} -->

skribble needs Flutter 3.47.0 or later (Dart 3.13.0 or later). Run `flutter --version` to check yours.

<!-- {/docsRequirements} -->

<!-- {=docsQuickInstallSection|replace:"// Static example: setup\n":""} -->

```bash
flutter pub add skribble
```

The package includes plain skribble Noto, so widgets and text share the Notebook style from the first frame. Import the library in your Dart files.

```dart
import 'package:skribble/skribble.dart';
```

<!-- {/docsQuickInstallSection} -->

Replace `lib/main.dart` with a minimal app and run it with `flutter run`:

<!-- {=docsMinimalAppSection|replace:"// Static example: setup\n":""} -->

```dart
import 'package:flutter/widgets.dart';
import 'package:skribble/skribble.dart';

void main() {
  var pages = 3;
  runApp(
    SkribbleApp(
      title: 'My notebook',
      darkWiredTheme: WiredThemeData.cuddly(brightness: Brightness.dark),
      builder: (context, child) => WiredMaterialTheme(child: child!),
      home: WiredScaffold(
        appBar: const WiredAppBar(title: Text('My notebook')),
        body: StatefulBuilder(
          builder: (context, update) => Center(
            child: SizedBox(
              width: 560,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // A spring day, or a moonlit night in the dark theme.
                  const WiredMeadow(
                    trees: 2,
                    child: Text(
                      'Hello, spring!',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      WiredFilledButton(
                        inkInteraction: WiredInkInteraction.redraw,
                        onPressed: () => update(() => pages++),
                        child: const Text('Add a page'),
                      ),
                      WiredTextButton(
                        onPressed: pages == 0
                            ? null
                            : () => update(() => pages--),
                        child: const Text('Undo'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (var page = 1; page <= pages; page++)
                        WiredEntrance(
                          child: WiredCard(
                            height: null,
                            // The next colour of the theme.
                            color: WiredTheme.of(context).accentAt(page),
                            child: SizedBox(
                              width: 80,
                              height: 64,
                              child: Center(child: Text('Page $page')),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
```

<!-- {/docsMinimalAppSection} -->

<!-- {=docsNotebookStart} -->

## Design your first screen

Notebook is built in. Start with `SkribbleApp`, keep plain skribble Noto for reading and choose one action that moves the task forward. In a note editor, **Save note** gets a `WiredFilledButton`. Put **Cancel** in a `WiredTextButton` and give **Preview** a `WiredOutlinedButton` if it needs a visible boundary.

Let each widget choose its pen. A 1 px card groups the fields, a 1.5 px outline invites input and a 2 px stroke shows focus. To change the palette, pass the same `WiredColorway` to the light and dark themes. An explicit `borderColor` requests uniform borders. Set `softenBorders: true` alongside it to keep the three widths.

See [Notebook patterns for forms, lists and multi-step tasks](https://openbudgetfun.github.io/skribble/guides/vivid-design#choose-a-pattern) for examples you can use in your app.

<!-- {/docsNotebookStart} -->

The [Quick start](https://openbudgetfun.github.io/skribble/getting-started/quick-start) builds a full form and a widget test from here, and [Installation](https://openbudgetfun.github.io/skribble/getting-started/installation) covers other typefaces, icons, maps, and charts.

## Design with skribble

Open the [Figma design system](https://www.figma.com/design/pjRi0rh4NWkGRROPlWLLBo/Skribble-Design-System) for reusable components, light and dark colors, the bracketed-smile logo, and hand-drawn flourishes. See the [design kit guide](docs/design/README.md) for coverage, downloads, and how the Figma assets map to Flutter.

Prefer a local file? Download the [editable Figma source from the latest release](https://github.com/openbudgetfun/skribble/releases/latest/download/skribble-design-system.fig) and open it in Figma.

Butterflies, hearts, smiles, flowers, sparkles, scribbles, leaves, clouds, suns, moons, rainbows, comets, balloons, mushrooms, cupcakes, birds, sprouts, waves, and confetti are generated from stable seeds:

```dart
WiredDoodle(kind: WiredDoodleKind.butterfly, seed: 8)
```

Choose a colourway once. Use `theme.accentAt(index)` to distinguish categories and `theme.tintAt(index)` for larger groups. Keep a single `WiredGuide.butterfly` beside a changing step and update its position as people progress. The current step should remain clear when motion is off.

```dart
SkribbleApp(
  wiredTheme: WiredThemeData.colorway(WiredColorway.ocean),
  darkWiredTheme: WiredThemeData.colorway(
    WiredColorway.ocean,
    brightness: Brightness.dark,
  ),
  home: const Home(),
)
```

`WiredCascade`, `WiredEntrance`, `WiredBoil`, `WiredHighlight`, and the `WiredCurves` springs bring screens to life, and all of it settles when the platform asks for reduced motion. [Vivid and alive](https://openbudgetfun.github.io/skribble/guides/vivid-design) has the design rules, written so coding agents can follow them too. The gentle, playful, and expressive roughness presets work with every colourway.

## Packages

<!-- {=docsPackageCatalog} -->

| Package                                                                           | What it adds                                                                                 |
| --------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------- |
| [`skribble`](https://pub.dev/packages/skribble)                                   | The Wired widgets, `SkribbleApp`, the theme, and the Flutter painting layer. Start here.     |
| [`skribble_font_noto`](https://pub.dev/packages/skribble_font_noto)               | Plain skribble Noto, the default hand-drawn lettering                                        |
| [`skribble_font_noto_sketch`](https://pub.dev/packages/skribble_font_noto_sketch) | skribble Noto Sketch, with a bounce and alternating letters                                  |
| [`skribble_font_noto_lively`](https://pub.dev/packages/skribble_font_noto_lively) | skribble Noto Lively, the most playful Noto level                                            |
| [`skribble_font_recursive`](https://pub.dev/packages/skribble_font_recursive)     | Roughened Recursive Casual, Linear, and Mono, which follow the roughness level               |
| [`skribble_icons`](https://pub.dev/packages/skribble_icons)                       | Every icon set behind one import, with a unified lookup                                      |
| [`skribble_icons_material`](https://pub.dev/packages/skribble_icons_material)     | Flutter's Material icons as hand-drawable geometry                                           |
| [`skribble_icons_lucide`](https://pub.dev/packages/skribble_icons_lucide)         | Lucide outline icons                                                                         |
| [`skribble_icons_bxs`](https://pub.dev/packages/skribble_icons_bxs)               | Boxicons Solid icons                                                                         |
| [`skribble_icons_simple`](https://pub.dev/packages/skribble_icons_simple)         | Simple Icons brand marks                                                                     |
| [`skribble_icons_cib`](https://pub.dev/packages/skribble_icons_cib)               | CoreUI Brands marks                                                                          |
| [`skribble_emoji`](https://pub.dev/packages/skribble_emoji)                       | skribble's own hand-drawn emoji for every Unicode emoji                                      |
| [`skribble_maps`](https://pub.dev/packages/skribble_maps)                         | MapLibre maps with hand-drawn pins, routes, areas, and controls                              |
| [`skribble_charts`](https://pub.dev/packages/skribble_charts)                     | Exact OHLC data, hand-drawn financial charts, indicators, and drawing tools                  |
| [`skribble_rough`](https://pub.dev/packages/skribble_rough)                       | The pure-Dart rough engine, with SVG path output and no Flutter dependency                   |
| [`skribble_jaspr`](https://pub.dev/packages/skribble_jaspr)                       | Server-rendered hand-drawn components for Jaspr sites                                        |
| [`skribble_font_roughen`](https://pub.dev/packages/skribble_font_roughen)         | A command-line tool that roughens your own fonts                                             |
| [`skribble_emoji_gen`](https://pub.dev/packages/skribble_emoji_gen)               | The generator that compiles emoji, glyph art, and icon sets into Dart catalogs (maintainers) |
| [`skribble_lints`](https://pub.dev/packages/skribble_lints)                       | Shared lint rules, extending `very_good_analysis`                                            |

<!-- {/docsPackageCatalog} -->

## Beyond Dart

| Package                                | Description                                                                                                         |
| -------------------------------------- | ------------------------------------------------------------------------------------------------------------------- |
| [`@skribble.dev/rough`](js/rough/)     | The rough engine for JavaScript, with React, React Native, Vue, and Svelte bindings in [`js/`](js/)                 |
| [`skribble_rough`](rust/rough/) (Rust) | The rough engine for Rust, drawing byte-identical SVG                                                               |
| [`skribble_core`](rust/core/) (Rust)   | skribble's design system for Rust, free of any UI framework: colourways, component ink, scribbles, charts, and maps |

leptoskit apps get skribble through skribble's [`leptoskit_skribble`](https://github.com/openbudgetfun/skribble/tree/main/rust/leptoskit) crate, built on `skribble_core`.

## Apps

| App                                              | Description                                |
| ------------------------------------------------ | ------------------------------------------ |
| [`skribble_storybook`](apps/skribble_storybook/) | Interactive demo showcasing all widgets    |
| [`skribble_example`](apps/skribble_example/)     | A hand-drawn notes app built with skribble |
| [`skribble_benchmark`](apps/skribble_benchmark/) | Rendering benchmarks                       |
| [`skribble_site`](apps/skribble_site/)           | The skribble.dev landing page (Jaspr)      |

## Development

This project uses [devenv](https://devenv.sh) for reproducible environments and [melos](https://melos.invertase.dev) for monorepo management:

<!-- {=docsSetupSection} -->

```bash
# Clone the repository
git clone https://github.com/openbudgetfun/skribble.git
cd skribble

# With devenv (recommended): provides flutter, melos, mdt, dprint, and the git hooks
devenv shell

# Without devenv: install the pinned Flutter 3.47.0 with FVM
fvm install
fvm use --force

# Install dependencies for the whole workspace
flutter pub get
```

<!-- {/docsSetupSection} -->

[CONTRIBUTING.md](CONTRIBUTING.md) lists every workspace command, the conventions, and the quality gates.

## Quality

- `dart analyze --fatal-infos .` passes with zero issues.
- Library and storybook test suites are exercised in CI.
- Screenshot artifacts are validated against `docs/ui-snapshots/screenshot-manifest.txt`.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for setup, conventions, and quality gates.

## License

MIT — see [LICENSE](LICENSE).

---
title: Installation
description: Add skribble and its default hand-drawn typeface to a Flutter app, then pick optional fonts, icons, maps, and charts.
order: 1
---

# Installation

Adding skribble to a Flutter app takes one command. If you want to work on skribble itself, skip to [Contribute to skribble](#contribute-to-skribble).

## Requirements

<!-- {=docsRequirements} -->

skribble needs Flutter 3.47.0 or later (Dart 3.13.0 or later). Run `flutter --version` to check yours.

<!-- {/docsRequirements} -->

Any Flutter app works, including one made with `flutter create`. skribble supports every Flutter platform: Android, iOS, web, macOS, Windows, and Linux.

<!-- {=docsInstallSection} -->

## Install in an app

From your Flutter app's directory, add the library and its default typeface in one step:

```bash
flutter pub add skribble
```

The Notebook theme uses white paper, indigo ink and the gentlest hand-drawn Noto face. Flutter registers the single Regular face from `skribble_font_noto` automatically. The font works offline.

Then import the library in your Dart files:

```dart
// Static example: setup
import 'package:skribble/skribble.dart';
```

<!-- {/docsInstallSection} -->

That is the whole setup. Continue with the [Quick Start](/getting-started/quick-start) to build and run your first hand-drawn screen.

## Choose another typeface

Plain skribble Noto is included. To choose another typeface, install its package and set the theme font.

<!-- {=docsTypefaceTable} -->

| Typeface                                  | Package                     | Select with                                                  | Follows the roughness level |
| ----------------------------------------- | --------------------------- | ------------------------------------------------------------ | --------------------------- |
| skribble Noto (default)                   | `skribble_font_noto`        | Included automatically as `WiredFont.noto`                   | No                          |
| skribble Noto Sketch                      | `skribble_font_noto_sketch` | `WiredThemeData(font: WiredFont.notoSketch)`                 | No                          |
| skribble Noto Lively                      | `skribble_font_noto_lively` | `WiredThemeData(font: WiredFont.notoLively)`                 | No                          |
| Recursive Casual, Linear, and Mono (code) | `skribble_font_recursive`   | `WiredThemeData(font: WiredFont.casual)`, `.linear`, `.mono` | Yes                         |

Install a separate package for each additional typeface. Each package bundles its own font files for offline use. The skribble Noto packages register their family and cover Latin, Greek, and Cyrillic in one Regular face, and Flutter synthesizes bold and italic. Recursive has seven real weights with italics, and its package registers nothing: list the faces you use in your app's pubspec, as `dart run skribble_font_recursive:pubspec_fonts` prints them, so the app bundles only those (see [Recursive faces](/getting-started/installation#recursive-faces)). An explicit `fontFamily` on `WiredThemeData` overrides the choice.

<!-- {/docsTypefaceTable} -->

### Recursive faces

The Recursive typefaces are the right choice for code (`WiredFont.mono`) or when you need real bold and italic faces. Their package ships 129 faces (41 MiB) and registers none of them, so your app lists the ones it uses and bundles only those. Add the package, then print the pubspec entries for the typeface and level you use:

```bash
flutter pub add skribble_font_recursive
dart run skribble_font_recursive:pubspec_fonts --font casual --level playful
```

Paste the output under `flutter:` in your `pubspec.yaml`. By default it lists the four weights skribble's widgets draw with (400 to 700), upright, about 1.0 MiB:

```yaml
flutter:
  fonts:
    - family: SkribblePlayful
      fonts:
        - asset: packages/skribble_font_recursive/fonts/SkribblePlayful-Regular.ttf
          weight: 400
        - asset: packages/skribble_font_recursive/fonts/SkribblePlayful-Medium.ttf
          weight: 500
        - asset: packages/skribble_font_recursive/fonts/SkribblePlayful-SemiBold.ttf
          weight: 600
        - asset: packages/skribble_font_recursive/fonts/SkribblePlayful-Bold.ttf
          weight: 700
```

Repeat `--font` and `--level` for every typeface and roughness level your app switches between, and add `--weight`, `--italic`, `--variable`, or `--all` for more faces. Then select the typeface:

```dart
// Static example: configuration
WiredThemeData(font: WiredFont.casual)
```

The families register under their plain names, so a `TextStyle` of your own names one with no `package`, as in `TextStyle(fontFamily: 'SkribblePlayful')`. Flutter prefixes a family with the `package` of the nearest ancestor `DefaultTextStyle` that names one, so set your own text style ancestors with `fontFamily: theme.qualifiedFontFamily` and no `package`, as `WiredTheme` does.

To use the default family on a single `TextStyle` outside the theme, qualify it with its package:

```dart
// Static example: configuration
TextStyle(
  fontFamily: skribbleFontFamily, // 'SkribbleNoto'
  package: 'skribble_font_noto',
)
```

Every other script Noto covers, including Arabic, Hebrew, Devanagari, Thai, Chinese, Japanese, and Korean, is in the Skribble Noto font kit on each [GitHub release](https://github.com/openbudgetfun/skribble/releases/latest). Add the scripts you need as your own font families and list them in `WiredThemeData.fontFamilyFallback`; [Compare the lettering](/core/font-comparison#skribble-noto) shows how. The fonts live in separate packages so the core stays small and an app ships only the lettering it uses; see [Upgrading to 0.2](/getting-started/upgrading-to-0-2).

## Troubleshooting

**Text is drawn in the system font.** Check for a local `fontFamily` override. Stop and rebuild the app after upgrading so Flutter refreshes its font manifest.

**Upgrading an existing app.** Remove the explicit Sketch dependency if nothing else uses it. To keep that lettering, retain `skribble_font_noto_sketch` and choose `WiredThemeData(font: WiredFont.notoSketch)`.

**Version solving failed.** Check the [requirements](#requirements) with `flutter --version`, and run `flutter upgrade` if your Flutter is older.

## Optional packages

Install a companion package when your app needs it:

```bash
flutter pub add skribble_icons   # Material, Lucide, Boxicons, and brand icons
flutter pub add skribble_emoji   # hand-drawn emoji for every Unicode emoji
flutter pub add skribble_maps    # MapLibre maps with hand-drawn overlays
flutter pub add skribble_charts  # hand-drawn financial charts
```

[Icons](/widgets/icons), [Emoji](/widgets/emoji), [Maps](/widgets/maps), and [Charts](/widgets/charts) document each one with interactive examples. The core package already draws 51 of its own glyphs (`SkribbleGlyphs`) for checkboxes, chevrons, and close buttons, so you only need `skribble_icons` for larger icon sets. Every published package is listed in the [API overview](/reference/api-overview#companion-packages).

## Beyond Flutter

- **Jaspr websites.** `skribble_jaspr` renders rough borders, highlights, and doodles on the server with zero client JavaScript. See [Using skribble on Jaspr](../guides/jaspr).
- **JavaScript and TypeScript.** The `@skribble.dev` npm packages draw the same hand-drawn shapes in plain browsers, Node, React, React Native, Vue, and Svelte, and replace rough.js. See [Using skribble from JavaScript](../guides/javascript).
- **Rust.** `skribble_core` holds skribble's colourways, component ink, scribbles, charts, and maps with no UI framework, and `skribble_rough` is the Rust port of the rough engine underneath. See [skribble for Rust](../guides/rust). [leptoskit](https://github.com/leptoskit/leptoskit) apps get the components from leptoskit's own [`leptoskit_skribble`](https://github.com/leptoskit/leptoskit/tree/main/crates/leptoskit_skribble) crate; see [Using skribble with leptoskit](../guides/leptoskit).

## Contribute to skribble

To work on skribble itself, clone the workspace:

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

The [Contributing](/reference/contributing) guide lists the workspace commands, conventions, and quality gates.

## Next steps

- [Quick Start](/getting-started/quick-start) -- build and run your first skribble app
- [Your First Widget](/getting-started/first-widget) -- add buttons, inputs, cards, and checkboxes
- [Theming](/getting-started/theming) -- customize the hand-drawn palette

# skribble_font_noto_sketch

Skribble Noto Sketch: a hand-drawn typeface generated from [Google Noto Sans](https://fonts.google.com/noto/specimen/Noto+Sans), at the Sketch level, a marker on paper: a stronger wobble, a slight bounce, and three drawings of each basic Latin letter that take turns.

![“Hello, spring!” in English, Russian, and Greek, lettered at the Soft, Sketch, and Lively levels](https://github.com/user-attachments/assets/5b70b8ff-fe22-4ffc-b28e-2f7f059e420f)

This package bundles Latin, Greek and Cyrillic. Every other Noto script, including Arabic, Devanagari, Thai, Chinese, Japanese and Korean, is in the Skribble Noto Sketch font kit attached to each [GitHub release](https://github.com/openbudgetfun/skribble/releases/latest).

The other levels are [`skribble_font_noto`](https://pub.dev/packages/skribble_font_noto) (Soft) and [`skribble_font_noto_lively`](https://pub.dev/packages/skribble_font_noto_lively) (Lively). Each level is its own package so an app ships only the one it uses.

## Usage

```bash
flutter pub add skribble_font_noto_sketch
```

Sketch is an optional face for expressive notes. Flutter registers the `SkribbleNotoSketch` family from this package. Select it explicitly where needed.

```dart
import 'package:skribble/skribble.dart';

WiredTheme(
  data: WiredThemeData(font: WiredFont.notoSketch),
  child: const MyApp(),
)
```

Unlike the Recursive families, the Skribble Noto levels are fixed: the ink's `WiredRoughness` still changes borders and icons, but not this lettering. A bare `TextStyle` qualifies the family with its package:

```dart
const TextStyle(fontFamily: 'SkribbleNotoSketch', package: 'skribble_font_noto_sketch')
```

The face is Regular (400) only. Flutter synthesises bold where a style asks for it.

## More scripts

Download `SkribbleNotoSketch-Kit-<version>.zip` from the release, copy the scripts you need into your app, declare them as font families, and list them in the theme's `fontFamilyFallback`:

```yaml
flutter:
  fonts:
    - family: SkribbleNotoSketchJP
      fonts:
        - asset: fonts/SkribbleNotoSketchJP-Regular.ttf
```

```dart
WiredThemeData(
  font: WiredFont.notoSketch,
  fontFamilyFallback: const ['SkribbleNotoSketchJP'],
)
```

Keep app fallbacks off a `TextStyle` that sets `package:`, since Flutter would prefix them with this package.

The kit's own README lists every file. Chinese, Japanese and Korean files are 15 to 27 MB each, so bundle only the ones you ship.

## Provenance

| Field     | Value                                                                                                                               |
| --------- | ----------------------------------------------------------------------------------------------------------------------------------- |
| Source    | [Noto Sans](https://github.com/notofonts/latin-greek-cyrillic) 2.015 via [google/fonts](https://github.com/google/fonts) `47d54ca1` |
| Licence   | SIL OFL 1.1 (`assets/fonts/OFL.txt`)                                                                                                |
| Generator | `python3 tool/skribble_noto/build.py` (see [`tool/skribble_noto/README.md`](../../tool/skribble_noto/README.md))                    |
| Registry  | `tool/asset_sources.txt`                                                                                                            |

Generation is deterministic: the same Noto sources and pinned Python libraries rebuild byte-identical files. Noto is a trademark of Google LLC.

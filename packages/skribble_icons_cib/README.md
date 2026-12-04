# skribble_icons_cib

CoreUI brand marks: 830 logos covering products, platforms, languages, and social networks, for sign-in buttons, footer links, and tech-stack sections.

Part of the [skribble](https://github.com/openbudgetfun/skribble) design system. Artwork comes from **CoreUI** ([homepage](https://github.com/coreui/coreui-icons)) under **CC0-1.0**, gently bent through the shared skribble rough pass at generation time. At render time `WiredSvgIcon` adds the theme's wavering and inks the result with its pen, so the icons follow the active roughness level and `weight`.

## Installation

```bash
dart pub add skribble_icons_cib
```

To pull in every skribble icon set at once, use [`skribble_icons`](https://pub.dev/packages/skribble_icons) instead.

## Usage

Name the icons you draw through `CibIcons`. A release build keeps only the icons an app names and drops the rest of the set:

```dart
import 'package:skribble/skribble.dart';
import 'package:skribble_icons_cib/skribble_icons_cib.dart';

const icon = WiredSvgIcon(data: CibIcons.github, size: 32);
```

Members are the icon's name in lowerCamelCase (`a-arrow-down` is `aArrowDown`). A name that would start with a digit gets a leading `$`, and a Dart reserved word a trailing `_`.

To look an icon up by a name chosen at runtime, use `lookupCibIconByIdentifier`. A lookup keeps every icon in the set in the build, since any name could arrive:

```dart
import 'package:skribble/skribble.dart';
import 'package:skribble_icons_cib/skribble_icons_cib.dart';

final data = lookupCibIconByIdentifier('github');
if (data != null) {
  WiredSvgIcon(data: data, size: 32);
}
```

Every identifier is also available through the umbrella package's `lookupSkribbleIconByIdentifier`, which searches all sets.

## Catalog

|                |                 |
| -------------- | --------------- |
| Names          | 831             |
| Grid           | 32x32, filled   |
| Codepoint band | `0xF400–0xF7FF` |
| License        | CC0-1.0         |

`CibIcons` names every icon as a constant. `kCibIcons` maps codepoints to those constants. `kCibIconCodePoints` maps identifiers to codepoints. Names include upstream aliases, so several identifiers can resolve to the same artwork.

## Regenerating

The catalog is generated from a pinned upstream payload. The version and SHA-256 checksum live in `tool/asset_sources.txt` at the repository root, so an upstream bump is an explicit edit rather than a silent drift.

```bash
melos run icons-iconify          # regenerate
melos run icons-check            # verify the committed catalog is current
```

`--check` re-derives the catalog into memory and fails on any byte difference, which is what CI enforces.

## Attribution

CoreUI brand marks: 830 logos covering products, platforms, languages, and social networks, for sign-in buttons, footer links, and tech-stack sections.

The generated catalog header records the source project, homepage, and license. Keep that header when redistributing.

## License

skribble is licensed under the root repository's [LICENSE](../../LICENSE). The icon artwork in this package is CC0-1.0, copyright CoreUI and its contributors.

## Provenance

This catalog is generated, never hand-edited. The table records exactly what it was built from. Bumping a value means editing `tool/asset_sources.txt` in the same commit as the regenerated catalog.

| Field                     | Value                                                              |
| ------------------------- | ------------------------------------------------------------------ |
| Source                    | [CoreUI-Brands](https://github.com/coreui/coreui-icons)            |
| Upstream version          | `1.2.3`                                                            |
| Source checksum (SHA-256) | `1ca1a73bb741c5fcf73e112d5ce74e5577b43ef7a17facf11529d9356e2a6f82` |
| License                   | CC0-1.0                                                            |
| Codepoint band            | `0xF400-0xF7FF`                                                    |
| Icons generated           | 831                                                                |
| Generator                 | `scripts/generate_iconify_sets.sh`                                 |
| Registry                  | `tool/asset_sources.txt`                                           |

Generation is deterministic: rebuilding from the same source bytes reproduces this catalog byte for byte. CI re-derives every catalog and fails on any diff, so an upstream change can never land silently.

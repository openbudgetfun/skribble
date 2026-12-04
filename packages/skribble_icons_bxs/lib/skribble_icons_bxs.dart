/// Boxicons Solid icon set for skribble.
///
/// The solid weight of Boxicons: 665 filled silhouettes on a 24×24 grid. It
/// pairs with an outline set the way a filled Material icon pairs with its
/// outlined counterpart.
///
/// Artwork comes from [Boxicons](https://boxicons.com) under the MIT license,
/// gently bent through the shared skribble rough pass at generation time. At
/// render time `WiredSvgIcon` adds the theme's wavering and inks it with the
/// theme pen, so icons follow the roughness level and `weight`.
///
/// ```dart
/// import 'package:skribble/skribble.dart';
/// import 'package:skribble_icons_bxs/skribble_icons_bxs.dart';
///
/// // Name icons as constants. A build keeps only the icons it names.
/// const icon = WiredSvgIcon(data: BxsIcons.analyse);
///
/// // A lookup by name works too, but keeps every icon in the build.
/// final data = lookupBxsIconByIdentifier('analyse');
/// if (data != null) WiredSvgIcon(data: data);
/// ```
library;

import 'package:skribble/skribble.dart';
import 'package:skribble_icons_bxs/src/generated/bxs_icons.g.dart';

export 'package:skribble_icons_bxs/src/generated/bxs_icons.g.dart'
    show BxsIcons, kBxsIconCodePoints, kBxsIcons;

/// Returns hand-drawn geometry for a Boxicons Solid icon [identifier], or
/// `null` when this set does not ship it.
WiredSvgIconData? lookupBxsIconByIdentifier(String identifier) {
  final codePoint = kBxsIconCodePoints[identifier];

  if (codePoint == null) return null;
  return kBxsIcons[codePoint];
}

/// Number of names in this set, including aliases.
int get bxsIconCount => kBxsIconCodePoints.length;

/// Identifiers in this set, sorted.
List<String> get bxsIconIdentifiers =>
    kBxsIconCodePoints.keys.toList(growable: false);

/// Codepoints in this set, ascending.
List<int> get bxsIconCodePoints => kBxsIcons.keys.toList(growable: false);

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_charts/skribble_charts.dart';
import 'package:skribble_docs_site/src/examples/example.dart';
import 'package:skribble_emoji/skribble_emoji.dart'
    show
        EmojiSkinTone,
        MeadowFriend,
        SkribbleEmoji,
        WiredAnimatedEmoji,
        WiredEmoji,
        WiredEmojiText,
        WiredMeadowFriend;
import 'package:skribble_icons_material/skribble_icons_material.dart'
    show MaterialRoughIcons, kMaterialRoughIconsFontFamily;
import 'package:skribble_maps/skribble_maps.dart';

part 'buttons.examples.dart';
part 'charts.examples.dart';
part 'cupertino.examples.dart';
part 'emoji.examples.dart';
part 'feedback.examples.dart';
part 'glass.examples.dart';
part 'icons.examples.dart';
part 'inputs.examples.dart';
part 'layout.examples.dart';
part 'maps.examples.dart';
part 'motion.examples.dart';
part 'navigation.examples.dart';
part 'patterns.examples.dart';
part 'selection.examples.dart';
part 'shapes.examples.dart';
part 'catalog.g.dart';

/// Material icons rendered by the interactive examples and embedded map demos.
///
/// Registering this exact subset through [MaterialRoughIcons] lets release
/// builds tree-shake the remaining 8,600+ catalog entries out of the deferred
/// examples chunk.
const Map<int, WiredSvgIconData> _exampleIconsByCodePoint = {
  0xe047: MaterialRoughIcons.add,
  0xe0b7: MaterialRoughIcons.auto_awesome,
  0xe0f1: MaterialRoughIcons.bookmark,
  0xe0f4: MaterialRoughIcons.bookmark_border,
  0xe156: MaterialRoughIcons.check,
  0xe178: MaterialRoughIcons.coffee,
  0xe205: MaterialRoughIcons.drafts,
  0xe21a: MaterialRoughIcons.edit,
  0xe248: MaterialRoughIcons.explore,
  0xe25b: MaterialRoughIcons.favorite,
  0xe318: MaterialRoughIcons.home,
  0xe33a: MaterialRoughIcons.inbox,
  0xe33d: MaterialRoughIcons.info_outline,
  0xe3c3: MaterialRoughIcons.mail,
  0xe3dc: MaterialRoughIcons.menu,
  0xe44f: MaterialRoughIcons.notifications,
  0xe46b: MaterialRoughIcons.palette,
  0xe491: MaterialRoughIcons.person,
  0xe4c9: MaterialRoughIcons.place,
  0xe516: MaterialRoughIcons.remove,
  0xe571: MaterialRoughIcons.send,
  0xe593: MaterialRoughIcons.share,
  0xe60c: MaterialRoughIcons.storefront,
};

const Map<String, int> _exampleIconCodePoints = {
  'add': 0xe047,
  'auto_awesome': 0xe0b7,
  'bookmark': 0xe0f1,
  'bookmark_border': 0xe0f4,
  'bookmark_outline': 0xe0f4,
  'check': 0xe156,
  'coffee': 0xe178,
  'drafts': 0xe205,
  'edit': 0xe21a,
  'explore': 0xe248,
  'favorite': 0xe25b,
  'home': 0xe318,
  'inbox': 0xe33a,
  'info_outline': 0xe33d,
  'mail': 0xe3c3,
  'menu': 0xe3dc,
  'notifications': 0xe44f,
  'palette': 0xe46b,
  'person': 0xe491,
  'place': 0xe4c9,
  'remove': 0xe516,
  'send': 0xe571,
  'share': 0xe593,
  'storefront': 0xe60c,
};

WiredSvgIconData? _resolveExampleIcon(IconData icon) {
  if (icon.fontFamily != 'MaterialIcons') {
    return null;
  }
  return _exampleIconsByCodePoint[icon.codePoint];
}

WiredSvgIconData? _resolveExampleIconByIdentifier(String identifier) {
  final codePoint = _exampleIconCodePoints[identifier];
  if (codePoint == null) {
    return null;
  }
  return _exampleIconsByCodePoint[codePoint];
}

const Map<String, IconData> _exampleFontIcons = {
  'add': IconData(
    0xe047,
    fontFamily: kMaterialRoughIconsFontFamily,
    fontPackage: 'skribble_icons_material',
  ),
  'auto_awesome': IconData(
    0xe0b7,
    fontFamily: kMaterialRoughIconsFontFamily,
    fontPackage: 'skribble_icons_material',
  ),
  'bookmark': IconData(
    0xe0f1,
    fontFamily: kMaterialRoughIconsFontFamily,
    fontPackage: 'skribble_icons_material',
  ),
  'bookmark_border': IconData(
    0xe0f4,
    fontFamily: kMaterialRoughIconsFontFamily,
    fontPackage: 'skribble_icons_material',
  ),
  'bookmark_outline': IconData(
    0xe0f4,
    fontFamily: kMaterialRoughIconsFontFamily,
    fontPackage: 'skribble_icons_material',
  ),
  'check': IconData(
    0xe156,
    fontFamily: kMaterialRoughIconsFontFamily,
    fontPackage: 'skribble_icons_material',
  ),
  'coffee': IconData(
    0xe178,
    fontFamily: kMaterialRoughIconsFontFamily,
    fontPackage: 'skribble_icons_material',
  ),
  'drafts': IconData(
    0xe205,
    fontFamily: kMaterialRoughIconsFontFamily,
    fontPackage: 'skribble_icons_material',
  ),
  'edit': IconData(
    0xe21a,
    fontFamily: kMaterialRoughIconsFontFamily,
    fontPackage: 'skribble_icons_material',
  ),
  'explore': IconData(
    0xe248,
    fontFamily: kMaterialRoughIconsFontFamily,
    fontPackage: 'skribble_icons_material',
  ),
  'favorite': IconData(
    0xe25b,
    fontFamily: kMaterialRoughIconsFontFamily,
    fontPackage: 'skribble_icons_material',
  ),
  'home': IconData(
    0xe318,
    fontFamily: kMaterialRoughIconsFontFamily,
    fontPackage: 'skribble_icons_material',
  ),
  'inbox': IconData(
    0xe33a,
    fontFamily: kMaterialRoughIconsFontFamily,
    fontPackage: 'skribble_icons_material',
  ),
  'info_outline': IconData(
    0xe33d,
    fontFamily: kMaterialRoughIconsFontFamily,
    fontPackage: 'skribble_icons_material',
  ),
  'mail': IconData(
    0xe3c3,
    fontFamily: kMaterialRoughIconsFontFamily,
    fontPackage: 'skribble_icons_material',
  ),
  'menu': IconData(
    0xe3dc,
    fontFamily: kMaterialRoughIconsFontFamily,
    fontPackage: 'skribble_icons_material',
  ),
  'notifications': IconData(
    0xe44f,
    fontFamily: kMaterialRoughIconsFontFamily,
    fontPackage: 'skribble_icons_material',
  ),
  'palette': IconData(
    0xe46b,
    fontFamily: kMaterialRoughIconsFontFamily,
    fontPackage: 'skribble_icons_material',
  ),
  'person': IconData(
    0xe491,
    fontFamily: kMaterialRoughIconsFontFamily,
    fontPackage: 'skribble_icons_material',
  ),
  'place': IconData(
    0xe4c9,
    fontFamily: kMaterialRoughIconsFontFamily,
    fontPackage: 'skribble_icons_material',
  ),
  'remove': IconData(
    0xe516,
    fontFamily: kMaterialRoughIconsFontFamily,
    fontPackage: 'skribble_icons_material',
  ),
  'send': IconData(
    0xe571,
    fontFamily: kMaterialRoughIconsFontFamily,
    fontPackage: 'skribble_icons_material',
  ),
  'share': IconData(
    0xe593,
    fontFamily: kMaterialRoughIconsFontFamily,
    fontPackage: 'skribble_icons_material',
  ),
  'storefront': IconData(
    0xe60c,
    fontFamily: kMaterialRoughIconsFontFamily,
    fontPackage: 'skribble_icons_material',
  ),
};

IconData? _resolveExampleFontIcon(String identifier) =>
    _exampleFontIcons[identifier];

/// The examples look Material identifiers up by name, which needs a registered
/// catalog. Registering here means any entry point that renders an example —
/// the app, a widget test, an embedded preview — resolves them correctly.
bool _iconsRegistered = false;

/// Registers the icon catalog and returns [identifier]'s geometry.
///
/// Examples use this rather than calling the lookup directly, so the
/// registration happens on first use and the example keeps an expression body
/// (which `tool/generate_examples.dart` requires).
WiredSvgIconData exampleIcon(String identifier) {
  registerExampleIcons();
  return lookupMaterialRoughIconByIdentifier(identifier)!;
}

/// Registers the subset of skribble's Material icons used by the docs examples
/// once, so `WiredIcon` and map controls draw hand-drawn geometry without
/// bundling all 8,600+ Material icons into the site script.
void registerExampleIcons() {
  if (_iconsRegistered) return;
  registerWiredIconCatalog(
    WiredIconCatalog(
      name: 'docs-examples-material',
      resolve: _resolveExampleIcon,
      resolveByIdentifier: _resolveExampleIconByIdentifier,
      fontFamily: kMaterialRoughIconsFontFamily,
      identifierCodePoints: _exampleIconCodePoints,
      codePoints: _exampleIconsByCodePoint.keys.toList(growable: false),
      resolveFontIcon: _resolveExampleFontIcon,
    ),
  );
  _iconsRegistered = true;
}

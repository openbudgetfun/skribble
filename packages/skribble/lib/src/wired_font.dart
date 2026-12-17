import 'wired_roughness.dart';

/// Bundled hand-drawn typefaces.
///
/// [casual], [linear], and [mono] come from `skribble_font_recursive`. They
/// follow the theme's [WiredRoughness] and contain upright and italic static
/// faces at weights 300–900. [variableFamilyFor] resolves a shared font with
/// continuous style axes. That package registers no families itself: an app
/// lists the faces it uses in its own pubspec, under their plain family
/// names, so it bundles only those. `dart run
/// skribble_font_recursive:pubspec_fonts` prints the entries.
///
/// [noto], [notoSketch], and [notoLively] are skribble Noto, generated from
/// Google Noto Sans. Each is a fixed level of hand-drawn character in its own
/// package, so they ignore the roughness level. They ship a Regular face for
/// Latin, Greek, and Cyrillic; every other Noto script is in the skribble Noto
/// font kit attached to each release.
enum WiredFont {
  /// Recursive Sans Casual, a warped handwriting that follows the roughness
  /// level. Requires the `skribble_font_recursive` package and its faces
  /// declared in the app's pubspec.
  casual,

  /// Recursive Sans Linear, with simpler shapes before roughening.
  linear,

  /// Recursive Mono Linear, preserving equal character advances for code.
  mono,

  /// skribble Noto, the default and calmest level, a round pen with a gentle wobble.
  /// Included through the `skribble_font_noto` package.
  noto,

  /// skribble Noto Sketch, with a stronger wobble, a slight bounce,
  /// and three alternating drawings of every Latin letter. Requires the
  /// `skribble_font_noto_sketch` package.
  notoSketch,

  /// skribble Noto Lively: a wider pen, the strongest wobble and bounce, and
  /// roomier spacing. Requires the `skribble_font_noto_lively` package.
  notoLively;

  /// The Recursive typefaces, which follow the roughness level.
  static const List<WiredFont> recursiveFonts = [casual, linear, mono];

  /// The skribble Noto typefaces, from calmest to most playful.
  static const List<WiredFont> notoFonts = [noto, notoSketch, notoLively];

  /// The package that ships this typeface's font files.
  String get assetPackage => switch (this) {
    casual || linear || mono => 'skribble_font_recursive',
    noto => 'skribble_font_noto',
    notoSketch => 'skribble_font_noto_sketch',
    notoLively => 'skribble_font_noto_lively',
  };

  /// The package whose pubspec registers this typeface's families, or null
  /// when the app registers them.
  ///
  /// Pass it as `TextStyle.package` when using [familyFor] directly. The
  /// Recursive typefaces return null: the app declares the faces it uses,
  /// from [assetPackage], under their plain family names.
  String? get package => followsRoughness ? null : assetPackage;

  /// Whether [familyFor] changes with the roughness level.
  bool get followsRoughness => recursiveFonts.contains(this);

  /// Package font family for [roughness], suitable for a Flutter TextStyle.
  /// Set `package:` to [package] when using this name directly.
  ///
  /// skribble Noto families are fixed levels and ignore [roughness].
  String familyFor(WiredRoughness roughness) {
    switch (this) {
      case noto:
        return 'SkribbleNoto';
      case notoSketch:
        return 'SkribbleNotoSketch';
      case notoLively:
        return 'SkribbleNotoLively';
      case casual:
        return roughness.fontFamily;
      case linear:
      case mono:
        break;
    }

    final prefix = this == linear ? 'SkribbleLinear' : 'SkribbleMono';

    final suffix = switch (roughness) {
      WiredRoughness.gentle => 'Gentle',
      WiredRoughness.playful => 'Playful',
      WiredRoughness.expressive => 'Expressive',
    };

    return '$prefix$suffix';
  }

  /// Shared variable family for [roughness], with weight 300–900, casualness,
  /// monospace, slant, and cursive axes. Declare it in the app's pubspec
  /// (`pubspec_fonts --variable`) and use explicit `FontVariation` values in a
  /// TextStyle, with no `package`. Defaults are linear sans at 400.
  static String variableFamilyFor(WiredRoughness roughness) =>
      switch (roughness) {
        WiredRoughness.gentle => 'SkribbleVariableGentle',
        WiredRoughness.playful => 'SkribbleVariablePlayful',
        WiredRoughness.expressive => 'SkribbleVariableExpressive',
      };

  /// The package whose pubspec registers [family], or null when the app
  /// registers it: an app font, or a Recursive family the app declared from
  /// `skribble_font_recursive`.
  static String? packageFor(String family) => _fontFor(family)?.package;

  /// The package that ships [family]'s font files, or null for an app font.
  static String? assetPackageFor(String family) =>
      _fontFor(family)?.assetPackage;

  /// Whether [family] is a font supplied by a skribble font package.
  static bool isBundled(String family) => _fontFor(family) != null;

  static WiredFont? _fontFor(String family) {
    if (WiredRoughness.values.any(
      (roughness) => variableFamilyFor(roughness) == family,
    )) {
      return casual;
    }

    for (final font in values) {
      if (WiredRoughness.values.any(
        (roughness) => font.familyFor(roughness) == family,
      )) {
        return font;
      }
    }

    return null;
  }
}

/// The hand-drawn Recursive typefaces for skribble, as font files an app
/// declares in its own pubspec.
///
/// The package ships 126 static faces and 3 variable fonts in `lib/fonts/`
/// and registers none of them, so an app bundles only the faces it lists.
/// [skribbleRecursiveFaces] describes every file, [selectRecursiveFaces]
/// picks the ones a theme uses, and [recursivePubspecFonts] writes the
/// `flutter: fonts:` entries for them. The command line does the same:
///
/// ```sh
/// dart run skribble_font_recursive:pubspec_fonts --font casual --level playful
/// ```
///
/// Family names match core's `WiredFont` and `WiredRoughness`, so
/// `WiredThemeData(font: WiredFont.casual)` finds the faces once they are
/// declared.
///
/// Regenerate the fonts with
/// `devenv shell dart run packages/skribble_font_roughen/bin/roughen_fonts.dart`.
/// See [the provenance notes](https://github.com/openbudgetfun/skribble/blob/main/docs/asset-provenance.md)
/// for the pinned upstream source and the determinism guarantee.
library;

/// The package that ships the font files.
const String recursivePackage = 'skribble_font_recursive';

/// A Recursive design: the letter shapes before roughening.
enum RecursiveFont {
  /// Recursive Sans Casual, a warped handwriting (`WiredFont.casual`).
  casual(''),

  /// Recursive Sans Linear, with simpler shapes (`WiredFont.linear`).
  linear('Linear'),

  /// Recursive Mono Linear, with equal advances for code (`WiredFont.mono`).
  mono('Mono');

  const RecursiveFont(this._infix);

  final String _infix;

  /// The family drawn at [level], as `WiredFont.familyFor` names it.
  String familyFor(RecursiveLevel level) =>
      // Casual Expressive is the original family and keeps its short name.
      this == casual && level == RecursiveLevel.expressive
      ? 'Skribble'
      : 'Skribble$_infix${level._suffix}';
}

/// How rough the lettering is, matching core's `WiredRoughness`.
enum RecursiveLevel {
  /// The calmest wobble.
  gentle('Gentle'),

  /// The default wobble.
  playful('Playful'),

  /// The strongest wobble.
  expressive('Expressive');

  const RecursiveLevel(this._suffix);

  final String _suffix;

  /// The variable family at this level, with weight, casual, monospace,
  /// slant, and cursive axes (`WiredFont.variableFamilyFor`).
  String get variableFamily => 'SkribbleVariable$_suffix';
}

/// The weights every static family ships, lightest first.
const List<int> recursiveWeights = [300, 400, 500, 600, 700, 800, 900];

/// The weights skribble's widgets draw with: body text at 400, and labels,
/// titles, and emphasis at 500, 600, and 700.
const List<int> recursiveWidgetWeights = [400, 500, 600, 700];

/// One font file in this package.
final class RecursiveFace {
  /// Describes the file [file] in `lib/fonts/`, registered as [family].
  const RecursiveFace({
    required this.family,
    required this.file,
    this.weight,
    this.italic = false,
  });

  /// The family name to register, such as `SkribblePlayful`.
  final String family;

  /// The file name in `lib/fonts/`, such as `SkribblePlayful-Bold.ttf`.
  final String file;

  /// The face's weight, or null for a variable font, which covers 300–900.
  final int? weight;

  /// Whether this is an italic face.
  final bool italic;

  /// Whether this is a variable font.
  bool get variable => weight == null;

  /// The path an app's pubspec uses for this file.
  String get asset => 'packages/$recursivePackage/fonts/$file';

  @override
  String toString() => 'RecursiveFace($file)';
}

const _weightNames = {
  300: 'Light',
  400: 'Regular',
  500: 'Medium',
  600: 'SemiBold',
  700: 'Bold',
  800: 'ExtraBold',
  900: 'Black',
};

String _styleName(int weight, {required bool italic}) {
  final name = _weightNames[weight]!;
  if (!italic) return name;

  return weight == 400 ? 'Italic' : '${name}Italic';
}

/// Every font file in this package: each [RecursiveFont] at each
/// [RecursiveLevel] in every weight, upright then italic, followed by the
/// three variable fonts.
final List<RecursiveFace> skribbleRecursiveFaces = List.unmodifiable([
  for (final font in RecursiveFont.values)
    for (final level in RecursiveLevel.values)
      for (final italic in const [false, true])
        for (final weight in recursiveWeights)
          RecursiveFace(
            family: font.familyFor(level),
            file:
                '${font.familyFor(level)}-'
                '${_styleName(weight, italic: italic)}.ttf',
            weight: weight,
            italic: italic,
          ),
  for (final level in RecursiveLevel.values)
    RecursiveFace(
      family: level.variableFamily,
      file: '${level.variableFamily}-Regular.ttf',
    ),
]);

/// The faces an app needs for [fonts] at [levels].
///
/// Static faces come in [weights] (defaults to [recursiveWidgetWeights]),
/// with their italics when [italic] is true. [variable] adds the variable
/// font for each level, for apps that set `FontVariation`s themselves.
List<RecursiveFace> selectRecursiveFaces({
  Iterable<RecursiveFont> fonts = const [RecursiveFont.casual],
  Iterable<RecursiveLevel> levels = const [RecursiveLevel.playful],
  Iterable<int> weights = recursiveWidgetWeights,
  bool italic = false,
  bool variable = false,
}) {
  final unknown = weights.where((weight) => !recursiveWeights.contains(weight));
  if (unknown.isNotEmpty) {
    throw ArgumentError.value(
      unknown.toList(),
      'weights',
      'Recursive ships weights ${recursiveWeights.join(', ')}',
    );
  }

  final families = {
    for (final font in fonts)
      for (final level in levels) font.familyFor(level),
  };
  final variableFamilies = {
    if (variable)
      for (final level in levels) level.variableFamily,
  };
  final weightSet = weights.toSet();

  return [
    for (final face in skribbleRecursiveFaces)
      if (face.variable
          ? variableFamilies.contains(face.family)
          : families.contains(face.family) &&
                weightSet.contains(face.weight) &&
                (italic || !face.italic))
        face,
  ];
}

/// The `fonts:` entries that register [faces], indented to sit under an
/// app's `flutter:` key.
///
/// Faces of one family are grouped under one `- family:` entry, in the order
/// they first appear.
String recursivePubspecFonts(Iterable<RecursiveFace> faces) {
  final families = <String, List<RecursiveFace>>{};
  for (final face in faces) {
    (families[face.family] ??= []).add(face);
  }

  final buffer = StringBuffer('  fonts:\n');
  for (final MapEntry(key: family, value: members) in families.entries) {
    buffer
      ..writeln('    - family: $family')
      ..writeln('      fonts:');
    for (final face in members) {
      buffer.writeln('        - asset: ${face.asset}');
      if (face.weight case final weight?) {
        buffer.writeln('          weight: $weight');
      }
      if (face.italic) buffer.writeln('          style: italic');
    }
  }

  return buffer.toString();
}

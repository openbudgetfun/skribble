// Generates skribble's platform design constants from one authored file.
//
// The authored source is design/tokens.json. This tool validates it and
// writes four data-only constants files:
//
//   packages/skribble/lib/src/design_tokens.g.dart
//   packages/skribble_jaspr/lib/src/design_tokens.g.dart
//   rust/core/src/tokens.rs
//   js/rough/src/tokens.ts
//
// Usage (from the repository root):
//   dart run tool/sync_design_tokens.dart
//   dart run tool/sync_design_tokens.dart --check

import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

/// Relative path of the authored token file.
const String designTokensSourcePath = 'design/tokens.json';

/// Relative path of the generated Flutter constants file.
const String flutterTokensPath =
    'packages/skribble/lib/src/design_tokens.g.dart';

/// Relative path of the generated Jaspr constants file.
const String jasprTokensPath =
    'packages/skribble_jaspr/lib/src/design_tokens.g.dart';

/// Relative path of the generated Rust constants file.
const String rustTokensPath = 'rust/core/src/tokens.rs';

/// Relative path of the generated TypeScript constants file.
const String jsTokensPath = 'js/rough/src/tokens.ts';

const List<String> _swatchNames = [
  'paper',
  'night',
  'ink',
  'nightFace',
  'lilac',
  'peach',
  'sage',
  'butter',
  'mutedInk',
  'mutedPaper',
  'dusk',
  'coral',
  'blush',
  'sunshine',
  'tomato',
  'tangerine',
  'sky',
  'aqua',
  'mint',
  'lime',
  'bubblegum',
  'magenta',
  'grape',
  'cobalt',
  'cherry',
  'cherryGlow',
];

const List<String> _colorwayNames = [
  'sunny',
  'berry',
  'ocean',
  'citrus',
  'quiet',
];

const List<String> _roughnessNames = ['gentle', 'playful', 'expressive'];

const List<String> _rustSwatchNames = [
  'paper',
  'night',
  'ink',
  'mutedInk',
  'mutedPaper',
  'lilac',
  'peach',
  'sage',
  'butter',
  'dusk',
  'coral',
  'blush',
  'sunshine',
  'tomato',
  'tangerine',
  'sky',
  'aqua',
  'mint',
  'lime',
  'bubblegum',
  'magenta',
  'grape',
  'cobalt',
  'cherry',
  'cherryGlow',
];

/// Result of syncing generated design token files.
final class DesignTokenSyncResult {
  /// Creates a sync result.
  const DesignTokenSyncResult({
    required this.staleFiles,
    required this.writtenFiles,
  });

  /// Relative paths that differ from their generated output in check mode.
  final List<String> staleFiles;

  /// Relative paths whose generated output was written in write mode.
  final List<String> writtenFiles;
}

/// Runs the generator for the repository rooted at [root].
///
/// With [check] set, validates and compares without writing anything and
/// reports stale files. Otherwise writes every generated file.
DesignTokenSyncResult syncDesignTokens(Directory root, {bool check = false}) {
  final source = File(_join(root.path, designTokensSourcePath));
  if (!source.existsSync()) {
    throw FormatException('${source.path} does not exist.');
  }
  final files = renderDesignTokenFiles(source.readAsStringSync());
  final stale = <String>[];
  final written = <String>[];
  for (final MapEntry(key: path, value: contents) in files.entries) {
    final file = File(_join(root.path, path));
    final current = file.existsSync() ? file.readAsStringSync() : null;
    if (check) {
      if (current != contents) stale.add(path);
    } else {
      if (current != contents) {
        file.parent.createSync(recursive: true);
        file.writeAsStringSync(contents);
      }
      written.add(path);
    }
  }
  return DesignTokenSyncResult(staleFiles: stale, writtenFiles: written);
}

/// Validates [source] and renders every generated file keyed by relative path.
Map<String, String> renderDesignTokenFiles(
  String source, {
  String sourceName = designTokensSourcePath,
}) {
  final tokens = _parseTokens(source, sourceName);
  return {
    flutterTokensPath: _renderFlutterTokens(tokens),
    jasprTokensPath: _renderJasprTokens(tokens),
    rustTokensPath: _renderRustTokens(tokens),
    jsTokensPath: _renderJsTokens(tokens),
  };
}

Future<void> main(List<String> arguments) async {
  var check = false;
  for (final argument in arguments) {
    if (argument == '--check') {
      check = true;
    } else {
      stderr
        ..writeln('Unknown option: $argument')
        ..writeln('Usage: dart run tool/sync_design_tokens.dart [--check]');
      exitCode = 64;
      return;
    }
  }

  try {
    final result = syncDesignTokens(Directory.current, check: check);
    if (check) {
      if (result.staleFiles.isEmpty) {
        stdout.writeln('Design tokens are up to date.');
      } else {
        for (final path in result.staleFiles) {
          stderr.writeln('Stale generated design tokens: $path');
        }
        stderr.writeln(
          "Run 'dart run tool/sync_design_tokens.dart' to regenerate them.",
        );
        exitCode = 1;
      }
    } else {
      for (final path in result.writtenFiles) {
        stdout.writeln('Wrote $path');
      }
      stdout.writeln(
        'Synced ${result.writtenFiles.length} design token files.',
      );
    }
  } on FormatException catch (error) {
    stderr.writeln('Error: ${error.message}');
    exitCode = 1;
  } on FileSystemException catch (error) {
    stderr.writeln('Error: ${error.message}');
    exitCode = 1;
  }
}

final class _Tokens {
  _Tokens({
    required this.swatches,
    required this.colorways,
    required this.strokeBase,
    required this.penSurface,
    required this.penControl,
    required this.penEmphasis,
    required this.outlineSurface,
    required this.outlineControl,
    required this.outlineOutlinedButton,
    required this.outlineDisabled,
    required this.tintAmount,
    required this.nightTintAmount,
    required this.nightTintLift,
    required this.warmHueMin,
    required this.warmHueMax,
    required this.warmChromaMin,
    required this.warmHueFrom,
    required this.warmHueTo,
    required this.warmHueScale,
    required this.warmChromaDivisor,
    required this.warmPastelStrength,
    required this.warmPastelChroma,
    required this.warmChroma,
    required this.warmLightnessLift,
    required this.defaultFontFamily,
    required this.roughness,
    required this.radiusButton,
    required this.radiusCard,
    required this.radiusInput,
    required this.radiusCheckbox,
    required this.radiusBox,
    required this.hachureGapCard,
    required this.choiceEdgeContrast,
    required this.choiceEdgeStep,
    required this.choiceSmallTick,
    required this.inkPaddingHorizontal,
    required this.inkPaddingVertical,
    required this.buttonPaddingHorizontal,
    required this.buttonPaddingVertical,
    required this.motionPressMs,
    required this.motionBoilMs,
    required this.motionDrawMs,
    required this.motionHighlightMs,
    required this.motionEntranceMs,
    required this.motionStaggerMs,
  });

  final Map<String, _Swatch> swatches;
  final Map<String, _Colorway> colorways;
  final double strokeBase;
  final double penSurface;
  final double penControl;
  final double penEmphasis;
  final double outlineSurface;
  final double outlineControl;
  final double outlineOutlinedButton;
  final double outlineDisabled;
  final double tintAmount;
  final double nightTintAmount;
  final double nightTintLift;
  final double warmHueMin;
  final double warmHueMax;
  final double warmChromaMin;
  final double warmHueFrom;
  final double warmHueTo;
  final double warmHueScale;
  final double warmChromaDivisor;
  final double warmPastelStrength;
  final double warmPastelChroma;
  final double warmChroma;
  final double warmLightnessLift;
  final String defaultFontFamily;
  final Map<String, _RoughnessPreset> roughness;
  final double radiusButton;
  final double radiusCard;
  final double radiusInput;
  final double radiusCheckbox;
  final double radiusBox;

  /// Distance between a card's hachure lines, in logical pixels.
  final double hachureGapCard;

  /// The contrast with the paper that the shade of a checkbox's or a radio's
  /// fill reaches. At 5.5 it also keeps 3:1 on every tinted panel.
  final double choiceEdgeContrast;

  /// How much darker than its fill a shaded edge is at the least, in OKLab
  /// lightness.
  final double choiceEdgeStep;

  /// The width of a small tick, as a share of a full one.
  final double choiceSmallTick;
  final double inkPaddingHorizontal;
  final double inkPaddingVertical;
  final double buttonPaddingHorizontal;
  final double buttonPaddingVertical;
  final int motionPressMs;
  final int motionBoilMs;
  final int motionDrawMs;
  final int motionHighlightMs;
  final int motionEntranceMs;
  final int motionStaggerMs;
}

final class _Swatch {
  const _Swatch(this.hex, this.p3);

  final String hex;
  final String? p3;

  int get argb => 0xFF000000 | int.parse(hex.substring(1), radix: 16);
}

final class _ColorwayOverride {
  const _ColorwayOverride({this.marker, this.accent, this.active, this.washes});

  final String? marker;
  final String? accent;
  final String? active;
  final List<String>? washes;
}

final class _Colorway {
  const _Colorway({
    required this.marker,
    required this.accent,
    required this.active,
    required this.washes,
    required this.dark,
  });

  final String marker;
  final String accent;
  final String active;
  final List<String> washes;
  final _ColorwayOverride? dark;

  String markerFor({required bool darkMode}) =>
      darkMode ? dark?.marker ?? marker : marker;

  String accentFor({required bool darkMode}) =>
      darkMode ? dark?.accent ?? accent : accent;

  String activeFor({required bool darkMode}) =>
      darkMode ? dark?.active ?? active : active;

  List<String> washesFor({required bool darkMode}) =>
      darkMode ? dark?.washes ?? washes : washes;
}

final class _RoughnessPreset {
  const _RoughnessPreset({
    required this.fontFamily,
    required this.roughness,
    required this.maxRandomnessOffset,
    required this.lineWobble,
    required this.pen,
  });

  final String fontFamily;
  final double roughness;
  final double maxRandomnessOffset;
  final double lineWobble;
  final String pen;
}

_Tokens _parseTokens(String source, String sourceName) {
  Object? decoded;
  try {
    decoded = jsonDecode(source);
  } on FormatException catch (error) {
    throw FormatException('$sourceName: invalid JSON: ${error.message}');
  }
  final root = _asMap(decoded, sourceName, '');
  _requireKeys(
    root,
    const [
      'swatches',
      'colorways',
      'stroke',
      'outline',
      'tint',
      'fonts',
      'roughness',
      'radii',
      'hachureGap',
      'choice',
      'padding',
      'motion',
    ],
    sourceName,
    '',
  );

  final swatchesMap = _asMap(root['swatches'], sourceName, 'swatches');
  _requireKeys(swatchesMap, _swatchNames, sourceName, 'swatches');
  final swatches = <String, _Swatch>{};
  for (final name in _swatchNames) {
    final item = _asMap(swatchesMap[name], sourceName, 'swatches.$name');
    _requireKeys(
      item,
      const ['hex'],
      sourceName,
      'swatches.$name',
      optional: const ['p3'],
    );
    final hex = _asString(item['hex'], sourceName, 'swatches.$name.hex');
    if (!RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(hex)) {
      throw FormatException(
        '$sourceName: swatches.$name.hex must be a #rrggbb colour, '
        'got "$hex".',
      );
    }
    String? p3;
    if (item['p3'] != null) {
      final value = _asString(item['p3'], sourceName, 'swatches.$name.p3');
      _validateP3(sourceName, name, hex.toLowerCase(), value);
      p3 = value;
    }
    swatches[name] = _Swatch(hex.toLowerCase(), p3);
  }

  final colorwaysMap = _asMap(root['colorways'], sourceName, 'colorways');
  _requireKeys(colorwaysMap, _colorwayNames, sourceName, 'colorways');
  final colorways = <String, _Colorway>{};
  for (final name in _colorwayNames) {
    final path = 'colorways.$name';
    final item = _asMap(colorwaysMap[name], sourceName, path);
    _requireKeys(
      item,
      const ['marker', 'accent', 'active', 'washes'],
      sourceName,
      path,
      optional: const ['dark'],
    );
    String role(String key) {
      final swatch = _asString(item[key], sourceName, '$path.$key');
      if (!swatches.containsKey(swatch)) {
        throw FormatException(
          '$sourceName: $path.$key refers to unknown swatch "$swatch".',
        );
      }
      return swatch;
    }

    List<String> washes(Object? value, String washesPath) {
      if (value is! List<Object?>) {
        throw FormatException('$sourceName: $washesPath must be a list.');
      }
      if (value.isEmpty) {
        throw FormatException('$sourceName: $washesPath must not be empty.');
      }
      return [
        for (var i = 0; i < value.length; i++)
          () {
            final swatch = _asString(value[i], sourceName, '$washesPath[$i]');
            if (!swatches.containsKey(swatch)) {
              throw FormatException(
                '$sourceName: $washesPath[$i] refers to unknown swatch '
                '"$swatch".',
              );
            }
            return swatch;
          }(),
      ];
    }

    _ColorwayOverride? dark;
    if (item['dark'] != null) {
      final darkPath = '$path.dark';
      final darkMap = _asMap(item['dark'], sourceName, darkPath);
      _requireKeys(
        darkMap,
        const [],
        sourceName,
        darkPath,
        optional: const ['marker', 'accent', 'active', 'washes'],
      );
      String? darkRole(String key) {
        if (darkMap[key] == null) return null;
        final swatch = _asString(darkMap[key], sourceName, '$darkPath.$key');
        if (!swatches.containsKey(swatch)) {
          throw FormatException(
            '$sourceName: $darkPath.$key refers to unknown swatch '
            '"$swatch".',
          );
        }
        return swatch;
      }

      dark = _ColorwayOverride(
        marker: darkRole('marker'),
        accent: darkRole('accent'),
        active: darkRole('active'),
        washes: darkMap['washes'] == null
            ? null
            : washes(darkMap['washes'], '$darkPath.washes'),
      );
    }
    colorways[name] = _Colorway(
      marker: role('marker'),
      accent: role('accent'),
      active: role('active'),
      washes: washes(item['washes'], '$path.washes'),
      dark: dark,
    );
  }

  final stroke = _asMap(root['stroke'], sourceName, 'stroke');
  _requireKeys(
    stroke,
    const ['base', 'surface', 'control', 'emphasis'],
    sourceName,
    'stroke',
  );

  final outline = _asMap(root['outline'], sourceName, 'outline');
  _requireKeys(
    outline,
    const ['surface', 'control', 'outlinedButton', 'disabled'],
    sourceName,
    'outline',
  );

  final tint = _asMap(root['tint'], sourceName, 'tint');
  _requireKeys(tint, const ['amount', 'night'], sourceName, 'tint');
  final nightTint = _asMap(tint['night'], sourceName, 'tint.night');
  _requireKeys(
    nightTint,
    const [
      'amount',
      'lift',
      'warmHueMin',
      'warmHueMax',
      'warmChromaMin',
      'warmHueFrom',
      'warmHueTo',
      'warmHueScale',
      'warmChromaDivisor',
      'warmPastelStrength',
      'warmPastelChroma',
      'warmChroma',
      'warmLightnessLift',
    ],
    sourceName,
    'tint.night',
  );

  final fonts = _asMap(root['fonts'], sourceName, 'fonts');
  _requireKeys(fonts, const ['defaultFamily'], sourceName, 'fonts');

  final roughnessMap = _asMap(root['roughness'], sourceName, 'roughness');
  _requireKeys(roughnessMap, _roughnessNames, sourceName, 'roughness');
  final roughnessPresets = <String, _RoughnessPreset>{};
  for (final name in _roughnessNames) {
    final path = 'roughness.$name';
    final item = _asMap(roughnessMap[name], sourceName, path);
    _requireKeys(
      item,
      const [
        'fontFamily',
        'roughness',
        'maxRandomnessOffset',
        'lineWobble',
        'pen',
      ],
      sourceName,
      path,
    );
    final pen = _asString(item['pen'], sourceName, '$path.pen');
    if (!const {'fineliner', 'ink', 'brush', 'uniform'}.contains(pen)) {
      throw FormatException(
        '$sourceName: $path.pen must be one of fineliner, ink, brush, '
        'uniform, got "$pen".',
      );
    }
    roughnessPresets[name] = _RoughnessPreset(
      fontFamily: _asString(item['fontFamily'], sourceName, '$path.fontFamily'),
      roughness: _asDouble(item['roughness'], sourceName, '$path.roughness'),
      maxRandomnessOffset: _asDouble(
        item['maxRandomnessOffset'],
        sourceName,
        '$path.maxRandomnessOffset',
      ),
      lineWobble: _asDouble(item['lineWobble'], sourceName, '$path.lineWobble'),
      pen: pen,
    );
  }

  final radii = _asMap(root['radii'], sourceName, 'radii');
  _requireKeys(
    radii,
    const ['button', 'card', 'input', 'checkbox', 'box'],
    sourceName,
    'radii',
  );

  final hachureGap = _asMap(root['hachureGap'], sourceName, 'hachureGap');
  _requireKeys(hachureGap, const ['card'], sourceName, 'hachureGap');
  final hachureGapCard = _asDouble(
    hachureGap['card'],
    sourceName,
    'hachureGap.card',
  );
  if (!(hachureGapCard > 0) || !hachureGapCard.isFinite) {
    throw FormatException(
      '$sourceName: hachureGap.card must be a positive number of pixels, '
      'got $hachureGapCard.',
    );
  }

  final choice = _asMap(root['choice'], sourceName, 'choice');
  _requireKeys(
    choice,
    const ['edgeContrast', 'edgeStep', 'smallTick'],
    sourceName,
    'choice',
  );

  final padding = _asMap(root['padding'], sourceName, 'padding');
  _requireKeys(padding, const ['ink', 'button'], sourceName, 'padding');
  final inkPadding = _asMap(padding['ink'], sourceName, 'padding.ink');
  _requireKeys(
    inkPadding,
    const ['horizontal', 'vertical'],
    sourceName,
    'padding.ink',
  );
  final buttonPadding = _asMap(padding['button'], sourceName, 'padding.button');
  _requireKeys(
    buttonPadding,
    const ['horizontal', 'vertical'],
    sourceName,
    'padding.button',
  );

  final motion = _asMap(root['motion'], sourceName, 'motion');
  _requireKeys(
    motion,
    const [
      'pressMs',
      'boilMs',
      'drawMs',
      'highlightMs',
      'entranceMs',
      'staggerMs',
    ],
    sourceName,
    'motion',
  );

  return _Tokens(
    swatches: swatches,
    colorways: colorways,
    strokeBase: _asDouble(stroke['base'], sourceName, 'stroke.base'),
    penSurface: _asDouble(stroke['surface'], sourceName, 'stroke.surface'),
    penControl: _asDouble(stroke['control'], sourceName, 'stroke.control'),
    penEmphasis: _asDouble(stroke['emphasis'], sourceName, 'stroke.emphasis'),
    outlineSurface: _asDouble(
      outline['surface'],
      sourceName,
      'outline.surface',
    ),
    outlineControl: _asDouble(
      outline['control'],
      sourceName,
      'outline.control',
    ),
    outlineOutlinedButton: _asDouble(
      outline['outlinedButton'],
      sourceName,
      'outline.outlinedButton',
    ),
    outlineDisabled: _asDouble(
      outline['disabled'],
      sourceName,
      'outline.disabled',
    ),
    tintAmount: _asDouble(tint['amount'], sourceName, 'tint.amount'),
    nightTintAmount: _asDouble(
      nightTint['amount'],
      sourceName,
      'tint.night.amount',
    ),
    nightTintLift: _asDouble(nightTint['lift'], sourceName, 'tint.night.lift'),
    warmHueMin: _asDouble(
      nightTint['warmHueMin'],
      sourceName,
      'tint.night.warmHueMin',
    ),
    warmHueMax: _asDouble(
      nightTint['warmHueMax'],
      sourceName,
      'tint.night.warmHueMax',
    ),
    warmChromaMin: _asDouble(
      nightTint['warmChromaMin'],
      sourceName,
      'tint.night.warmChromaMin',
    ),
    warmHueFrom: _asDouble(
      nightTint['warmHueFrom'],
      sourceName,
      'tint.night.warmHueFrom',
    ),
    warmHueTo: _asDouble(
      nightTint['warmHueTo'],
      sourceName,
      'tint.night.warmHueTo',
    ),
    warmHueScale: _asDouble(
      nightTint['warmHueScale'],
      sourceName,
      'tint.night.warmHueScale',
    ),
    warmChromaDivisor: _asDouble(
      nightTint['warmChromaDivisor'],
      sourceName,
      'tint.night.warmChromaDivisor',
    ),
    warmPastelStrength: _asDouble(
      nightTint['warmPastelStrength'],
      sourceName,
      'tint.night.warmPastelStrength',
    ),
    warmPastelChroma: _asDouble(
      nightTint['warmPastelChroma'],
      sourceName,
      'tint.night.warmPastelChroma',
    ),
    warmChroma: _asDouble(
      nightTint['warmChroma'],
      sourceName,
      'tint.night.warmChroma',
    ),
    warmLightnessLift: _asDouble(
      nightTint['warmLightnessLift'],
      sourceName,
      'tint.night.warmLightnessLift',
    ),
    defaultFontFamily: _asString(
      fonts['defaultFamily'],
      sourceName,
      'fonts.defaultFamily',
    ),
    roughness: roughnessPresets,
    radiusButton: _asDouble(radii['button'], sourceName, 'radii.button'),
    radiusCard: _asDouble(radii['card'], sourceName, 'radii.card'),
    radiusInput: _asDouble(radii['input'], sourceName, 'radii.input'),
    radiusCheckbox: _asDouble(radii['checkbox'], sourceName, 'radii.checkbox'),
    radiusBox: _asDouble(radii['box'], sourceName, 'radii.box'),
    hachureGapCard: hachureGapCard,
    choiceEdgeContrast: _asDouble(
      choice['edgeContrast'],
      sourceName,
      'choice.edgeContrast',
    ),
    choiceEdgeStep: _asDouble(
      choice['edgeStep'],
      sourceName,
      'choice.edgeStep',
    ),
    choiceSmallTick: _asDouble(
      choice['smallTick'],
      sourceName,
      'choice.smallTick',
    ),
    inkPaddingHorizontal: _asDouble(
      inkPadding['horizontal'],
      sourceName,
      'padding.ink.horizontal',
    ),
    inkPaddingVertical: _asDouble(
      inkPadding['vertical'],
      sourceName,
      'padding.ink.vertical',
    ),
    buttonPaddingHorizontal: _asDouble(
      buttonPadding['horizontal'],
      sourceName,
      'padding.button.horizontal',
    ),
    buttonPaddingVertical: _asDouble(
      buttonPadding['vertical'],
      sourceName,
      'padding.button.vertical',
    ),
    motionPressMs: _asInt(motion['pressMs'], sourceName, 'motion.pressMs'),
    motionBoilMs: _asInt(motion['boilMs'], sourceName, 'motion.boilMs'),
    motionDrawMs: _asInt(motion['drawMs'], sourceName, 'motion.drawMs'),
    motionHighlightMs: _asInt(
      motion['highlightMs'],
      sourceName,
      'motion.highlightMs',
    ),
    motionEntranceMs: _asInt(
      motion['entranceMs'],
      sourceName,
      'motion.entranceMs',
    ),
    motionStaggerMs: _asInt(
      motion['staggerMs'],
      sourceName,
      'motion.staggerMs',
    ),
  );
}

Map<String, Object?> _asMap(Object? value, String source, String path) {
  if (value is! Map<String, Object?>) {
    final name = path.isEmpty ? 'root' : path;
    throw FormatException('$source: $name must be an object.');
  }
  return value;
}

void _requireKeys(
  Map<String, Object?> map,
  List<String> required,
  String source,
  String path, {
  List<String> optional = const [],
}) {
  final prefix = path.isEmpty ? '' : '$path.';
  final allowed = {...required, ...optional};
  for (final key in required) {
    if (!map.containsKey(key)) {
      throw FormatException('$source: missing key "$prefix$key".');
    }
  }
  for (final key in map.keys) {
    if (!allowed.contains(key)) {
      throw FormatException('$source: unknown key "$prefix$key".');
    }
  }
}

String _asString(Object? value, String source, String path) {
  if (value is! String) {
    throw FormatException('$source: $path must be a string.');
  }
  return value;
}

double _asDouble(Object? value, String source, String path) {
  if (value is! num || !value.isFinite) {
    throw FormatException('$source: $path must be a finite number.');
  }
  return value.toDouble();
}

int _asInt(Object? value, String source, String path) {
  if (value is! int) {
    throw FormatException('$source: $path must be an integer.');
  }
  return value;
}

String _join(String root, String relative) {
  final separator = Platform.pathSeparator;
  return '$root$separator${relative.replaceAll('/', separator)}';
}

String _capitalize(String value) =>
    '${value[0].toUpperCase()}${value.substring(1)}';

String _upperSnake(String value) => value
    .replaceAllMapped(RegExp('[A-Z]'), (match) => '_${match.group(0)}')
    .toUpperCase();

String _colorConst(String swatch) => 'kSkribbleColor${_capitalize(swatch)}';

String _dartDouble(double value) => value.toString();

String _cssNumber(double value) {
  final rounded = double.parse(value.toStringAsFixed(6));
  if (rounded == rounded.roundToDouble()) return rounded.toInt().toString();
  return rounded.toString();
}

String _cssPercent(double fraction) =>
    '${_cssNumber(double.parse((fraction * 100).toStringAsFixed(6)))}%';

String _cssDuration(int milliseconds) {
  if (milliseconds < 100) return '${milliseconds}ms';
  return '${_cssNumber(milliseconds / 1000)}s';
}

String _renderFlutterTokens(_Tokens tokens) {
  final out = StringBuffer()
    ..writeln('// GENERATED CODE - DO NOT MODIFY BY HAND.')
    ..writeln(
      '// Generated from $designTokensSourcePath by tool/sync_design_tokens.dart.',
    )
    ..writeln('// Do not edit it directly; run the generator instead.')
    ..writeln()
    ..writeln("import 'package:skribble_rough/skribble_rough.dart';");

  void number(String name, double value) {
    out.writeln('const double $name = ${_dartDouble(value)};');
  }

  void integer(String name, int value) {
    out.writeln('const int $name = $value;');
  }

  void section(String title) {
    out
      ..writeln()
      ..writeln('// $title');
  }

  section('Swatches, as opaque ARGB values.');
  for (final name in _swatchNames) {
    final swatch = tokens.swatches[name]!;
    out.writeln('const int ${_colorConst(name)} = ${_argb(swatch.hex)};');
  }

  section('Colorway roles.');
  for (final name in _colorwayNames) {
    final colorway = tokens.colorways[name]!;
    final prefix = 'kSkribbleColorway${_capitalize(name)}';
    out
      ..writeln(
        'const int ${prefix}Marker = '
        '${_colorConst(colorway.marker)};',
      )
      ..writeln(
        'const int ${prefix}Accent = '
        '${_colorConst(colorway.accent)};',
      )
      ..writeln(
        'const int ${prefix}Active = '
        '${_colorConst(colorway.active)};',
      );
    for (var i = 0; i < colorway.washes.length; i++) {
      out.writeln(
        'const int ${prefix}Wash${i + 1} = '
        '${_colorConst(colorway.washes[i])};',
      );
    }
    final dark = colorway.dark;
    if (dark != null) {
      if (dark.marker != null) {
        out.writeln(
          'const int ${prefix}DarkMarker = '
          '${_colorConst(dark.marker!)};',
        );
      }
      if (dark.accent != null) {
        out.writeln(
          'const int ${prefix}DarkAccent = '
          '${_colorConst(dark.accent!)};',
        );
      }
      if (dark.active != null) {
        out.writeln(
          'const int ${prefix}DarkActive = '
          '${_colorConst(dark.active!)};',
        );
      }
      final darkWashes = dark.washes;
      if (darkWashes != null) {
        for (var i = 0; i < darkWashes.length; i++) {
          out.writeln(
            'const int ${prefix}DarkWash${i + 1} = '
            '${_colorConst(darkWashes[i])};',
          );
        }
      }
    }
  }

  section('Stroke widths and pen role factors.');
  number('kSkribbleStrokeBase', tokens.strokeBase);
  number('kSkribblePenSurface', tokens.penSurface);
  number('kSkribblePenControl', tokens.penControl);
  number('kSkribblePenEmphasis', tokens.penEmphasis);

  section('Outline softening weights.');
  number('kSkribbleOutlineSurface', tokens.outlineSurface);
  number('kSkribbleOutlineControl', tokens.outlineControl);
  number('kSkribbleOutlineOutlinedButton', tokens.outlineOutlinedButton);
  number('kSkribbleOutlineDisabled', tokens.outlineDisabled);

  section('Tint amounts and night-tint parameters.');
  number('kSkribbleTintAmount', tokens.tintAmount);
  number('kSkribbleNightTintAmount', tokens.nightTintAmount);
  number('kSkribbleNightTintLift', tokens.nightTintLift);
  number('kSkribbleNightTintWarmHueMin', tokens.warmHueMin);
  number('kSkribbleNightTintWarmHueMax', tokens.warmHueMax);
  number('kSkribbleNightTintWarmChromaMin', tokens.warmChromaMin);
  number('kSkribbleNightTintWarmHueFrom', tokens.warmHueFrom);
  number('kSkribbleNightTintWarmHueTo', tokens.warmHueTo);
  number('kSkribbleNightTintWarmHueScale', tokens.warmHueScale);
  number('kSkribbleNightTintWarmChromaDivisor', tokens.warmChromaDivisor);
  number('kSkribbleNightTintWarmPastelStrength', tokens.warmPastelStrength);
  number('kSkribbleNightTintWarmPastelChroma', tokens.warmPastelChroma);
  number('kSkribbleNightTintWarmChroma', tokens.warmChroma);
  number('kSkribbleNightTintWarmLightnessLift', tokens.warmLightnessLift);

  section('Roughness presets.');
  for (final name in _roughnessNames) {
    final preset = tokens.roughness[name]!;
    final prefix = 'kSkribbleRoughness${_capitalize(name)}';
    out
      ..writeln(
        'const String ${prefix}FontFamily = '
        "'${preset.fontFamily}';",
      )
      ..writeln(
        'const double ${prefix}Amplitude = '
        '${_dartDouble(preset.roughness)};',
      )
      ..writeln(
        'const double ${prefix}Offset = '
        '${_dartDouble(preset.maxRandomnessOffset)};',
      )
      ..writeln(
        'const double ${prefix}LineWobble = '
        '${_dartDouble(preset.lineWobble)};',
      )
      ..writeln('const RoughPen ${prefix}Pen = RoughPen.${preset.pen};');
  }

  section('Default font family.');
  out.writeln(
    "const String kSkribbleFontFamily = '${tokens.defaultFontFamily}';",
  );

  section('Corner radii.');
  number('kSkribbleRadiusButton', tokens.radiusButton);
  number('kSkribbleRadiusCard', tokens.radiusCard);
  number('kSkribbleRadiusInput', tokens.radiusInput);
  number('kSkribbleRadiusCheckbox', tokens.radiusCheckbox);
  number('kSkribbleRadiusBox', tokens.radiusBox);

  section('Hachure gaps, in logical pixels.');
  number('kSkribbleHachureGapCard', tokens.hachureGapCard);

  section('The edges and ticks of checkboxes and radios.');
  number('kSkribbleChoiceEdgeContrast', tokens.choiceEdgeContrast);
  number('kSkribbleChoiceEdgeStep', tokens.choiceEdgeStep);
  number('kSkribbleChoiceSmallTick', tokens.choiceSmallTick);

  section('Ink and button padding.');
  number('kSkribbleInkPaddingHorizontal', tokens.inkPaddingHorizontal);
  number('kSkribbleInkPaddingVertical', tokens.inkPaddingVertical);
  number('kSkribbleButtonPaddingHorizontal', tokens.buttonPaddingHorizontal);
  number('kSkribbleButtonPaddingVertical', tokens.buttonPaddingVertical);

  section('Motion durations, in milliseconds.');
  integer('kSkribbleMotionPressMs', tokens.motionPressMs);
  integer('kSkribbleMotionBoilMs', tokens.motionBoilMs);
  integer('kSkribbleMotionDrawMs', tokens.motionDrawMs);
  integer('kSkribbleMotionHighlightMs', tokens.motionHighlightMs);
  integer('kSkribbleMotionEntranceMs', tokens.motionEntranceMs);
  integer('kSkribbleMotionStaggerMs', tokens.motionStaggerMs);

  return out.toString();
}

String _renderJasprTokens(_Tokens tokens) {
  final sunny = tokens.colorways['sunny']!;
  String hex(String swatch) => tokens.swatches[swatch]!.hex;
  String p3(String swatch, String path) {
    final value = tokens.swatches[swatch]!.p3;
    if (value == null) {
      throw FormatException(
        '$designTokensSourcePath: $path needs a p3 oklch value for '
        'swatch "$swatch" to keep the stylesheet byte-stable.',
      );
    }
    return value;
  }

  final out = StringBuffer()
    ..writeln('// GENERATED CODE - DO NOT MODIFY BY HAND.')
    ..writeln(
      '// Generated from $designTokensSourcePath by tool/sync_design_tokens.dart.',
    )
    ..writeln('// Do not edit it directly; run the generator instead.');

  void string(String name, String value) {
    out.writeln("const String $name = '$value';");
  }

  void number(String name, double value) {
    out.writeln('const double $name = ${_dartDouble(value)};');
  }

  void section(String title) {
    out
      ..writeln()
      ..writeln('// $title');
  }

  section('Notebook swatches and the sunny colourway.');
  string('kSkribbleInk', hex('ink'));
  string('kSkribbleMutedInk', hex('mutedInk'));
  string('kSkribbleMutedPaper', hex('mutedPaper'));
  string('kSkribblePaper', hex('paper'));
  string('kSkribbleNight', hex('night'));
  string('kSkribbleAccent', hex(sunny.accent));
  string('kSkribbleMarker', hex(sunny.marker));
  string('kSkribbleActive', hex(sunny.active));
  for (var i = 0; i < sunny.washes.length; i++) {
    string('kSkribbleWash${i + 1}', hex(sunny.washes[i]));
  }

  section('Display P3 upgrades for the sunny colourway.');
  string('kSkribbleAccentP3', p3(sunny.accent, 'colorways.sunny.accent'));
  string('kSkribbleMarkerP3', p3(sunny.marker, 'colorways.sunny.marker'));
  string('kSkribbleActiveP3', p3(sunny.active, 'colorways.sunny.active'));
  for (var i = 0; i < sunny.washes.length; i++) {
    string(
      'kSkribbleWash${i + 1}P3',
      p3(sunny.washes[i], 'colorways.sunny.washes[$i]'),
    );
  }

  section('Night tints computed from the sunny washes.');
  final night = tokens.swatches['night']!.argb;
  for (var i = 0; i < sunny.washes.length; i++) {
    final wash = tokens.swatches[sunny.washes[i]]!.argb;
    final tint = _nightTint(wash, night, tokens);
    string(
      'kSkribbleNightTint${i + 1}',
      '#${(tint & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}',
    );
  }

  section('Tint amounts, pen roles and outline weights.');
  string('kSkribbleTintAmount', _cssPercent(tokens.tintAmount));
  string('kSkribbleNightTintAmount', _cssPercent(tokens.nightTintAmount));
  string('kSkribbleNightTintLift', _cssNumber(tokens.nightTintLift));
  string('kSkribbleStrokeWidthCss', '${_cssNumber(tokens.strokeBase)}px');
  number('kSkribbleStrokeWidth', tokens.strokeBase);
  number('kSkribblePenSurface', tokens.penSurface);
  number('kSkribblePenControl', tokens.penControl);
  string('kSkribbleOutlineSurface', _cssPercent(tokens.outlineSurface));
  string(
    'kSkribbleOutlineOutlinedButton',
    _cssPercent(tokens.outlineOutlinedButton),
  );
  string('kSkribbleOutlineDisabled', _cssPercent(tokens.outlineDisabled));

  section('Roughness and lettering.');
  number(
    'kSkribbleRoughnessPlayfulAmplitude',
    tokens.roughness['playful']!.roughness,
  );
  number(
    'kSkribbleRoughnessPlayfulOffset',
    tokens.roughness['playful']!.maxRandomnessOffset,
  );
  number(
    'kSkribbleRoughnessPlayfulLineWobble',
    tokens.roughness['playful']!.lineWobble,
  );
  string('kSkribbleFontFamily', tokens.defaultFontFamily);

  section('Corner radii.');
  number('kSkribbleRadiusButton', tokens.radiusButton);
  number('kSkribbleRadiusCard', tokens.radiusCard);
  number('kSkribbleRadiusBox', tokens.radiusBox);

  section('Hachure gaps, in nominal canvas units.');
  number('kSkribbleHachureGapCard', tokens.hachureGapCard);

  section('Motion durations.');
  string('kSkribbleDurationBoil', _cssDuration(tokens.motionBoilMs));
  string('kSkribbleDurationDraw', _cssDuration(tokens.motionDrawMs));
  string('kSkribbleDurationHighlight', _cssDuration(tokens.motionHighlightMs));
  string('kSkribbleDurationEntrance', _cssDuration(tokens.motionEntranceMs));
  string('kSkribbleDurationStagger', _cssDuration(tokens.motionStaggerMs));

  return out.toString();
}

String _renderRustTokens(_Tokens tokens) {
  final out = StringBuffer()
    ..writeln('//! Generated from `$designTokensSourcePath` by')
    ..writeln('//! `tool/sync_design_tokens.dart`. Do not edit by hand.');

  void number(String name, String type, double value) {
    out.writeln('pub const $name: $type = ${_dartDouble(value)};');
  }

  void section(String title) {
    out
      ..writeln()
      ..writeln('// $title');
  }

  section('Stroke width, pen role factors, and roughness.');
  number('STROKE_WIDTH', 'f32', tokens.strokeBase);
  number('PEN_SURFACE', 'f32', tokens.penSurface);
  number('PEN_CONTROL', 'f32', tokens.penControl);
  number('ROUGHNESS', 'f64', tokens.roughness['playful']!.roughness);

  section('Outline softening weights.');
  number('OUTLINE_SURFACE', 'f64', tokens.outlineSurface);
  number('OUTLINE_CONTROL', 'f64', tokens.outlineControl);
  number('OUTLINE_OUTLINED_BUTTON', 'f64', tokens.outlineOutlinedButton);
  number('OUTLINE_DISABLED', 'f64', tokens.outlineDisabled);

  section('Tint amounts and night-tint parameters.');
  number('TINT_AMOUNT', 'f64', tokens.tintAmount);
  number('NIGHT_TINT_AMOUNT', 'f64', tokens.nightTintAmount);
  number('NIGHT_TINT_LIFT', 'f64', tokens.nightTintLift);
  number('NIGHT_TINT_WARM_HUE_MIN', 'f64', tokens.warmHueMin);
  number('NIGHT_TINT_WARM_HUE_MAX', 'f64', tokens.warmHueMax);
  number('NIGHT_TINT_WARM_CHROMA_MIN', 'f64', tokens.warmChromaMin);
  number('NIGHT_TINT_WARM_HUE_FROM', 'f64', tokens.warmHueFrom);
  number('NIGHT_TINT_WARM_HUE_TO', 'f64', tokens.warmHueTo);
  number('NIGHT_TINT_WARM_HUE_SCALE', 'f64', tokens.warmHueScale);
  number('NIGHT_TINT_WARM_CHROMA_DIVISOR', 'f64', tokens.warmChromaDivisor);
  number('NIGHT_TINT_WARM_PASTEL_STRENGTH', 'f64', tokens.warmPastelStrength);
  number('NIGHT_TINT_WARM_PASTEL_CHROMA', 'f64', tokens.warmPastelChroma);
  number('NIGHT_TINT_WARM_CHROMA', 'f64', tokens.warmChroma);
  number('NIGHT_TINT_WARM_LIGHTNESS_LIFT', 'f64', tokens.warmLightnessLift);

  section('Corner radii.');
  number('RADIUS_BUTTON', 'f64', tokens.radiusButton);
  number('RADIUS_CARD', 'f64', tokens.radiusCard);
  number('RADIUS_INPUT', 'f64', tokens.radiusInput);
  number('RADIUS_CHECKBOX', 'f64', tokens.radiusCheckbox);
  number('RADIUS_BOX', 'f64', tokens.radiusBox);

  section('Hachure gaps, in nominal canvas units.');
  number('HACHURE_GAP_CARD', 'f64', tokens.hachureGapCard);

  section('The edges and ticks of checkboxes and radios.');
  number('CHOICE_EDGE_CONTRAST', 'f64', tokens.choiceEdgeContrast);
  number('CHOICE_EDGE_STEP', 'f64', tokens.choiceEdgeStep);
  number('CHOICE_SMALL_TICK', 'f64', tokens.choiceSmallTick);

  section('Swatches.');
  for (final name in _rustSwatchNames) {
    final swatch = tokens.swatches[name]!;
    out.writeln(
      'pub const SWATCH_${_upperSnake(name)}: u32 = '
      '${_rustHex(swatch.hex)};',
    );
  }

  section('Colorway roles.');
  for (final name in _colorwayNames) {
    final colorway = tokens.colorways[name]!;
    final prefix = 'COLORWAY_${_upperSnake(name)}';
    String swatchConst(String swatch) => 'SWATCH_${_upperSnake(swatch)}';
    out
      ..writeln(
        'pub const ${prefix}_MARKER_LIGHT: u32 = '
        '${swatchConst(colorway.markerFor(darkMode: false))};',
      )
      ..writeln(
        'pub const ${prefix}_MARKER_DARK: u32 = '
        '${swatchConst(colorway.markerFor(darkMode: true))};',
      )
      ..writeln(
        'pub const ${prefix}_ACCENT_LIGHT: u32 = '
        '${swatchConst(colorway.accentFor(darkMode: false))};',
      )
      ..writeln(
        'pub const ${prefix}_ACCENT_DARK: u32 = '
        '${swatchConst(colorway.accentFor(darkMode: true))};',
      )
      ..writeln(
        'pub const ${prefix}_ACTIVE_LIGHT: u32 = '
        '${swatchConst(colorway.activeFor(darkMode: false))};',
      )
      ..writeln(
        'pub const ${prefix}_ACTIVE_DARK: u32 = '
        '${swatchConst(colorway.activeFor(darkMode: true))};',
      );
    for (final darkMode in [false, true]) {
      final suffix = darkMode ? 'DARK' : 'LIGHT';
      final washes = colorway.washesFor(darkMode: darkMode);
      final values = washes.map(swatchConst).join(', ');
      final declaration =
          'pub const ${prefix}_WASHES_$suffix: [u32; ${washes.length}] = '
          '[$values];';
      if (declaration.length <= 100) {
        out.writeln(declaration);
      } else if ('[$values]'.length <= 60) {
        out
          ..writeln(
            'pub const ${prefix}_WASHES_$suffix: [u32; ${washes.length}] =',
          )
          ..writeln('\t[$values];');
      } else {
        out.writeln(
          'pub const ${prefix}_WASHES_$suffix: [u32; ${washes.length}] = [',
        );
        for (final wash in washes) {
          out.writeln('\t${swatchConst(wash)},');
        }
        out.writeln('];');
      }
    }
  }

  return out.toString();
}

String _renderJsTokens(_Tokens tokens) {
  final out = StringBuffer()
    ..writeln('// Generated from $designTokensSourcePath by')
    ..writeln('// tool/sync_design_tokens.dart. Do not edit by hand.');

  void constant(String doc, String name, Map<String, Object> values) {
    out
      ..writeln()
      ..writeln('/** $doc */')
      ..writeln('export const $name = {');
    for (final MapEntry(:key, :value) in values.entries) {
      out.writeln(
        '  $key: ${switch (value) {
          final double number => _formatNumber(number),
          _ => value,
        }},',
      );
    }
    out.writeln('} as const;');
  }

  constant(
    'The full pen, and what a surface and a control take of it.',
    'pen',
    {
      'full': tokens.strokeBase,
      'surface': tokens.penSurface,
      'control': tokens.penControl,
    },
  );
  constant('How much ink each softened outline keeps.', 'outline', {
    'surface': tokens.outlineSurface,
    'control': tokens.outlineControl,
    'outlinedButton': tokens.outlineOutlinedButton,
    'disabled': tokens.outlineDisabled,
  });
  constant('How a large surface takes a tint, by day and by night.', 'tint', {
    'amount': tokens.tintAmount,
    'nightAmount': tokens.nightTintAmount,
    'nightLift': tokens.nightTintLift,
    'warmHueMin': tokens.warmHueMin,
    'warmHueMax': tokens.warmHueMax,
    'warmChromaMin': tokens.warmChromaMin,
    'warmHueFrom': tokens.warmHueFrom,
    'warmHueTo': tokens.warmHueTo,
    'warmHueScale': tokens.warmHueScale,
    'warmChromaDivisor': tokens.warmChromaDivisor,
    'warmPastelStrength': tokens.warmPastelStrength,
    'warmPastelChroma': tokens.warmPastelChroma,
    'warmChroma': tokens.warmChroma,
    'warmLightnessLift': tokens.warmLightnessLift,
  });
  constant('Corner radii, in pixels.', 'radii', {
    'button': tokens.radiusButton,
    'card': tokens.radiusCard,
    'input': tokens.radiusInput,
    'checkbox': tokens.radiusCheckbox,
    'box': tokens.radiusBox,
  });
  constant("skribble's named colours.", 'palette', {
    for (final name in _swatchNames)
      name: '"${tokens.swatches[name]!.hex.toLowerCase()}"',
  });

  String role(String name) => 'palette.$name';
  out
    ..writeln()
    ..writeln('/** The roles each colourway gives those colours. */')
    ..writeln('export const colorways = {');
  for (final name in _colorwayNames) {
    final colorway = tokens.colorways[name]!;
    out.writeln('  $name: {');
    for (final (appearance, darkMode) in const [
      ('light', false),
      ('dark', true),
    ]) {
      out
        ..writeln('    $appearance: {')
        ..writeln(
          '      marker: ${role(colorway.markerFor(darkMode: darkMode))},',
        )
        ..writeln(
          '      accent: ${role(colorway.accentFor(darkMode: darkMode))},',
        )
        ..writeln(
          '      active: ${role(colorway.activeFor(darkMode: darkMode))},',
        )
        ..writeln('      washes: [');
      for (final wash in colorway.washesFor(darkMode: darkMode)) {
        out.writeln('        ${role(wash)},');
      }
      out
        ..writeln('      ],')
        ..writeln('    },');
    }
    out.writeln('  },');
  }
  out.writeln('} as const;');

  return out.toString();
}

String _formatNumber(double value) =>
    value == value.roundToDouble() ? '${value.toInt()}' : '$value';

String _rustHex(String hex) {
  final digits = hex.substring(1).toLowerCase();
  return '0x${digits.substring(0, 2)}_${digits.substring(2)}';
}

String _argb(String hex) => '0xFF${hex.substring(1).toUpperCase()}';

final _p3Pattern = RegExp(
  r'^oklch\(\s*([0-9]+(?:\.[0-9]+)?)%\s+([0-9]+(?:\.[0-9]+)?)\s+'
  r'([0-9]+(?:\.[0-9]+)?)\s*\)$',
);

void _validateP3(String source, String name, String hex, String p3) {
  final match = _p3Pattern.firstMatch(p3);
  if (match == null) {
    throw FormatException(
      '$source: swatches.$name.p3 must be an oklch(L% C H) colour, '
      'got "$p3".',
    );
  }
  final p3Lightness = double.parse(match.group(1)!);
  final p3Chroma = double.parse(match.group(2)!);
  final p3Hue = double.parse(match.group(3)!);
  final (hexLightness, hexChroma, hexHue) = _hexOklch(hex);
  if ((p3Lightness - hexLightness).abs() > 1 ||
      _hueDistance(hexHue, p3Hue) > 1.5 ||
      p3Chroma < hexChroma - 0.005) {
    final lightness = _formatOklch(hexLightness, 1);
    final chroma = _formatOklch(hexChroma, 3);
    final hue = _formatOklchHue(hexHue, 1);
    final chromaFloor = _formatOklch(hexChroma - 0.005, 3);
    throw FormatException(
      '$source: swatches.$name.p3 "$p3" does not match '
      'swatches.$name.hex "$hex": expected lightness $lightness% and hue '
      '$hue° (hex OKLCH is $lightness% $chroma $hue°); p3 chroma may not '
      'go below $chromaFloor.',
    );
  }
}

(double, double, double) _hexOklch(String hex) {
  final argb = 0xFF000000 | int.parse(hex.substring(1), radix: 16);
  final (lightness, a, b) = _toOklab(argb);
  return (
    lightness * 100,
    math.sqrt(a * a + b * b),
    (math.atan2(b, a) * 180 / math.pi) % 360,
  );
}

double _hueDistance(double a, double b) {
  final difference = (a - b).abs() % 360;
  return difference > 180 ? 360 - difference : difference;
}

String _formatOklch(double value, int digits) => value.toStringAsFixed(digits);

String _formatOklchHue(double hue, int digits) {
  final text = (hue % 360).toStringAsFixed(digits);
  final full = 360.toStringAsFixed(digits);
  return text == full ? 0.0.toStringAsFixed(digits) : text;
}

int _nightTint(int wash, int night, _Tokens tokens) {
  final amount = tokens.nightTintAmount;
  final t = amount.clamp(0.0, 1.0);
  if (t == 0) return night;
  final a = _toOklab(wash);
  final b = _toOklab(night);
  final lightness = b.$1 + (a.$1 - b.$1) * t;
  final washChroma = math.sqrt(a.$2 * a.$2 + a.$3 * a.$3);
  final washHue = (math.atan2(a.$3, a.$2) * 180 / math.pi) % 360;
  if (washHue >= tokens.warmHueMin &&
      washHue <= tokens.warmHueMax &&
      washChroma > tokens.warmChromaMin) {
    final hue =
        (tokens.warmHueTo -
            math.max(0, washHue - tokens.warmHueFrom) * tokens.warmHueScale) *
        math.pi /
        180;
    final strength =
        math.max(
          math.min(1, washChroma / tokens.warmChromaDivisor),
          tokens.warmPastelStrength *
              math.min(1, washChroma / tokens.warmPastelChroma),
        ) *
        math.min(1, t / tokens.nightTintAmount);
    final chroma = tokens.warmChroma * strength;
    return _fromOklab(
      lightness + tokens.warmLightnessLift * strength,
      chroma * math.cos(hue),
      chroma * math.sin(hue),
    );
  }
  return _fromOklab(
    lightness,
    (b.$2 + (a.$2 - b.$2) * t) * tokens.nightTintLift,
    (b.$3 + (a.$3 - b.$3) * t) * tokens.nightTintLift,
  );
}

double _toLinear(double c) =>
    c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

double _toGamma(double c) {
  final v = c <= 0.0031308 ? 12.92 * c : 1.055 * math.pow(c, 1 / 2.4) - 0.055;
  return v.clamp(0.0, 1.0);
}

double _cbrt(double x) =>
    x < 0 ? -math.pow(-x, 1 / 3).toDouble() : math.pow(x, 1 / 3).toDouble();

(double, double, double) _toOklab(int argb) {
  final r = _toLinear(((argb >> 16) & 0xFF) / 255);
  final g = _toLinear(((argb >> 8) & 0xFF) / 255);
  final b = _toLinear((argb & 0xFF) / 255);
  final l = _cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  final m = _cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  final s = _cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  return (
    0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
    1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
    0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
  );
}

int _fromOklab(double lightness, double a, double b) {
  final l = math.pow(lightness + 0.3963377774 * a + 0.2158037573 * b, 3);
  final m = math.pow(lightness - 0.1055613458 * a - 0.0638541728 * b, 3);
  final s = math.pow(lightness - 0.0894841775 * a - 1.2914855480 * b, 3);
  int channel(double value) => (value * 255).round();
  final r = channel(
    _toGamma(4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s),
  );
  final g = channel(
    _toGamma(-1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s),
  );
  final bChannel = channel(
    _toGamma(-0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s),
  );
  return 0xFF000000 | (r << 16) | (g << 8) | bChannel;
}

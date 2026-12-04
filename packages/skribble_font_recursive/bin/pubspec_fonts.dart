// Prints the `flutter: fonts:` entries an app adds to its pubspec to use the
// Recursive faces it names.
//
//     dart run skribble_font_recursive:pubspec_fonts --font casual --level playful
import 'dart:io';

import 'package:skribble_font_recursive/skribble_font_recursive.dart';

const _usage = '''
Prints the pubspec `fonts:` entries for the skribble Recursive faces an app uses.

Usage: dart run skribble_font_recursive:pubspec_fonts [options]

  --font <name>     casual, linear, or mono. Repeat for more. Default: casual.
  --level <name>    gentle, playful, or expressive. Repeat for more.
                    Default: playful, the theme's default level.
  --weight <n>      300 to 900 in steps of 100. Repeat for more.
                    Default: 400, 500, 600, 700, the weights skribble's
                    widgets use.
  --italic          Add the italic of every chosen weight.
  --variable        Add the variable font for each level.
  --all             Every face in the package (about 57 MiB).
  -h, --help        Show this help.

Paste the output under `flutter:` in your app's pubspec.yaml.''';

void main(List<String> arguments) {
  try {
    stdout.write(pubspecFontsFor(arguments));
  } on FormatException catch (error) {
    stderr
      ..writeln(error.message)
      ..writeln()
      ..writeln(_usage);
    exitCode = 64;
  }
}

/// The pubspec entries [arguments] ask for, or the usage text for `--help`.
String pubspecFontsFor(List<String> arguments) {
  final fonts = <RecursiveFont>{};
  final levels = <RecursiveLevel>{};
  final weights = <int>{};
  var italic = false;
  var variable = false;
  var all = false;

  for (var index = 0; index < arguments.length; index++) {
    final argument = arguments[index];
    String value() {
      if (index + 1 >= arguments.length) {
        throw FormatException('$argument needs a value.');
      }

      return arguments[++index];
    }

    switch (argument) {
      case '-h' || '--help':
        return '$_usage\n';
      case '--font':
        fonts.add(_named(RecursiveFont.values, value(), argument));
      case '--level':
        levels.add(_named(RecursiveLevel.values, value(), argument));
      case '--weight':
        final text = value();
        final weight = int.tryParse(text);
        if (weight == null || !recursiveWeights.contains(weight)) {
          throw FormatException(
            'Unknown weight $text. Use one of ${recursiveWeights.join(', ')}.',
          );
        }
        weights.add(weight);
      case '--italic':
        italic = true;
      case '--variable':
        variable = true;
      case '--all':
        all = true;
      default:
        throw FormatException('Unknown option $argument.');
    }
  }

  final faces = all
      ? skribbleRecursiveFaces
      : selectRecursiveFaces(
          fonts: fonts.isEmpty ? const [RecursiveFont.casual] : fonts,
          levels: levels.isEmpty ? const [RecursiveLevel.playful] : levels,
          weights: weights.isEmpty ? recursiveWidgetWeights : weights,
          italic: italic,
          variable: variable,
        );

  return recursivePubspecFonts(faces);
}

T _named<T extends Enum>(List<T> values, String name, String option) {
  for (final value in values) {
    if (value.name == name) return value;
  }

  throw FormatException(
    'Unknown $option $name. Use one of '
    '${values.map((value) => value.name).join(', ')}.',
  );
}

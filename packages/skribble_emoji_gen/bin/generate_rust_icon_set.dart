import 'dart:io';

import 'package:args/args.dart';

/// Writes a generated Dart icon catalog out again as a Rust module for
/// `skribble_core`, so Rust apps draw the same geometry as the Flutter
/// packages without parsing Dart themselves.
///
/// Reads the named constants of a catalog that `generate_iconify_set.dart`
/// wrote (`static const WiredSvgIconData house = ...`, each after a
/// "/// The `house` icon." comment) and emits one `pub const` [Icon] per
/// icon, a `by_name` lookup, and a sorted `NAMES` list.
///
/// ```bash
/// dart run packages/skribble_emoji_gen/bin/generate_rust_icon_set.dart \
///   --input packages/skribble_icons_lucide/lib/src/generated/lucide_icons.g.dart \
///   --output rust/core/src/icons/lucide.rs \
///   --set Lucide --license ISC --attribution-url https://lucide.dev
/// ```
Future<void> main(List<String> arguments) async {
  final parser = ArgParser()
    ..addOption('input', mandatory: true, help: 'Generated Dart catalog.')
    ..addOption('output', mandatory: true, help: 'Rust module to write.')
    ..addOption('set', mandatory: true, help: 'Display name of the set.')
    ..addOption('license', mandatory: true, help: 'SPDX identifier.')
    ..addOption('attribution-url', mandatory: true, help: 'Upstream URL.')
    ..addFlag(
      'check',
      negatable: false,
      help: 'Verify the committed module is current without writing it.',
    );
  final args = parser.parse(arguments);
  final input = File(args['input'] as String);
  final output = File(args['output'] as String);

  final icons = parseDartCatalog(input.readAsStringSync());
  final rendered = renderRustModule(
    icons,
    set: args['set'] as String,
    license: args['license'] as String,
    attributionUrl: args['attribution-url'] as String,
    source: input.path,
  );

  if (args['check'] as bool) {
    final current = output.existsSync() ? output.readAsStringSync() : '';
    if (current != rendered) {
      stderr.writeln('Stale Rust icon module: ${output.path}');
      exitCode = 1;
    } else {
      stdout.writeln('${output.path} up to date (${icons.length} icons).');
    }
    return;
  }

  output.parent.createSync(recursive: true);
  output.writeAsStringSync(rendered);
  stdout.writeln('Wrote ${icons.length} icons into ${output.path}.');
}

/// One path of a parsed icon.
class RustIconPath {
  /// A path with SVG [data], also [filled] under its stroke.
  const RustIconPath(this.data, {required this.filled});

  /// SVG path data.
  final String data;

  /// Whether the path is filled as well as stroked.
  final bool filled;
}

/// One icon parsed from a Dart catalog.
class RustIcon {
  /// An icon called [name] on a [width] by [height] grid.
  const RustIcon({
    required this.name,
    required this.width,
    required this.height,
    required this.strokeWidth,
    required this.paths,
  });

  /// The upstream name, such as `a-arrow-down`.
  final String name;

  /// Grid width.
  final String width;

  /// Grid height.
  final String height;

  /// Stroke width every path shares.
  final String strokeWidth;

  /// The paths, bottom first.
  final List<RustIconPath> paths;
}

final _iconPattern = RegExp(
  r"/// The `([^`]+)` icon\.\s+"
  r'static const WiredSvgIconData \S+ =\s+WiredSvgIconData\(\s+'
  r'width: ([\d.]+),\s+'
  r'height: ([\d.]+),\s+'
  r'primitives: <WiredSvgPrimitive>\[\s+'
  r'([\s\S]*?)'
  r'\],\s+'
  r'\);',
);

final _primitivePattern = RegExp(
  r'WiredSvgPrimitive\.(\w+)\(\s+'
  r"'([^']*)',"
  r'([\s\S]*?)'
  r'\),',
);

/// Parses every named icon constant in a generated Dart catalog.
///
/// Throws a [FormatException] on anything this emitter cannot carry over
/// faithfully: a primitive other than a path, an even-odd fill, a colour
/// other than `currentColor`, or paths with different stroke widths.
List<RustIcon> parseDartCatalog(String source) {
  final icons = <RustIcon>[];
  for (final match in _iconPattern.allMatches(source)) {
    final name = match.group(1)!;
    final paths = <RustIconPath>[];
    String? strokeWidth;
    for (final primitive in _primitivePattern.allMatches(match.group(4)!)) {
      final kind = primitive.group(1)!;
      final fields = primitive.group(3)!;
      if (kind != 'path') {
        throw FormatException('Icon "$name" has a $kind primitive.');
      }
      if (fields.contains('evenOdd')) {
        throw FormatException('Icon "$name" uses an even-odd fill.');
      }
      final colours = RegExp(r"(?:fill|stroke)Color: '([^']*)'")
          .allMatches(fields)
          .map((colour) => colour.group(1));
      if (colours.any((colour) => colour != 'currentColor')) {
        throw FormatException('Icon "$name" has a fixed colour.');
      }
      final width =
          RegExp(r'strokeWidth: ([\d.]+)').firstMatch(fields)?.group(1) ?? '1';
      if (strokeWidth != null && strokeWidth != width) {
        throw FormatException('Icon "$name" mixes stroke widths.');
      }
      strokeWidth = width;
      paths.add(
        RustIconPath(
          primitive.group(2)!,
          filled: fields.contains('fillColor:'),
        ),
      );
    }
    if (paths.isEmpty) throw FormatException('Icon "$name" has no paths.');
    icons.add(
      RustIcon(
        name: name,
        width: match.group(2)!,
        height: match.group(3)!,
        strokeWidth: strokeWidth!,
        paths: paths,
      ),
    );
  }
  if (icons.isEmpty) {
    throw const FormatException('Found no named icon constants.');
  }

  return icons;
}

/// Converts an icon [name] such as `arrow-down-0-1` into a Rust constant name
/// such as `ARROW_DOWN_0_1`. A name that would start with a digit gets a
/// leading `N` (`1password` becomes `N1PASSWORD`).
String rustConstName(String name) {
  final parts = name
      .split(RegExp('[^A-Za-z0-9]+'))
      .where((part) => part.isNotEmpty)
      .map((part) => part.toUpperCase());
  final joined = parts.join('_');
  if (joined.isEmpty) {
    throw ArgumentError.value(name, 'name', 'has no letters or digits');
  }

  return RegExp('^[0-9]').hasMatch(joined) ? 'N$joined' : joined;
}

String _float(String value) => value.contains('.') ? value : '$value.0';

String _rustString(String value) =>
    value.replaceAll(r'\', r'\\').replaceAll('"', r'\"');

/// Renders [icons] as a Rust module.
String renderRustModule(
  List<RustIcon> icons, {
  required String set,
  required String license,
  required String attributionUrl,
  required String source,
}) {
  final sorted = [...icons]..sort((a, b) => a.name.compareTo(b.name));
  final consts = <String, String>{};
  final owners = <String, String>{};
  for (final icon in sorted) {
    final constName = rustConstName(icon.name);
    final owner = owners[constName];
    if (owner != null) {
      throw StateError(
        'Icons "$owner" and "${icon.name}" both become "$constName".',
      );
    }
    owners[constName] = icon.name;
    consts[icon.name] = constName;
  }

  final buffer = StringBuffer()
    ..writeln('//! The $set icons, ${sorted.length} names, as hand-drawn path')
    ..writeln('//! data on their own grid.')
    ..writeln('//!')
    ..writeln('//! Each constant is the icon\'s name in upper snake case:')
    ..writeln(
      '//! [`${consts[sorted.first.name]}`] is `"${sorted.first.name}"`. '
      'The linker keeps',
    )
    ..writeln('//! only the icons an app names; [`by_name`] keeps them all.')
    ..writeln('//!')
    ..writeln('//! Artwork: <$attributionUrl>, $license.')
    ..writeln('//!')
    ..writeln('//! GENERATED from `$source` by')
    ..writeln(
      '//! `packages/skribble_emoji_gen/bin/generate_rust_icon_set.dart`. '
      'Do not edit.',
    )
    ..writeln()
    ..writeln('use super::Icon;')
    ..writeln('use super::IconPath;')
    ..writeln();

  for (final icon in sorted) {
    buffer
      ..writeln('/// The `${icon.name}` icon.')
      ..writeln(
        'pub const ${consts[icon.name]}: Icon = Icon { '
        'name: "${_rustString(icon.name)}", '
        'width: ${_float(icon.width)}, '
        'height: ${_float(icon.height)}, '
        'stroke_width: ${_float(icon.strokeWidth)}, paths: &[',
      );
    for (final path in icon.paths) {
      buffer.writeln(
        '\tIconPath { data: "${_rustString(path.data)}", '
        'filled: ${path.filled} },',
      );
    }
    buffer.writeln('] };');
  }

  buffer
    ..writeln()
    ..writeln('/// Every name in this set, sorted, including upstream aliases.')
    ..writeln('pub const NAMES: &[&str] = &[');
  for (final icon in sorted) {
    buffer.writeln('\t"${_rustString(icon.name)}",');
  }
  buffer
    ..writeln('];')
    ..writeln()
    ..writeln('/// The icon called `name`, or `None` when this set has no such')
    ..writeln('/// icon. A lookup keeps every icon in the build, since any')
    ..writeln('/// name could arrive.')
    ..writeln('pub fn by_name(name: &str) -> Option<&\'static Icon> {')
    ..writeln('\tmatch name {');
  for (final icon in sorted) {
    buffer.writeln(
      '\t\t"${_rustString(icon.name)}" => Some(&${consts[icon.name]}),',
    );
  }
  buffer
    ..writeln('\t\t_ => None,')
    ..writeln('\t}')
    ..writeln('}');

  return buffer.toString();
}

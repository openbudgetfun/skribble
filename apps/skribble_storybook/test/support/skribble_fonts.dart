import 'dart:io';

import 'package:flutter/services.dart';

/// Loads every skribble font family this app uses from the repository, so
/// text in tests and rendered frames uses the real typefaces instead of the
/// test font. Run from a package two levels below the repository root.
///
/// The skribble Noto packages register their own families, under
/// `packages/<package>/<family>`. The Recursive faces are declared in this
/// app's pubspec from `skribble_font_recursive`, under their plain names.
Future<void> loadSkribbleFonts() async {
  // The date picker still uses the app's platform icons for month navigation.
  // Widget tests otherwise render those arrows as missing-glyph boxes.
  final icons = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await icons.load();

  for (final package in const [
    'skribble_font_noto',
    'skribble_font_noto_sketch',
    'skribble_font_noto_lively',
  ]) {
    final root = '../../packages/$package';
    await _loadFamilies(
      _familiesIn('$root/pubspec.yaml'),
      name: (family) => 'packages/$package/$family',
      file: (asset) => '$root/$asset',
    );
  }

  await _loadFamilies(
    _familiesIn('pubspec.yaml'),
    name: (family) => family,
    file: (asset) {
      final match = RegExp(r'^packages/([^/]+)/(.+)$').firstMatch(asset);
      return match == null
          ? null
          : '../../packages/${match.group(1)}/lib/${match.group(2)}';
    },
  );
}

/// The `fonts:` families in the pubspec at [path], with their asset paths.
Map<String, List<String>> _familiesIn(String path) {
  String? family;
  final families = <String, List<String>>{};
  for (final line in File(path).readAsLinesSync()) {
    final name = RegExp(r'^\s*- family:\s*(\S+)').firstMatch(line);
    if (name != null) {
      family = name.group(1);
      families[family!] = [];
      continue;
    }
    final asset = RegExp(r'asset:\s*(\S+)').firstMatch(line);
    if (asset != null && family != null) families[family]!.add(asset.group(1)!);
  }

  return families;
}

Future<void> _loadFamilies(
  Map<String, List<String>> families, {
  required String Function(String family) name,
  required String? Function(String asset) file,
}) async {
  for (final MapEntry(key: family, value: assets) in families.entries) {
    final paths = [
      for (final asset in assets) ?file(asset),
    ];
    if (paths.isEmpty) continue;

    final loader = FontLoader(name(family));
    for (final path in paths) {
      final bytes = File(path).readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }
}

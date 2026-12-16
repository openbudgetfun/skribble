import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_docs_site/src/examples/catalog.dart';
import 'package:skribble_maps/skribble_maps.dart';

void main() {
  test(
    'docs examples register a minimal tree-shakeable Material icon subset',
    () {
      registerExampleIcons();

      // Keep the deferred docs bundle small by never pulling in the full
      // 8,600+ Material icon map.
      expect(registeredMaterialRoughCodePoints.length, lessThanOrEqualTo(32));

      final exampleFiles =
          Directory('lib/src/examples')
              .listSync()
              .whereType<File>()
              .where((file) => file.path.endsWith('.examples.dart'))
              .toList()
            ..sort((a, b) => a.path.compareTo(b.path));
      expect(exampleFiles, isNotEmpty);

      final codePointPattern = RegExp(
        r"IconData\(\s*0x([0-9a-fA-F]+)\s*,\s*fontFamily:\s*'MaterialIcons'",
      );
      final identifierPattern = RegExp(r"exampleIcon\(\s*'([^']+)'\s*\)");

      final codePoints = <int>{};
      final identifiers = <String>{
        'add',
        'remove',
        for (final pin in WiredMapPinIcon.values) pin.identifier,
      };

      for (final file in exampleFiles) {
        final source = file.readAsStringSync();
        for (final match in codePointPattern.allMatches(source)) {
          codePoints.add(int.parse(match.group(1)!, radix: 16));
        }
        for (final match in identifierPattern.allMatches(source)) {
          identifiers.add(match.group(1)!);
        }
      }

      expect(codePoints, isNotEmpty);
      final registeredCodePoints = registeredMaterialRoughCodePoints.toSet();
      for (final codePoint in codePoints) {
        expect(
          registeredCodePoints,
          contains(codePoint),
          reason:
              'Add 0x${codePoint.toRadixString(16)} to '
              '_exampleIconsByCodePoint in lib/src/examples/catalog.dart',
        );
      }
      expect(
        lookupMaterialRoughIcon(
          const IconData(0xe318, fontFamily: 'MaterialIcons'),
        ),
        isNotNull,
      );
      expect(
        lookupMaterialRoughIcon(
          const IconData(0xe25b, fontFamily: 'MaterialIcons'),
        ),
        isNotNull,
      );

      for (final identifier in identifiers) {
        expect(
          lookupMaterialRoughIconByIdentifier(identifier),
          isNotNull,
          reason:
              "Add '$identifier' to _exampleIconCodePoints in "
              'lib/src/examples/catalog.dart',
        );
      }
    },
  );
}

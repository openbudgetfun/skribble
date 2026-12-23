import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_icons_material/skribble_icons_material.dart';

void main() {
  setUpAll(registerSkribbleMaterialIcons);

  group('materialRoughIconCodePoints', () {
    test('exposes generated rough icon codepoints', () {
      expect(materialRoughIconCodePoints, isNotEmpty);
      expect(materialRoughIconCodePoints, contains(Icons.search.codePoint));
    });
  });

  group('material rough icon identifier catalog', () {
    test('exposes identifiers and codepoint map', () {
      expect(materialRoughIconIdentifiers, isNotEmpty);
      expect(materialRoughIconIdentifiers, contains('search'));

      expect(materialRoughFontCodePoints, isNotEmpty);
      expect(materialRoughFontCodePoints['search'], Icons.search.codePoint);
    });

    test('looks up rough SVG icon data by identifier', () {
      final byIdentifier = lookupMaterialRoughIconByIdentifier('search');
      final byIconData = lookupMaterialRoughIcon(Icons.search);

      expect(byIdentifier, isNotNull);
      expect(byIdentifier, same(byIconData));
    });

    test('looks up generated font IconData by identifier', () {
      final icon = lookupMaterialRoughFontIcon('search');

      expect(icon, isNotNull);
      expect(icon!.codePoint, Icons.search.codePoint);
      expect(icon.fontFamily, materialRoughFontFamily);
      expect(materialRoughFontFamily, 'material_rough_icons');
    });

    test('resolves committed supplemental fallback icons', () {
      final adobeByIdentifier = lookupMaterialRoughIconByIdentifier('adobe');
      final adobeByIconData = lookupMaterialRoughIcon(Icons.adobe);
      final faceUnlockByIdentifier = lookupMaterialRoughIconByIdentifier(
        'face_unlock_sharp',
      );
      final faceUnlockByIconData = lookupMaterialRoughIcon(
        Icons.face_unlock_sharp,
      );

      expect(adobeByIdentifier, isNotNull);
      expect(adobeByIdentifier, same(adobeByIconData));
      expect(faceUnlockByIdentifier, isNotNull);
      expect(faceUnlockByIdentifier, same(faceUnlockByIconData));

      final adobeFontIcon = lookupMaterialRoughFontIcon('adobe');
      final faceUnlockFontIcon = lookupMaterialRoughFontIcon(
        'face_unlock_sharp',
      );
      expect(adobeFontIcon, isNotNull);
      expect(faceUnlockFontIcon, isNotNull);
      expect(adobeFontIcon!.codePoint, Icons.adobe.codePoint);
      expect(faceUnlockFontIcon!.codePoint, Icons.face_unlock_sharp.codePoint);
    });

    test('resolves legacy alias identifiers that share codepoints', () {
      final trendingNeutralByIdentifier = lookupMaterialRoughIconByIdentifier(
        'trending_neutral',
      );
      final trendingFlatByIconData = lookupMaterialRoughIcon(
        Icons.trending_flat,
      );
      final radioButtonOnByIdentifier = lookupMaterialRoughIconByIdentifier(
        'radio_button_on',
      );
      final radioButtonCheckedByIconData = lookupMaterialRoughIcon(
        Icons.radio_button_checked,
      );

      expect(trendingNeutralByIdentifier, isNotNull);
      expect(trendingNeutralByIdentifier, same(trendingFlatByIconData));
      expect(radioButtonOnByIdentifier, isNotNull);
      expect(radioButtonOnByIdentifier, same(radioButtonCheckedByIconData));

      final trendingNeutralFontIcon = lookupMaterialRoughFontIcon(
        'trending_neutral',
      );
      final radioButtonOnFontIcon = lookupMaterialRoughFontIcon(
        'radio_button_on',
      );
      expect(trendingNeutralFontIcon, isNotNull);
      expect(radioButtonOnFontIcon, isNotNull);
      expect(
        trendingNeutralFontIcon!.codePoint,
        Icons.trending_neutral.codePoint,
      );
      expect(
        radioButtonOnFontIcon!.codePoint,
        Icons.radio_button_on.codePoint,
      );
    });

    test('returns null for unknown identifiers', () {
      expect(lookupMaterialRoughIconByIdentifier('does_not_exist'), isNull);
      expect(lookupMaterialRoughFontIcon('does_not_exist'), isNull);
    });

    test('font IconData values are compile-time constants', () {
      final source = File(
        'lib/src/generated/material_rough_icon_font.g.dart',
      ).readAsStringSync();

      expect(
        source,
        contains(
          'const Map<String, IconData> kMaterialRoughIconsByIdentifier',
        ),
      );
      expect(source, isNot(contains('IconData(codePoint')));
      expect(
        lookupMaterialRoughIconsIconData('search'),
        kMaterialRoughIconsByIdentifier['search'],
      );
    });

    test('draws every icon inside its box', () {
      final outside = <String>[];
      for (final MapEntry(key: name, value: codePoint)
          in materialRoughFontCodePoints.entries) {
        final icon = lookupMaterialRoughIcon(
          // The test walks the whole font, so the codepoint isn't a constant.
          // ignore: non_const_argument_for_const_parameter
          IconData(codePoint, fontFamily: 'MaterialIcons'),
        );
        if (icon == null) continue;
        // Bounds take in a curve's control points, which may lie outside it.
        final box = (Offset.zero & Size(icon.width, icon.height)).inflate(
          icon.width * .2,
        );
        for (final primitive in icon.primitives) {
          final shape = primitive.buildPath().getBounds();
          if (!box.contains(shape.topLeft) ||
              !box.contains(shape.bottomRight)) {
            outside.add(name);
            break;
          }
        }
      }
      expect(outside, isEmpty);
    });

    test('MaterialRoughIcons exposes tree-shakeable constants and aliases', () {
      expect(
        MaterialRoughIcons.search,
        same(lookupMaterialRoughIcon(Icons.search)),
      );
      expect(
        MaterialRoughIcons.notes,
        same(lookupMaterialRoughIcon(Icons.notes)),
      );
      expect(
        MaterialRoughIcons.trending_neutral,
        same(MaterialRoughIcons.trending_flat),
      );
      expect(
        MaterialRoughIcons.radio_button_on,
        same(MaterialRoughIcons.radio_button_checked),
      );
    });
  });
}

import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_maps/skribble_maps.dart';
import 'package:skribble_maps/src/map_lettering.dart';
import 'package:skribble_maps/src/wired_basemap.dart';

import 'helpers/pump_map.dart';

Matcher _hasLuminance(Matcher matcher) => isA<Color>().having(
  (color) => color.computeLuminance(),
  'luminance',
  matcher,
);

void main() {
  Map<String, Object?> styleOf(WiredThemeData theme) =>
      jsonDecode(WiredMapStyle.themed(theme).styleString)
          as Map<String, Object?>;

  List<Map<String, Object?>> layersOf(WiredThemeData theme) =>
      (styleOf(theme)['layers']! as List<Object?>).cast<Map<String, Object?>>();

  Set<Object?> fontsOf(Map<String, Object?> style) => {
    for (final layer in (style['layers']! as List).cast<Map<String, Object?>>())
      if (layer['type'] == 'symbol')
        ...(layer['layout']! as Map<String, Object?>)['text-font']!
            as List<Object?>,
  };

  Map<String, Object?> layer(WiredThemeData theme, String id) =>
      layersOf(theme).singleWhere((layer) => layer['id'] == id);

  /// Every colour a layer can take: one, or several where an expression picks.
  Iterable<Color> colors(Map<String, Object?> layer, String property) {
    final value = (layer['paint']! as Map<String, Object?>)[property];
    return RegExp('#([0-9a-fA-F]{6})')
        .allMatches(jsonEncode(value))
        .map(
          (hex) => Color(0xff000000 | int.parse(hex.group(1)!, radix: 16)),
        );
  }

  Color color(Map<String, Object?> layer, String property) =>
      colors(layer, property).single;

  double contrast(Color a, Color b) {
    final light = a.computeLuminance() + .05;
    final dark = b.computeLuminance() + .05;
    return light > dark ? light / dark : dark / light;
  }

  final themes = {
    for (final colorway in WiredColorway.values)
      for (final brightness in Brightness.values)
        '${colorway.name} ${brightness.name}': WiredThemeData.colorway(
          colorway,
          brightness: brightness,
        ),
  };

  group('WiredMapStyle.themed', () {
    test('writes a style with one vector source and unique layers', () {
      for (final MapEntry(key: name, value: theme) in themes.entries) {
        final style = styleOf(theme);
        expect(style['version'], 8, reason: name);
        final sources = style['sources']! as Map<String, Object?>;
        expect(sources, hasLength(1), reason: name);

        final layers = layersOf(theme);
        expect(
          {for (final layer in layers) layer['id']},
          hasLength(layers.length),
          reason: name,
        );
        for (final layer in layers.skip(1)) {
          expect(sources, contains(layer['source']), reason: '$name $layer');
          expect(layer['source-layer'], isNotEmpty, reason: '$name $layer');
        }
      }
    });

    test('reads tiles and lettering from where it is told', () {
      final style = jsonDecode(
        WiredMapStyle.themed(
          WiredThemeData(),
          tiles: 'https://tiles.example.com/planet',
          glyphs: 'https://fonts.example.com/{fontstack}/{range}.pbf',
        ).styleString,
      ) as Map<String, Object?>;
      expect(jsonEncode(style['sources']), contains('tiles.example.com'));
      expect(
        style['glyphs'],
        'https://fonts.example.com/{fontstack}/{range}.pbf',
      );
      expect(jsonEncode(style), isNot(contains('openfreemap')));
    });

    test('letters names with served Noto Sans off the web', () {
      final style = styleOf(WiredThemeData());
      expect(style['glyphs'], startsWith('https://tiles.openfreemap.org/'));
      expect(fontsOf(style), {
        'Noto Sans Regular',
        'Noto Sans Bold',
        'Noto Sans Italic',
      });
    });

    test('letters names with the faces of the page without a server', () {
      final style = jsonDecode(
        wiredBasemapStyle(WiredThemeData(), tiles: 'tiles.json'),
      ) as Map<String, Object?>;
      expect(style, isNot(contains('glyphs')));
      expect(fontsOf(style), {
        for (final face in [
          MapLettering.page.regular,
          MapLettering.page.bold,
          MapLettering.page.italic,
        ])
          face,
      });
      // MapLibre reads the weight and the slant from the name.
      expect(MapLettering.page.bold, endsWith('bold'));
      expect(MapLettering.page.italic, endsWith('italic'));
    });

    test('houses fade in as the map comes closer', () {
      final paint = layer(WiredThemeData(), 'building')['paint']! as Map;
      final [_, _, _, ...stops] = paint['fill-opacity'] as List<Object?>;
      final opacities = [
        for (var at = 1; at < stops.length; at += 2) stops[at]! as num,
      ];
      expect(opacities.first, 0);
      expect(opacities.last, 1);
      expect(opacities, orderedEquals([...opacities]..sort()));
    });

    test('paints parks and water with the washes of the theme', () {
      final theme = WiredThemeData();
      expect(
        color(layer(theme, 'park'), 'fill-color'),
        WiredPalette.mix(WiredPalette.mint, theme.fillColor, .42),
      );
      expect(
        color(layer(theme, 'water'), 'fill-color'),
        WiredPalette.mix(WiredPalette.sky, theme.fillColor, .55),
      );

      final quiet = WiredThemeData.colorway(WiredColorway.quiet);
      expect(
        color(layer(quiet, 'park'), 'fill-color'),
        WiredPalette.mix(WiredPalette.sage, quiet.fillColor, .42),
      );
    });

    test('turns to night with the theme', () {
      for (final colorway in WiredColorway.values) {
        final day = WiredThemeData.colorway(colorway);
        final night = WiredThemeData.colorway(
          colorway,
          brightness: Brightness.dark,
        );
        for (final (id, property) in [
          ('land', 'background-color'),
          ('park', 'fill-color'),
          ('water', 'fill-color'),
          ('building', 'fill-color'),
          ('street', 'line-color'),
        ]) {
          expect(
            colors(layer(day, id), property),
            everyElement(_hasLuminance(greaterThan(.45))),
            reason: '${colorway.name} $id by day',
          );
          expect(
            colors(layer(night, id), property),
            everyElement(_hasLuminance(lessThan(.12))),
            reason: '${colorway.name} $id at night',
          );
        }
      }
    });

    test('every name reads on its halo in every colourway', () {
      for (final MapEntry(key: name, value: theme) in themes.entries) {
        final names = layersOf(
          theme,
        ).where((layer) => layer['type'] == 'symbol').toList();
        expect(names, hasLength(greaterThan(6)));
        for (final layer in names) {
          expect(
            contrast(
              color(layer, 'text-color'),
              color(layer, 'text-halo-color'),
            ),
            greaterThanOrEqualTo(4.5),
            reason: '$name ${layer['id']}',
          );
        }
      }
    });

    test('draws every street line under every street', () {
      final ids = [for (final layer in layersOf(WiredThemeData())) layer['id']];
      const kinds = ['lane', 'street', 'avenue', 'motorway'];
      final lastLine = kinds
          .map((kind) => ids.indexOf('$kind-line'))
          .reduce((a, b) => a > b ? a : b);
      for (final kind in kinds) {
        expect(ids.indexOf(kind), greaterThan(lastLine), reason: kind);
      }
    });

    test('stops grow with the zoom, as MapLibre requires', () {
      void check(Object? value) {
        if (value is Map) return value.values.forEach(check);
        if (value is! List) return;
        if (value.isNotEmpty && value.first == 'interpolate') {
          final zooms = [
            for (var i = 3; i < value.length; i += 2) value[i] as num,
          ];
          expect(zooms, orderedEquals([...zooms]..sort()));
          expect(zooms.toSet(), hasLength(zooms.length));
        }
        value.forEach(check);
      }

      layersOf(WiredThemeData()).forEach(check);
    });
  });

  testWidgets('a map without a style follows its theme', (tester) async {
    const map = WiredMap(mapViewBuilder: buildTestMapView);
    expect(map.style, isNull);
    await pumpMapApp(tester, map);
    await pumpMapApp(
      tester,
      map,
      theme: WiredThemeData.colorway(
        WiredColorway.sunny,
        brightness: Brightness.dark,
      ),
    );
    expect(tester.takeException(), isNull);
  });
}

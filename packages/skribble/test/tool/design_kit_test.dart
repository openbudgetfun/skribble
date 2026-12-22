import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:xml/xml.dart';

import '../../tool/design_kit.dart';

void main() {
  test('editable shapes carry the same role widths as the Flutter theme', () {
    final shapes = jsonDecode(
      File('../../docs/design/geometry.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final theme = WiredThemeData();
    for (final level in WiredRoughness.values) {
      for (final (name, pen, width) in [
        ('dialog', 'surface', theme.surfaceStrokeWidth),
        ('card', 'surface', theme.surfaceStrokeWidth),
        ('button', 'control', theme.controlStrokeWidth),
        ('input', 'control', theme.controlStrokeWidth),
        ('filled-button', 'emphasis', theme.strokeWidth),
        ('fab', 'emphasis', theme.strokeWidth),
      ]) {
        final shape = shapes['$name/${level.name}'] as Map<String, dynamic>;
        expect(shape['pen'], pen);
        expect(shape['strokeWidth'], width);
      }
    }
  });

  test(
    'export copies every font, notices and portable reduced-motion links',
    () async {
      final repository = Directory('../..');
      final destination = await Directory.systemTemp.createTemp(
        'skribble-kit-',
      );
      addTearDown(() => destination.delete(recursive: true));
      await exportDesignKit(repository, destination);
      final manifestFile = File('${destination.path}/manifest.json');
      final firstManifest = await manifestFile.readAsString();
      final manifest = jsonDecode(firstManifest) as Map<String, dynamic>;
      final theme = WiredThemeData();
      expect(manifest['theme'], 'Notebook');
      final figma = manifest['figma'] as Map<String, dynamic>;
      expect(figma['family'], 'Skribble Noto');
      expect(figma['style'], 'Regular');
      expect(figma['font'], 'fonts/SkribbleNoto-Regular.ttf');
      final plugin = File('${destination.path}/${figma['plugin']}');
      final config =
          jsonDecode(await plugin.readAsString()) as Map<String, dynamic>;
      expect(config['networkAccess'], {
        'allowedDomains': ['none'],
      });
      final script = File('${plugin.parent.path}/${config['main']}');
      expect(
        await script.readAsString(),
        await File('${repository.path}/docs/design/figma-noto/code.js')
            .readAsString(),
      );
      expect(manifest['strokeWidths'], {
        'surface': theme.surfaceStrokeWidth,
        'control': theme.controlStrokeWidth,
        'emphasis': theme.strokeWidth,
      });
      expect(manifest['colors'], {
        'paper': '#FFFFFF',
        'ink': '#2A1A40',
        'night': '#181232',
        'marker': '#FADB2C',
        'active': '#60CCFC',
        'accent': '#FB6A50',
      });
      final fonts = manifest['fonts'] as List<dynamic>;
      expect(fonts, hasLength(39));
      final first = fonts.first as Map<String, dynamic>;
      expect(first['family'], skribbleFontFamily);
      expect(first['default'], isTrue);

      for (final entry in fonts.cast<Map<String, dynamic>>()) {
        final name = (entry['file'] as String).split('/').last;
        final package = WiredFont.assetPackageFor(entry['family'] as String);
        final folder = package == 'skribble_font_recursive'
            ? 'lib/fonts'
            : 'assets/fonts';
        expect(
          await File('${destination.path}/${entry['file']}').readAsBytes(),
          await File(
            '${repository.path}/packages/$package/$folder/$name',
          ).readAsBytes(),
        );
      }
      expect(
        await File('${destination.path}/fonts/OFL-Noto.txt').readAsString(),
        await File(
          '${repository.path}/packages/skribble_font_noto_sketch/assets/fonts/OFL.txt',
        ).readAsString(),
      );

      final notice = await File(
        '${repository.path}/packages/skribble/tool/font/RECURSIVE-OFL.txt',
      ).readAsString();
      expect(
        await File('${destination.path}/fonts/OFL.txt').readAsString(),
        notice,
      );
      expect(
        await File(
          '${repository.path}/apps/skribble_storybook/assets/fonts/OFL.txt',
        ).readAsString(),
        notice,
      );
      expect(
        await File('${destination.path}/LICENSE').readAsString(),
        await File('${repository.path}/LICENSE').readAsString(),
      );

      final specimens = manifest['specimens'] as List<dynamic>;
      expect(specimens, hasLength(18));

      for (final entry in specimens.cast<Map<String, dynamic>>()) {
        final (pen, width, ink) = switch (entry['name']) {
          'card' => (
            'surface',
            theme.surfaceStrokeWidth,
            theme.surfaceBorderColor(),
          ),
          'field' => (
            'control',
            theme.controlStrokeWidth,
            theme.controlBorderColor,
          ),
          _ => ('emphasis', theme.strokeWidth, theme.borderColor),
        };
        expect(entry['pen'], pen);
        expect(entry['strokeWidth'], width);
        final reduced = File(
          '${destination.path}/${entry['reducedMotionFile']}',
        );
        final svg = XmlDocument.parse(await reduced.readAsString());
        final layer = svg
            .findAllElements('g')
            .singleWhere((group) => group.getAttribute('id') == 'ink');
        final hex = ink.toARGB32().toRadixString(16).substring(2).toUpperCase();
        expect(layer.getAttribute('fill'), '#$hex');
        expect(layer.getAttribute('stroke'), '#$hex');
        expect(svg.findAllElements('animate'), isEmpty);
        expect(svg.findAllElements('image'), isEmpty);
        expect(svg.findAllElements('text'), isEmpty);
        expect(
          svg.rootElement.getAttribute('width'),
          '${entry['layoutWidth']}',
        );
        expect(
          svg.rootElement.getAttribute('height'),
          '${entry['layoutHeight']}',
        );
        expect(
          svg.findAllElements('g').map((g) => g.getAttribute('id')),
          containsAll(['ink', 'layout-bounds']),
        );
        expect(svg.findAllElements('path'), isNotEmpty);
      }

      await exportDesignKit(repository, destination);
      expect(await manifestFile.readAsString(), firstManifest);
    },
  );

  test('SVG paths match the runtime ink and pressure only reinforces it', () {
    for (final level in WiredRoughness.values) {
      final theme = WiredThemeData(roughnessLevel: level);
      final bleed = theme.inkExtent / 2;
      final expected = DrawableInk(
        Generator(theme.drawConfig, NoFiller()).roundedRectangle(
          bleed,
          2 + bleed,
          160 - 2 * bleed,
          44 - 2 * bleed,
          10,
          10,
          10,
          10,
        ),
        outlineWidth: theme.strokeWidth,
        sketchWidth: 2,
      ).svgPaths();
      final rest = XmlDocument.parse(designSpecimens[0].svg(level));
      final pressed = XmlDocument.parse(designSpecimens[1].svg(level));
      final paths = rest.findAllElements('path').toList();
      expect(
        paths.map((p) => p.getAttribute('d')),
        expected.map((path) => path.data),
        reason: '${level.name} exports the painted ink',
      );
      expect(
        paths.map((p) => p.getAttribute('d')),
        pressed.findAllElements('path').map((p) => p.getAttribute('d')),
      );
      expect(paths.map((p) => p.getAttribute('stroke')), everyElement('none'));
      expect(
        pressed
            .findAllElements('path')
            .map((p) => p.getAttribute('stroke-width')),
        everyElement('${theme.strokeWidth * 0.25}'),
      );
      expect(designSpecimens[0].svg(level), designSpecimens[0].svg(level));
    }
  });

  test(
    'all specimen control points reserve room for the pen inside the frame',
    () {
      for (final level in WiredRoughness.values) {
        for (final specimen in designSpecimens) {
          final svg = XmlDocument.parse(specimen.svg(level));

          for (final path in svg.findAllElements('path')) {
            final width = path.getAttribute('stroke-width');
            final halfPen = width == null ? 0.0 : double.parse(width) / 2;
            final points = RegExp(r'-?\d+(?:\.\d+)?(?:e[+-]?\d+)?')
                .allMatches(path.getAttribute('d')!)
                .map((m) => double.parse(m.group(0)!))
                .toList();

            for (var i = 0; i < points.length; i += 2) {
              expect(
                points[i],
                inInclusiveRange(halfPen, specimen.width - halfPen),
                reason: '${level.name}/${specimen.name} x',
              );
              expect(
                points[i + 1],
                inInclusiveRange(halfPen, specimen.height - halfPen),
                reason: '${level.name}/${specimen.name} y',
              );
            }
          }
        }
      }
    },
  );
}

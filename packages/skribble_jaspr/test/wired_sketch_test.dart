import 'package:html/dom.dart' as html;
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_test/server_test.dart';
import 'package:skribble_jaspr/skribble_jaspr.dart';

import 'helpers/render.dart';

double _playfulRoughness() => 1.1;

/// Counts the subpaths (pen strokes) in an SVG path.
int _strokes(String data) => 'M'.allMatches(absolutePath(data)).length;

void main() {
  group('WiredSketch', () {
    final sketches = <String, Component Function()>{
      'rectangle': () => WiredSketch.rectangle(width: 120, height: 60),
      'ellipse': () => WiredSketch.ellipse(width: 80, height: 80),
      'line': () =>
          WiredSketch.line(width: 100, height: 20, from: (2, 10), to: (98, 10)),
      'polygon': () => WiredSketch.polygon(
        width: 60,
        height: 60,
        points: const [(30, 2), (58, 58), (2, 58)],
      ),
      'curve': () => WiredSketch.curve(
        width: 120,
        height: 60,
        points: const [(4, 50), (40, 10), (80, 40), (116, 12)],
      ),
    };

    for (final MapEntry(key: name, value: sketch) in sketches.entries) {
      testServer('$name renders a decorative svg at its intrinsic size', (
        tester,
      ) async {
        final body = await renderBody(tester, sketch());
        final svg = single(body, 'svg.skribble-sketch');
        final width = svg.attributes['width']!;
        final height = svg.attributes['height']!;

        expect(svg.attributes['viewBox'], '0 0 $width $height');
        expect(svg.attributes.containsKey('preserveAspectRatio'), isFalse);
        expect(svg.attributes['aria-hidden'], 'true');
        expect(
          single(
            svg,
            '.skribble-ink-outline:not(.skribble-ink-repeat)',
          ).attributes['d'],
          startsWith('M'),
        );
      });
    }

    testServer('a label makes the sketch an image', (tester) async {
      final body = await renderBody(
        tester,
        WiredSketch.ellipse(width: 40, height: 40, label: 'A hand-drawn sun'),
      );
      final svg = single(body, 'svg');

      expect(svg.attributes['role'], 'img');
      expect(svg.attributes['aria-label'], 'A hand-drawn sun');
      expect(svg.attributes.containsKey('aria-hidden'), isFalse);
    });

    testServer('arrowheads add two barbs to lines and curves', (tester) async {
      final plainLine = await renderBody(
        tester,
        WiredSketch.line(width: 100, height: 40, from: (2, 20), to: (98, 20)),
      );
      final arrowLine = await renderBody(
        tester,
        WiredSketch.line(
          width: 100,
          height: 40,
          from: (2, 20),
          to: (98, 20),
          arrowhead: true,
        ),
      );
      final plainCurve = await renderBody(
        tester,
        WiredSketch.curve(
          width: 100,
          height: 40,
          points: const [(2, 30), (98, 10)],
        ),
      );
      final arrowCurve = await renderBody(
        tester,
        WiredSketch.curve(
          width: 100,
          height: 40,
          points: const [(2, 30), (98, 10)],
          arrowhead: true,
        ),
      );

      String outline(html.Element body) => single(
        body,
        '.skribble-ink-outline:not(.skribble-ink-repeat)',
      ).attributes['d']!;

      // Each rough line is drawn as two pen strokes, so two barbs add four.
      expect(_strokes(outline(arrowLine)), _strokes(outline(plainLine)) + 4);
      expect(_strokes(outline(arrowCurve)), _strokes(outline(plainCurve)) + 4);
    });

    testServer('fills closed shapes and themes the ink', (tester) async {
      final body = await renderBody(
        tester,
        WiredSketch.polygon(
          width: 60,
          height: 60,
          points: const [(30, 2), (58, 58), (2, 58)],
          fillStyle: RoughFillStyle.hachure,
          fill: 'gold',
          color: 'navy',
          classes: 'doodle',
        ),
      );
      final svg = single(body, 'svg');

      expect(svg.classes, containsAll(['skribble-sketch', 'doodle']));
      expect(
        svg.attributes['style'],
        '--skribble-ink: navy; --skribble-fill: gold',
      );
      expect(svg.querySelectorAll('.skribble-ink-hatch'), hasLength(1));
    });

    testServer('rejects colours that would inject declarations', (
      tester,
    ) async {
      for (final sketch in [
        WiredSketch.ellipse(width: 10, height: 10, color: 'red; opacity: 0'),
        WiredSketch.ellipse(width: 10, height: 10, fill: 'gold}'),
      ]) {
        await expectBuildError(tester, sketch);
      }
    });

    test('a curve needs at least two points', () {
      expect(
        () => WiredSketch.curve(width: 10, height: 10, points: const [(1, 1)]),
        throwsArgumentError,
      );
    });

    testServer('renders identical markup for the same seed', (tester) async {
      Component arrow() => WiredSketch.curve(
        width: 120,
        height: 60,
        seed: 9,
        points: const [(4, 50), (60, 10), (116, 40)],
        arrowhead: true,
      );

      expect(
        await renderMarkup(tester, arrow()),
        await renderMarkup(tester, arrow()),
      );
    });

    testServer('defaults every shape to playful 1.1 roughness', (tester) async {
      final shapes = <String, (Component, Component, Component)>{
        'rectangle': (
          WiredSketch.rectangle(width: 120, height: 60, seed: 4),
          WiredSketch.rectangle(
            width: 120,
            height: 60,
            seed: 4,
            roughness: _playfulRoughness(),
          ),
          WiredSketch.rectangle(width: 120, height: 60, seed: 4, roughness: 1),
        ),
        'ellipse': (
          WiredSketch.ellipse(width: 80, height: 60, seed: 4),
          WiredSketch.ellipse(
            width: 80,
            height: 60,
            seed: 4,
            roughness: _playfulRoughness(),
          ),
          WiredSketch.ellipse(width: 80, height: 60, seed: 4, roughness: 1),
        ),
        'line': (
          WiredSketch.line(
            width: 100,
            height: 20,
            seed: 4,
            from: (2, 10),
            to: (98, 10),
          ),
          WiredSketch.line(
            width: 100,
            height: 20,
            seed: 4,
            from: (2, 10),
            to: (98, 10),
            roughness: _playfulRoughness(),
          ),
          WiredSketch.line(
            width: 100,
            height: 20,
            seed: 4,
            from: (2, 10),
            to: (98, 10),
            roughness: 1,
          ),
        ),
        'polygon': (
          WiredSketch.polygon(
            width: 60,
            height: 60,
            seed: 4,
            points: const [(30, 2), (58, 58), (2, 58)],
          ),
          WiredSketch.polygon(
            width: 60,
            height: 60,
            seed: 4,
            points: const [(30, 2), (58, 58), (2, 58)],
            roughness: _playfulRoughness(),
          ),
          WiredSketch.polygon(
            width: 60,
            height: 60,
            seed: 4,
            points: const [(30, 2), (58, 58), (2, 58)],
            roughness: 1,
          ),
        ),
        'curve': (
          WiredSketch.curve(
            width: 120,
            height: 60,
            seed: 4,
            points: const [(4, 50), (40, 10), (80, 40), (116, 12)],
          ),
          WiredSketch.curve(
            width: 120,
            height: 60,
            seed: 4,
            points: const [(4, 50), (40, 10), (80, 40), (116, 12)],
            roughness: _playfulRoughness(),
          ),
          WiredSketch.curve(
            width: 120,
            height: 60,
            seed: 4,
            points: const [(4, 50), (40, 10), (80, 40), (116, 12)],
            roughness: 1,
          ),
        ),
        'layers': (
          WiredSketch.layers(
            width: 60,
            height: 60,
            seed: 4,
            layers: [
              SketchLayer.ellipse(center: (30, 30), width: 40, height: 40),
            ],
          ),
          WiredSketch.layers(
            width: 60,
            height: 60,
            seed: 4,
            roughness: _playfulRoughness(),
            layers: [
              SketchLayer.ellipse(center: (30, 30), width: 40, height: 40),
            ],
          ),
          WiredSketch.layers(
            width: 60,
            height: 60,
            seed: 4,
            roughness: 1,
            layers: [
              SketchLayer.ellipse(center: (30, 30), width: 40, height: 40),
            ],
          ),
        ),
      };

      for (final MapEntry(key: name, value: (defaults, playful, flat))
          in shapes.entries) {
        final markup = await renderMarkup(tester, defaults);

        expect(markup, await renderMarkup(tester, playful), reason: name);
        expect(markup, isNot(await renderMarkup(tester, flat)), reason: name);
      }
    });
  });

  group('WiredSketch.layers', () {
    List<SketchLayer> scene() => [
      SketchLayer.rectangle(
        origin: (4, 4),
        width: 112,
        height: 52,
        classes: 'skribble-wash-2',
      ),
      SketchLayer.ellipse(
        center: (30, 30),
        width: 30,
        height: 30,
        fill: 'gold',
        fillStyle: RoughFillStyle.solid,
      ),
      SketchLayer.line(from: (50, 30), to: (110, 30), arrowhead: true),
      SketchLayer.polygon(points: const [(70, 50), (90, 10), (110, 50)]),
      SketchLayer.curve(
        points: const [(10, 56), (60, 40), (110, 56)],
        color: 'navy',
      ),
    ];

    testServer('draws one group per layer, bottom first', (tester) async {
      final body = await renderBody(
        tester,
        WiredSketch.layers(width: 120, height: 60, layers: scene()),
      );
      final svg = single(body, 'svg.skribble-sketch');
      final groups = svg.querySelectorAll('g.skribble-sketch-layer');

      expect(svg.attributes['viewBox'], '0 0 120 60');
      expect(svg.attributes['width'], '120');
      expect(svg.attributes['height'], '60');
      expect(svg.attributes['aria-hidden'], 'true');
      expect(groups, hasLength(5));
      expect(groups.first.classes, contains('skribble-wash-2'));
      for (final group in groups) {
        expect(
          group.querySelector('.skribble-ink-outline')?.attributes['d'],
          startsWith('M'),
        );
      }
    });

    testServer('gives each layer its own ink and fill', (tester) async {
      final body = await renderBody(
        tester,
        WiredSketch.layers(width: 120, height: 60, layers: scene()),
      );
      final groups = body.querySelectorAll('g.skribble-sketch-layer');

      expect(groups[0].attributes.containsKey('style'), isFalse);
      expect(groups[1].attributes['style'], '--skribble-fill: gold');
      expect(groups[1].querySelectorAll('.skribble-ink-solid'), hasLength(1));
      expect(groups[4].attributes['style'], '--skribble-ink: navy');
    });

    testServer('a label makes the scene an image', (tester) async {
      final body = await renderBody(
        tester,
        WiredSketch.layers(
          width: 120,
          height: 60,
          label: 'A sun over a hill',
          classes: 'hero',
          layers: scene(),
        ),
      );
      final svg = single(body, 'svg');

      expect(svg.classes, containsAll(['skribble-sketch', 'hero']));
      expect(svg.attributes['role'], 'img');
      expect(svg.attributes['aria-label'], 'A sun over a hill');
      expect(svg.attributes.containsKey('aria-hidden'), isFalse);
    });

    testServer('offsets each layer seed so repeated shapes differ', (
      tester,
    ) async {
      final twins = await renderBody(
        tester,
        WiredSketch.layers(
          width: 60,
          height: 60,
          layers: [
            SketchLayer.ellipse(center: (30, 30), width: 40, height: 40),
            SketchLayer.ellipse(center: (30, 30), width: 40, height: 40),
          ],
        ),
      );
      final pinned = await renderBody(
        tester,
        WiredSketch.layers(
          width: 60,
          height: 60,
          layers: [
            SketchLayer.ellipse(
              center: (30, 30),
              width: 40,
              height: 40,
              seed: 3,
            ),
            SketchLayer.ellipse(
              center: (30, 30),
              width: 40,
              height: 40,
              seed: 3,
            ),
          ],
        ),
      );

      List<String> outlines(html.Element body) => [
        for (final path in body.querySelectorAll('.skribble-ink-outline'))
          path.attributes['d']!,
      ];

      expect(outlines(twins)[0], isNot(outlines(twins)[1]));
      expect(outlines(pinned)[0], outlines(pinned)[1]);
    });

    testServer('renders identical markup for the same seed', (tester) async {
      Component sketch() =>
          WiredSketch.layers(width: 120, height: 60, seed: 4, layers: scene());

      expect(
        await renderMarkup(tester, sketch()),
        await renderMarkup(tester, sketch()),
      );
    });

    testServer('rejects layer colours that would inject declarations', (
      tester,
    ) async {
      await expectBuildError(
        tester,
        WiredSketch.layers(
          width: 10,
          height: 10,
          layers: [
            SketchLayer.ellipse(
              center: (5, 5),
              width: 8,
              height: 8,
              color: 'red; opacity: 0',
            ),
          ],
        ),
      );
    });

    test('needs at least one layer and enough points', () {
      expect(
        () => WiredSketch.layers(width: 10, height: 10, layers: const []),
        throwsArgumentError,
      );
      expect(
        () => SketchLayer.curve(points: const [(1, 1)]),
        throwsArgumentError,
      );
    });
  });
}

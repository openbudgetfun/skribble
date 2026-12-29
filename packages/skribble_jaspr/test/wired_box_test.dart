import 'dart:math' as math;

import 'package:jaspr/jaspr.dart';
import 'package:jaspr_test/server_test.dart';
import 'package:skribble_jaspr/skribble_jaspr.dart';
import 'package:skribble_jaspr/src/design_tokens.g.dart';
import 'package:skribble_jaspr/src/ink.dart';

import 'helpers/css.dart';
import 'helpers/render.dart';

double _playfulRoughness() => 1.1;

void main() {
  group('WiredBox', () {
    testServer('wraps its child in a div behind a rough outline', (
      tester,
    ) async {
      final body = await renderBody(
        tester,
        const WiredBox(child: Component.text('Inside')),
      );
      final box = single(body, '.skribble-box');

      expect(box.localName, 'div');
      expect(box.text, contains('Inside'));
      expectInkFrame(inkOf(box).single);
      expect(box.querySelectorAll('.skribble-ink-hatch'), isEmpty);
      expect(box.querySelectorAll('.skribble-ink-solid'), isEmpty);
    });

    testServer('renders the ink before the child so it paints behind', (
      tester,
    ) async {
      final body = await renderBody(
        tester,
        const WiredBox(child: Component.text('Inside')),
      );
      final box = single(body, '.skribble-box');

      expect(box.children.first.localName, 'svg');
    });

    testServer('uses the given tag, classes, and attributes', (tester) async {
      final body = await renderBody(
        tester,
        const WiredBox(
          tag: 'section',
          classes: 'pricing  tier',
          attributes: {'id': 'pro', 'aria-label': 'Pro plan'},
          child: Component.text('Pro'),
        ),
      );
      final box = single(body, 'section');

      expect(box.classes, containsAll(['skribble-box', 'pricing', 'tier']));
      expect(box.id, 'pro');
      expect(box.attributes['aria-label'], 'Pro plan');
    });

    testServer('draws sketched fills in the hatch group', (tester) async {
      for (final style in [
        RoughFillStyle.hachure,
        RoughFillStyle.crossHatch,
        RoughFillStyle.zigzag,
        RoughFillStyle.dashed,
        RoughFillStyle.dots,
      ]) {
        final body = await renderBody(
          tester,
          WiredBox(fillStyle: style, child: const Component.text('Filled')),
        );

        // Only the pattern stretches, inside the frame and its round corners.
        final [hatch, frame] = inkOf(single(body, '.skribble-box'));
        expect(
          hatch.querySelectorAll('.skribble-ink-hatch'),
          hasLength(1),
          reason: style.name,
        );
        expect(hatch.querySelectorAll('.skribble-ink-outline'), isEmpty);
        expectInkOverlay(hatch);
        expect(hatch.attributes['viewBox'], '3 3 234 114');
        expect(
          hatch.attributes['style'],
          'inset:3px; width:calc(100% - 6px); height:calc(100% - 6px); '
          'overflow:hidden; border-radius:12px',
        );
        expectInkFrame(frame);
      }
    });

    testServer('keeps its corners round at any size', (tester) async {
      final body = await renderBody(
        tester,
        const WiredBox(roughness: 0, child: Component.text('Wide and low')),
      );
      final frame = inkOf(single(body, '.skribble-box')).single;
      final corners = outlineOf(frame).querySelectorAll('path');

      // Each turns 12px, 3px in from the corner of the box it belongs to.
      expect(
        corners.map((corner) => corner.attributes['d']),
        [
          'M15 3C8.4 3 3 8.4 3 15',
          'M-15 3C-8.4 3 -3 8.4 -3 15',
          'M15 -3C8.4 -3 3 -8.4 3 -15',
          'M-15 -3C-8.4 -3 -3 -8.4 -3 -15',
        ],
      );
      expect(
        [
          for (final corner in corners.skip(1))
            (
              corner.parent!.attributes['x'],
              corner.parent!.attributes['y'],
              corner.parent!.attributes['overflow'],
            ),
        ],
        [
          ('100%', null, 'visible'),
          (null, '100%', 'visible'),
          ('100%', '100%', 'visible'),
        ],
      );
    });

    testServer('joins its edges to its corners and to each other', (
      tester,
    ) async {
      for (var seed = 1; seed <= 20; seed++) {
        final body = await renderBody(
          tester,
          WiredBox(seed: seed, child: const Component.text('Joined')),
        );
        final heavy = outlineOf(inkOf(single(body, '.skribble-box')).single);
        final [corner, first, second, ...] = heavy.children;

        final start = corner.attributes['d']!.substring(1).split('C').first;
        expect(
          '${first.attributes['x1']} ${first.attributes['y1']}',
          start,
          reason: 'seed $seed',
        );
        expect(first.attributes['x2'], second.attributes['x1']);
        expect(first.attributes['y2'], second.attributes['y1']);
      }
    });

    testServer('draws solid fills as a round rectangle', (tester) async {
      final body = await renderBody(
        tester,
        const WiredBox(
          fillStyle: RoughFillStyle.solid,
          child: Component.text('Solid'),
        ),
      );
      final solid = single(body, '.skribble-ink-solid');

      expect(solid.attributes['fill'], 'currentColor');
      expect(solid.localName, 'rect');
      expect(solid.attributes['rx'], '12');
      // Under the line, which sits 3px inside the box.
      expect(solid.attributes['x'], '3');
      expect(solid.attributes['y'], '3');
      expect(
        solid.attributes['style'],
        'width:calc(100% - 6px); height:calc(100% - 6px)',
      );
      expect(solid.parent!.children.first, solid);
    });

    testServer('exposes the fill colour as a custom property', (tester) async {
      final body = await renderBody(
        tester,
        const WiredBox(
          fill: '#ffe08a',
          fillStyle: RoughFillStyle.hachure,
          child: Component.text('Tinted'),
        ),
      );

      expect(
        single(body, '.skribble-box').attributes['style'],
        '--skribble-fill: #ffe08a',
      );
    });

    testServer('leaves the style attribute off without a fill', (tester) async {
      final body = await renderBody(
        tester,
        const WiredBox(child: Component.text('Plain')),
      );

      expect(single(body, '.skribble-box').attributes['style'], isNull);
    });

    testServer('merges class and style attributes instead of repeating them', (
      tester,
    ) async {
      final markup = await renderMarkup(
        tester,
        const WiredBox(
          fill: 'pink',
          fillStyle: RoughFillStyle.hachure,
          classes: 'tier',
          attributes: {'class': 'pro', 'style': 'max-width: 20rem;'},
          child: Component.text('Pro'),
        ),
      );
      final tag = RegExp('<div [^>]*>').firstMatch(markup)![0]!;

      // Browsers keep only the first copy of a repeated attribute.
      expect(' class='.allMatches(tag), hasLength(1), reason: tag);
      expect(' style='.allMatches(tag), hasLength(1), reason: tag);
      expect(tag, contains('class="skribble-box tier pro"'));
      expect(tag, contains('style="--skribble-fill: pink; max-width: 20rem"'));
    });

    testServer('rejects a fill that would inject declarations', (tester) async {
      for (final fill in ['red; background: url(x)', 'red} a {', '{']) {
        await expectBuildError(
          tester,
          WiredBox(fill: fill, child: const Component.text('x')),
        );
      }
    });

    testServer('renders identical markup for the same seed', (tester) async {
      Component box() => const WiredBox(
        seed: 12,
        fillStyle: RoughFillStyle.hachure,
        child: Component.text('Same'),
      );

      final first = await renderMarkup(tester, box());
      final second = await renderMarkup(tester, box());

      expect(first, second);
    });

    testServer('draws a different outline for a different seed', (
      tester,
    ) async {
      final first = await renderBody(
        tester,
        const WiredBox(child: Component.text('A')),
      );
      final second = await renderBody(
        tester,
        const WiredBox(seed: 2, child: Component.text('A')),
      );

      expect(
        strokesOf(first),
        isNot(
          strokesOf(second),
        ),
      );
    });

    testServer('defaults to playful 1.1 roughness', (tester) async {
      final defaultBox = await renderBody(
        tester,
        const WiredBox(child: Component.text('Box')),
      );
      final playful = await renderBody(
        tester,
        WiredBox(
          roughness: _playfulRoughness(),
          child: const Component.text('Box'),
        ),
      );
      final flat = await renderBody(
        tester,
        const WiredBox(roughness: 1, child: Component.text('Box')),
      );
      final defaultOutline = strokesOf(defaultBox);

      expect(
        defaultOutline,
        strokesOf(playful),
      );
      expect(
        defaultOutline,
        isNot(
          strokesOf(flat),
        ),
      );
    });

    testServer('draws straighter lines with less roughness', (tester) async {
      final calm = await renderBody(
        tester,
        const WiredBox(roughness: 0, child: Component.text('Calm')),
      );
      final wild = await renderBody(
        tester,
        const WiredBox(roughness: 3, child: Component.text('Wild')),
      );

      expect(
        strokesOf(calm),
        isNot(
          strokesOf(wild),
        ),
      );
      expect(
        strokesOf(calm),
        contains(contains('d="M15 3C')),
      );
    });
  });

  group('WiredCard', () {
    test('uses the Flutter card corner radius', () {
      expect(WiredCard.cardCanvas.radius, 16);
    });

    testServer('renders a padded card box', (tester) async {
      final body = await renderBody(
        tester,
        const WiredCard(
          classes: 'feature',
          child: Component.element(
            tag: 'h3',
            children: [Component.text('Feature')],
          ),
        ),
      );
      final card = single(body, '.skribble-card');

      expect(card.localName, 'div');
      expect(card.classes, containsAll(['skribble-box', 'feature']));
      expect(single(card, 'h3').text, 'Feature');
      expectInkFrame(inkOf(card).single);
    });

    testServer('supports fills', (tester) async {
      final body = await renderBody(
        tester,
        const WiredCard(
          fill: 'pink',
          fillStyle: RoughFillStyle.crossHatch,
          child: Component.text('Card'),
        ),
      );

      expect(body.querySelectorAll('.skribble-ink-hatch'), hasLength(1));
      expect(
        single(body, '.skribble-card').attributes['style'],
        '--skribble-fill: pink',
      );
    });

    test("hatches with Flutter's card gap", () {
      expect(kSkribbleHachureGapCard, 7);
      expect(WiredCard.cardCanvas.gap, kSkribbleHachureGapCard);
    });

    testServer('colours a hatched card in 7 units apart', (tester) async {
      final body = await renderBody(
        tester,
        const WiredCard(
          fillStyle: RoughFillStyle.hachure,
          child: Component.text('Card'),
        ),
      );
      final hatch = single(body, '.skribble-card > svg > .skribble-ink-hatch');
      final gaps = _hatchGaps(hatch.attributes['d']!);

      expect(gaps.length, greaterThan(40));
      expect(_median(gaps), closeTo(7, .25));
      expect(gaps.reduce((a, b) => a + b) / gaps.length, closeTo(7, .1));

      // A box keeps its own, wider hatching.
      final box = await renderBody(
        tester,
        const WiredBox(
          fillStyle: RoughFillStyle.hachure,
          child: Component.text('Box'),
        ),
      );
      final boxGaps = _hatchGaps(
        single(
          box,
          '.skribble-box > svg > .skribble-ink-hatch',
        ).attributes['d']!,
      );
      expect(_median(boxGaps), closeTo(WiredBox.boxCanvas.gap, .25));
    });

    test("colours a card in with the full pen, as Flutter's card does", () {
      expect(
        ruleFor(
          skribbleCss,
          '.skribble-card > .skribble-ink > .skribble-ink-hatch',
        )['stroke-width'],
        'var(--skribble-stroke-width)',
      );
      // Every other hatching keeps three quarters of the pen.
      expect(
        ruleFor(skribbleCss, '.skribble-ink-hatch')['stroke-width'],
        'calc(var(--skribble-stroke-width) * 0.75)',
      );
    });

    testServer('defaults to playful 1.1 roughness', (tester) async {
      Future<List<String>> frame(InkCanvas canvas, double roughness) async =>
          strokesOf(
            await renderBody(
              tester,
              inkFrame(canvas, seed: 1, roughness: roughness),
            ),
          );
      final body = await renderBody(
        tester,
        const WiredCard(child: Component.text('Card')),
      );
      final outline = strokesOf(body);

      expect(
        outline,
        await frame(WiredCard.cardCanvas, _playfulRoughness()),
      );
      expect(outline, isNot(await frame(WiredCard.cardCanvas, 1)));
    });
  });

  group('WiredCircle', () {
    testServer('defaults to playful 1.1 roughness', (tester) async {
      final defaultCircle = await renderBody(
        tester,
        const WiredCircle(child: Component.text('1')),
      );
      final playful = await renderBody(
        tester,
        WiredCircle(
          roughness: _playfulRoughness(),
          child: const Component.text('1'),
        ),
      );
      final flat = await renderBody(
        tester,
        const WiredCircle(roughness: 1, child: Component.text('1')),
      );
      final defaultOutline = single(
        defaultCircle,
        '.skribble-ink-outline:not(.skribble-ink-repeat)',
      ).attributes['d'];

      expect(
        defaultOutline,
        single(
          playful,
          '.skribble-ink-outline:not(.skribble-ink-repeat)',
        ).attributes['d'],
      );
      expect(
        defaultOutline,
        isNot(
          single(
            flat,
            '.skribble-ink-outline:not(.skribble-ink-repeat)',
          ).attributes['d'],
        ),
      );
    });

    testServer('wraps its child in a rough ellipse', (tester) async {
      final body = await renderBody(
        tester,
        const WiredCircle(tag: 'span', child: Component.text('1')),
      );
      final circle = single(body, '.skribble-circle');

      expect(circle.localName, 'span');
      expect(circle.text, contains('1'));
      expectInkOverlay(single(circle, 'svg'));
      expect(single(circle, 'svg').attributes['viewBox'], '0 0 120 120');
    });

    testServer('draws curves rather than straight edges', (tester) async {
      final body = await renderBody(
        tester,
        const WiredCircle(child: Component.text('Badge')),
      );
      final outline = single(
        body,
        '.skribble-ink-outline:not(.skribble-ink-repeat)',
      );

      expect(absolutePath(outline.attributes['d']!), contains('C'));
      expect(absolutePath(outline.attributes['d']!), isNot(contains('L')));
    });
  });
}

/// Where each stroke of SVG path [data] starts and ends. Understands the
/// absolute and relative moves, lines, and curves rough drawings are written
/// with, including implicit repetition.
List<(math.Point<double>, math.Point<double>)> _strokes(String data) {
  final tokens = RegExp(
    r'[MmLlCcZz]|-?(?:\d+\.?\d*|\.\d+)(?:e[-+]?\d+)?',
  ).allMatches(data).map((match) => match[0]!).toList();
  final strokes = <(math.Point<double>, math.Point<double>)>[];
  var command = 'M';
  var (x, y) = (0.0, 0.0);
  var i = 0;
  double next() => double.parse(tokens[i++]);
  while (i < tokens.length) {
    if (RegExp('[A-Za-z]').hasMatch(tokens[i])) command = tokens[i++];
    final relative = command == command.toLowerCase();
    switch (command.toUpperCase()) {
      case 'M':
        final (dx, dy) = (next(), next());
        (x, y) = relative ? (x + dx, y + dy) : (dx, dy);
        strokes.add((math.Point(x, y), math.Point(x, y)));
        command = relative ? 'l' : 'L';
      case 'L' || 'C':
        if (command.toUpperCase() == 'C') i += 4;
        final (dx, dy) = (next(), next());
        (x, y) = relative ? (x + dx, y + dy) : (dx, dy);
        strokes.last = (strokes.last.$1, math.Point(x, y));
      default:
        throw FormatException('Unexpected path command $command');
    }
  }
  return strokes;
}

/// The distance across neighbouring lines of the hatching in [data], from the
/// middle of one line to the middle of the next. The pen goes over each line
/// twice, so passes closer than half a gap are one line.
List<double> _hatchGaps(String data) {
  final strokes = [
    for (final stroke in _strokes(data))
      if (stroke.$1.distanceTo(stroke.$2) >= 2) stroke,
  ];
  var (alongX, alongY) = (0.0, 0.0);
  for (final (start, end) in strokes) {
    final run = end.x < start.x ? start - end : end - start;
    alongX += run.x / run.magnitude;
    alongY += run.y / run.magnitude;
  }
  final length = math.sqrt(alongX * alongX + alongY * alongY);
  final (acrossX, acrossY) = (-alongY / length, alongX / length);
  final offsets = [
    for (final (start, end) in strokes)
      (acrossX * (start.x + end.x) + acrossY * (start.y + end.y)) / 2,
  ]..sort();
  final roughGap =
      (offsets.last - offsets.first) / math.max(1, offsets.length / 2 - 1);
  final lines = <List<double>>[];
  for (final value in offsets) {
    if (lines.isEmpty || value - lines.last.first > roughGap * .45) {
      lines.add([value]);
    } else {
      lines.last.add(value);
    }
  }
  final middles = [
    for (final line in lines) line.reduce((a, b) => a + b) / line.length,
  ];
  return [for (var i = 1; i < middles.length; i++) middles[i] - middles[i - 1]];
}

double _median(List<double> values) =>
    (values.toList()..sort())[values.length ~/ 2];

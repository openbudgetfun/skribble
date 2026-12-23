import 'dart:math' as math;

import 'package:jaspr/jaspr.dart';
import 'package:jaspr_test/server_test.dart';
import 'package:skribble_jaspr/skribble_jaspr.dart';

import 'helpers/render.dart';

void main() {
  group('WiredHighlight', () {
    testServer('renders every kind as an inline span', (tester) async {
      for (final kind in WiredHighlightKind.values) {
        final body = await renderBody(
          tester,
          WiredHighlight(kind: kind, child: const Component.text('word')),
        );
        final span = single(body, '.skribble-highlight');

        expect(span.localName, 'span', reason: kind.name);
        expect(
          span.classes,
          contains('skribble-highlight--${kind.name}'),
          reason: kind.name,
        );
        expect(span.text, 'word', reason: kind.name);
        expectInkOverlay(single(span, 'svg'));
      }
    });

    testServer('defaults to the underline kind', (tester) async {
      final body = await renderBody(
        tester,
        const WiredHighlight(child: Component.text('word')),
      );
      final span = single(body, '.skribble-highlight');

      expect(span.classes, contains('skribble-highlight--underline'));
      expect(body.querySelectorAll('.skribble-ink-outline'), hasLength(1));
      expect(body.querySelectorAll('.skribble-ink-solid'), isEmpty);
    });

    testServer('draws pen kinds as outlines', (tester) async {
      for (final kind in [
        WiredHighlightKind.underline,
        WiredHighlightKind.circle,
        WiredHighlightKind.strikethrough,
        WiredHighlightKind.box,
      ]) {
        final body = await renderBody(
          tester,
          WiredHighlight(kind: kind, child: const Component.text('word')),
        );

        expect(
          body.querySelectorAll('.skribble-ink-outline'),
          // A straight mark is one stroke; the pen goes round a shape twice.
          hasLength(
            kind == WiredHighlightKind.circle || kind == WiredHighlightKind.box
                ? 2
                : 1,
          ),
          reason: kind.name,
        );
        expect(body.querySelectorAll('.skribble-ink-solid'), isEmpty);
      }
    });

    testServer('draws the marker as a solid swipe without an outline', (
      tester,
    ) async {
      final body = await renderBody(
        tester,
        const WiredHighlight(
          kind: WiredHighlightKind.marker,
          child: Component.text('word'),
        ),
      );

      expect(body.querySelectorAll('.skribble-ink-solid'), hasLength(1));
      expect(body.querySelectorAll('.skribble-ink-outline'), isEmpty);
    });

    testServer('exposes the colour as a custom property', (tester) async {
      final body = await renderBody(
        tester,
        const WiredHighlight(color: '#e8590c', child: Component.text('word')),
      );

      expect(
        single(body, '.skribble-highlight').attributes['style'],
        '--skribble-highlight: #e8590c',
      );
    });

    testServer('rejects a colour that would inject declarations', (
      tester,
    ) async {
      await expectBuildError(
        tester,
        const WiredHighlight(
          color: 'red; display: none',
          child: Component.text('word'),
        ),
      );
    });

    testServer('keeps semantic children intact', (tester) async {
      final body = await renderBody(
        tester,
        const Component.element(
          tag: 'p',
          children: [
            Component.text('Draw it '),
            WiredHighlight(
              kind: WiredHighlightKind.circle,
              child: Component.element(
                tag: 'em',
                children: [Component.text('differently')],
              ),
            ),
          ],
        ),
      );

      expect(single(body, 'p').text.trim(), 'Draw it differently');
      expect(single(body, '.skribble-highlight em').text, 'differently');
    });

    testServer('underlines keep a Flutter-like rise, bow, and seed variation', (
      tester,
    ) async {
      final unique = <String>{};
      for (var seed = 1; seed <= 50; seed++) {
        final body = await renderBody(
          tester,
          WiredHighlight(seed: seed, child: const Component.text('mark')),
        );
        final svg = single(body, 'svg');
        expect(svg.attributes['viewBox'], '0 0 100 20', reason: 'seed $seed');
        final data = absolutePath(
          single(
            svg,
            '.skribble-ink-outline:not(.skribble-ink-repeat)',
          ).attributes['d']!,
        );
        expect(data, contains('C'), reason: 'seed $seed');
        unique.add(data);
        final values = RegExp(r'-?\d+(?:\.\d+)?')
            .allMatches(data)
            .map((match) => double.parse(match[0]!))
            .toList();
        expect(values, hasLength(8), reason: 'seed $seed: $data');
        // The overlay is 0.5em tall: 8px at 16px text, 12px at 24px text.
        for (final height in [8.0, 12.0]) {
          const scaleX = 2.0;
          final scaleY = height / 20.0;
          final points = [
            for (var i = 0; i < values.length; i += 2)
              (values[i] * scaleX, values[i + 1] * scaleY),
          ];
          final rise = points[0].$2 - points[3].$2;
          expect(
            rise,
            inInclusiveRange(2.0, 4.0),
            reason: 'seed $seed at height $height',
          );
          final ys = <double>[];
          for (var step = 0; step <= 100; step++) {
            final t = step / 100.0;
            final u = 1 - t;
            ys.add(
              u * u * u * points[0].$2 +
                  3 * u * u * t * points[1].$2 +
                  3 * u * t * t * points[2].$2 +
                  t * t * t * points[3].$2,
            );
          }
          final range = ys.reduce(math.max) - ys.reduce(math.min);
          expect(
            range,
            inInclusiveRange(2.0, 8.0),
            reason: 'seed $seed at height $height',
          );
        }
      }
      expect(unique.length, greaterThanOrEqualTo(45));
    });

    testServer('renders identical markup for the same seed', (tester) async {
      Component highlight() => const WiredHighlight(
        seed: 5,
        kind: WiredHighlightKind.circle,
        child: Component.text('same'),
      );

      expect(
        await renderMarkup(tester, highlight()),
        await renderMarkup(tester, highlight()),
      );
    });
  });

  group('WiredDivider', () {
    testServer('renders an accessible separator', (tester) async {
      final body = await renderBody(
        tester,
        const WiredDivider(classes: 'wide'),
      );
      final divider = single(body, '.skribble-divider');

      expect(divider.localName, 'div');
      expect(divider.attributes['role'], 'separator');
      expect(divider.attributes['aria-orientation'], 'horizontal');
      expect(divider.classes, contains('wide'));
      expectInkOverlay(single(divider, 'svg'));
      expect(divider.querySelectorAll('.skribble-ink-outline'), hasLength(1));
    });

    testServer('replays the same line from a seed', (tester) async {
      final first = await renderMarkup(tester, const WiredDivider(seed: 4));
      final second = await renderMarkup(tester, const WiredDivider(seed: 4));
      final other = await renderMarkup(tester, const WiredDivider(seed: 5));

      expect(first, second);
      expect(first, isNot(other));
    });
  });
}

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../helpers/skribble_test_support.dart';

void main() {
  group('WiredRangeSlider', () {
    testWidgets('renders and paints', (tester) async {
      await pumpWired(
        tester,
        WiredRangeSlider.between(start: 0.2, end: 0.8),
      );

      expectRenders(tester, findWired<WiredRangeSlider>());
    });

    testWidgets('exposes a slider role with the current range', (tester) async {
      await pumpWired(
        tester,
        WiredRangeSlider.between(
          start: 0.2,
          end: 0.8,
          onChanged: (start, end) => true,
        ),
      );

      expectSemantics(tester, findWired<WiredRangeSlider>(), isSlider: true);
      expect(
        semanticsOf(tester, findWired<WiredRangeSlider>()).value,
        '0.2 to 0.8',
      );
    });

    testWidgets('exposes the supplied semantics label', (tester) async {
      await pumpWired(
        tester,
        WiredRangeSlider.between(
          start: 0.2,
          end: 0.8,
          semanticLabel: 'Price range',
        ),
      );

      expect(findWiredBySemanticsLabel('Price range'), findsOneWidget);
      expectSemantics(
        tester,
        findWired<WiredRangeSlider>(),
        label: 'Price range',
      );
    });

    testWidgets('reports disabled when there is no callback', (tester) async {
      await pumpWired(
        tester,
        WiredRangeSlider.between(start: 0.2, end: 0.8),
      );

      expectSemantics(
        tester,
        findWired<WiredRangeSlider>(),
        isSlider: true,
        isEnabled: false,
      );
    });

    for (final accept in [true, false]) {
      testWidgets('drag reports endpoints and respects acceptance: $accept', (
        tester,
      ) async {
        (double, double)? reported;

        await pumpWired(
          tester,
          WiredRangeSlider.between(
            start: .2,
            end: .8,
            onChanged: (start, end) {
              reported = (start, end);
              return accept;
            },
          ),
        );

        await dragWired(
          tester,
          findWired<WiredRangeSlider>(),
          const Offset(80, 0),
        );

        expect(reported, isNotNull);

        final value = semanticsOf(
          tester,
          findWired<WiredRangeSlider>(),
        ).value;
        if (accept) {
          expect(
            value,
            '${reported!.$1.toStringAsFixed(1)} to '
            '${reported!.$2.toStringAsFixed(1)}',
            reason: 'An accepted drag must move the reported endpoints.',
          );
        } else {
          expect(
            value,
            '0.2 to 0.8',
            reason: 'A rejected drag must keep the previous endpoints.',
          );
        }
      });
    }

    testWidgets('follows external endpoint changes', (tester) async {
      await pumpWired(
        tester,
        WiredRangeSlider.between(start: .2, end: .8),
      );
      expect(
        semanticsOf(tester, findWired<WiredRangeSlider>()).value,
        '0.2 to 0.8',
      );

      await pumpWired(
        tester,
        WiredRangeSlider.between(start: .4, end: .6),
      );

      expect(
        semanticsOf(tester, findWired<WiredRangeSlider>()).value,
        '0.4 to 0.6',
      );
    });

    testWidgets('honours custom min, max, and divisions', (tester) async {
      await pumpWired(
        tester,
        WiredRangeSlider.between(
          start: 20,
          end: 80,
          min: 10,
          max: 100,
          divisions: 5,
          onChanged: (start, end) => true,
        ),
      );

      expect(
        semanticsOf(tester, findWired<WiredRangeSlider>()).value,
        '20.0 to 80.0',
      );
      expectRenders(tester, findWired<WiredRangeSlider>());
    });

    testWidgets('lays out and paints in RTL', (tester) async {
      await pumpWiredRtl(
        tester,
        WiredRangeSlider.between(
          start: 0.2,
          end: 0.8,
          onChanged: (start, end) => true,
        ),
      );

      expectRenders(tester, findWired<WiredRangeSlider>());
      expectSemantics(tester, findWired<WiredRangeSlider>(), isSlider: true);
    });

    testWidgets('renders under small and zero constraints', (tester) async {
      await pumpWired(
        tester,
        WiredRangeSlider.between(start: 0.2, end: 0.8),
        surfaceSize: const Size(60, 24),
      );
      expectRenders(tester, findWired<WiredRangeSlider>());
      expect(tester.takeException(), isNull);

      await pumpWired(
        tester,
        WiredRangeSlider.between(start: 0.2, end: 0.8),
        surfaceSize: Size.zero,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('is unaffected by doubled text scale', (tester) async {
      await pumpWiredScaled(
        tester,
        WiredRangeSlider.between(
          start: 0.2,
          end: 0.8,
          onChanged: (start, end) => true,
        ),
      );

      expectSemantics(tester, findWired<WiredRangeSlider>(), isSlider: true);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('rules one line and colours the part between the thumbs', (
    tester,
  ) async {
    final theme = WiredThemeData();
    for (final direction in TextDirection.values) {
      final pixels = await paintWired(
        tester,
        WiredRangeSlider.between(
          start: .25,
          end: .5,
          onChanged: (start, end) => true,
        ),
        theme: theme,
        textDirection: direction,
        surfaceSize: const Size(320, 80),
      );
      final box = tester.getRect(findWired<WiredRangeSlider>());
      final fill = pixels.boundsOf(theme.activeColor)!;
      // A quarter to a half of the way along, from the side text starts.
      final start = direction == TextDirection.ltr
          ? (fill.left - box.left) / box.width
          : (box.right - fill.right) / box.width;
      expect(start, closeTo(.3, .08), reason: direction.name);
      expect(fill.width / box.width, closeTo(.16, .08));
      // The line runs on past both thumbs.
      final ink = pixels.boundsOf(theme.borderColor, within: box)!;
      expect(ink.left, lessThan(fill.left - 20));
      expect(ink.right, greaterThan(fill.right + 20));
    }
  });

  testWidgets('thumbs are paper discs ringed in ink', (tester) async {
    final theme = WiredThemeData();
    final pixels = await paintWired(
      tester,
      WiredRangeSlider.between(
        start: .25,
        end: .75,
        onChanged: (start, end) => true,
      ),
      theme: theme,
      surfaceSize: const Size(320, 80),
    );
    final box = tester.getRect(findWired<WiredRangeSlider>());
    final fill = pixels.boundsOf(theme.activeColor)!;
    // Just off either end of the fill is the middle of a thumb.
    for (final x in [fill.left - 5, fill.right + 5]) {
      expect(pixels.at(Offset(x, box.center.dy)), theme.fillColor);
    }
  });

  testWidgets('can be disabled by omitting onChanged', (tester) async {
    await pumpApp(tester, WiredRangeSlider.between(start: 0.2, end: 0.8));

    expectSemantics(tester, findWired<WiredRangeSlider>(), isEnabled: false);
  });
}

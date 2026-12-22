import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../helpers/skribble_test_support.dart';

/// Pumps [bar] and returns the bounds of its fill and of the whole bar.
Future<({Rect? fill, Rect bar})> _measure(
  WidgetTester tester,
  WiredProgress bar, {
  TextDirection textDirection = TextDirection.ltr,
}) async {
  final theme = WiredThemeData();
  final pixels = await paintWired(
    tester,
    bar,
    theme: theme,
    textDirection: textDirection,
    surfaceSize: const Size(300, 40),
  );
  return (
    fill: pixels.boundsOf(theme.activeColor),
    bar: tester.getRect(find.byType(WiredProgress)),
  );
}

/// The pen's reserve across both edges of the bar.
double _inkExtent(WidgetTester tester) =>
    WiredTheme.of(tester.element(find.byType(WiredProgress))).inkExtent;

void main() {
  group('WiredProgress', () {
    const size = Size(300, 40);

    testWidgets('fills the track to its value', (tester) async {
      for (final value in [.25, .5, .75]) {
        final (:fill, :bar) = await _measure(
          tester,
          WiredProgress(value: value),
        );
        expect(bar.height, 20);
        // The inked edge stands on the value, and the fill comes up to it.
        expect(
          fill!.right,
          closeTo(bar.left + bar.width * value, bar.width * .02),
          reason: '$value',
        );
        expect(fill.left, closeTo(bar.left, _inkExtent(tester)));
      }
    });

    testWidgets('glides to a new value', (tester) async {
      final theme = WiredThemeData();
      final key = GlobalKey();
      Widget bar(double value) => RepaintBoundary(
        key: key,
        child: WiredProgress(value: value),
      );
      Future<double> filled() async {
        final pixels = await repaintedPixels(tester, find.byKey(key));
        return pixels.boundsOf(theme.activeColor)?.width ?? 0;
      }

      await pumpWired(tester, bar(0), theme: theme, surfaceSize: size);
      await tester.pumpAndSettle();
      expect(await filled(), 0);

      await pumpWired(tester, bar(1), theme: theme, surfaceSize: size);
      await tester.pump(const Duration(milliseconds: 100));
      final midway = await filled();
      expect(midway, greaterThan(0));
      await tester.pumpAndSettle();
      expect(await filled(), greaterThan(midway));
    });

    testWidgets('settles at once when motion is off', (tester) async {
      final theme = WiredThemeData();
      final key = GlobalKey();
      Widget bar(double value) => RepaintBoundary(
        key: key,
        child: WiredMotion(enabled: false, child: WiredProgress(value: value)),
      );
      await pumpWired(tester, bar(0), theme: theme, surfaceSize: size);
      await pumpWired(tester, bar(.5), theme: theme, surfaceSize: size);
      await tester.pump();
      final pixels = await repaintedPixels(tester, find.byKey(key));
      final box = tester.getRect(find.byType(WiredProgress));
      expect(
        pixels.boundsOf(theme.activeColor)!.right,
        closeTo(box.center.dx, box.width * .02),
      );
    });

    testWidgets('rests in the middle when motion is off and the value is '
        'unknown', (tester) async {
      final theme = WiredThemeData();
      final pixels = await paintWired(
        tester,
        const WiredMotion(enabled: false, child: WiredProgress()),
        theme: theme,
        surfaceSize: size,
      );
      final box = tester.getRect(find.byType(WiredProgress));
      final fill = pixels.boundsOf(theme.activeColor)!;
      // Clear of both ends, so it cannot be read as an amount done.
      expect(fill.left, greaterThan(box.left + box.width * .2));
      expect(fill.right, lessThan(box.right - box.width * .2));
    });

    testWidgets('clamps values outside 0 to 1', (tester) async {
      final over = await _measure(tester, const WiredProgress(value: 3));
      final full = await _measure(tester, const WiredProgress(value: 1));
      expect(over.fill, full.fill);
      final under = await _measure(tester, const WiredProgress(value: -1));
      expect(under.fill, isNull);
    });

    testWidgets('sweeps while the value is unknown', (tester) async {
      await pumpWired(tester, const WiredProgress(), surfaceSize: size);
      expect(tester.hasRunningAnimations, isTrue);
      // A known value stops the sweep.
      await pumpWired(
        tester,
        const WiredProgress(value: .5),
        surfaceSize: size,
      );
      await tester.pumpAndSettle();
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('fills from the right in right-to-left text', (tester) async {
      final (:fill, :bar) = await _measure(
        tester,
        const WiredProgress(value: .25),
        textDirection: TextDirection.rtl,
      );
      expect(fill!.right, closeTo(bar.right, _inkExtent(tester)));
      expect(fill.left, closeTo(bar.right - bar.width / 4, bar.width * .02));
    });

    testWidgets('reports its label and percentage', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpWired(
        tester,
        const WiredProgress(value: .42, semanticLabel: 'Uploading'),
        surfaceSize: size,
      );
      expect(
        tester.getSemantics(find.byType(WiredProgress)),
        matchesSemantics(label: 'Uploading', value: '42%'),
      );
      semantics.dispose();
    });

    testWidgets('a short bar keeps a visible band inside its ink', (
      tester,
    ) async {
      await pumpWired(
        tester,
        const WiredProgress(value: .5, height: 12),
        surfaceSize: size,
      );
      await tester.pumpAndSettle();
      final bar = tester.getSize(find.byType(WiredProgress));
      // The ink takes about 11 units of a 12-unit box, which used to leave a
      // hairline; the box grows to fit the ink plus a band instead.
      expect(bar.height, greaterThanOrEqualTo(_inkExtent(tester) + 6));
    });

    testWidgets('a small value still paints its share of the track', (
      tester,
    ) async {
      final (:fill, :bar) = await _measure(
        tester,
        const WiredProgress(value: .04),
      );
      // The marker used to inset its own ink from a box only as wide as the
      // value, which painted nothing at all for small ones.
      expect(fill, isNotNull);
      expect(fill!.width, lessThan(bar.width * .1));
    });

    testWidgets('an empty bar is bare paper', (tester) async {
      final (:fill, bar: _) = await _measure(
        tester,
        const WiredProgress(value: 0),
      );
      expect(fill, isNull);
      expectPaints(findWired<WiredProgress>());
    });

    testWidgets('isolates repaints', (tester) async {
      await pumpWired(
        tester,
        const WiredProgress(value: .5),
        surfaceSize: size,
      );
      expect(findRepaintBoundary, findsWidgets);
    });
  });
}

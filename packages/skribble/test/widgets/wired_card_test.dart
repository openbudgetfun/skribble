import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble/testing.dart';

import '../helpers/finders.dart';
import '../helpers/pump_app.dart';

void main() {
  testWidgets(
    'natural height accepts responsive content without intrinsic layout',
    (tester) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(
              width: 240,
              child: WiredCard(
                height: null,
                child: LayoutBuilder(
                  builder: (context, constraints) => SizedBox(
                    height: constraints.maxWidth / 2,
                    child: const Text('Responsive paper'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(WiredCard)).height,
        greaterThanOrEqualTo(100),
      );
    },
  );

  group('WiredCard', () {
    testWidgets('the outline follows each wash on day and night paper', (
      tester,
    ) async {
      for (final brightness in Brightness.values) {
        final theme = WiredThemeData.cuddly(brightness: brightness);
        for (final wash in [WiredPalette.sky, WiredPalette.bubblegum]) {
          await pumpWired(tester, WiredCard(color: wash), theme: theme);
          final canvas = tester.widget<WiredCanvas>(findWiredCanvas);
          final painter = canvas.painter as WiredRoundedRectangleBase;
          expect(painter.fillColor, wash);
          expect(painter.strokeWidth, theme.surfaceStrokeWidth);
          expect(painter.borderColor, theme.surfaceBorderColor(wash));
          expect(painter.borderColor, isNot(theme.surfaceBorderColor()));
          // By day the ink is darker than its wash. On night paper the rim is
          // a lighter one, so the card glows.
          expect(
            painter.borderColor.computeLuminance(),
            brightness == Brightness.light
                ? lessThan(wash.computeLuminance())
                : greaterThan(wash.computeLuminance()),
          );
        }
      }
    });

    testWidgets('spans a bounded width and wraps an unbounded one', (
      tester,
    ) async {
      await pumpApp(
        tester,
        Column(
          children: [
            SizedBox(width: 300, child: WiredCard(child: const Text('Wide'))),
            SizedBox(
              height: 140,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: const [WiredCard(child: Text('Narrow'))],
              ),
            ),
            SizedBox(
              width: 300,
              child: Align(
                alignment: Alignment.centerLeft,
                child: WiredCard(height: null, child: const Text('Hugged')),
              ),
            ),
          ],
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(WiredCard).at(0)).width, 300);
      expect(tester.getSize(find.byType(WiredCard).at(1)).width, lessThan(300));
      expect(tester.getSize(find.byType(WiredCard).at(2)).width, lessThan(300));
    });

    testWidgets('renders child widget', (tester) async {
      await pumpApp(tester, WiredCard(child: const Text('Card content')));

      expect(find.text('Card content'), findsOneWidget);
    });

    testWidgets('renders with default height (130.0)', (tester) async {
      await pumpApp(tester, WiredCard(child: const Text('Default height')));

      final cardSize = tester.getSize(find.byType(WiredCard));
      expect(cardSize.height, 130.0);
    });

    testWidgets('renders with custom height', (tester) async {
      await pumpApp(
        tester,
        WiredCard(height: 200.0, child: const Text('Custom height')),
      );

      final cardSize = tester.getSize(find.byType(WiredCard));
      expect(cardSize.height, 200.0);
    });

    testWidgets('null height follows the child height', (tester) async {
      await pumpApp(
        tester,
        const WiredCard(
          height: null,
          child: SizedBox(height: 80, child: Text('Natural paper')),
        ),
      );
      final initial = tester.getSize(find.byType(WiredCard)).height;
      await pumpApp(
        tester,
        const WiredCard(
          height: null,
          child: SizedBox(height: 180, child: Text('Natural paper')),
        ),
      );
      expect(tester.getSize(find.byType(WiredCard)).height - initial, 100);
      expect(find.text('Natural paper'), findsOneWidget);
    });

    testWidgets('does not use IntrinsicHeight when height is provided', (
      tester,
    ) async {
      await pumpApp(
        tester,
        WiredCard(height: 130.0, child: const Text('No intrinsic')),
      );

      expect(
        find.descendant(
          of: find.byType(WiredCard),
          matching: find.byType(IntrinsicHeight),
        ),
        findsNothing,
      );
    });

    testWidgets('fill parameter adds filler', (tester) async {
      await pumpApp(tester, WiredCard(fill: true, child: const Text('Filled')));

      expect(findWiredCanvas, findsOneWidget);
      expect(find.text('Filled'), findsOneWidget);
    });

    testWidgets('fill defaults to false', (tester) async {
      await pumpApp(tester, WiredCard(child: const Text('No fill')));

      expect(find.byType(WiredCard), findsOneWidget);
      expect(find.text('No fill'), findsOneWidget);
    });

    testWidgets('keeps its text the ink padding from the outline', (
      tester,
    ) async {
      await pumpApp(
        tester,
        const Padding(
          padding: EdgeInsets.all(16),
          child: WiredCard(child: Text('Hello from a card')),
        ),
      );

      final card = tester.getRect(find.byType(WiredCard));
      final text = tester.getRect(find.text('Hello from a card'));
      expect(text.left - card.left, 12);
      expect(text.top - card.top, 8);
      expect(crampedText(tester.binding.renderViews.first), isEmpty);
    });

    testWidgets('grows past its height for taller content', (tester) async {
      await pumpApp(
        tester,
        const WiredCard(child: SizedBox(height: 200, width: 100)),
      );

      // 200 of content and 8 of ink padding above and below.
      expect(tester.getSize(find.byType(WiredCard)).height, 216);
      expect(tester.takeException(), isNull);
    });

    testWidgets('padding can be removed for a child with its own', (
      tester,
    ) async {
      await pumpApp(
        tester,
        const Padding(
          padding: EdgeInsets.all(16),
          child: WiredCard(padding: EdgeInsets.zero, child: Text('Flush')),
        ),
      );

      final card = tester.getRect(find.byType(WiredCard));
      expect(tester.getRect(find.text('Flush')).topLeft, card.topLeft);
    });
    testWidgets('a colour washes the card with a solid fill', (tester) async {
      await pumpWired(
        tester,
        const SizedBox(
          width: 200,
          child: WiredCard(color: WiredPalette.sky, child: Text('Wash')),
        ),
      );
      final canvas = tester.widget<WiredCanvas>(
        find.descendant(
          of: find.byType(WiredCard),
          matching: find.byType(WiredCanvas),
        ),
      );
      expect(canvas.fillerType, RoughFilter.solidFiller);
      expect(
        (canvas.painter as WiredRoundedRectangleBase).fillColor,
        WiredPalette.sky,
      );
    });

    testWidgets('a colour with fill hatches the card in that colour', (
      tester,
    ) async {
      await pumpWired(
        tester,
        const SizedBox(
          width: 200,
          child: WiredCard(color: WiredPalette.mint, fill: true),
        ),
      );
      final canvas = tester.widget<WiredCanvas>(
        find.descendant(
          of: find.byType(WiredCard),
          matching: find.byType(WiredCanvas),
        ),
      );
      expect(canvas.fillerType, RoughFilter.hachureFiller);
      expect(
        (canvas.painter as WiredRoundedRectangleBase).fillColor,
        WiredPalette.mint,
      );
    });

    testWidgets('content on a vivid wash turns dark at night', (tester) async {
      await pumpWired(
        tester,
        const SizedBox(
          width: 200,
          child: WiredCard(color: WiredPalette.sunshine, child: Text('Glow')),
        ),
        theme: WiredThemeData.cuddly(brightness: Brightness.dark),
      );
      final style = DefaultTextStyle.of(tester.element(find.text('Glow')));
      expect(style.style.color, WiredPalette.night);
    });
  });

  group('WiredCard hatching', () {
    // design/tokens.json's hachureGap.card, which skribble_jaspr and
    // skribble_core draw their hatched cards with too.
    const gap = 7.0;

    for (final (name, size) in const [
      ('normal', Size(320, 200)),
      ('wide', Size(960, 200)),
      ('tall', Size(320, 560)),
    ]) {
      testWidgets('colours a $name card in 7 pixels apart with the full pen', (
        tester,
      ) async {
        tester.view.physicalSize = size + const Offset(48, 48);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final theme = WiredThemeData.colorway(WiredColorway.sunny);
        final wash = theme.accentAt(0);
        await pumpWired(
          tester,
          SizedBox(
            width: size.width,
            child: WiredCard(color: wash, fill: true, height: size.height),
          ),
          theme: theme,
        );

        final (widths, gaps) = _hatching(tester, wash);
        expect(widths, {2.0});
        expect(gaps.length, greaterThan(40));
        expect(_median(gaps), closeTo(gap, .25));
        expect(gaps.reduce((a, b) => a + b) / gaps.length, closeTo(gap, .1));
      });
    }
  });

  group('WiredCard ink', () {
    testWidgets('a paper card on a vivid one writes in its own ink', (
      tester,
    ) async {
      final theme = WiredThemeData.colorway(
        WiredColorway.sunny,
        brightness: Brightness.dark,
      );
      await pumpWired(
        tester,
        WiredCard(
          color: theme.accentAt(1),
          height: null,
          child: const WiredCard(height: null, child: Text('Inside')),
        ),
        theme: theme,
      );
      final text = tester.element(find.text('Inside'));
      final ink = DefaultTextStyle.of(text).style.color!;
      final paper = WiredTheme.of(text).fillColor;
      final (a, b) = (
        ink.computeLuminance() + .05,
        paper.computeLuminance() + .05,
      );
      expect(a > b ? a / b : b / a, greaterThan(7));
    });
  });
}

/// The pen widths and the distances between neighbouring lines of the
/// hatching a [WiredCard] paints in [wash].
(Set<double>, List<double>) _hatching(WidgetTester tester, Color wash) {
  final canvas = findWiredIn<WiredCanvas>(findWired<WiredCard>());
  final paint = tester.widget<CustomPaint>(
    find.descendant(of: canvas, matching: find.byType(CustomPaint)),
  );
  final recording = TestRecordingCanvas();
  paint.painter!.paint(recording, tester.getSize(canvas));
  final widths = <double>{};
  final strokes = <(Offset, Offset)>[];
  for (final call in recording.invocations) {
    if (call.invocation.memberName != #drawPath) continue;
    final [path as Path, pen as Paint] = call.invocation.positionalArguments;
    if (pen.style != PaintingStyle.stroke ||
        pen.color.toARGB32() != wash.toARGB32()) {
      continue;
    }
    widths.add(pen.strokeWidth);
    for (final metric in path.computeMetrics()) {
      if (metric.length < 2) continue;
      strokes.add((
        metric.getTangentForOffset(0)!.position,
        metric.getTangentForOffset(metric.length)!.position,
      ));
    }
  }
  return (widths, _gaps(strokes));
}

/// The distance across neighbouring lines of hatching, from the middle of one
/// line to the middle of the next. The pen goes over each line twice, so
/// passes closer than half a gap are one line.
List<double> _gaps(List<(Offset, Offset)> strokes) {
  var along = Offset.zero;
  for (final (start, end) in strokes) {
    final run = end.dx < start.dx ? start - end : end - start;
    along += run / run.distance;
  }
  along /= along.distance;
  final across = Offset(-along.dy, along.dx);
  double offset(Offset point) => across.dx * point.dx + across.dy * point.dy;
  final offsets = [
    for (final (start, end) in strokes) (offset(start) + offset(end)) / 2,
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

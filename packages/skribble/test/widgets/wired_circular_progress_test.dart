import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../helpers/skribble_test_support.dart';

void main() {
  group('WiredCircularProgress', () {
    testWidgets('renders without error (indeterminate)', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: WiredCircularProgress())),
      );

      expect(find.byType(WiredCircularProgress), findsOneWidget);
    });

    testWidgets('renders without error (determinate)', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: WiredCircularProgress(value: 0.5))),
      );

      expect(find.byType(WiredCircularProgress), findsOneWidget);
    });

    testWidgets('default size is 48x48', (tester) async {
      await pumpApp(tester, Center(child: WiredCircularProgress(value: 0.5)));

      final size = tester.getSize(find.byType(WiredCircularProgress));
      expect(size.width, 48.0);
      expect(size.height, 48.0);
    });

    testWidgets('renders with custom size', (tester) async {
      await pumpApp(
        tester,
        Center(child: WiredCircularProgress(value: 0.5, size: 100.0)),
      );

      final size = tester.getSize(find.byType(WiredCircularProgress));
      expect(size.width, 100.0);
      expect(size.height, 100.0);
    });

    testWidgets('accepts value parameter', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: WiredCircularProgress(value: 0.75))),
      );

      final progress = tester.widget<WiredCircularProgress>(
        find.byType(WiredCircularProgress),
      );
      expect(progress.value, 0.75);
    });

    testWidgets('value defaults to null (indeterminate)', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: WiredCircularProgress())),
      );

      final progress = tester.widget<WiredCircularProgress>(
        find.byType(WiredCircularProgress),
      );
      expect(progress.value, isNull);
    });

    testWidgets('strokeWidth defaults to 8', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: WiredCircularProgress(value: 0.5))),
      );

      final progress = tester.widget<WiredCircularProgress>(
        find.byType(WiredCircularProgress),
      );
      expect(progress.strokeWidth, 8.0);
    });

    testWidgets('accepts custom strokeWidth', (tester) async {
      await pumpApp(
        tester,
        WiredCircularProgress(value: 0.5, strokeWidth: 5.0),
      );

      final progress = tester.widget<WiredCircularProgress>(
        find.byType(WiredCircularProgress),
      );
      expect(progress.strokeWidth, 5.0);
    });

    testWidgets('contains SizedBox wrapper', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: WiredCircularProgress(value: 0.5))),
      );

      expect(
        find.descendant(
          of: find.byType(WiredCircularProgress),
          matching: find.byType(SizedBox),
        ),
        findsOneWidget,
      );
    });

    testWidgets('isolates its spin from the page', (tester) async {
      await pumpWired(tester, const WiredCircularProgress());
      expectRepaintIsolation(findWired<WiredCircularProgress>());
      expectPaints(findWired<WiredCircularProgress>());
    });

    testWidgets('colours the ring in as far as the value', (tester) async {
      final theme = WiredThemeData();
      Future<int> filled(double value) async {
        final pixels = await paintWired(
          tester,
          WiredCircularProgress(value: value, size: 96),
          theme: theme,
        );
        return pixels.count(theme.activeColor);
      }

      expect(await filled(0), 0);
      final quarter = await filled(.25);
      final whole = await filled(1);
      expect(quarter, greaterThan(0));
      expect(quarter / whole, closeTo(.25, .04));
    });

    testWidgets('leaves bare paper in the middle of the ring', (tester) async {
      final theme = WiredThemeData();
      final pixels = await paintWired(
        tester,
        const WiredCircularProgress(value: 1, size: 96),
        theme: theme,
      );
      final centre = tester.getCenter(findWired<WiredCircularProgress>());
      expect(pixels.at(centre), theme.fillColor);
    });

    testWidgets('contains CustomPaint for arc', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: WiredCircularProgress(value: 0.5))),
      );

      expect(
        find.descendant(
          of: find.byType(WiredCircularProgress),
          matching: findCustomPaint,
        ),
        findsAtLeast(1),
      );
    });

    testWidgets('indeterminate mode animates', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: WiredCircularProgress())),
      );

      // Pump a few frames to verify animation is running without errors.
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(WiredCircularProgress), findsOneWidget);
    });

    testWidgets('value at 0 renders without error', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: WiredCircularProgress(value: 0.0))),
      );

      expect(find.byType(WiredCircularProgress), findsOneWidget);
    });

    testWidgets('value at 1 renders without error', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: WiredCircularProgress(value: 1.0))),
      );

      expect(find.byType(WiredCircularProgress), findsOneWidget);
    });

    testWidgets('stops scheduling frames once a value arrives', (
      tester,
    ) async {
      await pumpWired(tester, const WiredCircularProgress());
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.binding.hasScheduledFrame, isTrue);

      await pumpWired(tester, const WiredCircularProgress(value: .6));
      // pumpAndSettle times out while the spinner keeps repeating.
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('announces its label and percentage', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpWired(
        tester,
        const WiredCircularProgress(value: .25, semanticLabel: 'Syncing'),
      );

      expect(
        tester.getSemantics(find.byType(WiredCircularProgress)),
        matchesSemantics(label: 'Syncing', value: '25%'),
      );
      semantics.dispose();
    });
  });
}

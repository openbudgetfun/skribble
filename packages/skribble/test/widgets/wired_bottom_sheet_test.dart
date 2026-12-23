import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../helpers/finders.dart';
import '../helpers/pump_app.dart';

void main() {
  group('WiredBottomSheet', () {
    testWidgets('renders without error', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WiredBottomSheet(child: const Text('Sheet content')),
          ),
        ),
      );

      expect(find.byType(WiredBottomSheet), findsOneWidget);
    });

    testWidgets('renders child content', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WiredBottomSheet(child: const Text('Sheet content')),
          ),
        ),
      );

      expect(find.text('Sheet content'), findsOneWidget);
    });

    testWidgets('renders drag handle', (tester) async {
      await pumpApp(tester, WiredBottomSheet(child: const Text('Content')));

      // The drag handle is a 40x4 SizedBox containing a WiredCanvas.
      // There should be at least two WiredCanvas widgets: the top line and
      // the drag handle.
      expect(
        find.descendant(
          of: find.byType(WiredBottomSheet),
          matching: findWiredCanvas,
        ),
        findsNWidgets(2),
      );
    });

    testWidgets('inks round both top corners and runs off the foot', (
      tester,
    ) async {
      await pumpApp(tester, WiredBottomSheet(child: const Text('Content')));

      final theme = WiredThemeData.defaultTheme;
      final paper = paperOf(tester, WiredBottomSheet);
      expect(paper.borderRadius.topLeft, const Radius.circular(24));
      expect(paper.borderRadius.topRight, const Radius.circular(24));
      expect(paper.borderRadius.bottomLeft, Radius.zero);
      expect(paper.strokeWidth, theme.controlStrokeWidth);
      expect(paper.fillColor, theme.fillColor);
      expect(
        tester.getRect(findPaper(WiredBottomSheet)).bottom,
        greaterThan(tester.getRect(find.byType(WiredBottomSheet)).bottom),
      );
    });

    testWidgets('uses Column with MainAxisSize.min', (tester) async {
      await pumpApp(tester, WiredBottomSheet(child: const Text('Content')));

      final column = tester.widget<Column>(
        find.descendant(
          of: find.byType(WiredBottomSheet),
          matching: find.byType(Column),
        ),
      );
      expect(column.mainAxisSize, MainAxisSize.min);
    });

    testWidgets('renders multiple children correctly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WiredBottomSheet(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Text('Item 1'),
                  Text('Item 2'),
                  Text('Item 3'),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Item 1'), findsOneWidget);
      expect(find.text('Item 2'), findsOneWidget);
      expect(find.text('Item 3'), findsOneWidget);
    });
  });

  group('showWiredBottomSheet', () {
    testWidgets('opens a modal bottom sheet', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  unawaited(
                    showWiredBottomSheet<void>(
                      context: context,
                      builder: (context) => const Text('Bottom sheet content'),
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      // Tap the button to open the bottom sheet.
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('Bottom sheet content'), findsOneWidget);
      expect(find.byType(WiredBottomSheet), findsOneWidget);
    });

    testWidgets('wraps builder content in WiredBottomSheet', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  unawaited(
                    showWiredBottomSheet<void>(
                      context: context,
                      builder: (context) => const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('Wrapped content'),
                      ),
                    ),
                  );
                },
                child: const Text('Show'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();

      // The content should be inside a WiredBottomSheet.
      expect(
        find.descendant(
          of: find.byType(WiredBottomSheet),
          matching: find.text('Wrapped content'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('can be dismissed', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  unawaited(
                    showWiredBottomSheet<void>(
                      context: context,
                      builder: (context) => const Text('Dismissible'),
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('Dismissible'), findsOneWidget);

      // Tap the barrier/scrim to dismiss.
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();

      expect(find.text('Dismissible'), findsNothing);
    });

    testWidgets('keeps its content above the home indicator', (tester) async {
      tester.view
        ..physicalSize = const Size(360, 800)
        ..devicePixelRatio = 1
        ..padding = const FakeViewPadding(bottom: 34);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showWiredBottomSheet<void>(
                context: context,
                builder: (_) => const Text('Sheet body'),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(
        tester.getRect(find.text('Sheet body')).bottom,
        lessThanOrEqualTo(800 - 34),
      );
    });
  });
}

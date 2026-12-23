import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble/testing.dart';

import '../helpers/pump_app.dart';

void main() {
  group('WiredSelectableText', () {
    testWidgets('renders without error', (tester) async {
      await pumpApp(tester, WiredSelectableText('Hello World'));
      expect(find.byType(WiredSelectableText), findsOneWidget);
      expect(find.text('Hello World'), findsOneWidget);
    });

    testWidgets('renders with custom style', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: WiredSelectableText(
              'Styled',
              style: TextStyle(fontSize: 24, color: Colors.blue),
            ),
          ),
        ),
      );
      expect(find.text('Styled'), findsOneWidget);
    });

    testWidgets('is selectable', (tester) async {
      await pumpApp(tester, WiredSelectableText('Select me'));
      // SelectableText should be present
      expect(find.byType(SelectableText), findsOneWidget);
    });

    testWidgets('respects maxLines', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: WiredSelectableText('Line 1\nLine 2\nLine 3', maxLines: 2),
          ),
        ),
      );
      final selectableText = tester.widget<SelectableText>(
        find.byType(SelectableText),
      );
      expect(selectableText.maxLines, 2);
    });

    testWidgets('respects textAlign', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: WiredSelectableText('Centered', textAlign: TextAlign.center),
          ),
        ),
      );
      final selectableText = tester.widget<SelectableText>(
        find.byType(SelectableText),
      );
      expect(selectableText.textAlign, TextAlign.center);
    });

    testWidgets('shows cursor when showCursor is true', (tester) async {
      await pumpApp(tester, WiredSelectableText('Cursor', showCursor: true));
      final selectableText = tester.widget<SelectableText>(
        find.byType(SelectableText),
      );
      expect(selectableText.showCursor, isTrue);
    });

    testWidgets('renders within WiredTheme', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: WiredTheme(
            data: WiredThemeData(borderColor: Colors.blueGrey),
            child: Scaffold(body: WiredSelectableText('themed text')),
          ),
        ),
      );
      expect(find.text('themed text'), findsOneWidget);
    });
  });

  group('WiredSelectableText menu', () {
    Future<void> select(WidgetTester tester, {WiredThemeData? theme}) async {
      final data = theme ?? WiredThemeData();
      await pumpWired(
        tester,
        WiredCard(
          color: data.accentAt(1),
          child: const WiredSelectableText('Sorrel for lunch'),
        ),
        theme: data,
      );
      await tester.longPressAt(
        tester.getTopLeft(find.text('Sorrel for lunch')) + const Offset(20, 8),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('a finger gets a strip of buttons on paper', (tester) async {
      final theme = WiredThemeData.cuddly(brightness: Brightness.dark);
      await select(tester, theme: theme);
      expect(find.widgetWithText(WiredTextButton, 'Copy'), findsOneWidget);
      expect(
        find.widgetWithText(WiredTextButton, 'Select all'),
        findsOneWidget,
      );
      // On the paper of the page, not in the ink of the card.
      expect(
        WiredTheme.of(tester.element(find.text('Copy'))).fillColor,
        theme.fillColor,
      );
      expect(crampedText(tester.binding.renderViews.first), isEmpty);
    });

    testWidgets('a finger gets a pin at each end, clear of the words', (
      tester,
    ) async {
      await select(tester);
      final ends = find.byWidgetPredicate(
        (widget) =>
            widget is CustomPaint &&
            '${widget.painter.runtimeType}' == '_PinPainter',
      );
      expect(ends, findsNWidgets(2));
      final start = tester.getRect(ends.first);
      final end = tester.getRect(ends.last);
      // Each stem is as tall as the line. The dot stands over the start, and
      // hangs under the end.
      expect(end.top - start.top, closeTo(5, .1));
      expect(end.bottom - start.bottom, closeTo(5, .1));
      expect(start.bottom - end.top, inInclusiveRange(16, 26));
      for (final pin in [start, end]) {
        expect(pin.width, lessThanOrEqualTo(12));
      }
    });

    testWidgets('a mouse gets a menu at the pointer', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      try {
        await pumpWired(tester, const WiredSelectableText('Sorrel for lunch'));
        final at =
            tester.getTopLeft(find.text('Sorrel for lunch')) +
            const Offset(20, 8);
        await tester.tapAt(at, buttons: kSecondaryButton);
        await tester.pumpAndSettle();
        final row = tester.getRect(find.text('Select all'));
        expect(row.left, greaterThan(at.dx));
        expect(row.left - at.dx, lessThan(48));
        expect(find.byType(WiredTextButton), findsNothing);
        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is CustomPaint &&
                '${widget.painter.runtimeType}' == '_PinPainter',
          ),
          findsNothing,
        );
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('copies the selection', (tester) async {
      final copied = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied.add((call.arguments as Map<Object?, Object?>)['text']);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await select(tester);
      await tester.tap(find.text('Copy'));
      await tester.pumpAndSettle();
      expect(copied, ['Sorrel']);
    });
  });
}

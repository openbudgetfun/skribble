import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble/testing.dart';

import '../helpers/finders.dart';
import '../helpers/pump_app.dart';

void main() {
  group('WiredPopupMenuButton', () {
    testWidgets('renders without error', (tester) async {
      await pumpApp(
        tester,
        WiredPopupMenuButton<String>(
          items: const [WiredPopupMenuItem(value: 'a', child: Text('Item A'))],
        ),
      );

      expect(find.byType(WiredPopupMenuButton<String>), findsOneWidget);
    });

    testWidgets('renders default rough more_vert icon', (tester) async {
      await pumpApp(
        tester,
        WiredPopupMenuButton<String>(
          items: const [WiredPopupMenuItem(value: 'a', child: Text('Item A'))],
        ),
      );

      expect(findWiredGlyph(SkribbleGlyphs.moreVertical), findsOneWidget);
    });

    testWidgets('renders custom icon when provided', (tester) async {
      await pumpApp(
        tester,
        WiredPopupMenuButton<String>(
          icon: const Icon(Icons.menu),
          items: const [WiredPopupMenuItem(value: 'a', child: Text('Item A'))],
        ),
      );

      expect(find.byIcon(Icons.menu), findsOneWidget);
      expect(findWiredGlyph(SkribbleGlyphs.moreVertical), findsNothing);
    });

    testWidgets('shows popup menu items on tap', (tester) async {
      await pumpApp(
        tester,
        WiredPopupMenuButton<String>(
          items: const [
            WiredPopupMenuItem(value: 'a', child: Text('Item A')),
            WiredPopupMenuItem(value: 'b', child: Text('Item B')),
          ],
        ),
      );

      // Tap the popup menu button to open it.
      await tester.tap(find.byType(WiredPopupMenuButton<String>));
      await tester.pumpAndSettle();

      expect(find.text('Item A'), findsOneWidget);
      expect(find.text('Item B'), findsOneWidget);
    });

    testWidgets('items keep the ink padding inside their boxes', (
      tester,
    ) async {
      await pumpApp(
        tester,
        WiredPopupMenuButton<String>(
          items: const [
            WiredPopupMenuItem(value: 'a', child: Text('Item A')),
            WiredPopupMenuItem(value: 'b', child: Text('Item B')),
          ],
        ),
      );
      await tester.tap(find.byType(WiredPopupMenuButton<String>));
      await tester.pumpAndSettle();

      expect(crampedText(tester.binding.renderViews.first), isEmpty);
    });

    testWidgets('keeps an item that destroys something apart, in red', (
      tester,
    ) async {
      final theme = WiredThemeData();
      String? picked;
      await pumpWired(
        tester,
        WiredPopupMenuButton<String>(
          onSelected: (value) => picked = value,
          items: const [
            WiredPopupMenuItem(value: 'a', child: Text('Rename')),
            WiredPopupMenuItem(
              value: 'b',
              isDestructive: true,
              child: Text('Remove'),
            ),
          ],
        ),
        theme: theme,
      );
      await tester.tap(find.byType(WiredPopupMenuButton<String>));
      await tester.pumpAndSettle();

      Color? ink(String label) =>
          DefaultTextStyle.of(tester.element(find.text(label))).style.color;
      expect(ink('Rename'), theme.textColor);
      expect(ink('Remove'), theme.errorColor);
      final rule = find.byWidgetPredicate(
        (widget) => widget is WiredCanvas && widget.painter is WiredLineBase,
      );
      expect(rule, findsOneWidget);
      expect(
        tester.getCenter(rule).dy,
        inExclusiveRange(
          tester.getBottomLeft(find.text('Rename')).dy,
          tester.getTopLeft(find.text('Remove')).dy,
        ),
      );
      expect(crampedText(tester.binding.renderViews.first), isEmpty);

      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(picked, 'b');
    });

    testWidgets('calls onSelected when item is tapped', (tester) async {
      String? selectedValue;

      await pumpApp(
        tester,
        WiredPopupMenuButton<String>(
          items: const [
            WiredPopupMenuItem(value: 'a', child: Text('Item A')),
            WiredPopupMenuItem(value: 'b', child: Text('Item B')),
          ],
          onSelected: (value) {
            selectedValue = value;
          },
        ),
      );

      // Open the popup menu.
      await tester.tap(find.byType(WiredPopupMenuButton<String>));
      await tester.pumpAndSettle();

      // Select Item B.
      await tester.tap(find.text('Item B'));
      await tester.pumpAndSettle();

      expect(selectedValue, 'b');
    });

    testWidgets('has RepaintBoundary wrapper', (tester) async {
      await pumpApp(
        tester,
        WiredPopupMenuButton<String>(
          items: const [WiredPopupMenuItem(value: 'a', child: Text('Item A'))],
        ),
      );

      expect(
        find.descendant(
          of: find.byType(WiredPopupMenuButton<String>),
          matching: find.byType(RepaintBoundary),
        ),
        findsAtLeastNWidgets(1),
      );
    });

    testWidgets('renders with integer value type', (tester) async {
      int? selectedValue;

      await pumpApp(
        tester,
        WiredPopupMenuButton<int>(
          items: const [
            WiredPopupMenuItem(value: 1, child: Text('One')),
            WiredPopupMenuItem(value: 2, child: Text('Two')),
          ],
          onSelected: (value) {
            selectedValue = value;
          },
        ),
      );

      // Open the popup menu.
      await tester.tap(find.byType(WiredPopupMenuButton<int>));
      await tester.pumpAndSettle();

      // Select item.
      await tester.tap(find.text('Two'));
      await tester.pumpAndSettle();

      expect(selectedValue, 2);
    });

    testWidgets('does not call onSelected when null', (tester) async {
      await pumpApp(
        tester,
        WiredPopupMenuButton<String>(
          items: const [WiredPopupMenuItem(value: 'a', child: Text('Item A'))],
          onSelected: null,
        ),
      );

      // Open and select; should not throw.
      await tester.tap(find.byType(WiredPopupMenuButton<String>));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Item A'));
      await tester.pumpAndSettle();

      // No assertion needed; test passes if no error is thrown.
    });
  });

  group('WiredPopupMenuItem', () {
    test('stores value and child', () {
      const item = WiredPopupMenuItem<String>(
        value: 'test',
        child: Text('Test item'),
      );

      expect(item.value, 'test');
      expect(item.child, isA<Text>());
    });
  });

  group('WiredPopupMenuButton current choice', () {
    Future<void> open(WidgetTester tester, {String? initialValue}) async {
      await pumpWired(
        tester,
        WiredPopupMenuButton<String>(
          initialValue: initialValue,
          items: const [
            WiredPopupMenuItem(value: 'a', child: Text('Newest')),
            WiredPopupMenuItem(value: 'b', child: Text('Oldest')),
          ],
        ),
      );
      await tester.tap(find.byType(WiredPopupMenuButton<String>));
      await tester.pumpAndSettle();
    }

    FontWeight? weightOf(WidgetTester tester, String label) =>
        DefaultTextStyle.of(tester.element(find.text(label))).style.fontWeight;

    testWidgets('marks the item with initialValue', (tester) async {
      await open(tester, initialValue: 'b');
      expect(weightOf(tester, 'Oldest'), FontWeight.bold);
      expect(weightOf(tester, 'Newest'), isNot(FontWeight.bold));
    });

    testWidgets('marks nothing without one', (tester) async {
      await open(tester);
      expect(weightOf(tester, 'Oldest'), isNot(FontWeight.bold));
      expect(weightOf(tester, 'Newest'), isNot(FontWeight.bold));
    });

    testWidgets('writes in the theme ink on its own paper at night', (
      tester,
    ) async {
      final theme = WiredThemeData.colorway(
        WiredColorway.sunny,
        brightness: Brightness.dark,
      );
      await pumpWired(
        tester,
        WiredPopupMenuButton<String>(
          items: const [WiredPopupMenuItem(value: 'a', child: Text('Newest'))],
        ),
        theme: theme,
      );
      await tester.tap(find.byType(WiredPopupMenuButton<String>));
      await tester.pumpAndSettle();
      expect(
        DefaultTextStyle.of(tester.element(find.text('Newest'))).style.color,
        theme.textColor,
      );
    });
  });

  group('WiredPopupMenuButton keyboard and place', () {
    const items = [
      WiredPopupMenuItem(value: 'a', child: Text('Rename')),
      WiredPopupMenuItem(value: 'b', child: Text('Remove')),
    ];

    testWidgets('the arrow keys move, and Enter picks', (tester) async {
      String? picked;
      await pumpWired(
        tester,
        WiredPopupMenuButton<String>(
          items: items,
          onSelected: (value) => picked = value,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(picked, 'b');
    });

    for (final direction in TextDirection.values) {
      testWidgets('lines up with its button at the edge in $direction', (
        tester,
      ) async {
        await pumpWired(
          tester,
          const WiredPopupMenuButton<String>(items: items),
          alignment: direction == TextDirection.ltr
              ? Alignment.topRight
              : Alignment.topLeft,
          textDirection: direction,
        );
        await tester.tap(find.byType(WiredPopupMenuButton<String>));
        await tester.pumpAndSettle();
        final screen = Offset.zero & tester.view.physicalSize / 3;
        for (final label in ['Rename', 'Remove']) {
          final rect = tester.getRect(find.text(label));
          expect(screen.contains(rect.topLeft), isTrue);
          expect(screen.contains(rect.bottomRight), isTrue);
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('is a button that says it opens a menu', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpWired(tester, const WiredPopupMenuButton<String>(items: items));
      expect(
        find.semantics.byLabel('Show menu'),
        isSemantics(isButton: true, hasExpandedState: true),
      );
      handle.dispose();
    });
  });
}

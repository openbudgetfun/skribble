import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble/testing.dart';

import '../helpers/skribble_test_support.dart';

void main() {
  // The menu opens in the overlay, so what is inside the field is the choice.
  Finder inField(String label) => find.descendant(
    of: findWired<WiredCombo<String>>(),
    matching: find.text(label),
  );

  for (final direction in TextDirection.values) {
    testWidgets('selected label has an inset in $direction', (tester) async {
      await pumpApp(
        tester,
        Directionality(
          textDirection: direction,
          child: SizedBox(
            width: 320,
            child: WiredCombo<String>.options(
              value: 'paper',
              options: const {'paper': Text('Paper'), 'ink': Text('Ink')},
            ),
          ),
        ),
      );
      final field = tester.getRect(find.byType(WiredCombo<String>));
      final label = tester.getRect(find.text('Paper'));
      final inset = direction == TextDirection.ltr
          ? label.left - field.left
          : field.right - label.right;
      expect(inset, greaterThanOrEqualTo(16));
      expect(label.center.dy, closeTo(field.center.dy, 1));
      final arrow = tester.getRect(findWiredGlyph(SkribbleGlyphs.chevronDown));
      expect(arrow.center.dy, closeTo(field.center.dy, 1));
      expect(
        direction == TextDirection.ltr
            ? field.right - arrow.right
            : arrow.left - field.left,
        greaterThanOrEqualTo(16),
      );
    });
  }

  testWidgets('empty fields retain their own border', (tester) async {
    await pumpApp(tester, const WiredCombo<String>(items: []));
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is WiredCanvas &&
            widget.painter is WiredRoundedRectangleBase,
      ),
      findsOneWidget,
    );
    expect(tester.getSize(find.byType(WiredCombo<String>)).height, 48);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an empty selection shows the hint until one is picked', (
    tester,
  ) async {
    final theme = WiredThemeData();
    await pumpWired(
      tester,
      WiredCombo<String>.options(
        options: const {'a': Text('Alpha'), 'b': Text('Beta')},
        hint: 'Choose one…',
      ),
      theme: theme,
    );
    expect(
      DefaultTextStyle.of(
        tester.element(find.text('Choose one…')),
      ).style.color,
      theme.disabledTextColor,
    );

    await tester.tap(findWired<WiredCombo<String>>());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beta').last);
    await tester.pumpAndSettle();
    expect(find.text('Choose one…').hitTestable(), findsNothing);
    expect(find.text('Beta').hitTestable(), findsOneWidget);
  });

  testWidgets('long labels and large text fit without covering the indicator', (
    tester,
  ) async {
    const label = 'A long paper name that must fit the field';
    await pumpApp(
      tester,
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(3)),
        child: SizedBox(
          width: 180,
          child: WiredCombo<String>.options(
            value: 'paper',
            options: const {'paper': Text(label)},
          ),
        ),
      ),
    );
    final field = tester.getRect(find.byType(WiredCombo<String>));
    final text = tester.getRect(find.text(label));
    final arrow = tester.getRect(findWiredGlyph(SkribbleGlyphs.chevronDown));
    expect(field.height, 96);
    expect(text.right, lessThan(arrow.left));
    expect(text.top, greaterThan(field.top));
    expect(text.bottom, lessThan(field.bottom));
    expect(tester.takeException(), isNull);
  });

  testWidgets('menu keeps disabled items and per-item tap callbacks', (
    tester,
  ) async {
    var tapped = 0;
    await pumpApp(
      tester,
      WiredCombo<String>(
        value: 'paper',
        items: [
          const DropdownMenuItem(value: 'paper', child: Text('Paper')),
          const DropdownMenuItem(
            value: 'ink',
            enabled: false,
            child: Text('Ink'),
          ),
          DropdownMenuItem(
            value: 'ideas',
            onTap: () => tapped++,
            child: const Text('Ideas'),
          ),
        ],
      ),
    );
    await tester.tap(findWired<WiredCombo<String>>());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ink').last);
    await tester.pumpAndSettle();
    expect(inField('Paper'), findsOneWidget);
    await tester.tap(find.text('Ideas').last);
    await tester.pumpAndSettle();
    expect(tapped, 1);
    expect(inField('Ideas'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('options maps labels and updates an uncontrolled selection', (
    tester,
  ) async {
    await pumpApp(
      tester,
      WiredCombo<String>.options(
        value: 'a',
        options: const {'a': Text('Alpha'), 'b': Text('Beta')},
      ),
    );
    await tester.tap(findWired<WiredCombo<String>>());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beta').last);
    await tester.pumpAndSettle();
    expect(inField('Beta'), findsOneWidget);
  });
  testWidgets(
    'options preserves caller ownership and accepts external changes',
    (tester) async {
      String? received;
      Widget subject(String value) => WiredCombo<String>.options(
        value: value,
        options: const {'a': Text('Alpha'), 'b': Text('Beta')},
        onChanged: (value) {
          received = value;
          return true;
        },
      );
      await pumpApp(tester, subject('a'));
      await tester.tap(findWired<WiredCombo<String>>());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Beta').last);
      await tester.pumpAndSettle();
      expect(received, 'b');
      expect(inField('Alpha'), findsOneWidget);
      await pumpApp(tester, subject('b'));
      expect(inField('Beta'), findsOneWidget);
    },
  );

  group('WiredCombo', () {
    testWidgets('renders without error', (tester) async {
      await pumpApp(
        tester,
        WiredCombo<String>(
          value: 'a',
          items: const [
            DropdownMenuItem(value: 'a', child: Text('Option A')),
            DropdownMenuItem(value: 'b', child: Text('Option B')),
          ],
        ),
      );

      expect(find.byType(WiredCombo<String>), findsOneWidget);
    });

    testWidgets('shows dropdown items', (tester) async {
      await pumpApp(
        tester,
        WiredCombo<String>(
          value: 'a',
          items: const [
            DropdownMenuItem(value: 'a', child: Text('Option A')),
            DropdownMenuItem(value: 'b', child: Text('Option B')),
          ],
        ),
      );

      // The selected value should be visible.
      expect(find.text('Option A'), findsOneWidget);

      // Tap the dropdown to open it.
      await tester.tap(findWired<WiredCombo<String>>());
      await tester.pumpAndSettle();

      // Both items should now be visible in the dropdown overlay.
      expect(find.text('Option A'), findsAtLeast(1));
      expect(find.text('Option B'), findsAtLeast(1));
    });

    testWidgets('calls onChanged when item selected', (tester) async {
      String? changedValue;

      await pumpApp(
        tester,
        WiredCombo<String>(
          value: 'a',
          items: const [
            DropdownMenuItem(value: 'a', child: Text('Option A')),
            DropdownMenuItem(value: 'b', child: Text('Option B')),
          ],
          onChanged: (value) {
            changedValue = value;
            return false;
          },
        ),
      );

      // Open the dropdown.
      await tester.tap(findWired<WiredCombo<String>>());
      await tester.pumpAndSettle();

      // Select the second option from the overlay.
      await tester.tap(find.text('Option B').last);
      await tester.pumpAndSettle();

      expect(changedValue, 'b');
    });

    testWidgets('renders with null value', (tester) async {
      await pumpApp(
        tester,
        WiredCombo<String>(
          items: const [
            DropdownMenuItem(value: 'a', child: Text('Option A')),
            DropdownMenuItem(value: 'b', child: Text('Option B')),
          ],
        ),
      );

      expect(find.byType(WiredCombo<String>), findsOneWidget);
    });

    testWidgets('contains WiredCanvas for border and triangle', (tester) async {
      await pumpApp(
        tester,
        WiredCombo<String>(
          value: 'a',
          items: const [DropdownMenuItem(value: 'a', child: Text('Option A'))],
        ),
      );

      expect(findWiredCanvas, findsWidgets);
    });

    testWidgets('updates value when parent changes', (tester) async {
      await pumpApp(
        tester,
        WiredCombo<String>(
          value: 'a',
          items: const [
            DropdownMenuItem(value: 'a', child: Text('Option A')),
            DropdownMenuItem(value: 'b', child: Text('Option B')),
          ],
        ),
      );

      expect(find.text('Option A'), findsOneWidget);

      // Rebuild with different value
      await pumpApp(
        tester,
        WiredCombo<String>(
          value: 'b',
          items: const [
            DropdownMenuItem(value: 'a', child: Text('Option A')),
            DropdownMenuItem(value: 'b', child: Text('Option B')),
          ],
        ),
      );

      expect(find.text('Option B'), findsOneWidget);
    });

    testWidgets('renders within WiredTheme', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: WiredTheme(
            data: WiredThemeData(borderColor: Colors.teal),
            child: Scaffold(
              body: WiredCombo<String>(
                value: 'A',
                items: const [
                  DropdownMenuItem(value: 'A', child: Text('A')),
                  DropdownMenuItem(value: 'B', child: Text('B')),
                ],
                onChanged: (_) => true,
              ),
            ),
          ),
        ),
      );
      expect(find.byType(WiredCombo<String>), findsOneWidget);
    });
  });

  group('WiredCombo menu', () {
    const items = [
      DropdownMenuItem(value: 'south', child: Text('South window')),
      DropdownMenuItem(value: 'back', child: Text('Back step')),
      DropdownMenuItem(value: 'glass', child: Text('Greenhouse')),
    ];

    TextStyle styleOf(WidgetTester tester, String label) =>
        DefaultTextStyle.of(tester.element(find.text(label).last)).style;

    testWidgets('opens under the field, as wide as the field', (tester) async {
      await pumpWired(
        tester,
        const SizedBox(
          width: 240,
          child: WiredCombo<String>(value: 'south', items: items),
        ),
        alignment: Alignment.topCenter,
      );
      final field = tester.getRect(findWired<WiredCombo<String>>());
      await tester.tap(findWired<WiredCombo<String>>());
      await tester.pumpAndSettle();
      final first = tester.getRect(find.text('South window').last);
      final last = tester.getRect(find.text('Greenhouse'));
      expect(first.top, greaterThan(field.bottom));
      expect(first.left, greaterThan(field.left));
      expect(last.right, lessThan(field.right));
      expect(crampedText(tester.binding.renderViews.first), isEmpty);
    });

    testWidgets('marks the current choice', (tester) async {
      final theme = WiredThemeData.cuddly(brightness: Brightness.dark);
      await pumpWired(
        tester,
        const WiredCombo<String>(value: 'back', items: items),
        theme: theme,
      );
      await tester.tap(findWired<WiredCombo<String>>());
      await tester.pumpAndSettle();
      expect(styleOf(tester, 'Back step').fontWeight, FontWeight.bold);
      expect(
        styleOf(tester, 'Back step').color,
        theme.onColor(theme.markerColor),
      );
      expect(styleOf(tester, 'Greenhouse').color, theme.textColor);
    });

    testWidgets('the arrow keys choose, and Enter picks', (tester) async {
      String? picked;
      await pumpWired(
        tester,
        WiredCombo<String>(
          value: 'south',
          items: items,
          onChanged: (value) {
            picked = value;
            return false;
          },
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(picked, 'back');
      expect(inField('Back step'), findsOneWidget);
    });

    testWidgets('Escape and a tap outside leave the choice alone', (
      tester,
    ) async {
      await pumpWired(
        tester,
        const WiredCombo<String>(value: 'south', items: items),
      );
      await tester.tap(findWired<WiredCombo<String>>());
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Greenhouse'), findsNothing);

      await tester.tap(findWired<WiredCombo<String>>());
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(find.text('Greenhouse'), findsNothing);
      expect(inField('South window'), findsOneWidget);
    });

    testWidgets('says whether it is open', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpWired(
        tester,
        const WiredCombo<String>(value: 'south', items: items),
      );
      expect(
        tester.getSemantics(inField('South window')),
        isSemantics(
          label: 'South window',
          isButton: true,
          hasExpandedState: true,
          isExpanded: false,
          isEnabled: true,
          hasEnabledState: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('scrolls a long list to the current choice', (tester) async {
      tester.view
        ..physicalSize = const Size(360, 480)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpWired(
        tester,
        WiredCombo<int>(
          value: 28,
          items: [
            for (var day = 1; day <= 30; day++)
              DropdownMenuItem(value: day, child: Text('Day $day')),
          ],
        ),
      );
      await tester.tap(findWired<WiredCombo<int>>());
      await tester.pumpAndSettle();
      expect(find.text('Day 28').last.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

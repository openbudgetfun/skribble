import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../helpers/skribble_test_support.dart';

void main() {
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
      tester.widget<Text>(find.text('Choose one…')).style?.color,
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
    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ink').last);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<DropdownButton<String>>(find.byType(DropdownButton<String>))
          .value,
      'paper',
    );
    await tester.tap(find.text('Ideas').last);
    await tester.pumpAndSettle();
    expect(tapped, 1);
    expect(
      tester
          .widget<DropdownButton<String>>(find.byType(DropdownButton<String>))
          .value,
      'ideas',
    );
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
    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beta').last);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<DropdownButton<String>>(find.byType(DropdownButton<String>))
          .value,
      'b',
    );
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
      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Beta').last);
      await tester.pumpAndSettle();
      expect(received, 'b');
      expect(
        tester
            .widget<DropdownButton<String>>(find.byType(DropdownButton<String>))
            .value,
        'a',
      );
      await pumpApp(tester, subject('b'));
      expect(
        tester
            .widget<DropdownButton<String>>(find.byType(DropdownButton<String>))
            .value,
        'b',
      );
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
      await tester.tap(find.byType(DropdownButton<String>));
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
      await tester.tap(find.byType(DropdownButton<String>));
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
}

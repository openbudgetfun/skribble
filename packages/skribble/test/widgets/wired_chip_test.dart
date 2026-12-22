import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../helpers/finders.dart';
import '../helpers/pixels.dart';
import '../helpers/pump_app.dart';

void main() {
  group('WiredChip', () {
    testWidgets('renders without error', (tester) async {
      await pumpApp(tester, WiredChip(label: const Text('Chip')));

      expect(find.byType(WiredChip), findsOneWidget);
    });

    testWidgets('renders label text', (tester) async {
      await pumpApp(tester, WiredChip(label: const Text('My Label')));

      expect(find.text('My Label'), findsOneWidget);
    });

    testWidgets('renders avatar when provided', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WiredChip(
              label: const Text('Chip'),
              avatar: const Icon(Icons.person),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.person), findsOneWidget);
    });

    testWidgets('does not render avatar when not provided', (tester) async {
      await pumpApp(tester, WiredChip(label: const Text('Chip')));

      expect(find.byIcon(Icons.person), findsNothing);
    });

    testWidgets('renders rough delete icon when onDeleted is provided', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WiredChip(label: const Text('Chip'), onDeleted: () {}),
          ),
        ),
      );

      expect(findWiredGlyph(SkribbleGlyphs.close), findsOneWidget);
    });

    testWidgets('does not render delete icon when onDeleted is null', (
      tester,
    ) async {
      await pumpApp(tester, WiredChip(label: const Text('Chip')));

      expect(findWiredGlyph(SkribbleGlyphs.close), findsNothing);
    });

    testWidgets('calls onDeleted when delete icon is tapped', (tester) async {
      var deleted = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WiredChip(
              label: const Text('Chip'),
              onDeleted: () => deleted = true,
            ),
          ),
        ),
      );

      await tester.tap(findWiredGlyph(SkribbleGlyphs.close));
      await tester.pump();

      expect(deleted, isTrue);
    });

    testWidgets('is at least kWiredChipHeight tall', (tester) async {
      await pumpApp(tester, WiredChip(label: const Text('Chip')));
      expect(
        tester.getSize(find.byType(WiredChip)).height,
        kWiredChipHeight,
      );
    });

    testWidgets('contains WiredCanvas for the rounded rectangle border', (
      tester,
    ) async {
      await pumpApp(tester, WiredChip(label: const Text('Chip')));

      expect(
        find.descendant(of: find.byType(WiredChip), matching: findWiredCanvas),
        findsOneWidget,
      );
    });

    testWidgets('renders avatar and label together with spacing', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WiredChip(
              label: const Text('Tagged'),
              avatar: const CircleAvatar(child: Text('A')),
            ),
          ),
        ),
      );

      expect(find.text('Tagged'), findsOneWidget);
      expect(find.text('A'), findsOneWidget);
    });

    testWidgets('contains RepaintBoundary wrapper', (tester) async {
      await pumpApp(tester, WiredChip(label: const Text('Chip')));

      // WiredChip uses buildWiredElement which wraps with RepaintBoundary.
      expect(
        find.descendant(
          of: find.byType(WiredChip),
          matching: findRepaintBoundary,
        ),
        findsOneWidget,
      );
    });

    testWidgets('property defaults are correct', (tester) async {
      const chip = WiredChip(label: Text('Chip'));

      expect(chip.avatar, isNull);
      expect(chip.onDeleted, isNull);
    });

    testWidgets('shrinks a long label to fit a narrow chip', (tester) async {
      await pumpWired(
        tester,
        SizedBox(
          width: 140,
          child: WiredChip(label: const Text('Very long chip label')),
        ),
      );

      final label = find.text('Very long chip label');
      final chip = tester.getRect(find.byType(WiredChip));
      expect(
        tester.getRect(label).width,
        lessThan(tester.getSize(label).width),
      );
      // The label keeps the button padding from the ink on both sides.
      expect(
        tester.getRect(label).left - chip.left,
        greaterThanOrEqualTo(kWiredButtonPadding.left - 0.01),
      );
      expect(
        chip.right - tester.getRect(label).right,
        greaterThanOrEqualTo(kWiredButtonPadding.right - 0.01),
      );
    });
  });

  group('WiredChip paper', () {
    testWidgets('stands on paper of its own, at the shared chip height', (
      tester,
    ) async {
      final theme = WiredThemeData();
      final pixels = await paintWired(
        tester,
        const ColoredBox(
          color: WiredPalette.mint,
          child: Padding(
            padding: EdgeInsets.all(20),
            child: WiredChip(label: Text('Tulip')),
          ),
        ),
        theme: theme,
      );
      final chip = tester.getRect(find.byType(WiredChip));
      expect(chip.height, greaterThanOrEqualTo(kWiredChipHeight));
      expect(
        pixels.at(tester.getTopLeft(find.text('Tulip')) - const Offset(4, 2)),
        theme.fillColor,
      );
    });
  });
}

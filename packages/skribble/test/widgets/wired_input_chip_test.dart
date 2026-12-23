import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../helpers/skribble_test_support.dart';

void main() {
  group('WiredInputChip', () {
    testWidgets('renders label', (tester) async {
      await pumpApp(tester, WiredInputChip(label: Text('Tag')));
      expect(find.text('Tag'), findsOneWidget);
      expect(find.byType(WiredInputChip), findsOneWidget);
    });

    testWidgets('shows delete icon when onDeleted set', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WiredInputChip(label: const Text('X'), onDeleted: () {}),
          ),
        ),
      );
      expect(findWiredGlyph(SkribbleGlyphs.close), findsOneWidget);
    });

    testWidgets('calls onDeleted', (tester) async {
      var deleted = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WiredInputChip(
              label: const Text('Del'),
              onDeleted: () => deleted = true,
            ),
          ),
        ),
      );
      await tester.tap(findWiredGlyph(SkribbleGlyphs.close));
      expect(deleted, isTrue);
    });

    testWidgets('calls onSelected with toggled value', (tester) async {
      bool? val;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WiredInputChip(
              label: const Text('Sel'),
              onSelected: (v) => val = v,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Sel'));
      expect(val, isTrue);
    });

    testWidgets('renders avatar', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: WiredInputChip(
              label: Text('Name'),
              avatar: CircleAvatar(child: Text('A')),
            ),
          ),
        ),
      );
      expect(find.byType(CircleAvatar), findsOneWidget);
    });

    testWidgets('a disabled chip mutes its ink and fades its avatar', (
      tester,
    ) async {
      final theme = WiredThemeData();
      for (final (selected, line) in [
        (false, theme.disabledBorderColor),
        (true, theme.disabledTextColor),
      ]) {
        await pumpWired(
          tester,
          WiredInputChip(
            label: const Text('Off'),
            avatar: const SizedBox.square(dimension: 20),
            selected: selected,
            enabled: false,
          ),
          theme: theme,
        );
        final painter =
            tester.widget<WiredCanvas>(findWiredCanvas).painter
                as WiredRoundedRectangleBase;
        expect(painter.borderColor, line);
        expect(
          DefaultTextStyle.of(tester.element(find.text('Off'))).style.color,
          theme.disabledTextColor,
        );
        expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, .6);
      }
    });
  });

  group('WiredActionChip', () {
    testWidgets('renders label', (tester) async {
      await pumpApp(tester, WiredActionChip(label: Text('Action')));
      expect(find.text('Action'), findsOneWidget);
    });

    testWidgets('calls onPressed', (tester) async {
      var pressed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WiredActionChip(
              label: const Text('Go'),
              onPressed: () => pressed = true,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Go'));
      expect(pressed, isTrue);
    });

    testWidgets('renders avatar', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: WiredActionChip(
              label: Text('Share'),
              avatar: Icon(Icons.share, size: 16),
            ),
          ),
        ),
      );
      expect(find.byIcon(Icons.share), findsOneWidget);
    });
  });
}

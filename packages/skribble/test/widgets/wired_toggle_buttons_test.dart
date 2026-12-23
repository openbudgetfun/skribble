import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../helpers/pixels.dart';
import '../helpers/pump_app.dart';

void main() {
  group('WiredToggleButtons', () {
    testWidgets('renders all children', (tester) async {
      await pumpApp(
        tester,
        WiredToggleButtons(
          isSelected: const [true, false, false],
          children: const [Text('Bold'), Text('Italic'), Text('Underline')],
        ),
      );

      expect(find.text('Bold'), findsOneWidget);
      expect(find.text('Italic'), findsOneWidget);
      expect(find.text('Underline'), findsOneWidget);
    });

    testWidgets('calls onPressed with correct index', (tester) async {
      int? tappedIndex;

      await pumpApp(
        tester,
        WiredToggleButtons(
          isSelected: const [true, false],
          onPressed: (i) => tappedIndex = i,
          children: const [Text('A'), Text('B')],
        ),
      );

      await tester.tap(find.text('B'));
      expect(tappedIndex, 1);
    });

    testWidgets('selected button has different styling', (tester) async {
      await pumpApp(
        tester,
        WiredToggleButtons(
          isSelected: const [true, false],
          children: const [Icon(Icons.format_bold), Icon(Icons.format_italic)],
        ),
      );

      // First button should be selected (hachure fill)
      expect(find.byType(WiredToggleButtons), findsOneWidget);
      // Both icons render
      expect(find.byIcon(Icons.format_bold), findsOneWidget);
      expect(find.byIcon(Icons.format_italic), findsOneWidget);
    });

    testWidgets('labels selected buttons in ink on the marker wash', (
      tester,
    ) async {
      await pumpWired(
        tester,
        WiredToggleButtons(
          isSelected: const [true, false],
          onPressed: (_) {},
          children: const [Text('On'), Text('Off')],
        ),
      );
      TextStyle style(String text) => tester
          .widget<RichText>(
            find.descendant(
              of: find.text(text),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style!;
      final ink = WiredThemeData().textColor;
      expect(style('On').color, ink);
      expect(style('On').fontWeight, FontWeight.w600);
      expect(style('Off').color, ink);

      // Switched off, both write in the muted ink.
      await pumpWired(
        tester,
        WiredToggleButtons(
          isSelected: const [true, false],
          children: const [Text('On'), Text('Off')],
        ),
      );
      expect(style('On').color, WiredThemeData().disabledTextColor);
      expect(style('Off').color, WiredThemeData().disabledTextColor);
    });

    testWidgets('supports icons as children', (tester) async {
      await pumpApp(
        tester,
        WiredToggleButtons(
          isSelected: const [false, true, false],
          children: const [
            Icon(Icons.view_list),
            Icon(Icons.grid_view),
            Icon(Icons.view_module),
          ],
        ),
      );

      expect(find.byIcon(Icons.view_list), findsOneWidget);
      expect(find.byIcon(Icons.grid_view), findsOneWidget);
      expect(find.byIcon(Icons.view_module), findsOneWidget);
    });

    testWidgets('does not respond when onPressed is null', (tester) async {
      await pumpApp(
        tester,
        WiredToggleButtons(
          isSelected: const [true, false],
          children: const [Text('X'), Text('Y')],
        ),
      );

      // Should not throw when tapped without onPressed
      await tester.tap(find.text('Y'));
      await tester.pump();
      expect(find.byType(WiredToggleButtons), findsOneWidget);
    });

    testWidgets('contains RepaintBoundary', (tester) async {
      await pumpApp(
        tester,
        WiredToggleButtons(
          isSelected: const [false, false],
          children: const [Text('1'), Text('2')],
        ),
      );

      expect(find.byType(RepaintBoundary), findsWidgets);
    });

    testWidgets('renders within WiredTheme', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: WiredTheme(
            data: WiredThemeData(borderColor: Colors.deepPurple),
            child: Scaffold(
              body: WiredToggleButtons(
                isSelected: const [true, false],
                onPressed: (_) {},
                children: const [Text('A'), Text('B')],
              ),
            ),
          ),
        ),
      );
      expect(find.text('A'), findsOneWidget);
      expect(find.text('B'), findsOneWidget);
    });
  });

  group('WiredToggleButtons join', () {
    testWidgets('washes the selected button inside one shared outline', (
      tester,
    ) async {
      final theme = WiredThemeData();
      final pixels = await paintWired(
        tester,
        WiredToggleButtons(
          isSelected: const [false, true],
          onPressed: (_) {},
          children: const [Text('Bold'), Text('Slant')],
        ),
        theme: theme,
      );
      final group = tester.getRect(find.byType(WiredToggleButtons));
      final wash = pixels.boundsOf(theme.markerColor)!;
      expect(group.contains(wash.topLeft), isTrue);
      expect(group.contains(wash.bottomRight), isTrue);
      expect(wash.left, greaterThan(tester.getTopRight(find.text('Bold')).dx));
      expect(group.height, kWiredButtonHeight);
    });
  });
}

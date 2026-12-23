import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../helpers/skribble_test_support.dart';

void main() {
  group('WiredSnackBarContent', () {
    testWidgets('renders without error', (tester) async {
      await pumpApp(
        tester,
        WiredSnackBarContent(child: const Text('Snack bar message')),
      );

      expect(find.byType(WiredSnackBarContent), findsOneWidget);
    });

    testWidgets('renders child content', (tester) async {
      await pumpApp(
        tester,
        WiredSnackBarContent(child: const Text('Hello snack bar')),
      );

      expect(find.text('Hello snack bar'), findsOneWidget);
    });

    testWidgets('renders action widget when provided', (tester) async {
      await pumpApp(
        tester,
        WiredSnackBarContent(
          action: TextButton(onPressed: () {}, child: const Text('UNDO')),
          child: const Text('Message'),
        ),
      );

      expect(find.text('Message'), findsOneWidget);
      expect(find.text('UNDO'), findsOneWidget);
    });

    testWidgets('does not render action when null', (tester) async {
      await pumpApp(
        tester,
        WiredSnackBarContent(child: const Text('No action')),
      );

      expect(find.byType(TextButton), findsNothing);
    });

    testWidgets('contains Row for layout', (tester) async {
      await pumpApp(
        tester,
        WiredSnackBarContent(child: const Text('Row test')),
      );

      expect(
        find.descendant(
          of: find.byType(WiredSnackBarContent),
          matching: find.byType(Row),
        ),
        findsOneWidget,
      );
    });

    testWidgets('wraps child with DefaultTextStyle', (tester) async {
      await pumpApp(
        tester,
        WiredSnackBarContent(child: const Text('Styled text')),
      );

      expect(
        find.descendant(
          of: find.byType(WiredSnackBarContent),
          matching: find.byType(DefaultTextStyle),
        ),
        findsAtLeast(1),
      );
    });

    testWidgets('child is wrapped in Expanded', (tester) async {
      await pumpApp(
        tester,
        WiredSnackBarContent(child: const Text('Expanded test')),
      );

      expect(
        find.descendant(
          of: find.byType(WiredSnackBarContent),
          matching: find.byType(Expanded),
        ),
        findsOneWidget,
      );
    });
  });

  group('showWiredSnackBar', () {
    testWidgets('shows a SnackBar', (tester) async {
      await pumpApp(
        tester,
        Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () {
                showWiredSnackBar(
                  context,
                  content: const Text('Snack message'),
                );
              },
              child: const Text('Show'),
            );
          },
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();

      expect(find.text('Snack message'), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('SnackBar has floating behavior', (tester) async {
      await pumpApp(
        tester,
        Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () {
                showWiredSnackBar(context, content: const Text('Floating'));
              },
              child: const Text('Show'),
            );
          },
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();

      final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
      expect(snackBar.behavior, SnackBarBehavior.floating);
    });

    testWidgets('SnackBar has transparent background', (tester) async {
      await pumpApp(
        tester,
        Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () {
                showWiredSnackBar(context, content: const Text('Transparent'));
              },
              child: const Text('Show'),
            );
          },
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();

      final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
      expect(snackBar.backgroundColor, Colors.transparent);
      expect(snackBar.elevation, 0);
    });

    testWidgets('SnackBar uses zero padding', (tester) async {
      await pumpApp(
        tester,
        Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () {
                showWiredSnackBar(context, content: const Text('Zero padding'));
              },
              child: const Text('Show'),
            );
          },
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();

      final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
      expect(snackBar.padding, EdgeInsets.zero);
    });
  });

  group('showWiredSnackBar slip', () {
    Future<void> show(
      WidgetTester tester,
      void Function(BuildContext context) open, {
      WiredThemeData? theme,
      Color? card,
    }) async {
      final button = Builder(
        builder: (context) => WiredButton(
          onPressed: () => open(context),
          child: const Text('Show'),
        ),
      );
      await pumpWired(
        tester,
        card == null ? button : WiredCard(color: card, child: button),
        theme: theme,
      );
      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();
    }

    RoughBoxDecoration slip(WidgetTester tester) => tester
        .widgetList<Container>(
          find.descendant(
            of: findWired<WiredSnackBarContent>(),
            matching: find.byType(Container),
          ),
        )
        .map((box) => box.decoration)
        .whereType<RoughBoxDecoration>()
        .first;

    TextStyle styleOf(WidgetTester tester, String text) =>
        DefaultTextStyle.of(tester.element(find.text(text))).style;

    testWidgets('writes plain content on paper, in the theme font', (
      tester,
    ) async {
      final theme = WiredThemeData();
      await show(
        tester,
        (context) => showWiredSnackBar(context, content: const Text('Saved.')),
        theme: theme,
      );
      expect(findWired<WiredSnackBarContent>(), findsOneWidget);
      expect(slip(tester).fillStyle?.color, theme.fillColor);
      expect(slip(tester).borderStyle?.width, theme.controlStrokeWidth);
      final style = styleOf(tester, 'Saved.');
      expect(style.fontFamily, theme.qualifiedFontFamily);
      expect(style.fontSize, 16);
      expect(style.color, theme.textColor);
    });

    testWidgets('leaves content of your own as it is', (tester) async {
      await show(
        tester,
        (context) => showWiredSnackBar(
          context,
          content: const WiredSnackBarContent(child: Text('Mine')),
        ),
      );
      expect(findWired<WiredSnackBarContent>(), findsOneWidget);
    });

    testWidgets('draws leading before the words', (tester) async {
      await show(
        tester,
        (context) => showWiredSnackBar(
          context,
          leading: const WiredDoodle(
            kind: WiredDoodleKind.flower,
            size: 24,
          ),
          content: const Text('Watered.'),
        ),
      );
      final flower = tester.getRect(findWired<WiredDoodle>());
      final words = tester.getRect(find.text('Watered.'));
      expect(flower.right, lessThan(words.left));
      expect(flower.center.dy, closeTo(words.center.dy, 2));
    });

    testWidgets('an action runs, then closes the snack bar', (tester) async {
      var undone = 0;
      await show(
        tester,
        (context) => showWiredSnackBar(
          context,
          content: const Text('Note deleted'),
          action: SnackBarAction(label: 'Undo', onPressed: () => undone++),
        ),
      );
      expect(find.widgetWithText(WiredTextButton, 'Undo'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(undone, 1);
      expect(find.text('Note deleted'), findsNothing);
    });

    testWidgets('a coloured slip takes ink that reads on it', (tester) async {
      final theme = WiredThemeData.cuddly(brightness: Brightness.dark);
      final wash = theme.accentAt(2);
      await show(
        tester,
        (context) => showWiredSnackBar(
          context,
          color: wash,
          content: const Text('Saved.'),
        ),
        theme: theme,
      );
      expect(slip(tester).fillStyle?.color, wash);
      expect(styleOf(tester, 'Saved.').color, theme.onColor(wash));
    });

    testWidgets('opened from a coloured card, it lies on the page', (
      tester,
    ) async {
      final theme = WiredThemeData.cuddly(brightness: Brightness.dark);
      await show(
        tester,
        (context) => showWiredSnackBar(context, content: const Text('Saved.')),
        theme: theme,
        card: theme.accentAt(0),
      );
      expect(slip(tester).fillStyle?.color, theme.fillColor);
    });

    testWidgets('stays short enough to read on a wide screen', (tester) async {
      tester.view
        ..physicalSize = const Size(1280, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await show(
        tester,
        (context) => showWiredSnackBar(context, content: const Text('Saved.')),
      );
      final width = tester.getSize(findWired<WiredSnackBarContent>()).width;
      expect(width, lessThanOrEqualTo(560));
    });
  });
}

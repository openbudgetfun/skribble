import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble/testing.dart';

import '../helpers/finders.dart';
import '../helpers/pixels.dart';
import '../helpers/pump_app.dart';

void main() {
  group('WiredDialog', () {
    testWidgets('renders child content', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WiredDialog(child: const Text('Dialog content')),
          ),
        ),
      );

      expect(find.text('Dialog content'), findsOneWidget);
    });

    testWidgets('applies default padding', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WiredDialog(child: const Text('Padded content')),
          ),
        ),
      );

      // The WiredDialog wraps its child in a Padding with default 20.0.
      final paddingWidgets = find.descendant(
        of: find.byType(WiredDialog),
        matching: find.byType(Padding),
      );

      // There should be at least two Padding widgets: one for the
      // WiredCanvas (5.0) and one for the child (default 24.0).
      expect(paddingWidgets, findsAtLeast(2));

      // Verify the child's padding is EdgeInsets.all(24.0).
      final childPadding = tester.widgetList<Padding>(paddingWidgets).last;
      expect(childPadding.padding, const EdgeInsets.all(24.0));
    });

    testWidgets('applies custom padding', (tester) async {
      const customPadding = EdgeInsets.symmetric(
        horizontal: 40.0,
        vertical: 10.0,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WiredDialog(
              padding: customPadding,
              child: const Text('Custom padded'),
            ),
          ),
        ),
      );

      // Find the Padding widgets under the dialog.
      final paddingWidgets = find.descendant(
        of: find.byType(WiredDialog),
        matching: find.byType(Padding),
      );

      // The last Padding wraps the child with the custom padding.
      final childPadding = tester.widgetList<Padding>(paddingWidgets).last;
      expect(childPadding.padding, customPadding);
    });

    testWidgets('contains a Dialog widget', (tester) async {
      await pumpApp(tester, WiredDialog(child: const Text('Test')));

      expect(
        find.descendant(
          of: find.byType(WiredDialog),
          matching: find.byType(Dialog),
        ),
        findsOneWidget,
      );
    });

    testWidgets('contains WiredCanvas for border', (tester) async {
      await pumpApp(tester, WiredDialog(child: const Text('Border check')));

      expect(
        find.descendant(
          of: find.byType(WiredDialog),
          matching: findWiredCanvas,
        ),
        findsWidgets,
      );
    });

    testWidgets('renders complex child without error', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WiredDialog(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Title'),
                  const SizedBox(height: 16),
                  const Text('Body content here'),
                  const SizedBox(height: 16),
                  ElevatedButton(onPressed: () {}, child: const Text('OK')),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Title'), findsOneWidget);
      expect(find.text('Body content here'), findsOneWidget);
      expect(find.text('OK'), findsOneWidget);
    });

    testWidgets('renders within WiredTheme', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: WiredTheme(
            data: WiredThemeData(borderColor: Colors.amber),
            child: Scaffold(body: WiredDialog(child: Text('themed'))),
          ),
        ),
      );
      expect(find.text('themed'), findsOneWidget);
    });

    testWidgets('hugs its content inside a dialog route', (tester) async {
      tester.view
        ..physicalSize = const Size(360, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => const WiredDialog(child: Text('Short')),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final dialog = tester.getSize(
        find.descendant(
          of: find.byType(WiredDialog),
          matching: findWiredCanvas,
        ),
      );
      // A single line of text and the 20 pixel padding, not the full screen.
      expect(dialog.height, lessThan(150));
    });

    testWidgets('lays out inside unbounded height', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: WiredDialog(child: Text('Scrolling')),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Scrolling'), findsOneWidget);
    });
  });

  group('WiredDialog paper', () {
    testWidgets('draws its own paper with rounded corners', (tester) async {
      final theme = WiredThemeData();
      final pixels = await paintWired(
        tester,
        const ColoredBox(
          color: WiredPalette.sky,
          child: WiredDialog(child: SizedBox(width: 160, height: 80)),
        ),
        theme: theme,
      );
      final paper = pixels.boundsOf(theme.fillColor)!;
      expect(pixels.at(paper.center), theme.fillColor);
      expect(
        pixels.at(paper.topLeft + const Offset(1, 1)),
        isNot(theme.fillColor),
        reason: 'The corner is cut round',
      );
    });
  });

  group('WiredDialog note', () {
    Widget note({List<Widget>? actions, Widget? art, Widget? child}) =>
        WiredDialog(
          art: art,
          title: const Text('The daisies are out'),
          actions:
              actions ??
              [
                WiredOutlinedButton(
                  onPressed: () {},
                  child: const Text('Leave'),
                ),
                WiredFilledButton(
                  onPressed: () {},
                  child: const Text('Pick'),
                ),
              ],
          child: child ?? const Text('Shall we pick a bunch?'),
        );

    testWidgets('lays the title over the words and the answers at its foot', (
      tester,
    ) async {
      await pumpWired(tester, note());
      final title = tester.getRect(find.text('The daisies are out'));
      final words = tester.getRect(find.text('Shall we pick a bunch?'));
      final leave = tester.getRect(findWired<WiredOutlinedButton>());
      final pick = tester.getRect(findWired<WiredFilledButton>());
      expect(title.left, words.left);
      expect(title.bottom, lessThanOrEqualTo(words.top));
      expect(leave.top, greaterThan(words.bottom));
      expect(leave.center.dy, pick.center.dy);
      expect(leave.right, lessThan(pick.left));
    });

    testWidgets('starts from the right in a right-to-left language', (
      tester,
    ) async {
      await pumpWiredRtl(tester, note());
      final title = tester.getRect(find.text('The daisies are out'));
      final words = tester.getRect(find.text('Shall we pick a bunch?'));
      expect(title.right, words.right);
      expect(
        tester.getRect(findWired<WiredFilledButton>()).right,
        lessThan(tester.getRect(findWired<WiredOutlinedButton>()).left),
      );
    });

    testWidgets('puts the picture across the top', (tester) async {
      await pumpWired(tester, note(art: const WiredMeadow(height: 100)));
      await tester.pumpAndSettle();
      final art = tester.getRect(findWired<WiredMeadow>());
      final paper = tester.getRect(findPaper(WiredDialog));
      expect(art.width, greaterThan(paper.width * .85));
      expect(art.top, greaterThan(paper.top));
      expect(
        art.bottom,
        lessThan(tester.getRect(find.text('The daisies are out')).top),
      );
      expect(paper.width, lessThanOrEqualTo(400));
    });

    testWidgets('marks the title as a heading', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpWired(tester, note());
      expect(
        tester.getSemantics(find.text('The daisies are out')),
        isSemantics(label: 'The daisies are out', isHeader: true),
      );
      handle.dispose();
    });

    testWidgets('scrolls the words and keeps the answers on a short screen', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(360, 320)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpWiredScaled(
        tester,
        note(child: Text('A long afternoon in the meadow. ' * 20)),
        scale: 1.3,
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(find.text('Pick')).bottom,
        lessThan(320),
      );
      expect(crampedText(tester.binding.renderViews.first), isEmpty);
    });

    testWidgets('stacks the answers when they do not fit', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 700)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpWiredScaled(tester, note(), scale: 3);
      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(findWired<WiredOutlinedButton>()).bottom,
        lessThan(tester.getRect(findWired<WiredFilledButton>()).top),
      );
    });
  });

  group('showWiredDialog', () {
    Future<List<Object?>> open(
      WidgetTester tester, {
      WiredThemeData? theme,
      bool barrierDismissible = true,
      Color? card,
    }) async {
      final results = <Object?>[];
      final button = Builder(
        builder: (context) => WiredButton(
          onPressed: () async => results.add(
            await showWiredDialog<String>(
              context: context,
              barrierDismissible: barrierDismissible,
              builder: (context) => WiredDialog(
                child: WiredFilledButton(
                  onPressed: () => Navigator.of(context).pop('a bunch'),
                  child: const Text('Pick some'),
                ),
              ),
            ),
          ),
          child: const Text('Open'),
        ),
      );
      await pumpWired(
        tester,
        card == null ? button : WiredCard(color: card, child: button),
        theme: theme,
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      return results;
    }

    testWidgets('returns what the dialog is popped with', (tester) async {
      final results = await open(tester);
      expect(results, isEmpty);
      await tester.tap(find.text('Pick some'));
      await tester.pumpAndSettle();
      expect(results, ['a bunch']);
      expect(findWired<WiredDialog>(), findsNothing);
    });

    testWidgets('closes with a tap outside, or Escape', (tester) async {
      final results = await open(tester);
      await tester.tapAt(const Offset(8, 8));
      await tester.pumpAndSettle();
      expect(results, [null]);

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(results, [null, null]);
    });

    testWidgets('waits for an answer when it cannot be dismissed', (
      tester,
    ) async {
      final results = await open(tester, barrierDismissible: false);
      await tester.tapAt(const Offset(8, 8));
      await tester.pumpAndSettle();
      expect(results, isEmpty);
      expect(findWired<WiredDialog>(), findsOneWidget);
    });

    testWidgets('dims the page with the theme scrim', (tester) async {
      final theme = WiredThemeData.cuddly(brightness: Brightness.dark);
      await open(tester, theme: theme);
      expect(
        tester
            .widgetList<ModalBarrier>(find.byType(ModalBarrier))
            .map((barrier) => barrier.color),
        contains(theme.scrimColor),
      );
    });

    testWidgets('writes on the paper of the page, whatever card opened it', (
      tester,
    ) async {
      final theme = WiredThemeData.cuddly(brightness: Brightness.dark);
      await open(tester, theme: theme, card: theme.accentAt(0));
      expect(paperOf(tester, WiredDialog).fillColor, theme.fillColor);
      expect(paperOf(tester, WiredDialog).borderColor, theme.borderColor);
    });

    testWidgets('is there at once with motion turned off', (tester) async {
      final theme = WiredThemeData(motionEnabled: false);
      await pumpWired(
        tester,
        Builder(
          builder: (context) => WiredButton(
            onPressed: () => showWiredDialog<void>(
              context: context,
              builder: (_) => const WiredDialog(child: Text('Hello')),
            ),
            child: const Text('Open'),
          ),
        ),
        theme: theme,
      );
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump();
      final scale = tester.widget<ScaleTransition>(
        find
            .ancestor(
              of: findWired<WiredDialog>(),
              matching: find.byType(ScaleTransition),
            )
            .first,
      );
      expect(scale.scale.value, 1);
    });
  });
}

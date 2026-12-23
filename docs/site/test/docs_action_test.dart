import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_docs_site/src/docs_surface.dart';

void main() {
  testWidgets(
    'hover tints a quiet action and keeps the current choice marked',
    (tester) async {
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer();
      addTearDown(mouse.removePointer);
      final theme = WiredThemeData.colorway(WiredColorway.berry);
      await tester.pumpWidget(
        WiredMaterialApp(
          wiredTheme: theme,
          home: WiredScaffold(
            body: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DocsAction(onPressed: () {}, child: const Text('Next')),
                  DocsAction(
                    selected: true,
                    onPressed: () {},
                    child: const Text('Here'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      Color? fill(String label) {
        final box = tester.widget<DecoratedBox>(
          find.descendant(
            of: find.widgetWithText(DocsAction, label),
            matching: find.byType(DecoratedBox),
          ),
        );
        return switch (box.decoration) {
          RoughBoxDecoration(:final fillStyle) => fillStyle?.color,
          _ => null,
        };
      }

      expect(fill('Next'), isNull);
      await mouse.moveTo(tester.getCenter(find.text('Next')));
      await tester.pumpAndSettle();
      expect(fill('Next'), theme.docsPanel(1));
      await mouse.moveTo(tester.getCenter(find.text('Here')));
      await tester.pumpAndSettle();
      expect(fill('Next'), isNull);
      expect(fill('Here'), theme.markerColor);
    },
  );

  testWidgets('quiet actions support tab, space, enter, and button semantics', (
    tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(
      WiredMaterialApp(
        wiredTheme: WiredThemeData(),
        home: WiredScaffold(
          body: Center(
            child: DocsAction(
              onPressed: () => calls++,
              child: const Text('Change the ink'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(calls, 2);
    expect(find.bySemanticsLabel('Change the ink'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Change the ink')),
      matchesSemantics(
        label: 'Change the ink',
        isButton: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
        isFocused: true,
      ),
    );
  });
}

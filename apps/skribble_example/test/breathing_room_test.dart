import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/testing.dart';
import 'package:skribble_example/app.dart';

import 'support/skribble_fonts.dart';

/// A phone, a tablet, a desktop, and a phone with larger text.
const List<({double width, double textScale})> _screens = [
  (width: 360, textScale: 1),
  (width: 768, textScale: 1),
  (width: 1280, textScale: 1),
  (width: 360, textScale: 1.3),
];

void main() {
  setUpAll(loadSkribbleFonts);

  testWidgets('the narrow board wraps the count and keeps create above notes', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 800)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const SketchNotesApp());
    await tester.pumpAndSettle();

    final title = tester.getRect(find.text('Your notes'));
    final count = tester.getRect(find.text('5 notes'));
    expect(count.top, greaterThan(title.bottom));
    final create = find.bySemanticsLabel('Create new note');
    final headerButton = tester.getRect(create);
    expect(headerButton.bottom, lessThan(title.top));

    await tester.ensureVisible(find.text('Weekend Plans'));
    await tester.pumpAndSettle();
    expect(tester.getRect(create), headerButton);
    expect(find.text('Weekend Plans').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final screen in _screens) {
    for (final route in const ['/', '/edit', '/settings']) {
      testWidgets(
        '$route keeps the ink padding at ${screen.width.toInt()} pixels '
        'and ${screen.textScale}x text',
        (tester) async {
          tester.view
            ..physicalSize = Size(screen.width, 2400)
            ..devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = screen.textScale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

          await tester.pumpWidget(const SketchNotesApp());
          await tester.pump(const Duration(milliseconds: 300));
          if (route != '/') {
            tester
                .state<NavigatorState>(find.byType(Navigator).first)
                .pushNamedAndRemoveUntil(route, (_) => false);
            await tester.pump();
            await tester.pump(const Duration(seconds: 1));
          }

          expect(tester.takeException(), isNull);
          final root = tester.binding.renderViews.first;
          // Lines must not cross text, and icons keep clear of their shapes.
          expect(crampedText(root, lines: true, icons: true), isEmpty);
          expect(squeezedText(root), isEmpty);
        },
      );
    }
  }
}

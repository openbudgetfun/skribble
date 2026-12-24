import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble_icons/skribble_icons.dart';
import 'package:skribble_storybook/app.dart';

import 'support/skribble_fonts.dart';

/// Every storybook page but maps, which needs its platform channels mocked.
const _routes = [
  '/',
  '/buttons',
  '/inputs',
  '/navigation',
  '/selection',
  '/feedback',
  '/layout',
  '/glass',
  '/data-display',
  '/studio',
  '/drawing',
  '/motion',
  '/loading',
  '/skribble-icons',
  '/rough-icons',
  '/emoji',
  '/charts',
  '/font-specimen',
  '/variable-fonts',
];

/// People copy these pages, so a control with no name here ends up in their
/// apps too.
void main() {
  setUpAll(() async {
    registerSkribbleIcons();
    await loadSkribbleFonts();
  });

  for (final width in const [360.0, 1280.0]) {
    for (final route in _routes) {
      testWidgets(
        'every control on $route says its name at ${width.toInt()} pixels',
        (tester) async {
          final semantics = tester.ensureSemantics();
          // Tall enough that every section is laid out, not just the first.
          tester.view
            ..physicalSize = Size(width, 9000)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(const SkribbleStorybookApp());
          await tester.pump(const Duration(milliseconds: 300));
          tester
              .state<NavigatorState>(find.byType(Navigator).first)
              .pushNamedAndRemoveUntil(route, (_) => false);
          await tester.pump();
          await tester.pump(const Duration(seconds: 2));

          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          semantics.dispose();
        },
      );
    }
  }
}

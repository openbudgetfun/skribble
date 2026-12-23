import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/pages/buttons_page.dart';
import 'package:skribble_storybook/pages/data_display_page.dart';
import 'package:skribble_storybook/pages/drawing_page.dart';
import 'package:skribble_storybook/pages/feedback_page.dart';
import 'package:skribble_storybook/pages/font_specimen_page.dart';
import 'package:skribble_storybook/pages/inputs_page.dart';
import 'package:skribble_storybook/pages/layout_page.dart';
import 'package:skribble_storybook/pages/loading_page.dart';
import 'package:skribble_storybook/pages/motion_page.dart';
import 'package:skribble_storybook/pages/navigation_page.dart';
import 'package:skribble_storybook/pages/selection_page.dart';
import 'package:skribble_storybook/pages/variable_fonts_page.dart';

import 'support/skribble_fonts.dart';

/// Two sections closer than this down a column, or level with each other for
/// more than this in the next one, are seen as a pair.
const _near = 40.0;

void main() {
  setUpAll(loadSkribbleFonts);

  const pages = <String, Widget>{
    'Buttons': ButtonsPage(),
    'Inputs': InputsPage(),
    'Navigation': NavigationPage(),
    'Selection': SelectionPage(),
    'Feedback': FeedbackPage(),
    'Layout': LayoutPage(),
    'Data display': DataDisplayPage(),
    'Loading': WiredLoadingPage(),
    'Doodles': WiredDrawingPage(),
    'Motion': WiredMotionPage(),
    'Font specimen': FontSpecimenPage(),
    'Variable fonts': WiredVariableFontsPage(),
  };

  for (final MapEntry(key: name, value: page) in pages.entries) {
    testWidgets('$name: touching sections differ in wash and drawing', (
      tester,
    ) async {
      final alike = <String>{};
      for (final width in const [360.0, 1100.0, 1280.0]) {
        // Tall enough that no section waits off screen to be built.
        tester.view
          ..physicalSize = Size(width, 30000)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          WiredMaterialApp(
            wiredTheme: WiredThemeData.cuddly(),
            home: WiredMotion(enabled: false, child: page),
          ),
        );
        await tester.pump();

        final sections = [
          for (final element in find.byType(ShowcaseSection).evaluate())
            (
              section: element.widget as ShowcaseSection,
              rect: tester.getRect(
                find
                    .descendant(
                      of: find.byWidget(element.widget),
                      matching: find.byType(ShowcasePanel),
                    )
                    .first,
              ),
            ),
        ];
        expect(sections.length, greaterThan(3), reason: '$name at $width');

        for (final (i, a) in sections.indexed) {
          for (final b in sections.skip(i + 1)) {
            if (!_touch(a.rect, b.rect)) continue;
            final (one, two) = (a.section, b.section);
            final sameWash = one.index % _washes == two.index % _washes;
            final sameDrawing =
                ShowcaseSection.doodleFor(one.index) ==
                ShowcaseSection.doodleFor(two.index);
            if (sameWash || sameDrawing) {
              alike.add(
                '${one.title} (${one.index}) and ${two.title} '
                '(${two.index}) at ${width.toInt()}',
              );
            }
          }
        }
      }
      expect(alike, isEmpty);
    });
  }
}

/// How many washes the storybook's colourway holds.
final int _washes = WiredThemeData.cuddly().accents.length;

bool _touch(Rect a, Rect b) {
  final across = math.min(a.right, b.right) - math.max(a.left, b.left);
  final down = math.min(a.bottom, b.bottom) - math.max(a.top, b.top);
  return (across > _near && down > -_near) || (down > _near && across > -_near);
}

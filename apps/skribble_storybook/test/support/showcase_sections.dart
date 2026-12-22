import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble_storybook/components/component_showcase.dart';

/// The panel headed [name].
///
/// A heading breaks a long class name over several lines and speaks it as one
/// label, so look for the heading itself rather than its text.
Finder showcaseSection(String name) => find.byWidgetPredicate(
  (widget) => widget is ShowcaseSection && widget.title == name,
  description: 'section $name',
);

/// Scrolls a storybook page down to the panel headed [name], and returns it.
///
/// Pages build their panels lazily, and hold picker wheels that would catch a
/// drag, so this moves the page's own scroll position.
Future<Finder> scrollToSection(WidgetTester tester, String name) async {
  final section = showcaseSection(name);
  final position = tester
      .state<ScrollableState>(
        find
            .descendant(
              of: find.byType(ShowcaseList),
              matching: find.byType(Scrollable),
            )
            .first,
      )
      .position;
  position.jumpTo(0);
  await tester.pumpAndSettle();
  while (section.evaluate().isEmpty &&
      position.pixels < position.maxScrollExtent) {
    position.jumpTo(
      (position.pixels + 300).clamp(0, position.maxScrollExtent),
    );
    await tester.pumpAndSettle();
  }
  await tester.ensureVisible(section);
  await tester.pumpAndSettle();
  return section;
}

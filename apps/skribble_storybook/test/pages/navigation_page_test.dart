import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_storybook/app.dart';
import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/pages/navigation_page.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

import '../support/showcase_sections.dart';

void main() {
  group('NavigationPage', () {
    Future<void> navigateToNavigation(WidgetTester tester) async {
      await tester.pumpWidget(const SkribbleStorybookApp());
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Navigation'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Navigation'));
      await tester.pumpAndSettle();
    }

    testWidgets('renders NavigationPage', (tester) async {
      await navigateToNavigation(tester);
      expect(find.byType(NavigationPage), findsOneWidget);
    });

    testWidgets('shows WiredAppBar section', (tester) async {
      await navigateToNavigation(tester);
      expect(await scrollToSection(tester, 'WiredAppBar'), findsOneWidget);
    });

    testWidgets('has back button', (tester) async {
      await navigateToNavigation(tester);
      expect(find.byType(StorybookBackButton), findsOneWidget);
    });

    testWidgets('shows WiredPopupMenuButton section and interactions', (
      tester,
    ) async {
      await navigateToNavigation(tester);

      await scrollToSection(tester, 'WiredPopupMenuButton');

      final button = find.byType(WiredPopupMenuButton<String>);
      WiredPopupMenuButton<String> menu() => tester.widget(button);
      final before = menu().initialValue;
      expect(before, isNot('Sign out'));
      final shown = find.text('Sign out').evaluate().length;

      await tester.tap(button);
      await tester.pumpAndSettle();
      // The menu itself opens over the drawing of one beside the button.
      expect(find.text('Sign out'), findsNWidgets(shown + 1));

      await tester.tap(find.text('Sign out').last);
      await tester.pumpAndSettle();
      expect(find.text('Sign out'), findsNWidgets(shown));
      expect(menu().initialValue, 'Sign out');
    });

    testWidgets('page contains multiple showcase sections', (tester) async {
      await navigateToNavigation(tester);
      for (final name in ['WiredTabBar', 'WiredNavigationRail']) {
        expect(await scrollToSection(tester, name), findsOneWidget);
      }
    });

    testWidgets('navigates back to home', (tester) async {
      await navigateToNavigation(tester);

      await tester.tap(find.byType(StorybookBackButton));
      await tester.pumpAndSettle();

      expect(find.byType(NavigationPage), findsNothing);
    });

    testWidgets('renders multiple ComponentShowcase sections', (tester) async {
      await navigateToNavigation(tester);
      expect(find.byType(ComponentShowcase), findsWidgets);
    });
  });
}

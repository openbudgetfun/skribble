import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_storybook/app.dart';
import 'package:skribble_storybook/pages/buttons_page.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

void main() {
  group('ButtonsPage', () {
    Future<void> navigateToButtons(WidgetTester tester) async {
      await tester.pumpWidget(const SkribbleStorybookApp());
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Buttons'), 200);
      // Bring the whole card on screen so the tap lands on it.
      await tester.ensureVisible(find.text('Buttons'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Buttons'));
      await tester.pumpAndSettle();
    }

    testWidgets('renders ButtonsPage', (tester) async {
      await navigateToButtons(tester);
      expect(find.byType(ButtonsPage), findsOneWidget);
    });

    testWidgets('shows WiredButton section', (tester) async {
      await navigateToButtons(tester);
      await tester.scrollUntilVisible(
        find.text('WiredButton'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('WiredButton'), findsOneWidget);
    });

    testWidgets('has back button', (tester) async {
      await navigateToButtons(tester);
      expect(find.byType(StorybookBackButton), findsOneWidget);
    });

    testWidgets('navigates back to home', (tester) async {
      await navigateToButtons(tester);
      await tester.tap(find.byType(StorybookBackButton));
      await tester.pumpAndSettle();
      expect(find.text('Skribble Storybook'), findsOneWidget);
    });

    testWidgets('renders WiredAppBar with Buttons title', (tester) async {
      await navigateToButtons(tester);
      expect(find.byType(WiredAppBar), findsOneWidget);
      expect(find.text('Buttons'), findsAtLeast(1));
    });

    testWidgets('shows WiredFilledButton section on scroll', (tester) async {
      await navigateToButtons(tester);
      await tester.scrollUntilVisible(
        find.text('WiredFilledButton'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('WiredFilledButton'), findsOneWidget);
    });

    testWidgets('shows WiredCupertinoButton section on scroll', (tester) async {
      await navigateToButtons(tester);
      await tester.scrollUntilVisible(
        find.text('WiredCupertinoButton'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('WiredCupertinoButton'), findsOneWidget);
    });
  });
}

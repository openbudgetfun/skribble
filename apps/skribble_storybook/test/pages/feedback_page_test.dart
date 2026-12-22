import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_storybook/app.dart';
import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/pages/feedback_page.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

import '../support/showcase_sections.dart';

void main() {
  group('FeedbackPage', () {
    Future<void> navigateToFeedback(WidgetTester tester) async {
      await tester.pumpWidget(const SkribbleStorybookApp());
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Feedback'), 200);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Feedback'));
      await tester.pumpAndSettle();
    }

    testWidgets('renders FeedbackPage', (tester) async {
      await navigateToFeedback(tester);
      expect(find.byType(FeedbackPage), findsOneWidget);
    });

    testWidgets('shows WiredAnimatedIcon section', (tester) async {
      await navigateToFeedback(tester);
      expect(
        await scrollToSection(tester, 'WiredAnimatedIcon'),
        findsOneWidget,
      );
    });

    testWidgets('has back button', (tester) async {
      await navigateToFeedback(tester);
      expect(find.byType(StorybookBackButton), findsOneWidget);
    });

    testWidgets('renders WiredAppBar', (tester) async {
      await navigateToFeedback(tester);
      expect(find.byType(WiredAppBar), findsOneWidget);
    });

    testWidgets('page contains multiple showcase sections', (tester) async {
      await navigateToFeedback(tester);
      for (final name in ['WiredDialog', 'WiredBadge', 'WiredProgress']) {
        expect(await scrollToSection(tester, name), findsOneWidget);
      }
    });

    testWidgets('navigates back to home', (tester) async {
      await navigateToFeedback(tester);
      await tester.tap(find.byType(StorybookBackButton));
      await tester.pumpAndSettle();
      expect(find.text('Skribble Storybook'), findsOneWidget);
    });

    testWidgets('renders multiple ComponentShowcase sections', (tester) async {
      await navigateToFeedback(tester);
      expect(find.byType(ComponentShowcase), findsWidgets);
    });

    testWidgets('shows WiredCupertinoActivityIndicator section on scroll', (
      tester,
    ) async {
      await navigateToFeedback(tester);
      expect(
        await scrollToSection(tester, 'WiredCupertinoActivityIndicator'),
        findsOneWidget,
      );
      // The toggle demo starts paused so pages stay settle-safe.
      expect(find.text('Start animation'), findsOneWidget);
    });
  });
}

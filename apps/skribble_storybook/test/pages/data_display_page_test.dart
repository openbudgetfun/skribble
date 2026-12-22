import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_storybook/app.dart';
import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/pages/data_display_page.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

import '../support/showcase_sections.dart';

void main() {
  group('DataDisplayPage', () {
    Future<void> navigateToDataDisplay(WidgetTester tester) async {
      await tester.pumpWidget(const SkribbleStorybookApp());
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Data display'), 200);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Data display'));
      await tester.pumpAndSettle();
    }

    testWidgets('renders DataDisplayPage', (tester) async {
      await navigateToDataDisplay(tester);
      expect(find.byType(DataDisplayPage), findsOneWidget);
    });

    testWidgets('shows WiredCalendar section', (tester) async {
      await navigateToDataDisplay(tester);
      expect(
        await scrollToSection(tester, 'WiredCalendar'),
        findsOneWidget,
      );
    });

    testWidgets('has back button', (tester) async {
      await navigateToDataDisplay(tester);
      expect(find.byType(StorybookBackButton), findsOneWidget);
    });

    testWidgets('renders WiredAppBar', (tester) async {
      await navigateToDataDisplay(tester);
      expect(find.byType(WiredAppBar), findsOneWidget);
    });

    testWidgets('page contains multiple showcase sections', (tester) async {
      await navigateToDataDisplay(tester);
      for (final name in ['WiredCalendar', 'WiredDataTable']) {
        expect(await scrollToSection(tester, name), findsOneWidget);
      }
    });

    testWidgets('shows WiredCupertinoListSection on scroll', (tester) async {
      await navigateToDataDisplay(tester);
      expect(
        await scrollToSection(tester, 'WiredCupertinoListSection'),
        findsOneWidget,
      );
      expect(find.text('Roadmap.pdf'), findsOneWidget);
    });

    testWidgets('navigates back to home', (tester) async {
      await navigateToDataDisplay(tester);
      await tester.tap(find.byType(StorybookBackButton));
      await tester.pumpAndSettle();
      expect(find.text('Skribble Storybook'), findsOneWidget);
    });

    testWidgets('renders multiple ComponentShowcase sections', (tester) async {
      await navigateToDataDisplay(tester);
      expect(find.byType(ComponentShowcase), findsWidgets);
    });
  });
}

import 'package:flutter/cupertino.dart' show CupertinoDatePickerMode;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_storybook/app.dart';
import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/pages/selection_page.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

import '../support/showcase_sections.dart';

void main() {
  group('SelectionPage', () {
    Future<void> navigateToSelection(WidgetTester tester) async {
      await tester.pumpWidget(const SkribbleStorybookApp());
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Selection'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Selection'));
      await tester.pumpAndSettle();
    }

    testWidgets('renders SelectionPage', (tester) async {
      await navigateToSelection(tester);
      expect(find.byType(SelectionPage), findsOneWidget);
    });

    testWidgets('shows WiredChip section', (tester) async {
      await navigateToSelection(tester);
      expect(await scrollToSection(tester, 'WiredChip'), findsOneWidget);
    });

    testWidgets('has back button', (tester) async {
      await navigateToSelection(tester);
      expect(find.byType(StorybookBackButton), findsOneWidget);
    });

    testWidgets('renders WiredAppBar', (tester) async {
      await navigateToSelection(tester);
      expect(find.byType(WiredAppBar), findsOneWidget);
    });

    testWidgets('page contains multiple showcase sections', (tester) async {
      await navigateToSelection(tester);
      for (final name in ['WiredChip', 'WiredChoiceChip']) {
        expect(await scrollToSection(tester, name), findsOneWidget);
      }
    });

    testWidgets('shows WiredCupertinoTimerPicker section on scroll', (
      tester,
    ) async {
      await navigateToSelection(tester);
      expect(
        await scrollToSection(tester, 'WiredCupertinoTimerPicker'),
        findsOneWidget,
      );
      // The hour and a half it starts at.
      expect(find.text('01 hour'), findsOneWidget);
      expect(find.text('30 minutes'), findsOneWidget);
    });

    testWidgets('shows a phone one set of date wheels at a time', (
      tester,
    ) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(360, 780);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        WiredMaterialApp(
          wiredTheme: WiredThemeData.cuddly(),
          home: const SelectionPage(),
        ),
      );
      await tester.pumpAndSettle();
      WiredCupertinoDatePicker picker() => tester.widget(
        find.byType(WiredCupertinoDatePicker, skipOffstage: false),
      );
      expect(picker().mode, CupertinoDatePickerMode.dateAndTime);
      expect(find.text('Down to the minute.'), findsOneWidget);

      await tester.ensureVisible(find.text('Date'));
      await tester.tap(find.text('Date'));
      await tester.pumpAndSettle();
      expect(picker().mode, CupertinoDatePickerMode.date);
      expect(find.text('For birthdays and bulbs.'), findsOneWidget);
      expect(find.text('Down to the minute.'), findsNothing);

      // What was picked is still there when its wheels come back.
      picker().onDateTimeChanged(DateTime(2027, 6, 9));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Time'));
      await tester.pumpAndSettle();
      expect(picker().mode, CupertinoDatePickerMode.time);
      await tester.tap(find.text('Date'));
      await tester.pumpAndSettle();
      expect(picker().initialDateTime, DateTime(2027, 6, 9));
    });

    testWidgets('sets the date wheels side by side on a wide window', (
      tester,
    ) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(1280, 1500);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        WiredMaterialApp(
          wiredTheme: WiredThemeData.cuddly(),
          home: const SelectionPage(),
        ),
      );
      await tester.pumpAndSettle();
      final pickers = find.byType(WiredCupertinoDatePicker);
      expect(pickers, findsNWidgets(3));
      for (var i = 1; i < 3; i++) {
        expect(
          tester.getRect(pickers.at(i)).left,
          greaterThan(tester.getRect(pickers.at(i - 1)).right),
        );
      }
    });

    testWidgets('navigates back to home', (tester) async {
      await navigateToSelection(tester);
      await tester.tap(find.byType(StorybookBackButton));
      await tester.pumpAndSettle();
      expect(find.text('Skribble Storybook'), findsOneWidget);
    });

    testWidgets('renders multiple ComponentShowcase sections', (tester) async {
      await navigateToSelection(tester);
      expect(find.byType(ComponentShowcase), findsWidgets);
    });
  });
}

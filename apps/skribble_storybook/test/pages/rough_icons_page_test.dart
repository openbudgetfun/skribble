import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_storybook/app.dart';
import 'package:skribble_storybook/pages/rough_icons_page.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

void main() {
  group('RoughIconsPage', () {
    Future<void> navigateToRoughIcons(WidgetTester tester) async {
      await tester.pumpWidget(const SkribbleStorybookApp());
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Rough icons'), 200);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Rough icons'));
      await tester.pumpAndSettle();
    }

    testWidgets('renders RoughIconsPage', (tester) async {
      await navigateToRoughIcons(tester);

      expect(find.byType(RoughIconsPage), findsOneWidget);
    });

    testWidgets('shows title and subtitle text', (tester) async {
      await navigateToRoughIcons(tester);

      expect(find.text('Rough icons'), findsOneWidget);
      expect(
        find.text('Material icons, with the edges roughed up'),
        findsOneWidget,
      );
    });

    testWidgets('has back button', (tester) async {
      await navigateToRoughIcons(tester);

      expect(find.byType(StorybookBackButton), findsOneWidget);
    });

    testWidgets('renders WiredAppBar', (tester) async {
      await navigateToRoughIcons(tester);

      expect(find.byType(WiredAppBar), findsOneWidget);
    });

    testWidgets('separates icon names from their style', (tester) async {
      await navigateToRoughIcons(tester);

      expect(find.byType(WiredIcon), findsWidgets);
      expect(find.text('Abc'), findsNWidgets(4));
      expect(find.text('Outlined'), findsWidgets);
      expect(find.text('Rounded'), findsWidgets);
      expect(find.text('Sharp'), findsWidgets);
    });

    testWidgets('shows icon count text', (tester) async {
      await navigateToRoughIcons(tester);

      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Text &&
              widget.data != null &&
              RegExp(r'^\d+ icons$').hasMatch(widget.data!),
        ),
        findsOneWidget,
      );
    });

    testWidgets('renders a search input', (tester) async {
      await navigateToRoughIcons(tester);

      expect(find.byType(WiredInput), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('search filters icons by identifier', (tester) async {
      await navigateToRoughIcons(tester);

      await tester.enterText(find.byType(TextField), 'ac_unit');
      await tester.pumpAndSettle();

      expect(find.text('Ac unit'), findsNWidgets(4));
      expect(find.text('Abc'), findsNothing);
    });

    testWidgets('search accepts the words shown in the gallery', (
      tester,
    ) async {
      await navigateToRoughIcons(tester);
      await tester.enterText(find.byType(TextField), 'Access alarm rounded');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Access alarm'));
      await tester.pumpAndSettle();
      expect(find.text('access_alarm_rounded'), findsOneWidget);
    });

    testWidgets('search shows an empty state without matches', (tester) async {
      await navigateToRoughIcons(tester);

      await tester.enterText(find.byType(TextField), 'zzzznope');
      await tester.pumpAndSettle();

      expect(find.text('No icons match "zzzznope"'), findsOneWidget);
      // Only the app bar's back arrow is left; the grid draws no icons.
      expect(
        find.descendant(
          of: find.byType(GridView),
          matching: find.byType(WiredIcon),
        ),
        findsNothing,
      );
    });

    testWidgets('opens a preview popup when an icon is tapped', (tester) async {
      await navigateToRoughIcons(tester);

      await tester.tap(find.text('Abc').first);
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text('abc'), findsOneWidget);
      expect(find.text('24px'), findsOneWidget);
      expect(find.text('48px'), findsOneWidget);
      expect(find.text('96px'), findsOneWidget);
    });

    testWidgets('popup dismisses on outside tap', (tester) async {
      await navigateToRoughIcons(tester);

      await tester.tap(find.text('Abc').first);
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);

      await tester.tapAt(const Offset(10, 300));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
    });

    testWidgets('navigates back to home', (tester) async {
      await navigateToRoughIcons(tester);

      await tester.tap(find.byType(StorybookBackButton));
      await tester.pumpAndSettle();

      expect(find.byType(RoughIconsPage), findsNothing);
      expect(find.text('Skribble Storybook'), findsOneWidget);
    });
  });
}

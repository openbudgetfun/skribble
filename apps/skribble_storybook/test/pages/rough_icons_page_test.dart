import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_storybook/app.dart';
import 'package:skribble_storybook/pages/rough_icons_page.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

import '../support/skribble_fonts.dart';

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

    Future<void> press(WidgetTester tester, Finder style) async {
      await tester.ensureVisible(style);
      await tester.pumpAndSettle();
      await tester.tap(style);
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

    for (final width in [320.0, 412.0, 768.0, 1040.0]) {
      testWidgets('has room for every style name at $width pixels', (
        tester,
      ) async {
        await loadSkribbleFonts();
        tester.view.physicalSize = Size(width, 1400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          WiredMaterialApp(
            wiredTheme: WiredThemeData(),
            home: const RoughIconsPage(),
          ),
        );
        await tester.pumpAndSettle();

        final names = find.descendant(
          of: find.text('Outlined'),
          matching: find.byType(RichText),
        );
        expect(names, findsWidgets);
        for (final name in tester.renderObjectList<RenderBox>(names)) {
          expect(
            name.size.width,
            greaterThanOrEqualTo(
              name.getMaxIntrinsicWidth(double.infinity).floor(),
            ),
          );
        }
      });
    }

    testWidgets('puts the styles of an icon on one card', (tester) async {
      await navigateToRoughIcons(tester);

      expect(find.byType(WiredIcon), findsWidgets);
      expect(find.text('Abc'), findsOneWidget);
      final names = [
        for (final style in ['Regular', 'Outlined', 'Rounded', 'Sharp'])
          tester.getCenter(find.text(style).first),
      ];
      for (final (left, right) in [
        (names[0], names[1]),
        (names[1], names[2]),
        (names[2], names[3]),
      ]) {
        expect(right.dx, greaterThan(left.dx));
        expect(right.dy, left.dy);
      }
    });

    testWidgets('counts the icons and their drawings', (tester) async {
      await navigateToRoughIcons(tester);

      expect(
        find.textContaining(RegExp(r'^\d,\d{3} icons, \d,\d{3} drawings$')),
        findsOneWidget,
      );
    });

    testWidgets('names a style with its icon for a screen reader', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await navigateToRoughIcons(tester);

      expect(
        tester.getSemantics(find.bySemanticsLabel('Abc, Outlined')),
        isSemantics(isButton: true, hasTapAction: true),
      );
      semantics.dispose();
    });

    testWidgets('draws an icon with one style larger, and unnamed', (
      tester,
    ) async {
      await navigateToRoughIcons(tester);
      double size() => tester
          .widget<WiredIcon>(
            find
                .descendant(
                  of: find.byType(SliverGrid),
                  matching: find.byType(WiredIcon),
                )
                .first,
          )
          .size!;
      final small = size();

      await tester.enterText(find.byType(TextField), 'add_call');
      await tester.pumpAndSettle();

      expect(find.text('Add call'), findsOneWidget);
      expect(find.text('Regular'), findsNothing);
      expect(size(), greaterThan(small));
    });

    testWidgets('fits larger text on a phone', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpWidget(
        WiredMaterialApp(
          wiredTheme: WiredThemeData(),
          home: const RoughIconsPage(),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Abc'), findsOneWidget);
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

      expect(find.text('Ac unit'), findsOneWidget);
      expect(find.text('Abc'), findsNothing);
    });

    testWidgets('search accepts the words shown in the gallery', (
      tester,
    ) async {
      await navigateToRoughIcons(tester);
      await tester.enterText(find.byType(TextField), 'Access alarm rounded');
      await tester.pumpAndSettle();
      await press(tester, find.text('Rounded'));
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

      await press(tester, find.text('Regular').first);
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text('abc'), findsOneWidget);
      expect(find.text('24px'), findsOneWidget);
      expect(find.text('48px'), findsOneWidget);
      expect(find.text('96px'), findsOneWidget);
    });

    testWidgets('popup dismisses on outside tap', (tester) async {
      await navigateToRoughIcons(tester);

      await press(tester, find.text('Regular').first);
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

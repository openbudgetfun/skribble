import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_storybook/app.dart';
import 'package:skribble_storybook/pages/home_page.dart';
import 'package:skribble_storybook/widgets/roughness_picker.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

/// Every page pushed over the home page. Maps needs its platform channels
/// mocked, which `pages/maps_page_test.dart` does.
const _pages = [
  '/buttons',
  '/inputs',
  '/navigation',
  '/selection',
  '/feedback',
  '/layout',
  '/data-display',
  '/drawing',
  '/motion',
  '/loading',
  '/skribble-icons',
  '/rough-icons',
  '/emoji',
  '/font-specimen',
  '/variable-fonts',
  '/promo',
];

Future<void> _pumpAt(WidgetTester tester, String route) async {
  await tester.pumpWidget(const SkribbleStorybookApp());
  await tester.pump(const Duration(milliseconds: 300));
  if (route == '/') return;
  tester.state<NavigatorState>(find.byType(Navigator).first).pushNamed(route);
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

/// A storybook reader on a desktop, with only a keyboard, or on a small
/// phone with large text can still get around.
void main() {
  group('every page', () {
    for (final route in _pages) {
      testWidgets('$route has a back button that returns home', (
        tester,
      ) async {
        await _pumpAt(tester, route);

        expect(find.byType(StorybookBackButton), findsOneWidget);
        expect(find.bySemanticsLabel('Back'), findsWidgets);

        await tester.tap(find.byType(StorybookBackButton));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(
          find.byKey(HomePage.titleKey),
          findsOne,
        );
      });
    }
  });

  testWidgets('the toolbar leaves at least half a small screen to the page', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pumpAt(tester, '/');

    Color paper() => WiredTheme.of(
      tester.element(
        find.byKey(HomePage.titleKey),
      ),
    ).fillColor;
    final day = paper();
    final toolbar = tester.getSize(find.byType(WiredRoughnessPicker));
    expect(toolbar.height, lessThanOrEqualTo(640 / 2));
    expect(tester.takeException(), isNull);

    final scrollable = find.descendant(
      of: find.byType(WiredRoughnessPicker),
      matching: find.byType(Scrollable),
    );
    expect(scrollable, findsNothing);
    final night = find.byKey(const ValueKey('paper-Night'));
    await tester.tap(night);
    await tester.pump();
    expect(paper(), isNot(day));

    final toggle = find.byKey(const ValueKey('appearance-toggle'));
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byType(WiredRoughnessPicker)).height,
      lessThanOrEqualTo(640 / 2),
    );
    // The last typeface scrolls into reach without displacing the controls.
    final lively = find.byKey(const ValueKey('font-notoLively'));
    await tester.scrollUntilVisible(
      lively,
      40,
      scrollable: scrollable,
    );
    await tester.tap(lively);
    await tester.pumpAndSettle();
    expect(tester.widget<WiredChoiceChip>(lively).selected, isTrue);
    expect(night.hitTestable(), findsOneWidget);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(scrollable, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a category card shows when the keyboard focuses it', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1280, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pumpAt(tester, '/');

    WiredCard card(String title) => tester.widget<WiredCard>(
      find.ancestor(of: find.text(title), matching: find.byType(WiredCard)),
    );
    expect(card('The reel').fill, isFalse);

    // Size, Sparkles, Next design, Stamp it!, and the five colourways come
    // before the gallery.
    for (var i = 0; i < 10; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(card('The reel').fill, isTrue);
    expect(card('The sketchbook').fill, isFalse);
  });
}

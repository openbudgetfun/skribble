import 'package:flutter/material.dart' show InkWell;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_emoji/skribble_emoji.dart';
import 'package:skribble_storybook/app.dart';
import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/components/page_scene.dart';
import 'package:skribble_storybook/pages/home_page.dart';
import 'package:skribble_storybook/widgets/colorway_picker.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

void main() {
  group('HomePage', () {
    testWidgets('the wordmark is the only storybook heading', (tester) async {
      await tester.pumpWidget(const SkribbleStorybookApp());
      await tester.pumpAndSettle();

      const title = 'Skribble Storybook';
      final heading = find.bySemanticsLabel(title);
      expect(heading, findsOneWidget);
      expect(tester.getSemantics(heading), isSemantics(isHeader: true));
      final wordmark = tester.widget<Text>(find.text(title));
      expect(
        wordmark.textSpan?.toPlainText(includeSemanticsLabels: false),
        'skribble',
      );
    });

    testWidgets('renders the brand and highlights Flutter', (tester) async {
      await tester.pumpWidget(const SkribbleStorybookApp());
      await tester.pumpAndSettle();

      expect(find.byKey(HomePage.titleKey), findsOneWidget);
      expect(find.text('Flutter'), findsOneWidget);
    });

    testWidgets('the sheet keeps the original design, size and sparkles', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(1280, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const SkribbleStorybookApp());
      await tester.pumpAndSettle();
      final original = find.bySemanticsLabel('Rocket, size 3, with sparkles');
      expect(original, findsOneWidget);
      await tester.tap(find.text('Stamp it!'));
      await tester.pumpAndSettle();
      expect(original, findsNWidgets(2));

      await tester.tap(find.text('Next design'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(WiredSwitch));
      final slider = tester.getRect(find.byType(WiredSlider));
      await tester.tapAt(slider.centerLeft + const Offset(13, 0));
      await tester.pumpAndSettle();
      expect(original, findsOneWidget);
      expect(find.bySemanticsLabel('Rainbow, size 1'), findsOneWidget);
      await tester.tap(find.text('Stamp it!'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Rainbow, size 1'), findsNWidgets(2));
      expect(original, findsOneWidget);
    });

    testWidgets('rapid stamps announce the count and keep only four prints', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(1280, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(const SkribbleStorybookApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Stamp it!'));
      await tester.pump();
      await tester.tap(find.text('Next design'));
      await tester.pump();
      for (var i = 0; i < 4; i++) {
        await tester.tap(find.text('Stamp it!'));
        await tester.pump();
      }
      expect(find.bySemanticsLabel('Stamped 5. Newest first.'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Rocket, size')), findsNothing);
      // Four stamps and the current preview.
      expect(find.bySemanticsLabel(RegExp('Rainbow, size')), findsNWidgets(5));
    });

    testWidgets('controls reflow with large text on a narrow phone', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(280, 700)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(const SkribbleStorybookApp());
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Stamp it!'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Stamp it!'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byType(WiredAvatar).last);
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Stamped 1. Newest first.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders chart, map, and component category cards', (
      tester,
    ) async {
      await tester.pumpWidget(const SkribbleStorybookApp());
      await tester.pumpAndSettle();

      for (final title in [
        'Financial charts',
        'The sketchbook',
        'Buttons',
        'Inputs',
        'Navigation',
      ]) {
        await tester.scrollUntilVisible(find.text(title), 200);
        await tester.pumpAndSettle();
        expect(find.text(title), findsOneWidget);
      }

      // Scroll down to find middle categories.
      await tester.scrollUntilVisible(find.text('Selection'), 200);
      await tester.pumpAndSettle();
      expect(find.text('Selection'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Feedback'), 200);
      await tester.pumpAndSettle();
      expect(find.text('Feedback'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Layout'), 200);
      await tester.pumpAndSettle();
      expect(find.text('Layout'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Data display'), 200);
      await tester.pumpAndSettle();
      expect(find.text('Data display'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Maps'), 200);
      await tester.pumpAndSettle();
      expect(find.text('Maps'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Rough icons'), 200);
      await tester.pumpAndSettle();
      expect(find.text('Rough icons'), findsOneWidget);

      // Scroll down to find the new categories.
      await tester.scrollUntilVisible(find.text('skribble icons'), 200);
      await tester.pumpAndSettle();
      expect(find.text('skribble icons'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Emoji'), 200);
      await tester.pumpAndSettle();
      expect(find.text('Emoji'), findsOneWidget);
    });

    testWidgets(
      'the wordmark leads straight into the sticker maker on phones',
      (tester) async {
        tester.view
          ..physicalSize = const Size(360, 800)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(const SkribbleStorybookApp());
        await tester.pumpAndSettle();

        expect(find.byType(WiredAppBar), findsNothing);
        final brand = tester.getRect(find.byKey(HomePage.titleKey));
        final maker = tester.getRect(find.text('Make a sticker'));
        expect(brand.bottom, lessThan(maker.top));
        expect(
          maker.bottom,
          lessThan(tester.getTopLeft(find.text('Start here')).dy),
        );
      },
    );

    testWidgets('contains HomePage widget', (tester) async {
      await tester.pumpWidget(const SkribbleStorybookApp());
      await tester.pumpAndSettle();

      expect(find.byType(HomePage), findsOneWidget);
    });

    testWidgets('navigates to Buttons page on card tap', (tester) async {
      await tester.pumpWidget(const SkribbleStorybookApp());
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Buttons'), 200);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Buttons'));
      await tester.pumpAndSettle();

      // Should navigate away from home page
      expect(find.byType(HomePage), findsNothing);
    });

    testWidgets('navigates to Rough Icons page on card tap', (tester) async {
      await tester.pumpWidget(const SkribbleStorybookApp());
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Rough icons'), 200);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Rough icons'));
      await tester.pumpAndSettle();

      expect(
        find.text('Material icons, with the edges roughed up'),
        findsOneWidget,
      );
    });

    for (final (width, postcards) in const [(1280.0, 9), (360.0, 0)]) {
      testWidgets('draws $postcards postcards at $width pixels', (
        tester,
      ) async {
        tester.view
          ..physicalSize = Size(width, 4000)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(const SkribbleStorybookApp());
        await tester.pumpAndSettle();
        // The colours are picked from pictures too.
        final pictures = find.byType(ScenePostcard);
        expect(
          pictures.evaluate().length -
              find
                  .descendant(
                    of: find.byType(ColorwayPicker),
                    matching: pictures,
                  )
                  .evaluate()
                  .length,
          postcards,
        );
        // Where there is no room for one, a card has a window on its scene.
        final windows = 9 - postcards;
        expect(find.byType(SceneWindow), findsNWidgets(windows));
        expect(find.byType(WiredAnimatedEmoji), findsNWidgets(20 - windows));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a postcard opens on the place it shows', (tester) async {
      tester.view
        ..physicalSize = const Size(1280, 4000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const SkribbleStorybookApp());
      await tester.pumpAndSettle();
      for (final title in const [
        'Buttons',
        'Inputs',
        'Navigation',
        'Glass',
      ]) {
        final card = find.ancestor(
          of: find.text(title),
          matching: find.byType(InkWell),
        );
        final picture = tester.widget<ScenePostcard>(
          find.descendant(of: card, matching: find.byType(ScenePostcard)),
        );
        await tester.tap(find.text(title));
        await tester.pumpAndSettle();
        expect(
          tester.widget<ShowcaseMeadow>(find.byType(ShowcaseMeadow)).scene,
          picture.scene,
          reason: title,
        );
        await tester.tap(find.byType(StorybookBackButton));
        await tester.pumpAndSettle();
      }
    });

    testWidgets('renders WiredCard widgets for categories', (tester) async {
      await tester.pumpWidget(const SkribbleStorybookApp());
      await tester.pumpAndSettle();

      expect(
        find.ancestor(
          of: find.text('Buttons'),
          matching: find.byType(WiredCard),
        ),
        findsOneWidget,
      );
    });
  });
}

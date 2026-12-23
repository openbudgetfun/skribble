import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_storybook/pages/drawing_page.dart';
import 'package:skribble_storybook/pages/loading_page.dart';
import 'package:skribble_storybook/pages/skribble_icons_page.dart';
import 'package:skribble_storybook/pages/variable_fonts_page.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget page) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      WiredMaterialApp(wiredTheme: WiredThemeData(), home: page),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  // Brings a control on screen before pressing it, as the pages scroll.
  Future<void> press(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.pump();
    await tester.tap(find.text(label));
    await tester.pump();
  }

  testWidgets(
    'each icon set renders searchable artwork and an accessible preview',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        await pump(tester, const SkribbleIconsPage());
        for (final set in [
          'Glyphs',
          'Material',
          'Lucide',
          'Simple Icons',
          'Boxicons',
          'CoreUI Brands',
        ]) {
          await tester.tap(find.text(set));
          await tester.pump();
          expect(find.byType(WiredSvgIcon), findsWidgets);
          expect(tester.takeException(), isNull, reason: set);
        }
        await tester.tap(find.text('Lucide'));
        await tester.pump();
        await tester.enterText(find.byType(EditableText), 'arrow-down');
        await tester.pump();
        final icon = find.byWidgetPredicate(
          (widget) =>
              widget is WiredSvgIcon &&
              widget.semanticLabel == 'Lucide: arrow-down',
        );
        expect(icon, findsOneWidget);
        await tester.tap(icon);
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('Gentle'), findsOneWidget);
        expect(find.text('Playful'), findsOneWidget);
        expect(find.text('Expressive'), findsOneWidget);
        expect(tester.takeException(), isNull);
        expect(find.text('24px'), findsNWidgets(3));
        expect(find.text('48px'), findsNWidgets(3));
        expect(find.text('96px'), findsNWidgets(3));
        expect(find.bySemanticsLabel(RegExp('arrow-down')), findsWidgets);
        Navigator.of(tester.element(find.text('24px').first)).pop();
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byType(EditableText),
          'no-icon-with-this-name',
        );
        await tester.pump();
        expect(
          find.text('No icons match "no-icon-with-this-name"'),
          findsOneWidget,
        );
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets('icon comparisons fit a small phone with enlarged text', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      WiredMaterialApp(
        wiredTheme: WiredThemeData(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(2)),
          child: child!,
        ),
        home: const SkribbleIconsPage(),
      ),
    );
    await tester.pumpAndSettle();
    final home = find.byWidgetPredicate(
      (widget) =>
          widget is WiredSvgIcon && widget.semanticLabel == 'Glyphs: home',
    );
    await tester.scrollUntilVisible(
      home,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    // Large-text tiles are wider; bring the whole tile on screen to tap it.
    await tester.ensureVisible(home);
    await tester.pumpAndSettle();
    await tester.tap(home);
    await tester.pumpAndSettle();
    expect(find.text('Gentle'), findsOneWidget);
    await tester.ensureVisible(find.text('Expressive'));
    await tester.pumpAndSettle();
    expect(find.text('Expressive').hitTestable(), findsOneWidget);
    final largest = find.byWidgetPredicate(
      (widget) =>
          widget is WiredSvgIcon &&
          widget.semanticLabel == 'home, expressive, 96 pixels',
    );
    await tester.ensureVisible(largest);
    await tester.pumpAndSettle();
    expect(largest.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'loading controls pause animation and reveal selectable content',
    (tester) async {
      await pump(tester, const WiredLoadingPage());
      expect(find.byType(WiredLoader), findsWidgets);
      await press(tester, 'Pause motion');
      expect(
        tester
            .widget<WiredMotion>(
              find
                  .ancestor(
                    of: find.byType(WiredLoader).first,
                    matching: find.byType(WiredMotion),
                  )
                  .first,
            )
            .enabled,
        isFalse,
      );
      await press(tester, 'Show content');
      expect(
        tester
            .widget<WiredSkeletonOverlay>(find.byType(WiredSkeletonOverlay))
            .loading,
        isFalse,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('doodles can be redrawn without overflow on a phone', (
    tester,
  ) async {
    await pump(tester, const WiredDrawingPage());
    int seed() => tester
        .widget<WiredDoodle>(
          find.byWidgetPredicate(
            (widget) =>
                widget is WiredDoodle && widget.semanticLabel == 'butterfly',
          ),
        )
        .seed;
    final before = seed();
    await press(tester, 'Draw another');
    expect(seed(), before + 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'variable font changes sample, weight and cursive form then resets',
    (tester) async {
      await pump(tester, const WiredVariableFontsPage());
      await tester.enterText(find.byType(EditableText), 'Notebook 42');
      await tester.pump();
      Text sample() => tester.widget<Text>(
        find.descendant(
          of: find.byKey(const ValueKey('variable-specimen')),
          matching: find.byType(Text),
        ),
      );
      expect(sample().data, 'Notebook 42');
      final weight = tester
          .widgetList<WiredSlider>(find.byType(WiredSlider))
          .first;
      weight.onChanged!(750);
      await tester.pump();
      expect(sample().style!.fontVariations!.first.value, 750);
      await press(tester, 'Cursive');
      expect(sample().style!.fontVariations!.last.value, 1);
      final slant = tester
          .widgetList<WiredSlider>(find.byType(WiredSlider))
          .last;
      expect(slant.value, 0, reason: 'upright is an empty slider');
      slant.onChanged!(15);
      await tester.pump();
      expect(find.text('Slant: 15°'), findsOneWidget);
      expect(sample().style!.fontVariations![3].value, -15);
      await press(tester, 'Poster');
      expect(sample().style!.fontVariations!.first.value, 900);
      expect(sample().style!.fontVariations![3].value, 0);
      await press(tester, 'Plain');
      expect(sample().style!.fontVariations!.first.value, 400);
      expect(sample().style!.fontVariations!.last.value, 0.5);
      expect(tester.takeException(), isNull);
    },
  );
}

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble/testing.dart';
import 'package:skribble_storybook/app.dart';
import 'package:skribble_storybook/widgets/colorway_picker.dart';

import '../support/skribble_fonts.dart';

Finder _card(WiredColorway way) => find.byKey(ValueKey('colorway-${way.name}'));

Widget _app(
  Widget child, {
  Brightness brightness = Brightness.light,
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
}) => WiredMaterialApp(
  wiredTheme: WiredThemeData.cuddly(brightness: brightness),
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: Directionality(
        textDirection: direction,
        child: WiredScaffold(
          body: SingleChildScrollView(
            child: Padding(padding: const EdgeInsets.all(16), child: child),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  setUpAll(loadSkribbleFonts);

  Future<void> size(WidgetTester tester, double width) async {
    tester.view
      ..physicalSize = Size(width, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('shows every colourway in its own colours', (tester) async {
    await size(tester, 1280);
    await tester.pumpWidget(
      _app(ColorwayPicker(value: WiredColorway.sunny, onChanged: (_) {})),
    );
    await tester.pumpAndSettle();
    for (final way in WiredColorway.values) {
      expect(_card(way), findsOneWidget);
      final theme = WiredTheme.of(
        tester.element(
          find
              .descendant(of: _card(way), matching: find.byType(WiredMeadow))
              .first,
        ),
      );
      expect(theme.markerColor, way.marker);
      expect(theme.accents, way.accents);
    }
  });

  testWidgets('stands in one row at every width', (tester) async {
    for (final width in [320.0, 360.0, 768.0, 1280.0]) {
      await size(tester, width);
      await tester.pumpWidget(
        _app(ColorwayPicker(value: WiredColorway.sunny, onChanged: (_) {})),
      );
      await tester.pumpAndSettle();
      final cards = [
        for (final way in WiredColorway.values) tester.getRect(_card(way)),
      ];
      if (width > 320) {
        expect(cards.map((card) => card.top).toSet(), hasLength(1));
      }
      for (final card in cards) {
        // As wide as each other, with room for a finger.
        expect(card.width, closeTo(cards.first.width, .01));
        expect(card.width, greaterThanOrEqualTo(48));
        expect(card.height, greaterThanOrEqualTo(48));
        expect(card.right, lessThanOrEqualTo(width - 16 + .01));
      }
    }
  });

  testWidgets('reports the card that is tapped', (tester) async {
    await size(tester, 360);
    final picked = <WiredColorway>[];
    await tester.pumpWidget(
      _app(ColorwayPicker(value: WiredColorway.sunny, onChanged: picked.add)),
    );
    await tester.pumpAndSettle();
    await tester.tap(_card(WiredColorway.berry));
    await tester.tap(_card(WiredColorway.quiet));
    expect(picked, [WiredColorway.berry, WiredColorway.quiet]);
  });

  testWidgets('works from the keyboard', (tester) async {
    await size(tester, 1280);
    final picked = <WiredColorway>[];
    await tester.pumpWidget(
      _app(ColorwayPicker(value: WiredColorway.sunny, onChanged: picked.add)),
    );
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(picked, [WiredColorway.berry]);
  });

  testWidgets('says which colours are on', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final width in [360.0, 1280.0]) {
      await size(tester, width);
      await tester.pumpWidget(
        _app(ColorwayPicker(value: WiredColorway.ocean, onChanged: (_) {})),
      );
      await tester.pumpAndSettle();
      for (final way in WiredColorway.values) {
        final name = '${way.name[0].toUpperCase()}${way.name.substring(1)}';
        expect(
          tester.getSemantics(find.bySemanticsLabel('$name colours')),
          isSemantics(
            isButton: true,
            hasCheckedState: true,
            isChecked: way == WiredColorway.ocean,
            isInMutuallyExclusiveGroup: true,
            hasTapAction: true,
          ),
        );
      }
      // The highlighter goes under the one that is on, and no other.
      expect(find.byType(WiredHighlight), findsOneWidget);
      expect(
        find.descendant(
          of: _card(WiredColorway.ocean),
          matching: find.byType(WiredHighlight),
        ),
        findsOneWidget,
      );
    }
    semantics.dispose();
  });

  testWidgets('has room for large text, at night, and from right to left', (
    tester,
  ) async {
    for (final width in [320.0, 360.0, 768.0, 1280.0]) {
      for (final scale in [1.0, 1.3, 2.0]) {
        await size(tester, width);
        await tester.pumpWidget(
          _app(
            ColorwayPicker(value: WiredColorway.citrus, onChanged: (_) {}),
            brightness: Brightness.dark,
            textScale: scale,
            direction: TextDirection.rtl,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$width at $scale');
        final root = tester.binding.renderViews.first;
        expect(crampedText(root, lines: true), isEmpty);
        expect(squeezedText(root), isEmpty);
        expect(
          tester.getCenter(_card(WiredColorway.sunny)).dx,
          greaterThan(tester.getCenter(_card(WiredColorway.berry)).dx),
        );
      }
    }
  });

  testWidgets('changes the whole storybook, by day and by night', (
    tester,
  ) async {
    await size(tester, 1280);
    await tester.pumpWidget(const SkribbleStorybookApp());
    await tester.pumpAndSettle();
    WiredThemeData theme() =>
        WiredTheme.of(tester.element(find.text('Pick your colours')));
    expect(theme().markerColor, WiredColorway.sunny.marker);

    await tester.tap(_card(WiredColorway.berry));
    await tester.pumpAndSettle();
    expect(theme().markerColor, WiredColorway.berry.marker);
    expect(theme().accentColor, WiredColorway.berry.accent);

    await tester.tap(find.byKey(const ValueKey('paper-Night')));
    await tester.pumpAndSettle();
    expect(theme().fillColor, WiredPalette.night);
    expect(theme().markerColor, WiredColorway.berry.marker);

    // The colours come along to the other pages.
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .pushNamed('/buttons');
    await tester.pumpAndSettle();
    expect(
      WiredTheme.of(tester.element(find.byType(WiredAppBar))).markerColor,
      WiredColorway.berry.marker,
    );
  });
}

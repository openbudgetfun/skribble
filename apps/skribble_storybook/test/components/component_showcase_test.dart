import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_storybook/components/component_showcase.dart';

import '../support/skribble_fonts.dart';

const _title = 'WiredFloatingActionButton';
const _demo = Key('demo');

void main() {
  setUpAll(loadSkribbleFonts);

  final night = WiredThemeData.colorway(
    WiredColorway.sunny,
    brightness: Brightness.dark,
  );
  final day = WiredThemeData.colorway(WiredColorway.sunny);

  Future<void> pumpSection(
    WidgetTester tester, {
    double width = 360,
    double scale = 1,
    WiredThemeData? theme,
    TextDirection direction = TextDirection.ltr,
  }) async {
    tester.view
      ..physicalSize = Size(width, 800)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      WiredMaterialApp(
        wiredTheme: theme ?? night,
        home: Directionality(
          textDirection: direction,
          child: const ShowcaseList(
            children: [
              ShowcaseSection(
                title: _title,
                index: 0,
                children: [SizedBox(key: _demo, height: 48)],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  final card = find.byType(WiredCard);
  final heading = find.text(_title);

  testWidgets('night outline mixes the wash into the panel tint', (
    tester,
  ) async {
    await pumpSection(tester);
    final wash = night.accentAt(0);
    final panel = WiredPalette.nightTint(wash, night.fillColor);
    expect(tester.widget<WiredCard>(card).color, panel);
    expect(
      WiredTheme.of(tester.element(card)).borderColor,
      WiredPalette.mix(wash, panel, 0.4),
    );
    expect(
      tester.widget<WiredHighlight>(find.byType(WiredHighlight)).color,
      wash,
    );
  });

  testWidgets('demo controls retain the page ink at night', (tester) async {
    await pumpSection(tester);
    expect(
      WiredTheme.of(tester.element(find.byKey(_demo))).borderColor,
      night.borderColor,
    );
  });

  testWidgets('day panel keeps its tint and normal outline', (tester) async {
    await pumpSection(tester, theme: day);
    expect(tester.widget<WiredCard>(card).color, day.tintAt(0, amount: 0.22));
    expect(WiredTheme.of(tester.element(card)).borderColor, day.borderColor);
  });

  for (final (paper, theme) in [('day', day), ('night', night)]) {
    testWidgets('enlarged heading uses page ink on $paper paper', (
      tester,
    ) async {
      await pumpSection(tester, width: 320, scale: 2, theme: theme);
      expect(find.byType(WiredHighlight), findsNothing);
      final paragraph = tester.renderObject<RenderParagraph>(heading);
      expect(paragraph.text.style?.color, theme.textColor);
      expect(find.bySemanticsLabel(_title), findsOneWidget);
    });
  }

  for (final width in [320.0, 360.0]) {
    testWidgets('wraps whole words at $width pixels and 200% text', (
      tester,
    ) async {
      await pumpSection(tester, width: width, scale: 2);
      final paragraph = tester.renderObject<RenderParagraph>(heading);
      expect(paragraph.didExceedMaxLines, isFalse);
      final text = paragraph.text.toPlainText(includeSemanticsLabels: false);
      expect(text.replaceAll('\u200B', ''), _title);
      final rows = <int>{};
      for (final word in ['Wired', 'Floating', 'Action', 'Button']) {
        final start = text.indexOf(word);
        final boxes = paragraph.getBoxesForSelection(
          TextSelection(baseOffset: start, extentOffset: start + word.length),
        );
        expect(boxes, hasLength(1), reason: word);
        rows.add(boxes.single.top.round());
      }
      expect(rows.length, greaterThan(1));
      expect(
        tester.getRect(heading).bottom,
        lessThanOrEqualTo(tester.getRect(find.byKey(_demo)).top),
      );
    });
  }

  testWidgets('wide heading fits on one line', (tester) async {
    await pumpSection(tester, width: 768);
    expect(
      find.ancestor(of: heading, matching: find.byType(WiredHighlight)),
      findsOneWidget,
    );
    final paragraph = tester.renderObject<RenderParagraph>(heading);
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(
        baseOffset: 0,
        extentOffset: paragraph.text
            .toPlainText(includeSemanticsLabels: false)
            .length,
      ),
    );
    expect({for (final box in boxes) box.top.round()}, hasLength(1));
  });

  testWidgets('wrapped RTL heading exposes one continuous name', (
    tester,
  ) async {
    await pumpSection(
      tester,
      width: 320,
      scale: 2,
      direction: TextDirection.rtl,
    );
    expect(heading, findsOneWidget);
    expect(find.bySemanticsLabel(_title), findsOneWidget);
  });
}

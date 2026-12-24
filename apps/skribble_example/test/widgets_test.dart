import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_example/app.dart';
import 'package:skribble_example/widgets/meadow_page.dart';
import 'package:skribble_example/widgets/panel_title.dart';
import 'package:skribble_example/widgets/tinted_card.dart';
import 'package:skribble_example/widgets/word_garden.dart';

void main() {
  final day = dayPaper(roughness: 1.2);
  final night = nightPaper(roughness: 1.2);

  Future<void> pump(
    WidgetTester tester,
    Widget home, {
    WiredThemeData? theme,
    Size size = const Size(400, 800),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      WiredMaterialApp(wiredTheme: theme ?? day, home: home),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  group('MeadowPage', () {
    const content = Key('content');
    Widget page(double height) => MeadowPage(
      maxWidth: 300,
      children: [SizedBox(key: content, height: height)],
    );
    final meadow = find.byType(WiredMeadow, skipOffstage: false);

    testWidgets('stands its hills at the foot of a short page', (tester) async {
      await pump(tester, page(100));
      expect(tester.getRect(meadow), const Rect.fromLTRB(0, 132, 400, 800));
    });

    testWidgets('ends a long page in a meadow, clear of the words', (
      tester,
    ) async {
      await pump(tester, page(1200));
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(tester.getRect(meadow).bottom, 800);
      expect(tester.getSize(meadow).height, 152);
      expect(
        tester.widget<WiredMeadow>(meadow).landmark,
        WiredMeadowLandmark.windmill,
      );
      expect(
        tester.getRect(find.byKey(content)).bottom,
        lessThanOrEqualTo(tester.getRect(meadow).top),
      );
    });

    testWidgets('holds its content to a readable measure', (tester) async {
      await pump(tester, page(100), size: const Size(1200, 800));
      expect(tester.getSize(find.byKey(content)).width, 300);
      expect(tester.getSize(meadow).width, 1200);
    });
  });

  group('WordGarden', () {
    /// How many flowers stand, each springing up from nothing.
    int standing(WidgetTester tester) => tester
        .widgetList<ScaleTransition>(
          find.ancestor(
            of: find.byWidgetPredicate(
              (widget) =>
                  widget is WiredDoodle &&
                  widget.kind == WiredDoodleKind.flower,
            ),
            matching: find.byType(ScaleTransition),
          ),
        )
        .where((flower) => flower.scale.value > .9)
        .length;

    testWidgets('counts words, however they are spaced', (tester) async {
      expect(WordGarden.count(''), 0);
      expect(WordGarden.count('  \n '), 0);
      expect(WordGarden.count(' Tulip  bulbs,\nbread '), 3);
    });

    testWidgets('grows a flower for each word, up to three', (tester) async {
      for (final (words, flowers) in const [(0, 0), (1, 1), (3, 3), (40, 3)]) {
        await pump(tester, Center(child: WordGarden(words: words, wash: 0)));
        expect(standing(tester), flowers, reason: '$words words');
        expect(
          tester.getSize(find.byType(WordGarden)).height,
          WordGarden.height,
        );
      }
      // Rubbed out again, back to a sprout.
      await pump(tester, const Center(child: WordGarden(words: 0, wash: 0)));
      expect(standing(tester), 0);
    });

    testWidgets(
      'never plants a flower of the note’s own wash, nor a leaf-green '
      'one',
      (tester) async {
        for (var wash = 0; wash < day.accents.length; wash++) {
          await pump(tester, Center(child: WordGarden(words: 3, wash: wash)));
          final fills = tester
              .widgetList<WiredDoodle>(find.byType(WiredDoodle))
              .where((doodle) => doodle.kind == WiredDoodleKind.flower)
              .map((doodle) => doodle.fillColor)
              .toSet();
          expect(fills, hasLength(WordGarden.size));
          expect(fills, isNot(contains(day.accentAt(wash))));
          expect(fills, isNot(contains(day.accentAt(3))));
        }
      },
    );

    testWidgets('stands every bloom on a stem, no two alike', (tester) async {
      for (var wash = 0; wash < day.accents.length; wash++) {
        await pump(tester, Center(child: WordGarden(words: 3, wash: wash)));
        final foot = tester.getRect(find.byType(WordGarden)).bottom;
        final blooms = find.byWidgetPredicate(
          (widget) =>
              widget is WiredDoodle && widget.kind == WiredDoodleKind.flower,
        );
        final sizes = <double>{};
        for (var i = 0; i < WordGarden.size; i++) {
          final bloom = tester.getRect(blooms.at(i));
          sizes.add(bloom.width);
          // The stem's sheet reaches from the bloom's top to the ground.
          final stem = tester.getRect(
            find
                .ancestor(
                  of: blooms.at(i),
                  matching: find.byWidgetPredicate(
                    (widget) =>
                        widget is CustomPaint &&
                        widget.painter.runtimeType.toString() == '_StemPainter',
                  ),
                )
                .first,
          );
          expect(stem.top, moreOrLessEquals(bloom.top));
          expect(stem.bottom, moreOrLessEquals(foot));
          expect(stem.center.dx, moreOrLessEquals(bloom.center.dx));
        }
        expect(sizes, hasLength(WordGarden.size), reason: 'wash $wash');
      }
    });

    testWidgets('is still with motion off', (tester) async {
      Widget garden(int words) => WiredMotion(
        enabled: false,
        child: Center(child: WordGarden(words: words, wash: 0)),
      );
      await pump(tester, garden(0));
      await tester.pumpWidget(
        WiredMaterialApp(wiredTheme: day, home: garden(3)),
      );
      await tester.pump();
      expect(standing(tester), 3);
    });

    testWidgets('comes up in the middle first, then to either side', (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        await pump(
          tester,
          Directionality(
            textDirection: direction,
            child: const Center(child: WordGarden(words: 3, wash: 0)),
          ),
        );
        final flowers = find.byWidgetPredicate(
          (widget) =>
              widget is WiredDoodle && widget.kind == WiredDoodleKind.flower,
        );
        final [first, second, third] = [
          for (var i = 0; i < WordGarden.size; i++)
            tester.getCenter(flowers.at(i)).dx,
        ];
        final ltr = direction == TextDirection.ltr;
        expect(second < first, ltr, reason: '$direction');
        expect(third > first, ltr, reason: '$direction');
      }
    });
  });

  group('PanelTitle', () {
    const title = PanelTitle('Tips', wash: 2, doodle: WiredDoodleKind.leaf);

    testWidgets('is a heading, swiped in its wash', (tester) async {
      final semantics = tester.ensureSemantics();
      for (final theme in [day, night]) {
        await pump(tester, const Center(child: title), theme: theme);
        expect(
          tester.getSemantics(find.text('Tips')),
          isSemantics(label: 'Tips', isHeader: true),
        );
        expect(
          tester.widget<WiredHighlight>(find.byType(WiredHighlight)).color,
          theme.accentAt(2),
        );
        expect(
          tester.widget<WiredDoodle>(find.byType(WiredDoodle)).fillColor,
          theme.accentAt(2),
        );
      }
      semantics.dispose();
    });

    testWidgets('keeps its drawing in the far corner, both ways round', (
      tester,
    ) async {
      final doodle = find.byType(WiredDoodle);
      await pump(tester, const Center(child: title));
      expect(
        tester.getRect(doodle).left,
        greaterThan(tester.getRect(find.text('Tips')).right),
      );
      await pump(
        tester,
        const Directionality(
          textDirection: TextDirection.rtl,
          child: Center(child: title),
        ),
      );
      expect(
        tester.getRect(doodle).right,
        lessThan(tester.getRect(find.text('Tips')).left),
      );
    });

    testWidgets('wraps a long name beside its drawing', (tester) async {
      await pump(
        tester,
        Center(
          child: PanelTitle(
            'A long name for one panel ' * 3,
            wash: 0,
            doodle: WiredDoodleKind.sun,
          ),
        ),
        size: const Size(320, 640),
      );
      expect(
        tester.getRect(find.byType(WiredHighlight)).right,
        lessThanOrEqualTo(tester.getRect(find.byType(WiredDoodle)).left),
      );
    });
  });

  group('TintedCard', () {
    const child = Key('child');
    const card = TintedCard(wash: 3, child: SizedBox(key: child, height: 40));

    testWidgets('takes a soft tint by day', (tester) async {
      await pump(tester, const Center(child: card));
      expect(
        tester.widget<WiredCard>(find.byType(WiredCard)).color,
        day.tintAt(3),
      );
    });

    testWidgets('glows in its wash at night', (tester) async {
      await pump(tester, const Center(child: card), theme: night);
      final tint = WiredPalette.nightTint(night.accentAt(3), night.fillColor);
      final paper = find.byType(WiredCard);
      expect(tester.widget<WiredCard>(paper).color, tint);
      expect(
        WiredTheme.of(tester.element(paper)).borderColor,
        night.accentAt(3),
      );
    });

    testWidgets('leaves its content the page ink', (tester) async {
      for (final theme in [day, night]) {
        await pump(tester, const Center(child: card), theme: theme);
        expect(
          WiredTheme.of(tester.element(find.byKey(child))).borderColor,
          theme.borderColor,
        );
      }
    });
  });
}

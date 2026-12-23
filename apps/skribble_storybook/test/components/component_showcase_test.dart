import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/components/day_leaf.dart';
import 'package:skribble_storybook/components/meadow_friend.dart';
import 'package:skribble_storybook/components/picked_note.dart';
import 'package:skribble_storybook/components/spring_day.dart';

import '../support/skribble_fonts.dart';

const _title = 'WiredFloatingActionButton';
const _demo = Key('demo');

double _contrast(Color a, Color b) {
  final (one, other) = (a.computeLuminance(), b.computeLuminance());
  return (math.max(one, other) + .05) / (math.min(one, other) + .05);
}

void main() {
  setUpAll(loadSkribbleFonts);

  final night = WiredThemeData.colorway(
    WiredColorway.sunny,
    brightness: Brightness.dark,
  );
  final day = WiredThemeData.colorway(WiredColorway.sunny);

  /// Pumps [home] on a screen [width] by [height] in [theme].
  Future<void> pump(
    WidgetTester tester,
    Widget home, {
    double width = 360,
    double height = 800,
    double scale = 1,
    WiredThemeData? theme,
    TextDirection direction = TextDirection.ltr,
  }) async {
    tester.view
      ..physicalSize = Size(width, height)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final paper = theme ?? day;
    await tester.pumpWidget(
      WiredMaterialApp(
        wiredTheme: paper,
        home: Directionality(
          textDirection: direction,
          child: DefaultTextStyle(
            style: TextStyle(
              fontFamily: paper.qualifiedFontFamily,
              fontSize: 16,
              color: paper.textColor,
            ),
            child: home,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  Future<void> pumpSection(
    WidgetTester tester, {
    double width = 360,
    double scale = 1,
    WiredThemeData? theme,
    TextDirection direction = TextDirection.ltr,
    bool lead = false,
  }) => pump(
    tester,
    ShowcaseList(
      seed: 1,
      tagline: 'Hello, spring.',
      children: [
        ShowcaseSection(
          title: _title,
          index: 0,
          lead: lead,
          children: const [SizedBox(key: _demo, height: 48)],
        ),
      ],
    ),
    width: width,
    scale: scale,
    theme: theme ?? night,
    direction: direction,
  );

  final card = find.byType(WiredCard);
  final heading = find.byType(ShowcaseTitle);
  final swipes = find.descendant(
    of: heading,
    matching: find.byType(WiredHighlight),
  );
  final lines = find.descendant(of: heading, matching: find.byType(Text));

  List<String> written(WidgetTester tester) => [
    for (final line in tester.widgetList<Text>(lines)) line.data!,
  ];
  double lettering(WidgetTester tester) =>
      tester.widget<Text>(lines.first).style!.fontSize!;

  group('a section', () {
    testWidgets('glows in its wash at night', (tester) async {
      await pumpSection(tester);
      final wash = night.accentAt(0);
      final panel = WiredPalette.nightTint(wash, night.fillColor);
      expect(tester.widget<WiredCard>(card).color, panel);
      expect(
        WiredTheme.of(tester.element(card)).borderColor,
        wash,
      );
      expect(tester.widget<WiredHighlight>(swipes.first).color, wash);
    });

    testWidgets('leaves its demos the page ink at night', (tester) async {
      await pumpSection(tester);
      expect(
        WiredTheme.of(tester.element(find.byKey(_demo))).borderColor,
        night.borderColor,
      );
    });

    testWidgets('keeps a soft tint and the usual outline by day', (
      tester,
    ) async {
      await pumpSection(tester, theme: day);
      expect(tester.widget<WiredCard>(card).color, day.tintAt(0));
      expect(WiredTheme.of(tester.element(card)).borderColor, day.borderColor);
    });

    testWidgets('gives yellow and orange a stronger tint by day', (
      tester,
    ) async {
      expect(showcaseTint(day, 1), day.tintAt(1));
      expect(showcaseTint(day, 2), day.tintAt(2, amount: .5));
      expect(showcaseTint(day, 5), day.tintAt(5, amount: .5));
    });

    testWidgets('that leads wears a band of the full wash', (tester) async {
      await pumpSection(tester, theme: day, lead: true);
      expect(find.byType(ShowcaseBand), findsOneWidget);
      // The name is swiped in paper there, as the band is the wash itself.
      expect(
        tester.widget<WiredHighlight>(swipes.first).color,
        isNot(day.accentAt(0)),
      );
      expect(
        tester.getRect(find.byType(ShowcaseBand)).bottom,
        lessThanOrEqualTo(tester.getRect(find.byKey(_demo)).top),
      );
    });

    testWidgets('can wear the band without leading', (tester) async {
      for (final theme in [day, night]) {
        await pump(
          tester,
          const SingleChildScrollView(
            child: ShowcaseSection(
              title: 'WiredScaffold',
              index: 3,
              banded: true,
              children: [
                ComponentShowcase(
                  title: 'Paper',
                  description: 'For a page.',
                  child: SizedBox(key: _demo, width: 40, height: 40),
                ),
              ],
            ),
          ),
          theme: theme,
        );
        final band = tester.getRect(find.byType(ShowcaseBand));
        final panel = tester.getRect(find.byType(ShowcasePanel));
        expect(band.width, panel.width);
        expect(band.top, panel.top);
        // The rest of it is the tint every other panel has, and its demos keep
        // the usual room from the sides.
        expect(
          tester.widget<WiredCard>(card).color,
          showcaseTint(theme, 3),
        );
        final demo = tester.getRect(find.byKey(_demo));
        expect(demo.top, greaterThan(band.bottom));
        expect(demo.left - panel.left, greaterThanOrEqualTo(12));
      }
    });
  });

  group('a section with a visitor', () {
    Future<void> pumpLawn(
      WidgetTester tester, {
      double position = .84,
      double scale = 1,
      WiredThemeData? theme,
      TextDirection direction = TextDirection.ltr,
    }) => pump(
      tester,
      SingleChildScrollView(
        child: ShowcaseSection(
          title: 'WiredTextButton',
          index: 4,
          visitor: MeadowFriend.rabbit,
          visitorPosition: position,
          children: const [
            ComponentShowcase(
              title: 'Text button',
              description: 'Just a word and a line under it.',
              child: SizedBox(key: _demo, width: 40, height: 40),
            ),
          ],
        ),
      ),
      scale: scale,
      theme: theme,
      direction: direction,
    );
    final lawn = find.byType(WiredMeadow);
    final rabbit = find.byType(MeadowFriendDrawing);

    testWidgets('ends in a lawn, under its demos and up to its outline', (
      tester,
    ) async {
      for (final scale in const [1.0, 2.0]) {
        await pumpLawn(tester, scale: scale);
        final panel = tester.getRect(find.byType(ShowcasePanel));
        final grass = tester.getRect(lawn);
        expect(grass.left - panel.left, inInclusiveRange(1, 4));
        expect(panel.right - grass.right, inInclusiveRange(1, 4));
        expect(panel.bottom - grass.bottom, inInclusiveRange(1, 4));
        expect(
          grass.top,
          greaterThanOrEqualTo(tester.getRect(find.byKey(_demo)).bottom),
        );
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('draws the outline over the grass, in the same ink', (
      tester,
    ) async {
      for (final theme in [day, night]) {
        await pumpLawn(tester, theme: theme);
        final outline = tester.widget<WiredCanvas>(
          find
              .descendant(
                of: find.byType(ShowcasePanel),
                matching: find.byType(WiredCanvas),
              )
              .last,
        );
        expect(outline.fillerType, RoughFilter.noFiller);
        expect(outline.seed, 5);
        final painter = outline.painter as WiredRoundedRectangleBase;
        final inside = WiredTheme.of(
          tester.element(find.byType(WiredCard).first),
        );
        expect(
          painter.borderColor,
          inside.surfaceBorderColor(showcaseTint(theme, 4)),
        );
      }
    });

    testWidgets('has its visitor face the rest of the panel', (tester) async {
      Future<bool> flipped(double position, TextDirection direction) async {
        await pumpLawn(tester, position: position, direction: direction);
        final turn = tester.widget<Transform>(
          find.ancestor(of: rabbit, matching: find.byType(Transform)).first,
        );
        // The rabbit is drawn looking left.
        final left = tester.getCenter(rabbit).dx < tester.getCenter(lawn).dx;
        final looksRight = turn.transform.entry(0, 0) < 0;
        expect(looksRight, left, reason: '$position $direction');
        return looksRight;
      }

      expect(await flipped(.1, TextDirection.ltr), isTrue);
      expect(await flipped(.9, TextDirection.ltr), isFalse);
      expect(await flipped(.1, TextDirection.rtl), isFalse);
      expect(await flipped(.9, TextDirection.rtl), isTrue);
    });

    testWidgets('is scenery to a screen reader', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpLawn(tester);
      expect(
        find.descendant(of: lawn, matching: find.bySemanticsLabel(RegExp('.'))),
        findsNothing,
      );
      semantics.dispose();
    });
  });

  group('ShowcaseTitle', () {
    for (final (paper, theme) in [('day', day), ('night', night)]) {
      testWidgets('reads against its swipe on $paper paper', (tester) async {
        await pumpSection(tester, width: 320, scale: 2, theme: theme);
        expect(swipes, findsAtLeast(2));
        for (final line in lines.evaluate()) {
          final paragraph = tester.renderObject<RenderParagraph>(
            find.descendant(
              of: find.byElementPredicate((element) => element == line),
              matching: find.byType(RichText),
            ),
          );
          expect(
            _contrast(
              paragraph.text.style!.color!,
              theme.accentAt(0),
            ),
            greaterThanOrEqualTo(4.5),
          );
        }
        expect(find.bySemanticsLabel(_title), findsOneWidget);
      });
    }

    for (final width in [320.0, 360.0]) {
      testWidgets('wraps whole words at $width pixels and 200% text', (
        tester,
      ) async {
        await pumpSection(tester, width: width, scale: 2);
        final rows = written(tester);
        expect(rows.length, greaterThan(1));
        expect(rows.join(), _title);
        for (final row in rows) {
          expect(row, matches(r'^(Wired|Floating|Action|Button)+$'));
        }
        for (final line in lines.evaluate()) {
          final paragraph = tester.renderObject<RenderParagraph>(
            find.descendant(
              of: find.byElementPredicate((element) => element == line),
              matching: find.byType(RichText),
            ),
          );
          // Each part keeps to its own line and its own swipe.
          expect(paragraph.didExceedMaxLines, isFalse);
          expect(
            paragraph.size.height,
            lessThan(paragraph.getMaxIntrinsicHeight(double.infinity) * 1.5),
          );
        }
        expect(
          tester.getRect(heading).bottom,
          lessThanOrEqualTo(tester.getRect(find.byKey(_demo)).top),
        );
      });
    }

    testWidgets('fits on one line where there is room', (tester) async {
      await pumpSection(tester, width: 768);
      expect(swipes, findsOneWidget);
      expect(written(tester), [_title]);
      expect(lettering(tester), 21);
    });

    testWidgets('breaks into even lines at the same size', (tester) async {
      Future<void> at(double width) => pump(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: ShowcaseTitle(
              _title,
              mark: day.accentAt(0),
              doodle: WiredDoodleKind.sun,
              seed: 1,
            ),
          ),
        ),
        width: 600,
      );
      await at(500);
      expect(written(tester), hasLength(1));
      expect(lettering(tester), 19);

      // Just short of the measure the whole name needs.
      final full = tester.getSize(lines.first).width;
      await at(full + 12 * 2 + 38 + 4 - 6);
      expect(written(tester), hasLength(2));
      expect(lettering(tester), 19);
      expect(tester.getSize(lines.last).width, greaterThan(full / 3));
    });

    testWidgets('leaves the corner to a drawing, or to nothing', (
      tester,
    ) async {
      for (final doodle in [WiredDoodleKind.sun, null]) {
        await pump(
          tester,
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 340,
              child: ShowcaseTitle(
                'WiredCard',
                mark: day.accentAt(0),
                doodle: doodle,
                seed: 1,
              ),
            ),
          ),
        );
        final drawing = find.byType(WiredDoodle);
        expect(drawing, doodle == null ? findsNothing : findsOneWidget);
        if (doodle != null) {
          expect(tester.getRect(drawing).right, 338);
          expect(
            tester.getRect(drawing).overlaps(tester.getRect(lines.first)),
            isFalse,
          );
        }
      }
    });

    testWidgets('exposes one continuous name when wrapped right to left', (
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
      expect(
        tester.getRect(find.byType(WiredDoodle).last).left,
        lessThan(tester.getRect(lines.first).left),
      );
    });
  });

  group('ComponentShowcase', () {
    ShowcaseSection section(List<Widget> demos) =>
        ShowcaseSection(title: 'WiredCheckbox', index: 0, children: demos);

    testWidgets('drops a heading that only repeats the panel', (tester) async {
      await pump(
        tester,
        ShowcasePage(
          seed: 1,
          children: [
            section(const [
              ComponentShowcase(
                title: 'Checkbox',
                description: 'Ticked by hand.',
                child: SizedBox(height: 40),
              ),
              ComponentShowcase(title: 'Tristate', child: SizedBox(height: 40)),
            ]),
          ],
        ),
      );
      expect(find.text('Checkbox'), findsNothing);
      expect(find.text('Ticked by hand.'), findsOneWidget);
      expect(find.text('Tristate'), findsOneWidget);
    });

    testWidgets('takes the empty foot of a demo off its own room', (
      tester,
    ) async {
      Future<double> height(double tail) async {
        await pump(
          tester,
          SingleChildScrollView(
            child: ComponentShowcase(
              title: 'Tristate',
              tail: tail,
              child: const SizedBox(height: 40),
            ),
          ),
        );
        return tester.getSize(find.byType(ComponentShowcase)).height;
      }

      final plain = await height(0);
      expect(await height(10), plain - 10);
    });

    testWidgets('needs no heading as the only demo', (tester) async {
      await pump(
        tester,
        ShowcasePage(
          seed: 1,
          children: [
            section(const [
              ComponentShowcase(
                title: 'Something else',
                child: SizedBox(height: 40),
              ),
            ]),
          ],
        ),
      );
      expect(find.text('Something else'), findsNothing);
    });

    testWidgets('writes its caption in the secondary ink', (tester) async {
      Color? ink() => tester
          .widget<Text>(
            find.descendant(
              of: find.byType(ShowcaseCaption),
              matching: find.byType(Text),
            ),
          )
          .style
          ?.color;
      await pump(tester, const ShowcaseCaption('A quiet word.'));
      expect(ink(), day.secondaryTextColor);
      await pump(tester, const ShowcaseCaption('A quiet word.'), theme: night);
      expect(ink(), night.secondaryTextColor);
    });
  });

  group('BalancedText', () {
    const words =
        'Every spring the lane fills up with primroses, bluebells and one or '
        'two very early bees';

    List<double> widths(WidgetTester tester) {
      final paragraph = tester.renderObject<RenderParagraph>(
        find.byType(RichText),
      );
      final painter = TextPainter(
        text: paragraph.text,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: paragraph.constraints.maxWidth);
      final found = [
        for (final line in painter.computeLineMetrics()) line.width,
      ];
      painter.dispose();
      return found;
    }

    Future<List<double>> lay(WidgetTester tester, Widget text) async {
      await pump(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: text,
          ),
        ),
      );
      return widths(tester);
    }

    testWidgets('evens its lines without adding one', (tester) async {
      final plain = await lay(tester, const Text(words));
      final even = await lay(tester, const BalancedText(words));
      expect(even, hasLength(plain.length));
      double spread(List<double> lines) =>
          lines.reduce((a, b) => a > b ? a : b) - lines.last;
      expect(spread(even), lessThan(spread(plain)));
    });

    testWidgets('that is pretty leaves no stranded last word', (tester) async {
      final lines = await lay(tester, const BalancedText.pretty(words));
      final longest = lines.reduce((a, b) => a > b ? a : b);
      expect(lines.last, greaterThanOrEqualTo(longest * .55));
    });

    testWidgets('leaves a single line alone', (tester) async {
      expect(await lay(tester, const BalancedText('Hello')), hasLength(1));
    });

    testWidgets('speaks the words as they were written', (tester) async {
      await pump(tester, const BalancedText('A hand-drawn set of 6 pencils'));
      // The page holds the hyphen and the count together with special
      // characters, which a screen reader never hears.
      expect(
        find.bySemanticsLabel('A hand-drawn set of 6 pencils'),
        findsOneWidget,
      );
      expect(find.textContaining('hand\u2011drawn'), findsOneWidget);
      expect(find.textContaining('6\u00a0pencils'), findsOneWidget);
    });
  });

  group('ShowcasePanel', () {
    testWidgets('is tinted by day and by night, with labels that read', (
      tester,
    ) async {
      for (final theme in [day, night]) {
        await pump(
          tester,
          const ShowcasePanel(
            index: 3,
            child: SizedBox(key: _demo, height: 40),
          ),
          theme: theme,
        );
        final tint = showcaseTint(theme, 3);
        expect(tester.widget<WiredCard>(card).color, tint);
        final ink = WiredTheme.of(tester.element(find.byKey(_demo)));
        expect(_contrast(ink.textColor, tint), greaterThan(4.5));
      }
    });
  });

  group('ShowcasePage', () {
    testWidgets('ends in a lawn at the foot of the window', (tester) async {
      await pump(
        tester,
        const ShowcasePage(seed: 1, children: [SizedBox(height: 40)]),
      );
      final lawn = find.byType(ShowcaseLawn);
      expect(lawn, findsOneWidget);
      expect(
        tester.getRect(lawn).bottom,
        tester.getRect(find.byType(ShowcasePage)).bottom,
      );
    });
  });

  group('ShowcaseList', () {
    Widget page({List<double> heights = const [600, 60, 60, 60]}) =>
        ShowcaseList(
          seed: 2,
          tagline: 'Hello, spring.',
          children: [
            for (final (i, height) in heights.indexed)
              ShowcaseSection(
                key: ValueKey('section-$i'),
                title: 'WiredCard',
                index: i,
                lead: i == 0,
                children: [SizedBox(height: height)],
              ),
          ],
        );
    Rect section(WidgetTester tester, int i) =>
        tester.getRect(find.byKey(ValueKey('section-$i')));

    testWidgets('stacks its sections on a phone', (tester) async {
      await pump(tester, page(heights: const [60, 60, 60]), height: 1600);
      expect(section(tester, 1).top, section(tester, 0).bottom);
      expect(section(tester, 1).left, section(tester, 0).left);
    });

    testWidgets('sets two columns, then three, on a wide screen', (
      tester,
    ) async {
      for (final (width, columns) in [(1040.0, 2), (1280.0, 3)]) {
        await pump(
          tester,
          page(heights: const [60, 60, 60, 60, 60, 60]),
          width: width,
          height: 1600,
        );
        expect(
          {
            for (var i = 1; i < 6; i++) section(tester, i).left.round(),
            section(tester, 0).left.round(),
          },
          hasLength(columns),
        );
        // The page's feature spans two of them.
        expect(
          section(tester, 0).width,
          moreOrLessEquals(section(tester, 1).width * 2 + 24, epsilon: .01),
        );
        expect(
          section(tester, 1).overlaps(section(tester, 0)),
          isFalse,
        );
      }
    });

    testWidgets('plants a garden where a column ends early', (tester) async {
      final flowers = find.byWidgetPredicate(
        (widget) =>
            widget is WiredDoodle && widget.kind == WiredDoodleKind.flower,
      );
      await pump(tester, page(), width: 1280, height: 2000);
      // The banner, and the lawn at the foot.
      expect(find.byType(WiredMeadow), findsNWidgets(2));
      final planted = flowers.evaluate().length;
      await pump(
        tester,
        page(heights: const [60]),
        width: 1040,
        height: 2000,
      );
      expect(find.byType(WiredMeadow), findsNWidgets(2));
      expect(planted, greaterThanOrEqualTo(flowers.evaluate().length + 3));
    });

    testWidgets('ends in a lawn at the foot of the window', (tester) async {
      await pump(tester, page(heights: const [60]), height: 1800);
      expect(tester.getRect(find.byType(ShowcaseLawn)).bottom, 1800);
    });

    testWidgets('stands its feature beside its aside where there is room', (
      tester,
    ) async {
      const aside = Key('aside');
      Widget feature() => const ShowcaseList(
        seed: 1,
        tagline: 'Hello, spring.',
        children: [
          ShowcaseSection(
            title: 'WiredCard',
            index: 0,
            lead: true,
            aside: SizedBox(key: aside, height: 40),
            children: [SizedBox(key: _demo, height: 48)],
          ),
        ],
      );
      await pump(tester, feature());
      expect(find.byKey(aside), findsNothing);
      await pump(tester, feature(), width: 1280);
      expect(
        tester.getRect(find.byKey(aside)).left,
        greaterThanOrEqualTo(tester.getRect(find.byKey(_demo)).right),
      );
    });
  });

  group('the little props', () {
    testWidgets('DemoPage grows with the reader’s text', (tester) async {
      Widget page() => const Align(
        alignment: Alignment.topLeft,
        child: DemoPage(height: 100, child: SizedBox.expand(key: _demo)),
      );
      await pump(tester, page());
      expect(tester.getSize(find.byType(DemoPage)).height, 100);
      // The page stays inside its own outline.
      expect(tester.getRect(find.byKey(_demo)).top, 3);
      await pump(tester, page(), scale: 1.5);
      expect(tester.getSize(find.byType(DemoPage)).height, 150);
    });

    testWidgets('PickedNote shows what was picked', (tester) async {
      await pump(
        tester,
        const Center(
          child: PickedNote(
            heading: 'Thursday',
            value: '22 April',
            caption: 'A fine day for it.',
            doodle: WiredDoodleKind.sun,
            wash: 2,
          ),
        ),
      );
      for (final words in ['Thursday', '22 April', 'A fine day for it.']) {
        expect(find.text(words), findsOneWidget);
      }
      expect(
        tester.widget<WiredDoodle>(find.byType(WiredDoodle)).fillColor,
        day.accentAt(2),
      );
    });

    testWidgets('BesideNote gives the note only spare room', (tester) async {
      const note = Key('note');
      Widget demo() => const BesideNote(
        width: 300,
        note: SizedBox(key: note, height: 40),
        child: SizedBox(key: _demo, height: 80),
      );
      await pump(tester, demo());
      expect(find.byKey(note), findsNothing);
      await pump(tester, demo(), width: 600);
      expect(tester.getSize(find.byKey(_demo)).width, 300);
      expect(tester.getRect(find.byKey(note)).left, 320);
    });

    testWidgets('DayLeaf reads out its whole date', (tester) async {
      await pump(tester, Center(child: DayLeaf(day: springDay)));
      expect(find.text('Apr'), findsOneWidget);
      expect(find.text('22'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Thursday, April 22, 2027'),
        findsOneWidget,
      );
    });
  });
}

import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_docs_site/src/app.dart';
import 'package:skribble_docs_site/src/docs_keys.dart';
import 'package:skribble_docs_site/src/docs_scene.dart';
import 'package:skribble_docs_site/src/docs_surface.dart';
import 'package:skribble_docs_site/src/document.dart';
import 'package:skribble_emoji/skribble_emoji.dart';

import 'support/skribble_fonts.dart';

final WiredThemeData _day = WiredThemeData.cuddly();
final WiredThemeData _night = WiredThemeData.cuddly(
  brightness: Brightness.dark,
);

double _contrast(Color a, Color b) {
  final one = a.computeLuminance() + .05;
  final two = b.computeLuminance() + .05;
  return math.max(one, two) / math.min(one, two);
}

void main() {
  setUpAll(loadSkribbleFonts);

  final documents = [
    for (final file in Directory(
      'content',
    ).listSync(recursive: true).whereType<File>())
      if (file.path.endsWith('.md'))
        DocDocument.parse(file.path, file.readAsStringSync()),
  ]..sort((a, b) => a.path.compareTo(b.path));

  void useViewport(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  WiredThemeData shown(WidgetTester tester) =>
      WiredTheme.of(tester.element(find.byKey(DocsKeys.dayNight)));

  test('every page belongs to a section with a look of its own', () {
    for (final document in documents) {
      final segment = document.path.split('/')[1];
      expect(DocsSection.of(document).segment, segment, reason: document.path);
    }
    for (final trait in [
      {for (final section in DocsSection.values) section.title},
      {for (final section in DocsSection.values) section.doodle},
    ]) {
      expect(trait, hasLength(DocsSection.values.length));
    }
  });

  test('pages of one section seldom share an animal', () {
    final widgets = documents.where(
      (document) => DocsSection.of(document) == DocsSection.widgets,
    );
    expect({
      for (final document in widgets) docsFriend(document.path),
    }, hasLength(widgets.length - 1));
    // Two of them opened a different storybook page all along.
    expect(docsFriend('/widgets/buttons'), docsFriend('/'));
  });

  test('every ink reads on the paper and on every panel', () {
    for (final theme in [_day, _night]) {
      final papers = [
        theme.fillColor,
        for (var wash = 0; wash < 6; wash++) theme.docsPanel(wash),
      ];
      for (final paper in papers) {
        for (final ink in [
          theme.textColor,
          theme.docsQuietInk,
          theme.docsLinkInk,
          theme.docsCodeInk,
        ]) {
          expect(
            _contrast(ink, paper),
            greaterThanOrEqualTo(4.5),
            reason: '$ink on $paper',
          );
        }
      }
    }
  });

  testWidgets('every page opens on a meadow under its title', (tester) async {
    useViewport(tester, const Size(1280, 900));
    for (final document in documents.where((page) => page.path != '/')) {
      await tester.pumpWidget(
        DocsApp(
          key: ValueKey(document.path),
          documents: documents,
          initialLocation: document.path,
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      final banner = find.byType(DocsBanner);
      expect(banner, findsOneWidget, reason: document.path);
      expect(
        find.descendant(
          of: banner,
          matching: find.text(
            document.titleNode.textContent,
            findRichText: true,
          ),
        ),
        findsOneWidget,
        reason: document.path,
      );
      expect(
        tester
            .widget<WiredMeadowFriend>(
              find.descendant(
                of: banner,
                matching: find.byType(WiredMeadowFriend),
              ),
            )
            .friend,
        docsFriend(document.path),
      );
      expect(tester.takeException(), isNull, reason: document.path);
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  test('a page titled only in its frontmatter gets the heading from there', () {
    final page = DocDocument.parse(
      'content/reference/agents.md',
      '---\ntitle: Agents\n---\n\nStart here.\n\n## Rules',
    );
    expect(page.titleNode.textContent, 'Agents');
    expect(page.nodes.first, page.titleNode);
    // The Markdown to copy is what was written.
    expect(page.source, isNot(contains('# Agents')));

    final headed = DocDocument.parse(
      'content/core/motion.md',
      '---\ntitle: Motion\n---\n# Ink motion\n\nMove.',
    );
    expect(headed.titleNode.textContent, 'Ink motion');
    expect(
      headed.nodes.where((node) => node.textContent == 'Motion'),
      isEmpty,
    );
  });

  group('day and night', () {
    testWidgets('follow the device', (tester) async {
      useViewport(tester, const Size(1280, 900));
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpWidget(DocsApp(documents: documents));
      await tester.pump(const Duration(seconds: 1));
      expect(shown(tester).fillColor, _day.fillColor);

      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pump(const Duration(seconds: 1));
      expect(shown(tester).fillColor, _night.fillColor);
    });

    testWidgets('change at the reader\u2019s word, on every page after', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      useViewport(tester, const Size(1280, 900));
      await tester.pumpWidget(DocsApp(documents: documents));
      await tester.pump(const Duration(seconds: 1));

      expect(find.bySemanticsLabel('Switch to night'), findsOneWidget);
      await tester.tap(find.byKey(DocsKeys.dayNight));
      await tester.pump(const Duration(seconds: 1));
      expect(shown(tester).isNight, isTrue);
      expect(find.bySemanticsLabel('Switch to day'), findsOneWidget);

      await tester.tap(find.byKey(DocsKeys.page('/core/motion')));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(shown(tester).isNight, isTrue);
      await tester.tap(find.byKey(DocsKeys.dayNight));
      await tester.pump(const Duration(seconds: 1));
      expect(shown(tester).isNight, isFalse);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  });

  group('the menu', () {
    testWidgets('lists pages in reading order', (tester) async {
      useViewport(tester, const Size(1280, 6000));
      await tester.pumpWidget(DocsApp(documents: documents));
      await tester.pump(const Duration(seconds: 1));
      final heights = [
        for (final document in docsReadingOrder(documents))
          tester.getTopLeft(find.byKey(DocsKeys.page(document.path))).dy,
      ];
      expect(heights, [...heights]..sort());
    });

    testWidgets('shows the page being read, wherever it is listed', (
      tester,
    ) async {
      useViewport(tester, const Size(1280, 700));
      final last = docsReadingOrder(documents).last;
      await tester.pumpWidget(
        DocsApp(documents: documents, initialLocation: last.path),
      );
      await tester.pump(const Duration(seconds: 1));
      final entry = tester.getRect(find.byKey(DocsKeys.page(last.path)));
      expect(entry.top, greaterThan(72));
      expect(entry.bottom, lessThan(700));
    });

    testWidgets('stays where it is when a page is picked', (tester) async {
      useViewport(tester, const Size(1280, 700));
      await tester.pumpWidget(DocsApp(documents: documents));
      await tester.pump(const Duration(seconds: 1));
      final page = find.byKey(DocsKeys.page('/widgets/selection'));
      await Scrollable.ensureVisible(tester.element(page), alignment: .3);
      await tester.pump(const Duration(seconds: 1));
      final before = tester.getTopLeft(page).dy;
      await tester.tap(page);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.getTopLeft(page).dy, closeTo(before, 1));
      expect(find.byType(DocsBanner), findsOneWidget);
    });
  });

  testWidgets('the phone menu keeps its search in sight', (tester) async {
    useViewport(tester, const Size(360, 740));
    await tester.pumpWidget(
      DocsApp(documents: documents, initialLocation: '/widgets/selection'),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(DocsKeys.menu));
    await tester.pump(const Duration(seconds: 1));
    final search = tester.getRect(find.byKey(DocsKeys.search));
    final page = tester.getRect(
      find.byKey(DocsKeys.page('/widgets/selection')),
    );
    expect(search.top, inInclusiveRange(72, 160));
    expect(page.top, greaterThan(search.bottom));
    expect(page.bottom, lessThan(740));
    // Room for a finger.
    expect(page.height, greaterThanOrEqualTo(44));
  });

  testWidgets('a current page takes no more room than any other', (
    tester,
  ) async {
    useViewport(tester, const Size(1280, 700));
    await tester.pumpWidget(DocsApp(documents: documents));
    await tester.pump(const Duration(seconds: 1));
    double height(String path) =>
        tester.getSize(find.byKey(DocsKeys.page(path))).height;
    expect(height('/'), height('/widgets/glass'));
  });

  testWidgets('watering the flower ticks it off the plan', (tester) async {
    useViewport(tester, const Size(1280, 1200));
    await tester.pumpWidget(DocsApp(documents: documents));
    await tester.pump(const Duration(seconds: 1));
    final task = find.byWidgetPredicate(
      (widget) =>
          widget is WiredCheckbox && widget.semanticLabel == 'Water the flower',
    );
    double water() =>
        tester.widget<WiredSlider>(find.byType(WiredSlider).first).value;
    expect(tester.widget<WiredCheckbox>(task).value, isTrue);

    await tester.tap(task);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.widget<WiredCheckbox>(task).value, isFalse);
    expect(water(), lessThan(.25));

    await tester.tap(task);
    await tester.pump(const Duration(seconds: 1));
    expect(water(), greaterThan(.5));
  });

  testWidgets('the toys keep their state when the ink is drawn again', (
    tester,
  ) async {
    useViewport(tester, const Size(1280, 1400));
    await tester.pumpWidget(DocsApp(documents: documents));
    await tester.pump(const Duration(seconds: 1));
    WiredSlider slider() => tester.widget(find.byType(WiredSlider).first);
    await tester.tap(find.byType(WiredCheckbox).first);
    await tester.drag(find.byType(WiredSlider).first, const Offset(300, 0));
    await tester.pump(const Duration(seconds: 1));
    final water = slider().value;
    expect(water, greaterThan(.9));
    await tester.tap(find.byKey(DocsKeys.replay));
    await tester.pump(const Duration(seconds: 1));
    expect(slider().value, water);
    expect(
      tester.widget<WiredCheckbox>(find.byType(WiredCheckbox).first).value,
      isFalse,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a lost page fits a phone and a wide window', (tester) async {
    for (final size in const [Size(320, 480), Size(1600, 1000)]) {
      useViewport(tester, size);
      await tester.pumpWidget(
        DocsApp(
          key: ValueKey(size),
          documents: documents,
          initialLocation: '/wandered-off',
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(find.byType(DocsHero), findsOneWidget);
      final hero = tester.getRect(find.byType(DocsHero));
      expect(hero.height, lessThanOrEqualTo(520));
      expect(
        hero.contains(tester.getCenter(find.text('Back to Skribble'))),
        isTrue,
      );
    }
  });
}

import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_docs_site/src/app.dart';
import 'package:skribble_docs_site/src/code_view.dart';
import 'package:skribble_docs_site/src/docs_keys.dart';
import 'package:skribble_docs_site/src/docs_scene.dart';
import 'package:skribble_docs_site/src/document.dart';
import 'package:skribble_docs_site/src/storybook_postcards.dart';
import 'package:skribble_emoji/skribble_emoji.dart';

import 'support/skribble_fonts.dart';

void main() {
  setUpAll(loadSkribbleFonts);

  Future<void> open(
    WidgetTester tester,
    String body, {
    double width = 1280,
    double textScale = 1,
  }) async {
    tester.view
      ..physicalSize = Size(width, 1200)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final document = DocDocument.parse(
      'content/guides/tables.md',
      '---\ntitle: Tables\n---\n# Tables\n\n$body',
    );
    await tester.pumpWidget(
      DocsApp(documents: [document], initialLocation: '/guides/tables'),
    );
    await tester.pump(const Duration(seconds: 2));
  }

  /// The widths of the columns of the only table there is.
  List<double> columns(WidgetTester tester) {
    final table = tester.renderObject<RenderTable>(find.byType(Table));
    return [
      for (var column = 0; column < table.columns; column++)
        table.column(column).first.size.width,
    ];
  }

  group('a table', () {
    testWidgets('shares its width between columns of prose', (tester) async {
      await open(
        tester,
        '| Screen | Start with | Then |\n'
        '| --- | --- | --- |\n'
        '| Form | ${'one word after another ' * 4} | ${'more words ' * 9} |',
      );
      final [screen, start, then] = columns(tester);

      expect(screen, lessThan(150));
      expect(start, closeTo(then, 60));
      expect(screen + start + then, closeTo(815, 1));
    });

    testWidgets('keeps a long name in one piece', (tester) async {
      const name = 'WiredNavigationDrawerDestination.selected';
      await open(
        tester,
        '| Name | Purpose |\n| --- | --- |\n'
        '| `$name` | ${'what it is for ' * 20} |',
      );
      final words = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.byType(Table),
          matching: find.text(name, findRichText: true),
        ),
      );

      expect(
        words
            .getBoxesForSelection(
              const TextSelection(baseOffset: 0, extentOffset: name.length),
            )
            .map((box) => box.top)
            .toSet(),
        hasLength(1),
      );
    });

    testWidgets('takes smaller words before it stacks', (tester) async {
      const word = 'abcdefghabcdefghabcdefg';
      String crowded(int columns) {
        final row = '| ${'$word | ' * columns}';
        return '$row\n|${' --- |' * columns}\n$row';
      }

      double size() => tester
          .widget<RichText>(find.text(word, findRichText: true).last)
          .text
          .style!
          .fontSize!;

      await open(tester, crowded(3));
      expect(size(), 15);

      await open(tester, crowded(4));
      expect(find.byType(Table), findsOneWidget);
      expect(size(), 13.5);

      await open(tester, crowded(5));
      expect(find.byType(Table), findsNothing);
    });

    testWidgets('stacks its rows where large text leaves no room', (
      tester,
    ) async {
      const body =
          '| Parameter | Type | Default |\n| --- | --- | --- |\n'
          '| `selectedDestinations` | `WiredNavigationDestination` | `const []` |';
      await open(tester, body);
      expect(find.byType(Table), findsOneWidget);

      await open(tester, body, textScale: 2);
      expect(find.byType(Table), findsNothing);
      expect(find.text('Default', findRichText: true), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('of two columns has no headings to repeat on a phone', (
      tester,
    ) async {
      await open(
        tester,
        '| Landmark | What it draws |\n| --- | --- |\n'
        '| `pond` | A pond with lily pads. |\n| `fence` | A picket fence. |',
        width: 320,
      );

      expect(find.byType(Table), findsNothing);
      expect(find.text('pond', findRichText: true), findsOneWidget);
      expect(find.text('A picket fence.', findRichText: true), findsOneWidget);
      expect(find.text('What it draws', findRichText: true), findsNothing);
    });

    for (final width in [1280.0, 720.0]) {
      testWidgets('never runs off a page $width pixels wide', (tester) async {
        tester.view
          ..physicalSize = Size(width, 1000)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        var tables = 0;
        for (final file in Directory(
          'content',
        ).listSync(recursive: true).whereType<File>()) {
          if (!file.path.endsWith('.md')) continue;
          final document = DocDocument.parse(
            file.path,
            file.readAsStringSync(),
          );
          await tester.pumpWidget(
            DocsApp(
              key: ValueKey(file.path),
              documents: [document],
              initialLocation: document.path,
            ),
          );
          await tester.pump(const Duration(seconds: 2));
          for (final element in find.byType(Table).evaluate()) {
            final table = element.renderObject! as RenderTable;
            tables++;
            expect(
              [
                for (var column = 0; column < table.columns; column++)
                  table.column(column).first.size.width,
              ].fold<double>(0, (sum, column) => sum + column),
              lessThanOrEqualTo(table.constraints.maxWidth + 1),
              reason: '${file.path} ${table.row(0).length}',
            );
          }
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 5));
        }
        expect(tables, greaterThan(100));
      });
    }
  });

  group('the pages of the storybook', () {
    final showcase = DocDocument.parse(
      'content/showcase/overview.md',
      File('content/showcase/overview.md').readAsStringSync(),
    );

    test('each have somebody living there', () {
      final pages = RegExp(
        'storybook/#/[a-z-]+',
      ).allMatches(showcase.source).map((match) => match[0]!).toList();

      expect(pages, hasLength(MeadowFriend.values.length));
      expect(
        {for (final page in pages) storybookFriend('../../$page')},
        MeadowFriend.values.toSet(),
      );
      expect(storybookFriend('../../storybook/#/nowhere'), isNull);
      expect(storybookFriend('/widgets/buttons'), isNull);
      expect(storybookFriend(null), isNull);
    });

    for (final width in [360.0, 1280.0]) {
      testWidgets('are postcards $width pixels wide', (tester) async {
        tester.view
          ..physicalSize = Size(width, 1200)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          DocsApp(
            documents: [showcase],
            initialLocation: '/showcase/overview',
          ),
        );
        await tester.pump(const Duration(seconds: 2));

        expect(find.byType(DocsStamp), findsNWidgets(18));
        expect(find.byType(Table), findsNothing);
        expect(find.text('A rabbit under a rainbow'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('open from anywhere on the card', (tester) async {
      final opened = <String>[];
      await tester.pumpWidget(
        SkribbleApp(
          home: StorybookPostcards(
            cards: const [
              (
                title: 'Glass',
                note: 'A frog by its pond',
                href: '../../storybook/#/glass',
                friend: MeadowFriend.frog,
              ),
            ],
            onOpen: opened.add,
          ),
        ),
      );
      await tester.tap(find.byType(DocsStamp));
      await tester.tap(find.text('A frog by its pond'));

      expect(opened, List.filled(2, '../../storybook/#/glass'));
      expect(
        tester.getSemantics(find.text('Glass')),
        isSemantics(isLink: true, hasTapAction: true),
      );
    });
  });

  testWidgets('a link alone in bold is a button', (tester) async {
    await open(
      tester,
      '**[Open it](/nowhere)**\n\nAnd **[this](/there)** one.',
    );
    expect(
      find.descendant(
        of: find.byKey(DocsKeys.action),
        matching: find.text('Open it'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(DocsKeys.action));
    await tester.pumpAndSettle();
    expect(find.text('This page wandered off.'), findsOneWidget);
  });

  testWidgets('running text keeps to a line that is easy to follow', (
    tester,
  ) async {
    await open(tester, '${'word after word ' * 40}\n\n```\ncode\n```');
    final prose = tester.getSize(
      find.textContaining('word after word', findRichText: true),
    );
    expect(prose.width, lessThanOrEqualTo(720));
    expect(tester.getSize(find.byType(CodeView)).width, 820);
  });

  testWidgets('code that runs on past the edge fades and shows a bar', (
    tester,
  ) async {
    const long = 'final somethingRatherLong = somethingElse(that, is, long);';
    Finder fade() => find.descendant(
      of: find.byType(CodeView),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).gradient != null,
      ),
    );
    Finder bar() => find.descendant(
      of: find.byType(CodeView),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration ==
                BoxDecoration(
                  color: WiredTheme.of(
                    tester.element(find.byType(CodeView)),
                  ).accentAt(4),
                  borderRadius: BorderRadius.circular(3),
                ),
      ),
    );
    await open(tester, '```dart\n$long\n```', width: 360);
    await tester.pump();
    expect(fade(), findsOneWidget);
    final left = tester.getTopLeft(bar()).dx;

    await tester.drag(
      find.textContaining('somethingRatherLong', findRichText: true),
      const Offset(-600, 0),
    );
    await tester.pumpAndSettle();
    expect(fade(), findsNothing);
    expect(tester.getTopLeft(bar()).dx, greaterThan(left));

    await open(tester, '```dart\n$long\n```');
    await tester.pump();
    expect(fade(), findsNothing);
    expect(bar(), findsNothing);
  });
}

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../helpers/pump_app.dart';

void main() {
  group('WiredPaginatedDataTable', () {
    late NotebookSource source;

    setUp(() => source = NotebookSource());
    tearDown(() => source.dispose());

    WiredPaginatedDataTable table({
      ValueChanged<int>? onPageChanged,
      String? semanticLabel,
    }) => WiredPaginatedDataTable(
      columns: NotebookSource.columns,
      source: source,
      rowsPerPage: 2,
      showCheckboxColumn: false,
      header: const Text('Notebook'),
      onPageChanged: onPageChanged,
      semanticLabel: semanticLabel,
    );

    RoughBoxDecoration outline(WidgetTester tester) => tester
        .widgetList<Container>(
          find.descendant(
            of: find.byType(WiredPaginatedDataTable),
            matching: find.byType(Container),
          ),
        )
        .map((widget) => widget.decoration)
        .whereType<RoughBoxDecoration>()
        .single;

    testWidgets('uses the surface pen on day and night paper', (tester) async {
      for (final mode in Brightness.values) {
        final theme = WiredThemeData.cuddly(brightness: mode);
        await pumpWired(tester, table(), theme: theme);
        final ink = outline(tester).borderStyle;
        expect(ink?.width, 1);
        expect(ink?.color, theme.surfaceBorderColor());
      }
    });

    testWidgets('scales the surface pen and honours uniform borders', (
      tester,
    ) async {
      final theme = WiredThemeData(strokeWidth: 4);
      await pumpWired(tester, table(), theme: theme);
      final size = tester.getSize(find.byType(WiredPaginatedDataTable));
      expect(size.width, greaterThan(0));
      expect(size.height, greaterThan(0));
      expect(outline(tester).borderStyle?.width, 2);

      final uniform = theme.copyWith(borderColor: WiredPalette.ink);
      await pumpWired(tester, table(), theme: uniform);
      expect(outline(tester).borderStyle?.width, 4);
      expect(outline(tester).borderStyle?.color, uniform.borderColor);
      expect(tester.getSize(find.byType(WiredPaginatedDataTable)), size);
    });

    testWidgets('shows a partial last page in RTL with scaled text', (
      tester,
    ) async {
      final pages = <int>[];
      await pumpWired(
        tester,
        table(onPageChanged: pages.add),
        textDirection: TextDirection.rtl,
        textScaler: const TextScaler.linear(1.3),
      );
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.byTooltip('Next page'));
        await tester.pumpAndSettle();
      }
      expect(pages, [2, 4]);
      expect(find.text('Idea 4'), findsOneWidget);
      expect(find.text('Idea 3'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders the header and only the first page of rows', (
      tester,
    ) async {
      await pumpWired(tester, table());
      expect(find.text('Notebook'), findsOneWidget);
      expect(find.text('Note'), findsOneWidget);
      expect(find.text('Idea 0'), findsOneWidget);
      expect(find.text('Idea 1'), findsOneWidget);
      expect(find.text('Idea 2'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('changes pages in both directions and reports the first row', (
      tester,
    ) async {
      final pages = <int>[];
      await pumpWired(tester, table(onPageChanged: pages.add));
      await tester.tap(find.byTooltip('Next page'));
      await tester.pumpAndSettle();
      expect(find.text('Idea 0'), findsNothing);
      expect(find.text('Idea 2'), findsOneWidget);
      await tester.tap(find.byTooltip('Previous page'));
      await tester.pumpAndSettle();
      expect(find.text('Idea 0'), findsOneWidget);
      expect(pages, [2, 0]);
    });

    testWidgets('shows source changes after notification', (tester) async {
      await pumpWired(tester, table());
      source.renameFirst('A new thought');
      await tester.pumpAndSettle();
      expect(find.text('A new thought'), findsOneWidget);
      expect(find.text('Idea 0'), findsNothing);
    });

    testWidgets('renders an empty source without layout errors', (
      tester,
    ) async {
      source.notes.clear();
      await pumpWired(tester, table());
      expect(find.text('Notebook'), findsOneWidget);
      expect(find.text('Idea 0'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('exposes the supplied accessible label', (tester) async {
      await pumpWired(tester, table(semanticLabel: 'Saved notebook ideas'));
      expect(find.bySemanticsLabel('Saved notebook ideas'), findsOneWidget);
    });

    testWidgets('pagination remains usable while the border is drawing', (
      tester,
    ) async {
      final progress = AnimationController(vsync: tester);
      addTearDown(progress.dispose);
      await pumpWired(
        tester,
        WiredDrawTransition(progress: progress, child: table()),
      );
      final border = outline(tester);
      expect(border.progress, same(progress));
      await tester.tap(find.byTooltip('Next page'));
      await tester.pumpAndSettle();
      progress.value = .5;
      await tester.pump();
      expect(find.text('Idea 2'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('motion opt-out completes the border without hiding rows', (
      tester,
    ) async {
      await pumpWired(
        tester,
        WiredMotion(
          enabled: false,
          child: WiredDrawTransition(
            progress: const AlwaysStoppedAnimation(.2),
            child: table(),
          ),
        ),
      );
      final border = outline(tester);
      expect(border.progress, isNull);
      expect(find.text('Idea 0'), findsOneWidget);
      await tester.tap(find.byTooltip('Next page'));
      await tester.pumpAndSettle();
      expect(find.text('Idea 2'), findsOneWidget);
    });
  });
}

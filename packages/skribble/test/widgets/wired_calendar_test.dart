import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../helpers/skribble_test_support.dart';

void main() {
  group('WiredCalendar', () {
    Future<void> pumpSubject(
      WidgetTester tester, {
      String? selected,
      void Function(String)? onSelected,
    }) {
      return pumpApp(
        tester,
        SizedBox(
          height: 800,
          width: 800,
          child: WiredCalendar(selected: selected, onSelected: onSelected),
        ),
      );
    }

    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    /// The days with the marker swiped over them.
    Finder markedDay(WidgetTester tester, {WiredThemeData? theme}) {
      final marker =
          (theme ?? WiredTheme.of(tester.element(findWired<WiredCalendar>())))
              .markerColor;
      return find.byWidgetPredicate(
        (widget) => switch (widget) {
          DecoratedBox(decoration: ShapeDecoration(:final color)) =>
            color == marker,
          _ => false,
        },
      );
    }

    // Set a large viewport so hand-drawn font text doesn't overflow.
    void useLargeViewport(WidgetTester tester) {
      tester.view.physicalSize = const Size(1200, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
    }

    testWidgets('renders without error', (tester) async {
      useLargeViewport(tester);

      await pumpSubject(tester);
      await tester.pumpAndSettle();

      expect(find.byType(WiredCalendar), findsOneWidget);
    });

    testWidgets('shows current month and year', (tester) async {
      useLargeViewport(tester);

      await pumpSubject(tester);
      await tester.pumpAndSettle();

      final now = DateTime.now();
      final expectedMonthYear = '${months[now.month - 1]} ${now.year}';

      expect(find.text(expectedMonthYear), findsOneWidget);
    });

    testWidgets('shows weekday headers', (tester) async {
      useLargeViewport(tester);

      await pumpSubject(tester);
      await tester.pumpAndSettle();

      // One short name over each column, Sunday first.
      var last = 0.0;
      for (final name in const [
        'Sun',
        'Mon',
        'Tue',
        'Wed',
        'Thu',
        'Fri',
        'Sat',
      ]) {
        final middle = tester.getCenter(find.text(name)).dx;
        expect(middle, greaterThan(last), reason: name);
        last = middle;
      }
    });

    testWidgets('navigate to previous month with << button', (tester) async {
      useLargeViewport(tester);

      await pumpSubject(tester);
      await tester.pumpAndSettle();

      final now = DateTime.now();
      final currentMonthYear = '${months[now.month - 1]} ${now.year}';
      expect(find.text(currentMonthYear), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Previous month'));
      await tester.pumpAndSettle();

      final prevMonth = now.month == 1 ? 12 : now.month - 1;
      final prevYear = now.month == 1 ? now.year - 1 : now.year;
      final expectedPrevMonthYear = '${months[prevMonth - 1]} $prevYear';

      expect(find.text(expectedPrevMonthYear), findsOneWidget);
    });

    testWidgets('navigate to next month with >> button', (tester) async {
      useLargeViewport(tester);

      await pumpSubject(tester);
      await tester.pumpAndSettle();

      final now = DateTime.now();
      final currentMonthYear = '${months[now.month - 1]} ${now.year}';
      expect(find.text(currentMonthYear), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Next month'));
      await tester.pumpAndSettle();

      final nextMonth = now.month == 12 ? 1 : now.month + 1;
      final nextYear = now.month == 12 ? now.year + 1 : now.year;
      final expectedNextMonthYear = '${months[nextMonth - 1]} $nextYear';

      expect(find.text(expectedNextMonthYear), findsOneWidget);
    });

    testWidgets('calls onSelected when date tapped', (tester) async {
      useLargeViewport(tester);

      String? selectedDate;

      await pumpSubject(tester, onSelected: (value) => selectedDate = value);
      await tester.pumpAndSettle();

      await tester.tap(find.text('10').first);
      await tester.pumpAndSettle();

      expect(selectedDate, isNotNull);
      expect(selectedDate!.length, 8); // Format: YYYYMMDD
    });

    testWidgets('marks the selected date with the highlighter', (tester) async {
      useLargeViewport(tester);

      final now = DateTime.now();
      final selectedStr =
          '${now.year}${now.month.toString().padLeft(2, '0')}15';

      await pumpSubject(tester, selected: selectedStr);
      await tester.pumpAndSettle();

      expect(markedDay(tester), findsOneWidget);
      expect(
        find.descendant(of: markedDay(tester), matching: find.text('15')),
        findsOneWidget,
      );
    });

    // Run with TZ=America/New_York (or any zone with daylight saving) to
    // exercise the clock changes; the expectations hold in every zone.
    testWidgets('lists every day once across a clock change in November', (
      tester,
    ) async {
      useLargeViewport(tester);
      await pumpSubject(tester, selected: '20261115');
      await tester.pumpAndSettle();

      expect(find.text('November 2026'), findsOneWidget);
      // November 1 2026 is a Sunday, so the grid runs Nov 1..30, Dec 1..5.
      expect(find.text('30'), findsOneWidget);
      expect(find.text('1'), findsNWidgets(2));
      expect(find.text('2'), findsNWidgets(2));
    });

    testWidgets('marks a selection after the March clock change', (
      tester,
    ) async {
      useLargeViewport(tester);
      await pumpSubject(tester, selected: '20260320');
      await tester.pumpAndSettle();

      expect(find.text('March 2026'), findsOneWidget);
      expect(markedDay(tester), findsOneWidget);
    });

    testWidgets('follows a new selected value from its parent', (
      tester,
    ) async {
      useLargeViewport(tester);
      await pumpSubject(tester, selected: '20260115');
      await tester.pumpAndSettle();
      expect(find.text('January 2026'), findsOneWidget);

      await pumpSubject(tester, selected: '20260410');
      await tester.pumpAndSettle();

      expect(find.text('April 2026'), findsOneWidget);
      expect(markedDay(tester), findsOneWidget);
    });

    testWidgets('the arrow keys walk the days and Enter picks one', (
      tester,
    ) async {
      useLargeViewport(tester);
      final semantics = tester.ensureSemantics();
      final picked = <String>[];
      await pumpSubject(tester, selected: '20260629', onSelected: picked.add);
      Future<void> press(LogicalKeyboardKey key) async {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
      }

      bool isOn(String day) => tester
          .getSemantics(find.bySemanticsLabel(day))
          .getSemanticsData()
          .flagsCollection
          .isFocused
          .toBoolOrNull()!;

      // The two arrows of the month, and then its days as one stop.
      for (var i = 0; i < 3; i++) {
        await press(LogicalKeyboardKey.tab);
      }
      expect(isOn('Monday, June 29, 2026'), isTrue);

      await press(LogicalKeyboardKey.arrowDown);
      expect(find.text('July 2026'), findsOneWidget);
      expect(isOn('Monday, July 6, 2026'), isTrue);
      await press(LogicalKeyboardKey.arrowLeft);
      await press(LogicalKeyboardKey.enter);
      expect(picked, ['20260705']);
      await press(LogicalKeyboardKey.arrowUp);
      await press(LogicalKeyboardKey.space);
      expect(picked.last, '20260628');
      semantics.dispose();
    });

    testWidgets('names each day and its selection for screen readers', (
      tester,
    ) async {
      useLargeViewport(tester);
      final semantics = tester.ensureSemantics();
      await pumpSubject(tester, selected: '20260615');
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(find.bySemanticsLabel('Monday, June 15, 2026')),
        matchesSemantics(
          label: 'Monday, June 15, 2026',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasSelectedState: true,
          isSelected: true,
          hasTapAction: true,
        ),
      );
      expectSemantics(
        tester,
        find.bySemanticsLabel('Previous month'),
        label: 'Previous month',
        isButton: true,
        isEnabled: true,
        hasTapAction: true,
      );
      semantics.dispose();
    });

    testWidgets('inks its text and marker with the theme', (tester) async {
      useLargeViewport(tester);
      final dark = WiredThemeData.cuddly(brightness: Brightness.dark);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WiredTheme(
              data: dark,
              child: const SizedBox(
                height: 800,
                width: 800,
                child: WiredCalendar(selected: '20260615'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.widget<Text>(find.text('June 2026')).style?.color,
        dark.textColor,
      );
      expect(
        tester.widget<Text>(find.text('Mon')).style?.color,
        dark.textColor,
      );
      expect(markedDay(tester, theme: dark), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('15')).style?.color,
        dark.onMarkerColor,
      );
    });

    testWidgets('underlines today until it is picked', (tester) async {
      useLargeViewport(tester);
      final now = DateTime.now();
      // Another day this month is picked, so today keeps its line.
      final other = now.day == 15 ? 16 : 15;
      final month = '${now.year}${now.month.toString().padLeft(2, '0')}';
      Finder today() => find.byWidgetPredicate((widget) {
        final shape = switch (widget) {
          DecoratedBox(decoration: ShapeDecoration(:final shape)) => shape,
          _ => null,
        };
        return shape is OutlinedBorder && shape.side.style == BorderStyle.solid;
      });

      await pumpSubject(tester, selected: '$month$other');
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: today(), matching: find.text('${now.day}')),
        findsOneWidget,
      );

      await pumpSubject(
        tester,
        selected: '$month${now.day.toString().padLeft(2, '0')}',
      );
      await tester.pumpAndSettle();
      expect(today(), findsNothing);
      expect(markedDay(tester), findsOneWidget);
    });
  });
}

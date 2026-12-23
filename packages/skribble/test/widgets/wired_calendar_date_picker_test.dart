import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../helpers/skribble_test_support.dart';

void main() {
  final theme = WiredThemeData();

  Widget subject({
    DateTime? initialDate,
    DateTime? firstDate,
    DateTime? lastDate,
    ValueChanged<DateTime>? onDateChanged,
    ValueChanged<DateTime>? onDisplayedMonthChanged,
    DatePickerMode mode = DatePickerMode.day,
    bool Function(DateTime)? selectableDayPredicate,
  }) => SizedBox(
    width: 360,
    child: WiredCalendarDatePicker(
      initialDate: initialDate ?? DateTime(2025, 6, 15),
      firstDate: firstDate ?? DateTime(2020),
      lastDate: lastDate ?? DateTime(2030, 12, 31),
      onDateChanged: onDateChanged ?? (_) {},
      onDisplayedMonthChanged: onDisplayedMonthChanged,
      initialCalendarMode: mode,
      selectableDayPredicate: selectableDayPredicate,
    ),
  );

  /// The cell with the marker swiped over it.
  Finder marked(String text) => find.ancestor(
    of: find.text(text),
    matching: find.byWidgetPredicate(
      (widget) => switch (widget) {
        DecoratedBox(decoration: ShapeDecoration(:final color)) =>
          color == theme.markerColor,
        _ => false,
      },
    ),
  );

  group('WiredCalendarDatePicker', () {
    testWidgets('shows the month of its first date on a sheet of paper', (
      tester,
    ) async {
      await pumpWired(tester, subject(), theme: theme);

      expectRenders(tester, findWired<WiredCalendarDatePicker>());
      expectPaints(findWired<WiredCalendarDatePicker>());
      expectRepaintIsolation(findWired<WiredCalendarDatePicker>());
      expect(find.text('June 2025'), findsOneWidget);
      expect(find.text('30'), findsOneWidget);
      expect(find.text('31'), findsNothing);
      expect(marked('15'), findsOneWidget);
    });

    testWidgets('names the weekdays in the language of the app', (
      tester,
    ) async {
      await pumpWired(tester, subject(), theme: theme);
      expect(find.text('Sun'), findsOneWidget);
      expect(find.text('Sat'), findsOneWidget);

      await pumpWired(
        tester,
        Builder(
          builder: (context) => Localizations.override(
            context: context,
            locale: const Locale('fr'),
            delegates: const [_FrenchDays()],
            child: subject(),
          ),
        ),
        theme: theme,
      );
      await tester.pumpAndSettle();
      expect(find.text('Sun'), findsNothing);
      // Dimanche.
      expect(find.text('D'), findsOneWidget);
    });

    testWidgets('a tap picks a day and moves the marker', (tester) async {
      DateTime? picked;
      await pumpWired(
        tester,
        subject(onDateChanged: (day) => picked = day),
        theme: theme,
      );

      await tester.tap(find.text('20'));
      await tester.pumpAndSettle();

      expect(picked, DateTime(2025, 6, 20));
      expect(marked('20'), findsOneWidget);
      expect(marked('15'), findsNothing);
    });

    testWidgets('fades and ignores days it may not pick', (tester) async {
      final picked = <DateTime>[];
      await pumpWired(
        tester,
        subject(
          initialDate: DateTime(2025, 6, 16),
          firstDate: DateTime(2025, 6, 4),
          lastDate: DateTime(2025, 6, 26),
          onDateChanged: picked.add,
          selectableDayPredicate: (day) => day.weekday != DateTime.sunday,
        ),
        theme: theme,
      );

      // Before the first date, a refused Sunday, and after the last.
      for (final day in ['3', '15', '27']) {
        await tester.tap(find.text(day));
        await tester.pump();
        expect(
          tester.widget<Text>(find.text(day)).style?.color,
          theme.disabledTextColor,
        );
      }
      expect(picked, isEmpty);

      await tester.tap(find.text('4'));
      expect(picked, [DateTime(2025, 6, 4)]);
    });

    testWidgets('the arrows and a swipe turn the month within the bounds', (
      tester,
    ) async {
      final months = <DateTime>[];
      await pumpWired(
        tester,
        subject(
          firstDate: DateTime(2025, 6),
          lastDate: DateTime(2025, 8, 31),
          onDisplayedMonthChanged: months.add,
        ),
        theme: theme,
      );

      await tester.tap(find.bySemanticsLabel('Previous month'));
      await tester.pumpAndSettle();
      expect(find.text('June 2025'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Next month'));
      await tester.pumpAndSettle();
      expect(find.text('July 2025'), findsOneWidget);

      await tester.fling(find.text('15'), const Offset(-200, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text('August 2025'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Next month'));
      await tester.pumpAndSettle();
      expect(find.text('August 2025'), findsOneWidget);
      expect(months, [DateTime(2025, 7), DateTime(2025, 8)]);
    });

    testWidgets('the month name opens the years', (tester) async {
      DateTime? picked;
      await pumpWired(
        tester,
        subject(
          initialDate: DateTime(2024, 2, 29),
          onDateChanged: (day) => picked = day,
        ),
        theme: theme,
      );

      await tester.tap(find.text('February 2024'));
      await tester.pumpAndSettle();
      expect(marked('2024'), findsOneWidget);

      await tester.tap(find.text('2025'));
      await tester.pumpAndSettle();
      // The last day of a shorter February, not the first of March.
      expect(picked, DateTime(2025, 2, 28));
      expect(find.text('February 2025'), findsOneWidget);
      expect(marked('28'), findsOneWidget);
    });

    testWidgets('can open on the years, at the picked one', (tester) async {
      await pumpWired(
        tester,
        subject(
          firstDate: DateTime(1950),
          lastDate: DateTime(2050),
          mode: DatePickerMode.year,
        ),
        theme: theme,
      );
      expect(marked('2025').hitTestable(), findsOneWidget);
      expect(find.text('1950'), findsNothing);
    });

    testWidgets('arrow keys walk the days and Enter picks one', (tester) async {
      final picked = <DateTime>[];
      await pumpWired(
        tester,
        subject(
          initialDate: DateTime(2025, 6, 29),
          onDateChanged: picked.add,
        ),
        theme: theme,
      );
      Future<void> press(LogicalKeyboardKey key) async {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
      }

      // Tab past the month's name and its arrows, on to the days.
      bool onDays() =>
          FocusManager.instance.primaryFocus?.debugLabel ==
          'WiredCalendarDatePicker days';
      for (var i = 0; i < 6 && !onDays(); i++) {
        await press(LogicalKeyboardKey.tab);
      }
      expect(onDays(), isTrue);

      await press(LogicalKeyboardKey.arrowDown);
      expect(find.text('July 2025'), findsOneWidget);
      await press(LogicalKeyboardKey.arrowLeft);
      await press(LogicalKeyboardKey.enter);
      expect(picked, [DateTime(2025, 7, 5)]);
      await press(LogicalKeyboardKey.arrowUp);
      await press(LogicalKeyboardKey.space);
      expect(picked.last, DateTime(2025, 6, 28));
    });

    testWidgets('names each day for a screen reader', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpWired(
        tester,
        subject(lastDate: DateTime(2025, 6, 20)),
        theme: theme,
      );

      expectSemantics(
        tester,
        find.bySemanticsLabel('15, Sunday, June 15, 2025'),
        isButton: true,
        isEnabled: true,
        isSelected: true,
        hasTapAction: true,
      );
      expectSemantics(
        tester,
        find.bySemanticsLabel('21, Saturday, June 21, 2025'),
        isEnabled: false,
        isSelected: false,
        hasTapAction: false,
      );
      semantics.dispose();
    });

    testWidgets('marks the day with an inked swipe, wider than it is tall', (
      tester,
    ) async {
      final pixels = await paintWired(
        tester,
        subject(),
        theme: theme,
        surfaceSize: const Size(360, 400),
      );
      final day = Rect.fromCenter(
        center: tester.getCenter(find.text('15')),
        width: 52,
        height: 52,
      );
      final swipe = pixels.boundsOf(theme.markerColor, within: day)!;
      expect(swipe.width, greaterThan(20));
      expect(swipe.width, greaterThan(swipe.height + 4));
      expect(pixels.count(theme.borderColor, within: day), greaterThan(0));
    });

    testWidgets('runs from the right in right-to-left text', (tester) async {
      await pumpWiredRtl(tester, subject(), theme: theme);
      expect(
        tester.getCenter(find.text('9')).dx,
        greaterThan(tester.getCenter(find.text('10')).dx),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps its days on one line with large text', (tester) async {
      await pumpWiredScaled(
        tester,
        subject(),
        theme: theme,
        surfaceSize: const Size(360, 600),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getCenter(find.text('15')).dy,
        tester.getCenter(find.text('21')).dy,
      );
    });
  });
}

class _FrenchDays extends LocalizationsDelegate<MaterialLocalizations> {
  const _FrenchDays();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      SynchronousFuture(const _FrenchWords());

  @override
  bool shouldReload(_FrenchDays old) => false;
}

class _FrenchWords extends DefaultMaterialLocalizations {
  const _FrenchWords();

  @override
  List<String> get narrowWeekdays => const ['D', 'L', 'M', 'M', 'J', 'V', 'S'];
}

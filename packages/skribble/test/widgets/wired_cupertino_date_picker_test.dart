import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble/testing.dart';

import '../helpers/skribble_test_support.dart';

void main() {
  final theme = WiredThemeData();

  Future<void> pumpSubject(
    WidgetTester tester, {
    ValueChanged<DateTime>? onDateTimeChanged,
    DateTime? initialDateTime,
    DateTime? minimumDate,
    DateTime? maximumDate,
    CupertinoDatePickerMode mode = CupertinoDatePickerMode.dateAndTime,
    bool use24hFormat = false,
    double height = 216,
    Size? surfaceSize,
    TextScaler textScaler = TextScaler.noScaling,
  }) async {
    await pumpWired(
      tester,
      WiredCupertinoDatePicker(
        onDateTimeChanged: onDateTimeChanged ?? (_) {},
        initialDateTime: initialDateTime ?? DateTime(2027, 4, 22, 10, 10),
        minimumDate: minimumDate,
        maximumDate: maximumDate,
        mode: mode,
        use24hFormat: use24hFormat,
        height: height,
      ),
      theme: theme,
      surfaceSize: surfaceSize,
      textScaler: textScaler,
    );
    await tester.pumpAndSettle();
  }

  /// Turns the wheel showing [text] by [rows] rows.
  Future<void> turn(WidgetTester tester, String text, int rows) async {
    await tester.drag(find.text(text).first, Offset(0, -40.0 * rows));
    await tester.pumpAndSettle();
  }

  group('WiredCupertinoDatePicker', () {
    testWidgets('writes the date and time it opens on, on inked paper', (
      tester,
    ) async {
      await pumpSubject(tester);

      expectRenders(tester, findWired<WiredCupertinoDatePicker>());
      expectPaints(findWired<WiredCupertinoDatePicker>());
      expectRepaintIsolation(findWired<WiredCupertinoDatePicker>());
      expect(find.text('Thu Apr 22'), findsWidgets);
      expect(find.text('AM'), findsWidgets);
    });

    testWidgets('each mode shows its own wheels', (tester) async {
      await pumpSubject(tester, mode: CupertinoDatePickerMode.date);
      expect(find.text('April'), findsWidgets);
      expect(find.text('2027'), findsWidgets);
      expect(find.text('AM'), findsNothing);

      await pumpSubject(tester, mode: CupertinoDatePickerMode.monthYear);
      expect(find.text('April'), findsWidgets);
      expect(find.text('22'), findsNothing);

      await pumpSubject(
        tester,
        mode: CupertinoDatePickerMode.time,
        use24hFormat: true,
      );
      expect(find.text('April'), findsNothing);
      expect(find.text('AM'), findsNothing);
      expect(find.text('10'), findsWidgets);
    });

    testWidgets('turning a wheel reports the new moment', (tester) async {
      DateTime? moment;
      await pumpSubject(
        tester,
        mode: CupertinoDatePickerMode.date,
        onDateTimeChanged: (value) => moment = value,
      );
      await turn(tester, 'April', 1);
      expect(moment, isNotNull);
      expect((moment!.year, moment!.month, moment!.day), (2027, 5, 22));
    });

    testWidgets('a shorter month brings the day back to its last', (
      tester,
    ) async {
      DateTime? moment;
      await pumpSubject(
        tester,
        mode: CupertinoDatePickerMode.date,
        initialDateTime: DateTime(2027, 3, 31),
        onDateTimeChanged: (value) => moment = value,
      );
      await turn(tester, 'March', 1);
      expect((moment!.month, moment!.day), (4, 30));
    });

    testWidgets('comes to rest inside its bounds', (tester) async {
      final moments = <DateTime>[];
      final first = DateTime(2027, 4, 20);
      final last = DateTime(2027, 4, 24);
      await pumpSubject(
        tester,
        mode: CupertinoDatePickerMode.date,
        minimumDate: first,
        maximumDate: last,
        onDateTimeChanged: moments.add,
      );
      await turn(tester, '22', 4);
      for (final moment in moments) {
        expect(moment.isBefore(first), isFalse);
        expect(moment.isAfter(DateTime(2027, 4, 25)), isFalse);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('swipes the marker across the chosen row', (tester) async {
      final pixels = await paintWired(
        tester,
        WiredCupertinoDatePicker(
          onDateTimeChanged: (_) {},
          initialDateTime: DateTime(2027, 4, 22),
          mode: CupertinoDatePickerMode.date,
        ),
        theme: theme,
        surfaceSize: const Size(360, 240),
      );
      final box = tester.getRect(findWired<WiredCupertinoDatePicker>());
      final band = pixels.boundsOf(theme.markerColor)!;
      expect(band.center.dy, closeTo(box.center.dy, 2));
      expect(band.width, greaterThan(box.width * .9));
      expect(band.height, inInclusiveRange(28, 40));
    });

    testWidgets('keeps the height it is given', (tester) async {
      await pumpSubject(tester, height: 300);
      expect(
        tester.getSize(findWired<WiredCupertinoDatePicker>()).height,
        300,
      );
    });

    testWidgets('fits a narrow slot and large text', (tester) async {
      await pumpSubject(tester, surfaceSize: const Size(260, 300));
      expect(tester.takeException(), isNull);
      await pumpSubject(
        tester,
        surfaceSize: const Size(320, 300),
        textScaler: const TextScaler.linear(1.6),
      );
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('fits its rows to a slot shorter than its height', (
    tester,
  ) async {
    await pumpWired(
      tester,
      SizedBox(
        width: 340,
        height: 150,
        child: WiredCupertinoDatePicker(
          onDateTimeChanged: (_) {},
          initialDateTime: DateTime(2027, 4, 22, 10, 10),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(WiredCupertinoDatePicker)).height, 150);
    expect(find.text('Thu Apr 22'), findsWidgets);
    expect(crampedText(tester.binding.rootElement!.renderObject!), isEmpty);
    expect(tester.takeException(), isNull);
  });
}

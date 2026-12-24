import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_charts/skribble_charts.dart';
import 'package:skribble_charts/src/chart_ink.dart';
import 'package:skribble_charts/src/chart_ticks.dart';

void main() {
  List<String> written(List<double> values, int places) => [
    for (final value in values) value.toStringAsFixed(places),
  ];

  group('round prices', () {
    test('steps are 1, 2, 2.5, or 5 times a power of ten', () {
      expect(roundStep(10, 5), 2);
      expect(roundStep(10, 4), 2.5);
      expect(roundStep(10, 3), 5);
      expect(roundStep(10, 1), 10);
      expect(roundStep(0.7, 4), closeTo(0.2, 1e-12));
      expect(roundStep(61, 1), 100);
    });

    test('no step is finer than the prices can be written', () {
      expect(roundStep(0.05, 10, finest: 0.01), 0.01);
      // A quarter of a tenth takes a second decimal.
      expect(roundStep(0.9, 4, finest: 0.1), 0.5);
      expect(roundStep(9, 4, finest: 0.1), 2.5);
    });

    test('values are every multiple inside the range', () {
      expect(written(roundValues(143.2, 147.4, 5), 0), [
        '144',
        '145',
        '146',
        '147',
      ]);
      expect(written(roundValues(-3, 3, 3), 0), ['-2', '0', '2']);
      expect(written(roundValues(0, 1, 4), 2), [
        '0.00',
        '0.25',
        '0.50',
        '0.75',
        '1.00',
      ]);
    });

    test('a flat or broken range has none', () {
      expect(roundValues(5, 5, 4), isEmpty);
      expect(roundValues(10000000000000000, 1e16 + 2, 4), isEmpty);
      expect(roundValues(double.nan, 1, 4), isEmpty);
      expect(roundValues(0, double.infinity, 4), isEmpty);
    });
  });

  group('round times', () {
    DateTime at(int day, [int hour = 0, int minute = 0]) =>
        DateTime.utc(2026, 9, day, hour, minute);

    test('fall on minutes and hours people count in', () {
      expect(roundTimes(at(10, 13, 33), at(10, 14, 2), 3), [
        at(10, 13, 40),
        at(10, 13, 50),
        at(10, 14),
      ]);
      expect(roundTimes(at(10, 7), at(11, 1), 4), [
        at(10, 12),
        at(10, 18),
        at(11),
      ]);
    });

    test('weeks start on a Monday', () {
      final weeks = roundTimes(at(1), at(29), 5);
      expect(weeks, [at(7), at(14), at(21), at(28)]);
      expect(weeks.map((time) => time.weekday).toSet(), {DateTime.monday});
    });

    test('no step is finer than the candles', () {
      expect(
        roundTimes(
          at(10),
          at(10, 4),
          200,
          interval: const Duration(hours: 1),
        ),
        [at(10), at(10, 1), at(10, 2), at(10, 3), at(10, 4)],
      );
    });

    test('a single moment has none', () {
      expect(roundTimes(at(10), at(10), 4), isEmpty);
      expect(roundTimes(at(11), at(10), 4), isEmpty);
    });
  });

  group('chart ink', () {
    test('a slip takes the marker, or a pale wash without one', () {
      final themed = WiredChartStyle.fromTheme(WiredThemeData());
      expect(themed.markerWash, WiredThemeData().markerColor);
      const plain = WiredChartStyle();
      expect(plain.marker, isNull);
      expect(plain.markerWash, isNot(plain.background));
      expect(plain.inkOn(plain.markerWash), plain.foreground);
    });

    test('lettering takes whichever of ink and paper reads better', () {
      final night = WiredChartStyle.fromTheme(
        WiredThemeData.colorway(
          WiredColorway.sunny,
          brightness: Brightness.dark,
        ),
      );
      expect(night.isNight, isTrue);
      expect(night.inkOn(night.markerWash), night.background);
      expect(night.inkOn(night.background), night.foreground);
    });

    test('a pen line and a box keep to their corners', () {
      const a = Offset(4, 6);
      const b = Offset(90, 40);
      final line = Path();
      addPenLine(line, a, b, 2, 7);
      final metric = line.computeMetrics().single;
      expect(metric.getTangentForOffset(0)!.position, a);
      expect(
        (metric.getTangentForOffset(metric.length)!.position - b).distance,
        lessThan(0.01),
      );
      const rect = Rect.fromLTWH(10, 10, 60, 20);
      final box = penBox(rect, 6, 1, 3).getBounds();
      expect(box.contains(rect.center), isTrue);
      expect(rect.inflate(1.01).contains(box.topLeft), isTrue);
      expect(rect.inflate(1.01).contains(box.bottomRight), isTrue);
    });

    test('dashes stop at the end of their line', () {
      final dashes = Path();
      addDashes(dashes, Offset.zero, const Offset(30, 0));
      expect(dashes.computeMetrics().length, 3);
      expect(dashes.getBounds().right, 28);
      addDashes(dashes, Offset.zero, Offset.zero);
      expect(dashes.computeMetrics().length, 3);
    });

    test('a slip is moved only as far as it takes to stay inside', () {
      const bounds = Rect.fromLTWH(0, 0, 100, 50);
      expect(
        keepWithin(const Rect.fromLTWH(90, -5, 30, 10), bounds),
        const Rect.fromLTWH(70, 0, 30, 10),
      );
      const inside = Rect.fromLTWH(5, 5, 30, 10);
      expect(keepWithin(inside, bounds), inside);
      // One that is too wide keeps its start.
      expect(
        keepWithin(const Rect.fromLTWH(20, 5, 130, 10), bounds).left,
        0,
      );
    });
  });
}

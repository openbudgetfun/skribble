import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble_charts/src/chart_controller.dart';
import 'package:skribble_charts/src/chart_data.dart';
import 'package:skribble_charts/src/chart_geometry.dart';
import 'package:skribble_charts/src/chart_indicators.dart';
import 'package:skribble_charts/src/chart_painter.dart';
import 'package:skribble_charts/src/chart_snapshot.dart';
import 'package:skribble_charts/src/chart_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('WiredChartDecimal fast paths', () {
    test(
      'toDouble matches double.parse(toString()) across scales and limits',
      () {
        const samples = <String>[
          '0',
          '-0',
          '1',
          '-1',
          '0.1',
          '-0.125',
          '142.9875',
          '123456789012345.0',
          '-123456789012345.0',
          '4503599627370495', // 2^52 - 1
          '-4503599627370495',
          '4503599627370496', // 2^52
          '9007199254740992', // 2^53
          '9007199254740993', // 2^53 + 1
          '1e-18',
          '1e-22',
          '1e-23',
          '1e-300',
          '1e22',
          '1e308',
          '-1e308',
          '1e500',
          '0.000000000000000000123456',
        ];

        for (final raw in samples) {
          final decimal = WiredChartDecimal.parse(raw);
          final expected = double.parse(decimal.toString());
          expect(decimal.toDouble(), expected, reason: 'toDouble($raw)');
          // Repeated reads return the cached identical double.
          expect(decimal.toDouble(), expected, reason: 'cached toDouble($raw)');
        }
      },
    );

    test('ratio and fractionBetween stay accurate across scales', () {
      final a = WiredChartDecimal.parse('123.45');
      final b = WiredChartDecimal.parse('246.9');
      expect(a.ratio(b), closeTo(0.5, 1e-15));
      expect(b.ratio(a), closeTo(2.0, 1e-15));

      final small = WiredChartDecimal.parse('0.000125');
      final large = WiredChartDecimal.parse('1.25');
      expect(small.ratio(large), closeTo(1e-4, 1e-15));
      expect(large.ratio(small), closeTo(1e4, 1e-10));

      final min = WiredChartDecimal.parse('140.25');
      final max = WiredChartDecimal.parse('180.75');
      final mid = WiredChartDecimal.parse('160.50');
      expect(mid.fractionBetween(min, max), closeTo(0.5, 1e-15));
    });
  });

  group('WiredChartPriceTransform.yForDouble', () {
    test('matches yForPrice on linear, logarithmic, and percentage scales', () {
      final min = WiredChartDecimal.parse('100.25');
      final max = WiredChartDecimal.parse('250.75');

      for (final scale in WiredChartPriceScale.values) {
        final transform = WiredChartPriceTransform(
          min: min,
          max: max,
          top: 20,
          bottom: 420,
          scale: scale,
          reference: scale == WiredChartPriceScale.percentage ? min : null,
        );

        for (final value in <double>[100.25, 125.5, 175.5, 210.125, 250.75]) {
          final expected = transform.yForPrice(
            WiredChartDecimal.parse(value.toString()),
          );
          expect(
            transform.yForDouble(value),
            closeTo(expected, 1e-9),
            reason: '$scale value=$value',
          );
        }
      }
    });

    test('handles flat, high-precision, and extreme bounds cleanly', () {
      final flat = WiredChartPriceTransform(
        min: WiredChartDecimal.fromInt(42),
        max: WiredChartDecimal.fromInt(42),
        top: 10,
        bottom: 110,
      );
      expect(flat.yForDouble(42), 60);

      final tightMin = WiredChartDecimal.parse('10000000000000000.000000001');
      final tightMax = WiredChartDecimal.parse('10000000000000000.000000005');
      final tight = WiredChartPriceTransform(
        min: tightMin,
        max: tightMax,
        top: 0,
        bottom: 100,
      );
      expect(
        tight.yForDouble(10000000000000000),
        closeTo(
          tight.yForPrice(WiredChartDecimal.parse('10000000000000000')),
          1e-9,
        ),
      );

      final logTransform = WiredChartPriceTransform(
        min: WiredChartDecimal.fromInt(1),
        max: WiredChartDecimal.fromInt(100),
        top: 0,
        bottom: 100,
        scale: WiredChartPriceScale.logarithmic,
      );
      expect(() => logTransform.yForDouble(0), throwsArgumentError);
      expect(() => logTransform.yForDouble(-5), throwsArgumentError);
      expect(() => logTransform.yForDouble(double.nan), throwsArgumentError);
      expect(
        () => logTransform.yForDouble(double.infinity),
        throwsArgumentError,
      );
    });
  });

  group('Incremental indicator parity and snapshot immutability', () {
    const allIndicators = <WiredChartIndicator>[
      WiredSma(period: 1),
      WiredSma(period: 5),
      WiredEma(period: 1),
      WiredEma(period: 5),
      WiredRsi(period: 1),
      WiredRsi(period: 5),
      WiredMacd(fastPeriod: 3, slowPeriod: 6, signalPeriod: 3),
      WiredMacd(fastPeriod: 4, slowPeriod: 4, signalPeriod: 2),
      WiredBollingerBands(period: 1, deviations: 2),
      WiredBollingerBands(period: 5, deviations: 2),
    ];

    test(
      'matches cold calculation bit-for-bit across appends, corrections, prepends, and middle edits',
      () {
        final controller = WiredChartController(
          instrument: WiredChartInstrument(id: 'SOL-USDC'),
        );
        addTearDown(controller.dispose);

        // Start from empty, then append 35 bars with 3 live corrections each.
        _assertMatchesCold(controller.candles, allIndicators);

        for (var bar = 0; bar < 35; bar++) {
          controller.mergeCandles([_candle(bar, price: 100 + bar * 0.7)]);
          _assertMatchesCold(controller.candles, allIndicators);

          for (var rev = 1; rev <= 3; rev++) {
            final delta = math.sin(bar * 0.9 + rev) * 4.5;
            controller.mergeCandles([
              _candle(bar, price: 100 + bar * 0.7 + delta, revision: rev),
            ]);
            _assertMatchesCold(controller.candles, allIndicators);
          }
        }

        // Middle historical correction must invalidate prefix and stay exact.
        controller.mergeCandles([_candle(10, price: 185.25, revision: 10)]);
        _assertMatchesCold(controller.candles, allIndicators);

        // Prepending earlier history must invalidate prefix and stay exact.
        controller.mergeCandles([
          for (var bar = -10; bar < 0; bar++)
            _candle(bar, price: 90 + bar * 0.5),
        ]);
        _assertMatchesCold(controller.candles, allIndicators);

        // Replacement snapshot must stay exact.
        controller.replaceCandles([
          for (var bar = 0; bar < 15; bar++) _candle(bar, price: 50.0 + bar),
        ]);
        _assertMatchesCold(controller.candles, allIndicators);
      },
    );

    test(
      'falls back cleanly when extreme magnitudes enter or leave the tail',
      () {
        final controller = WiredChartController(
          instrument: WiredChartInstrument(id: 'EXTREME'),
          candles: [
            for (var i = 0; i < 25; i++) _candle(i, price: 100 + i.toDouble()),
          ],
        );
        addTearDown(controller.dispose);
        _assertMatchesCold(controller.candles, allIndicators);

        // Extreme tail value forces scaling fallback.
        final huge = WiredChartDecimal.parse('1e308');
        controller.mergeCandles([
          WiredChartCandle(
            time: _epoch.add(const Duration(minutes: 25)),
            open: huge,
            high: huge,
            low: huge,
            close: huge,
          ),
        ]);
        _assertMatchesCold(controller.candles, const [
          WiredSma(period: 5),
          WiredEma(period: 5),
          WiredRsi(period: 5),
          WiredMacd(fastPeriod: 3, slowPeriod: 6, signalPeriod: 3),
          WiredBollingerBands(period: 5, deviations: 1),
        ]);

        // Underflowing tail close throws ArgumentError at the exact tail index.
        final tiny = WiredChartDecimal.parse('1e-1000');
        controller.mergeCandles([
          WiredChartCandle(
            time: _epoch.add(const Duration(minutes: 25)),
            open: tiny,
            high: tiny,
            low: tiny,
            close: tiny,
            revision: 1,
          ),
        ]);
        expect(
          () => const WiredSma(period: 5).calculate(controller.candles),
          throwsArgumentError,
        );
      },
    );

    test(
      'snapshots remain immutable and unmodifiable across tail mutations',
      () {
        final controller = WiredChartController(
          instrument: WiredChartInstrument(id: 'IMMUT'),
          candles: List.generate(300, (i) => _candle(i, price: 100 + i * 0.25)),
        );
        addTearDown(controller.dispose);

        final before = controller.candles;
        final beforeTailClose = before.last.close;
        expect(
          () => before.add(_candle(301, price: 1)),
          throwsUnsupportedError,
        );
        expect(() => before[0] = _candle(0, price: 1), throwsUnsupportedError);
        expect(before.clear, throwsUnsupportedError);
        expect(before.sort, throwsUnsupportedError);

        // Tail replacement does not mutate captured snapshot.
        controller.mergeCandles([_candle(299, price: 999, revision: 1)]);
        final afterReplace = controller.candles;
        expect(before.length, 300);
        expect(before.last.close, beforeTailClose);
        expect(afterReplace.last.close, WiredChartDecimal.parse('999'));

        // Tail append does not mutate earlier snapshots.
        controller.mergeCandles([_candle(300, price: 888)]);
        final afterAppend = controller.candles;
        expect(before.length, 300);
        expect(afterReplace.length, 300);
        expect(afterAppend.length, 301);
        expect(afterAppend.last.close, WiredChartDecimal.parse('888'));
      },
    );
  });

  group('Structural performance regression gates', () {
    test(
      'live tail replacement shares prefix and indicator output lists in O(1)',
      () {
        final controller = WiredChartController(
          instrument: WiredChartInstrument(id: 'SOL-USDC'),
          candles: List.generate(
            1000,
            (i) => _candle(i, price: 100 + (i % 50)),
          ),
        );
        addTearDown(controller.dispose);

        const indicators = <WiredChartIndicator>[
          WiredSma(),
          WiredEma(),
          WiredRsi(),
          WiredMacd(),
          WiredBollingerBands(),
        ];

        final firstSnapshot = controller.candles as ChartCandleSnapshot;
        final firstResults = calculateWiredChartIndicators(
          firstSnapshot,
          indicators,
        );

        // Trailing correction must reuse the exact prefix instance.
        controller.mergeCandles([_candle(999, price: 145.5, revision: 1)]);
        final secondSnapshot = controller.candles as ChartCandleSnapshot;
        expect(identical(firstSnapshot.prefix, secondSnapshot.prefix), isTrue);

        final secondResults = calculateWiredChartIndicators(
          secondSnapshot,
          indicators,
        );

        for (final indicator in indicators) {
          final firstLines = firstResults[indicator]!.lines;
          final secondLines = secondResults[indicator]!.lines;
          for (var i = 0; i < firstLines.length; i++) {
            final firstValues =
                firstLines[i].values as WiredChartTailList<double?>;
            final secondValues =
                secondLines[i].values as WiredChartTailList<double?>;
            expect(
              identical(firstValues.prefix, secondValues.prefix),
              isTrue,
              reason: '${indicator.label} line $i must share prefix in O(1)',
            );
          }
        }

        // Appending a new bar links its prefix to the prior prefix for O(1) advance.
        controller.mergeCandles([_candle(1000, price: 146.25)]);
        final thirdSnapshot = controller.candles as ChartCandleSnapshot;
        expect(
          identical(
            thirdSnapshot.prefix.parentPrefix?.target,
            secondSnapshot.prefix,
          ),
          isTrue,
        );
      },
    );

    test(
      'hand-drawn candlestick and volume paint batches into bounded draw calls',
      () {
        final candles = List<WiredChartCandle>.unmodifiable(
          List.generate(200, (i) {
            final base = 100.0 + math.sin(i * 0.4) * 8;
            final delta = i.isEven ? 2.5 : -2.2;
            return WiredChartCandle(
              time: _epoch.add(Duration(minutes: i)),
              open: WiredChartDecimal.parse(base.toStringAsFixed(2)),
              high: WiredChartDecimal.parse(
                (math.max(base, base + delta) + 1.5).toStringAsFixed(2),
              ),
              low: WiredChartDecimal.parse(
                (math.min(base, base + delta) - 1.5).toStringAsFixed(2),
              ),
              close: WiredChartDecimal.parse((base + delta).toStringAsFixed(2)),
              volume: WiredChartDecimal.fromInt(500 + (i * 19) % 700),
            );
          }),
        );

        final scene = ChartScene(
          candles: candles,
          instrument: WiredChartInstrument(id: 'SOL/USDC'),
          firstVisible: 80,
          visibleCount: 120,
          size: const Size(960, 640),
          series: WiredPriceSeries.candlesticks,
          scale: WiredChartPriceScale.linear,
          style: const WiredChartStyle(),
          overlays: const [
            WiredSma(),
            WiredEma(period: 12),
            WiredBollingerBands(),
          ],
          panes: const [
            WiredVolumePane(),
            WiredIndicatorPane(indicator: WiredRsi()),
            WiredIndicatorPane(indicator: WiredMacd()),
          ],
        );

        final canvas = _RecordingCanvas();
        ChartPainter(scene).paint(canvas, scene.size);

        // Batched candle bodies, wicks, hatches, outlines, volume, overlays,
        // and MACD histogram stay under 35 total drawPath calls (vs 1,500+ unbatched)
        // and avoid per-candle save/clipRect/restore cycles.
        expect(canvas.paths, lessThanOrEqualTo(35));
        expect(canvas.rectangles, lessThanOrEqualTo(5));
        expect(canvas.lines, lessThanOrEqualTo(10));
        expect(canvas.saves, lessThanOrEqualTo(10));
      },
    );
  });
}

final _epoch = DateTime.utc(2026, 9, 10, 12);

WiredChartCandle _candle(
  int index, {
  required double price,
  int revision = 0,
}) {
  final open = WiredChartDecimal.parse((price - 0.5).toStringAsFixed(4));
  final close = WiredChartDecimal.parse(price.toStringAsFixed(4));
  final high = WiredChartDecimal.parse((price + 1.0).toStringAsFixed(4));
  final low = WiredChartDecimal.parse((price - 1.0).toStringAsFixed(4));

  return WiredChartCandle(
    time: _epoch.add(Duration(minutes: index)),
    open: open,
    high: high,
    low: low,
    close: close,
    volume: WiredChartDecimal.fromInt(100 + index.abs() * 7 % 200),
    revision: revision,
  );
}

void _assertMatchesCold(
  List<WiredChartCandle> snapshot,
  List<WiredChartIndicator> indicators,
) {
  final plain = List<WiredChartCandle>.of(snapshot);
  final incrementalMap = calculateWiredChartIndicators(snapshot, indicators);

  for (final indicator in indicators) {
    final expected = indicator.calculate(plain);
    final actualFromBatch = incrementalMap[indicator]!;
    final actualDirect = indicator.calculate(snapshot);

    for (final actual in <WiredIndicatorResult>[
      actualFromBatch,
      actualDirect,
    ]) {
      expect(actual.lines.length, expected.lines.length);
      for (var l = 0; l < expected.lines.length; l++) {
        expect(actual.lines[l].label, expected.lines[l].label);
        _expectSeriesExact(
          actual.lines[l].values,
          expected.lines[l].values,
          '${indicator.label} line $l (len=${snapshot.length})',
        );
      }
      if (expected.histogram == null) {
        expect(actual.histogram, isNull);
      } else {
        _expectSeriesExact(
          actual.histogram!,
          expected.histogram!,
          '${indicator.label} histogram (len=${snapshot.length})',
        );
      }
    }
  }
}

void _expectSeriesExact(
  List<double?> actual,
  List<double?> expected,
  String context,
) {
  expect(actual.length, expected.length, reason: context);
  for (var i = 0; i < expected.length; i++) {
    final a = actual[i];
    final e = expected[i];
    if (e == null) {
      expect(a, isNull, reason: '$context[$i]');
    } else {
      expect(a, isNotNull, reason: '$context[$i]');
      expect(a, closeTo(e, 1e-12), reason: '$context[$i]');
    }
  }
}

class _RecordingCanvas implements Canvas {
  int paths = 0;
  int rectangles = 0;
  int lines = 0;
  int saves = 0;

  @override
  void drawPath(Path path, Paint paint) => paths++;

  @override
  void drawRect(Rect rect, Paint paint) => rectangles++;

  @override
  void drawLine(Offset p1, Offset p2, Paint paint) => lines++;

  @override
  void save() => saves++;

  @override
  Object? noSuchMethod(Invocation invocation) => null;
}

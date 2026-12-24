import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble_charts/src/chart_annotations.dart';
import 'package:skribble_charts/src/chart_data.dart';
import 'package:skribble_charts/src/chart_geometry.dart';
import 'package:skribble_charts/src/chart_indicators.dart';
import 'package:skribble_charts/src/chart_painter.dart';
import 'package:skribble_charts/src/chart_theme.dart';

/// The default skribble typeface, read from its package so labels are
/// measured with real glyph metrics rather than the test font.
const _font = 'ChartLabelFont';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    const path = 'skribble_font_noto/assets/fonts/SkribbleNoto-Regular.ttf';
    final sibling = File('../$path');
    final file = sibling.existsSync() ? sibling : File('packages/$path');
    final loader = FontLoader(_font)
      ..addFont(file.readAsBytes().then(ByteData.sublistView));
    await loader.load();
  });

  group('axis labels', () {
    for (final size in const [
      Size(320, 200),
      Size(320, 420),
      Size(1280, 260),
      Size(1280, 640),
    ]) {
      final width = size.width;
      for (final (scale, latest) in [(1.0, false), (1.0, true), (2.0, true)]) {
        for (final (name, base) in [
          ('small', 0.0042),
          ('negative', -40.0),
          ('cents', 142.0),
          ('millions', 12345678.0),
          ('billions', 123456789012.0),
        ]) {
          test(
            '$name prices at ${width.toInt()}x${size.height.toInt()} and '
            '${scale}x text${latest ? ' with the latest price' : ''} '
            'neither collide nor leave the chart',
            () {
              final scene = _scene(
                candles: _candles(base),
                size: size,
                textScaler: TextScaler.linear(scale),
                instrument: WiredChartInstrument(
                  id: 'TEST',
                  priceDecimals: base.abs() < 1 ? 6 : 2,
                ),
                showLatestPrice: latest,
              );
              final labels = _paintLabels(scene);
              final bounds = Offset.zero & scene.size;

              expect(labels, isNotEmpty);

              for (final label in labels) {
                expect(
                  bounds.inflate(0.5).contains(label.rect.topLeft) &&
                      bounds.inflate(0.5).contains(label.rect.bottomRight),
                  isTrue,
                  reason: 'label at ${label.rect} leaves $bounds',
                );
              }

              for (var a = 0; a < labels.length; a++) {
                for (var b = a + 1; b < labels.length; b++) {
                  final overlap = labels[a].rect
                      .deflate(0.5)
                      .intersect(labels[b].rect.deflate(0.5));
                  expect(
                    overlap.width <= 0 || overlap.height <= 0,
                    isTrue,
                    reason:
                        'labels at ${labels[a].rect} and ${labels[b].rect} '
                        'overlap',
                  );
                }
              }

              // The right gutter widens to fit price labels instead of
              // shortening them, while still leaving most width for prices.
              final priceLabels = labels.where(
                (label) => label.rect.left >= scene.priceRect.right,
              );
              if (width >= 1280 || scale == 1) {
                expect(
                  priceLabels.where((label) => label.ellipsized),
                  isEmpty,
                );
              }
              expect(scene.priceRect.width, greaterThan(width * 0.5));
            },
          );
        }
      }
    }

    test('prices are round, and each stands beside its grid line', () {
      final scene = _scene(candles: _candles(142));
      expect(scene.priceTicks.length, greaterThan(2));
      for (final tick in scene.priceTicks) {
        final price = double.parse(tick.label);
        expect(price % 0.5, 0, reason: tick.label);
        expect(tick.position, closeTo(scene.yForDouble(price), 0.01));
      }
      final gap = scene.priceTicks[0].position - scene.priceTicks[1].position;
      expect(
        scene.priceTicks[1].position - scene.priceTicks[2].position,
        closeTo(gap, 0.01),
      );
    });

    test('the latest price stands at the last close while it is in sight', () {
      final candles = _candles(142);
      ChartScene scene({
        List<WiredChartCandle>? data,
        Size size = const Size(720, 480),
        bool shown = true,
      }) => _scene(
        candles: data ?? candles,
        size: size,
        showLatestPrice: shown,
      );

      final marked = scene();
      expect(marked.latest!.candle, candles.last);
      expect(
        marked.latestSlip!.center.dy,
        closeTo(marked.yForPrice(candles.last.close), 0.01),
      );
      expect(marked.latestSlip!.left, greaterThan(marked.priceRect.right));
      expect(marked.latestSlip!.right, lessThanOrEqualTo(marked.size.width));

      expect(scene(shown: false).latest, isNull);
      expect(scene(data: const []).latest, isNull);
      // A chart too small for a price axis has nowhere to write it.
      expect(scene(size: const Size(120, 90)).latest, isNull);
      final jumped = scene(
        data: [
          ...candles.take(79),
          WiredChartCandle(
            time: candles.last.time,
            open: WiredChartDecimal.fromInt(900),
            high: WiredChartDecimal.fromInt(900),
            low: WiredChartDecimal.fromInt(900),
            close: WiredChartDecimal.fromInt(900),
          ),
        ],
      );
      expect(jumped.latest, isNull);
    });

    test('a line is marked in its own colour, and candles in the last one', () {
      final candles = _candles(142);
      final falling = [
        for (var length = 40; length < 80; length++) candles.take(length),
      ].firstWhere((some) => !some.last.isBullish).toList();
      for (final (series, rises) in [
        (WiredPriceSeries.candlesticks, false),
        (WiredPriceSeries.bars, false),
        (WiredPriceSeries.line, true),
        (WiredPriceSeries.area, true),
      ]) {
        expect(_scene(candles: falling, series: series).latestRises, rises);
      }
    });

    test('notes and levels leave the candles they can in sight', () {
      final candles = _candles(142);
      final busy = _scene(candles: candles);
      WiredChartAnchor anchor(int index, {double by = 0}) => WiredChartAnchor(
        time: candles[index].time,
        price: WiredChartDecimal.parse(
          (candles[index].high.toDouble() + by).toStringAsFixed(2),
        ),
      );
      final scene = _scene(
        candles: candles,
        annotations: [
          WiredChartText(id: 'note', anchor: anchor(30, by: 1), label: 'News'),
          WiredChartFibonacci(
            id: 'levels',
            start: anchor(26, by: -9),
            end: anchor(36, by: -1),
          ),
        ],
      );
      final before = {for (final label in _paintLabels(busy)) label.rect};
      final added = _paintLabels(
        scene,
      ).where((label) => !before.contains(label.rect)).toList();
      expect(added.length, greaterThan(3), reason: '$added');

      var hidden = 0;
      for (var index = 0; index < 60; index++) {
        final x = scene.xForIndex(index.toDouble());
        final wick = Rect.fromLTRB(
          x - 1,
          scene.yForPrice(candles[index].high),
          x + 1,
          scene.yForPrice(candles[index].low),
        );
        for (final label in added) {
          expect(scene.priceRect.contains(label.rect.center), isTrue);
          if (label.rect.overlaps(wick)) hidden++;
        }
      }
      // The candles fill the plot from top to bottom, so a few are covered.
      expect(hidden, lessThan(4));
      for (final (index, label) in added.indexed) {
        for (final other in added.skip(index + 1)) {
          expect(label.rect.overlaps(other.rect), isFalse);
        }
      }
    });

    test('a short plot looks for finer steps before it leaves gaps', () {
      for (final height in [240.0, 260.0, 280.0, 300.0]) {
        final scene = _scene(
          candles: _candles(142),
          size: Size(720, height),
        );
        final room = scene.priceRect.height / 40;
        expect(
          scene.priceTicks.length,
          greaterThanOrEqualTo(math.min(3, room.floor())),
          reason: '$height: ${scene.priceTicks}',
        );
      }
    });

    test('a narrow pane names its lines in place of itself', () {
      int titles(double width) {
        final scene = _scene(candles: _candles(142), size: Size(width, 480));
        final pane = scene.paneRects.last;
        return _paintLabels(scene)
            .where(
              (label) =>
                  label.rect.top < pane.top + 6 &&
                  label.rect.top >= pane.top &&
                  label.rect.left < pane.right,
            )
            .length;
      }

      // The pane, MACD, and Signal; then the last two; then the pane alone.
      expect(titles(720), 3);
      expect(titles(260), 2);
      expect(titles(190), 1);
    });

    test('times fall under their grid lines', () {
      final scene = _scene(candles: _candles(142));
      expect(scene.timeLabels.length, greaterThan(2));
      for (final label in scene.timeLabels) {
        expect(
          scene.timeGrid.any((x) => (x - label.rect.center.dx).abs() < 1),
          isTrue,
          reason: label.label,
        );
      }
    });

    test('price labels keep clear of the end edge', () {
      final scene = _scene(candles: _candles(142));
      final prices = _paintLabels(
        scene,
      ).where((label) => label.rect.left >= scene.priceRect.right);

      expect(prices, isNotEmpty);
      for (final label in prices) {
        expect(
          scene.size.width - label.rect.right,
          greaterThanOrEqualTo(7.5),
          reason: '${label.rect}',
        );
      }
    });

    test('labels scale with the reader text size', () {
      final small = _scene(candles: _candles(142));
      final large = _scene(
        candles: _candles(142),
        textScaler: const TextScaler.linear(2),
      );
      final smallHeight = _paintLabels(small)
          .map((l) => l.rect.height)
          .reduce(
            math.max,
          );
      final largeHeight = _paintLabels(large)
          .map((l) => l.rect.height)
          .reduce(
            math.max,
          );

      expect(largeHeight, greaterThan(smallHeight * 1.6));
      expect(large.size.height - large.plotBottom, greaterThan(28));
      expect(large.timeTickCount, lessThanOrEqualTo(small.timeTickCount));
    });

    test(
      'a short pane leaves its scale and title off instead of overlapping',
      () {
        final scene = _scene(
          candles: _candles(142),
          size: const Size(320, 200),
          textScaler: const TextScaler.linear(2),
        );
        final labels = _paintLabels(scene);

        for (final pane in scene.paneRects) {
          expect(pane.height, lessThan(40));
          expect(
            labels.where((label) => label.rect.overlaps(pane.deflate(1))),
            isEmpty,
          );
        }
      },
    );

    test('a narrow chart names both ends of its time axis', () {
      List<Rect> times(Size size) {
        final scene = _scene(candles: _candles(142), size: size);
        return [
          for (final label in _paintLabels(scene))
            // The time zone is named past the end of the prices.
            if (label.rect.top >= scene.plotBottom &&
                label.rect.left < scene.priceRect.right)
              label.rect,
        ];
      }

      final narrow = times(const Size(280, 420));
      expect(narrow, hasLength(2));
      expect(narrow.first.right, lessThan(narrow.last.left));
      expect(times(const Size(1280, 420)).length, greaterThan(2));
    });

    test('empty history draws a sprout over its message, together centred', () {
      final roomy = _scene(candles: const []);
      final message = _paintLabels(roomy).singleWhere(
        (label) => roomy.priceRect.contains(label.rect.center),
      );
      final centre = roomy.priceRect.center;
      expect(message.rect.center.dx, closeTo(centre.dx, 1));
      expect(message.rect.center.dy, greaterThan(centre.dy + 40));
      expect(message.rect.bottom, lessThan(roomy.priceRect.bottom - 10));
    });

    test('empty history with room for words alone centres them', () {
      final scene = _scene(candles: const [], size: const Size(320, 160));
      final labels = _paintLabels(scene);
      final message = labels.singleWhere(
        (label) => scene.priceRect.contains(label.rect.center),
      );

      expect(
        (message.rect.center - scene.priceRect.center).distance,
        lessThan(1),
      );
    });
  });

  group('compactChartNumber', () {
    test('rounds before choosing a unit', () {
      expect(compactChartNumber(0), '0.00');
      expect(compactChartNumber(99.5), '99.50');
      expect(compactChartNumber(142.37), '142');
      expect(compactChartNumber(999.4), '999');
      expect(compactChartNumber(999.6), '1.0k');
      expect(compactChartNumber(1500), '1.5k');
      expect(compactChartNumber(-1500), '-1.5k');
      expect(compactChartNumber(999949), '999.9k');
      expect(compactChartNumber(999999), '1.0M');
      expect(compactChartNumber(999949999), '999.9M');
      expect(compactChartNumber(999999999), '1.0B');
      expect(compactChartNumber(-123456789012), '-123.5B');
      expect(compactChartNumber(999999999999), '1.0T');
      expect(compactChartNumber(2500000000000000), '2.5e+15');
      expect(compactChartNumber(0.004), '0.0040');
      expect(compactChartNumber(-0.00004), '-4.0e-5');
      expect(compactChartNumber(double.nan), '—');
      expect(compactChartNumber(double.infinity), '—');
    });
  });
}

final _epoch = DateTime.utc(2026, 9, 10, 22);

List<WiredChartCandle> _candles(double base) {
  final amplitude = base == 0 ? 0.0003 : (base.abs() * 0.04).clamp(0.5, 1e12);
  final decimals = base.abs() < 1 ? 6 : 2;
  WiredChartDecimal price(double value) =>
      WiredChartDecimal.parse(value.toStringAsFixed(decimals));

  return List.generate(80, (index) {
    final open = base + math.sin(index * .3) * amplitude;
    final close = base + math.sin((index + 1) * .3) * amplitude;
    return WiredChartCandle(
      time: _epoch.add(Duration(minutes: 15 * index)),
      open: price(open),
      close: price(close),
      high: price(math.max(open, close) + amplitude * .2),
      low: price(math.min(open, close) - amplitude * .2),
      volume: WiredChartDecimal.fromInt(98765432 + index * 1000),
    );
  });
}

ChartScene _scene({
  required List<WiredChartCandle> candles,
  Size size = const Size(720, 480),
  TextScaler textScaler = TextScaler.noScaling,
  WiredChartInstrument? instrument,
  bool showLatestPrice = false,
  WiredPriceSeries series = WiredPriceSeries.candlesticks,
  List<WiredChartAnnotation> annotations = const [],
}) => ChartScene(
  candles: candles,
  instrument: instrument ?? WiredChartInstrument(id: 'TEST'),
  firstVisible: 0,
  visibleCount: 60,
  size: size,
  series: series,
  scale: WiredChartPriceScale.linear,
  style: const WiredChartStyle(),
  overlays: const [WiredSma(period: 5)],
  panes: const [
    WiredVolumePane(),
    WiredIndicatorPane(indicator: WiredMacd()),
  ],
  textStyle: const TextStyle(fontFamily: _font, fontSize: 11),
  textScaler: textScaler,
  showLatestPrice: showLatestPrice,
  annotations: annotations,
);

typedef _Label = ({Rect rect, bool ellipsized});

List<_Label> _paintLabels(ChartScene scene) {
  final canvas = _LabelCanvas();
  ChartPainter(scene).paint(canvas, scene.size);
  return canvas.labels;
}

/// Records where every line of text lands, ignoring all other drawing.
class _LabelCanvas implements Canvas {
  final labels = <_Label>[];

  @override
  void drawParagraph(ui.Paragraph paragraph, Offset offset) {
    labels.add((
      rect: offset & Size(paragraph.longestLine, paragraph.height),
      ellipsized: paragraph.didExceedMaxLines,
    ));
  }

  @override
  Object? noSuchMethod(Invocation invocation) => null;
}

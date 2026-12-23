import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:skribble_charts/src/chart_annotations.dart';
import 'package:skribble_charts/src/chart_data.dart';
import 'package:skribble_charts/src/chart_geometry.dart';
import 'package:skribble_charts/src/chart_indicators.dart';
import 'package:skribble_charts/src/chart_theme.dart';

/// Cached layout and exact coordinate conversion used by chart and gestures.
///
/// Candle lists must be immutable snapshots in ascending timestamp order. An
/// indicator is calculated once per snapshot, so viewport changes only scan the
/// visible portion of history. The cache does not retain obsolete snapshots.
final class ChartScene {
  /// Lays out the chart, its lower [panes], and visible price bounds.
  ///
  /// [firstVisible] and [visibleCount] are candle-index coordinates. [size] is
  /// finite and nonnegative. Indicators in [overlays] share the price scale;
  /// indicators in [panes] have independent scales. [annotations] use market
  /// coordinates. [textStyle] customizes readable axis labels, and
  /// [textScaler] applies the reader's text size to them. The right and bottom
  /// gutters grow to fit the measured labels.
  factory ChartScene({
    required List<WiredChartCandle> candles,
    required WiredChartInstrument instrument,
    required double firstVisible,
    required double visibleCount,
    required Size size,
    required WiredPriceSeries series,
    required WiredChartPriceScale scale,
    required WiredChartStyle style,
    WiredChartDecimal? percentageReference,
    List<WiredChartIndicator> overlays = const [],
    List<WiredChartPane> panes = const [],
    List<WiredChartAnnotation> annotations = const [],
    TextStyle? textStyle,
    TextScaler textScaler = TextScaler.noScaling,
  }) {
    if (!size.width.isFinite ||
        !size.height.isFinite ||
        size.width < 0 ||
        size.height < 0) {
      throw ArgumentError.value(
        size,
        'size',
        'Must be finite and nonnegative.',
      );
    }

    if (!style.roughness.isFinite ||
        style.roughness < 0 ||
        style.roughness > 2) {
      throw ArgumentError.value(
        style.roughness,
        'roughness',
        'Must be between zero and two.',
      );
    }

    for (final pane in panes) {
      if (!pane.weight.isFinite || pane.weight <= 0) {
        throw ArgumentError.value(
          pane.weight,
          'weight',
          'Must be finite and positive.',
        );
      }
    }

    final labelStyle = textStyle ?? const TextStyle(fontSize: 13);
    final hasAxes = size.width >= 180 && size.height >= 80;
    // Buckets only reduce density. The extremes they keep do not depend on the
    // plot width, so a provisional width can size the price labels first.
    var plotWidth = math.max<double>(
      1,
      size.width - (size.width >= 180 ? 82 : 12),
    );
    var viewport = WiredChartViewport(
      firstVisible: firstVisible,
      visibleCount: visibleCount,
      width: plotWidth,
    );
    final start = math.max(0, firstVisible.floor());
    final end = math.min(candles.length, (firstVisible + visibleCount).ceil());
    var span = _bucketSpan(start, end, plotWidth);
    var buckets = _visibleBuckets(candles, start, end, span);
    final cache = _indicatorCache[candles] ??=
        <WiredChartIndicator, WiredIndicatorResult>{};
    final results = <WiredChartIndicator, WiredIndicatorResult>{};
    final indicators = <WiredChartIndicator>[
      ...overlays,
      for (final pane in panes)
        if (pane is WiredIndicatorPane) pane.indicator,
    ];
    final missing = indicators.where(
      (indicator) => !cache.containsKey(indicator),
    );
    cache.addAll(calculateWiredChartIndicators(candles, missing));

    for (final indicator in indicators) {
      results[indicator] = cache[indicator]!;
    }

    var minPrice = buckets.isNotEmpty
        ? buckets.first.low
        : WiredChartDecimal.fromInt(1);
    var maxPrice = buckets.isNotEmpty
        ? buckets.first.high
        : WiredChartDecimal.fromInt(2);

    for (final bucket in buckets) {
      if (bucket.low < minPrice) minPrice = bucket.low;

      if (bucket.high > maxPrice) maxPrice = bucket.high;
    }

    double? overlayMin;
    double? overlayMax;
    for (final indicator in overlays) {
      for (final line in results[indicator]!.lines) {
        final values = line.values;
        if (span == 1) {
          final stop = math.min(end, values.length);
          for (var index = start; index < stop; index++) {
            final value = values[index];
            if (value == null || !value.isFinite) continue;
            if (scale == WiredChartPriceScale.logarithmic && value <= 0) {
              continue;
            }
            if (overlayMin == null || value < overlayMin) overlayMin = value;
            if (overlayMax == null || value > overlayMax) overlayMax = value;
          }
        } else {
          for (final index in _valueIndices(values, buckets)) {
            final value = values[index];

            if (value == null || !value.isFinite) continue;

            if (scale == WiredChartPriceScale.logarithmic && value <= 0) {
              continue;
            }
            if (overlayMin == null || value < overlayMin) overlayMin = value;
            if (overlayMax == null || value > overlayMax) overlayMax = value;
          }
        }
      }
    }

    if (overlayMin != null) {
      final minDouble = minPrice.toDouble();
      if (!minDouble.isFinite ||
          overlayMin <= minDouble + minDouble.abs() * 1e-12) {
        final price = WiredChartDecimal.parse(overlayMin.toString());
        if (price < minPrice) minPrice = price;
      }
    }
    if (overlayMax != null) {
      final maxDouble = maxPrice.toDouble();
      if (!maxDouble.isFinite ||
          overlayMax >= maxDouble - maxDouble.abs() * 1e-12) {
        final price = WiredChartDecimal.parse(overlayMax.toString());
        if (price > maxPrice) maxPrice = price;
      }
    }

    if (scale == WiredChartPriceScale.logarithmic &&
        minPrice <= WiredChartDecimal.zero) {
      throw ArgumentError(
        'A logarithmic price scale requires positive visible prices.',
      );
    }

    final reference = candles.isEmpty
        ? WiredChartDecimal.fromInt(1)
        : percentageReference;
    final left = size.width >= 180 ? 10.0 : 0.0;
    final top = size.height >= 80 ? 12.0 : 0.0;
    var bottomGutter = size.height >= 80 ? 28.0 : 4.0;

    if (hasAxes) {
      // Reserve the measured width of the widest price or pane label, so long
      // prices, large text, and wide fonts stay inside the chart.
      String priceLabel(WiredChartDecimal price) =>
          scale == WiredChartPriceScale.percentage && reference != null
          ? _formatPercentage(price.relativeChangeFrom(reference) * 100)
          : _formatPrice(price, instrument.priceDecimals);
      final labelWidth = [
        _measure(priceLabel(minPrice), labelStyle, textScaler).width,
        _measure(priceLabel(maxPrice), labelStyle, textScaler).width,
        if (panes.isNotEmpty)
          _measure(
            '-888.8k',
            labelStyle.copyWith(fontSize: _paneFontSize),
            textScaler,
          ).width,
      ].reduce(math.max);
      final gutter = (labelWidth.ceilToDouble() + _labelGap + _labelEdge).clamp(
        48.0,
        math.max(48.0, size.width * 0.4),
      );
      final measuredWidth = math.max<double>(1, size.width - left - gutter);

      if (measuredWidth != plotWidth) {
        plotWidth = measuredWidth;
        final nextSpan = _bucketSpan(start, end, plotWidth);
        if (nextSpan != span) {
          span = nextSpan;
          buckets = _visibleBuckets(candles, start, end, span);
        }
        viewport = WiredChartViewport(
          firstVisible: firstVisible,
          visibleCount: visibleCount,
          width: plotWidth,
        );
      }

      final timeHeight = _measure(
        '00:00',
        labelStyle.copyWith(fontSize: _timeFontSize),
        textScaler,
      ).height;
      bottomGutter = math.max(bottomGutter, (timeHeight + 16).ceilToDouble());
    }

    final plotHeight = math.max<double>(1, size.height - bottomGutter);
    final usableHeight = math.max<double>(1, plotHeight - top);
    final mainHeight = panes.isEmpty ? usableHeight : usableHeight * 0.65;
    final priceRect = Rect.fromLTWH(left, top, plotWidth, mainHeight);
    final paneRects = <Rect>[];
    final weight = panes.fold<double>(0, (total, pane) => total + pane.weight);
    var paneTop = priceRect.bottom;

    for (final pane in panes) {
      final height = usableHeight * 0.35 * pane.weight / weight;
      paneRects.add(Rect.fromLTWH(left, paneTop, plotWidth, height));
      paneTop += height;
    }

    // Add breathing room in pixels rather than extending decimal bounds.
    // Even source prices at the maximum supported precision remain drawable.
    final inset = priceRect.height * (0.06 / 1.12);
    final transform = WiredChartPriceTransform(
      min: minPrice,
      max: maxPrice,
      top: priceRect.top + inset,
      bottom: priceRect.bottom - inset,
      scale: scale,
      reference: reference,
    );

    return ChartScene._(
      candles: candles,
      instrument: instrument,
      viewport: viewport,
      priceRect: priceRect,
      paneRects: List.unmodifiable(paneRects),
      transform: transform,
      series: series,
      scale: scale,
      style: style,
      overlays: overlays,
      panes: panes,
      annotations: annotations,
      textStyle: labelStyle,
      textScaler: textScaler,
      results: results,
      start: start,
      end: end,
      size: size,
      buckets: buckets,
    );
  }

  ChartScene._({
    required this.candles,
    required this.instrument,
    required this.viewport,
    required this.priceRect,
    required this.paneRects,
    required this.transform,
    required this.series,
    required this.scale,
    required this.style,
    required this.overlays,
    required this.panes,
    required this.annotations,
    required this.textStyle,
    required this.textScaler,
    required this.results,
    required this.start,
    required this.end,
    required this.size,
    required this._buckets,
  });

  final List<_CandleBucket> _buckets;

  /// Number of price envelopes painted after reducing subpixel candle density.
  /// At most one bucket per logical horizontal pixel, plus partial edge buckets.
  int get visibleBucketCount => _buckets.length;

  /// The ink and washes of coloured-in candles, or null while the candles are
  /// too narrow, or the style too crisp, to colour in.
  ({Color outline, Color rise, Color fall})? get _inked {
    final outline = style.outline;
    if (outline == null || !style.handDrawn || _buckets.isEmpty) return null;
    final first = _buckets.first;
    final slot = priceRect.width / viewport.visibleCount;
    if (slot * (first.end - first.start) * 0.68 < 6) return null;

    return (
      outline: outline,
      rise: style.riseWash ?? style.rise,
      fall: style.fallWash ?? style.fall,
    );
  }

  /// Original indices preserving first, last, minimum, and maximum values in
  /// each subpixel bucket. Pointer inspection continues to use source candles.
  List<int> sampledValueIndices(List<double?> values) =>
      _valueIndices(values, _buckets);

  List<int> get _priceIndices => [
    if (start > 0 && start <= candles.length) start - 1,
    for (final bucket in _buckets) ...bucket.priceIndices,
    if (end >= 0 && end < candles.length) end,
  ];

  static final _indicatorCache =
      Expando<Map<WiredChartIndicator, WiredIndicatorResult>>(
        'chart indicators',
      );

  /// Immutable data snapshot used by the scene.
  final List<WiredChartCandle> candles;

  /// Instrument identity and axis precision.
  final WiredChartInstrument instrument;

  /// Horizontal scale in logical pixels relative to [priceRect].
  final WiredChartViewport viewport;

  /// Price drawing bounds, excluding axes.
  final Rect priceRect;

  /// Bounds of each configured lower pane.
  final List<Rect> paneRects;

  /// Exact price conversion shared by rendering and gestures.
  final WiredChartPriceTransform transform;

  /// Price drawing representation.
  final WiredPriceSeries series;

  /// Vertical price scale policy.
  final WiredChartPriceScale scale;

  /// Palette and hand-drawn settings.
  final WiredChartStyle style;

  /// Indicators overlaid on the main price pane.
  final List<WiredChartIndicator> overlays;

  /// Lower pane configuration.
  final List<WiredChartPane> panes;

  /// Drawings anchored in time and price coordinates.
  final List<WiredChartAnnotation> annotations;

  /// Typography for axes and drawing labels.
  final TextStyle textStyle;

  /// Reader text scaling applied to axes and drawing labels.
  final TextScaler textScaler;

  /// Bottom edge of the lowest pane, directly above the time axis.
  double get plotBottom =>
      paneRects.isEmpty ? priceRect.bottom : paneRects.last.bottom;

  /// Number of time labels, and of vertical grid intervals, across the plot.
  ///
  /// Each interval is at least 105 logical pixels and wide enough for the
  /// longest time label at the current font and text scale.
  late final int timeTickCount = math.max(
    1,
    (priceRect.width /
            math.max(
              105,
              _measure(
                    '00/00 00:00',
                    textStyle.copyWith(fontSize: _timeFontSize),
                    textScaler,
                  ).width +
                  16,
            ))
        .floor(),
  );

  /// Indicator results cached for this immutable snapshot.
  final Map<WiredChartIndicator, WiredIndicatorResult> results;

  /// First potentially visible candle index.
  final int start;

  /// Exclusive end of the visible candle range.
  final int end;

  /// Overall chart size, including axes.
  final Size size;

  /// Converts a candle index to a chart-relative horizontal position.
  double xForIndex(double index) => priceRect.left + viewport.xForIndex(index);

  /// Interpolates a timestamp across actual candle intervals, including gaps.
  double xForTime(DateTime time) {
    if (candles.isEmpty) return priceRect.left;

    if (candles.length == 1) return xForIndex(0);
    var lo = 0;
    var hi = candles.length - 1;
    final target = time.microsecondsSinceEpoch;

    while (lo + 1 < hi) {
      final mid = (lo + hi) ~/ 2;

      if (candles[mid].time.microsecondsSinceEpoch <= target) {
        lo = mid;
      } else {
        hi = mid;
      }
    }

    final a = candles[lo].time.microsecondsSinceEpoch;
    final b = candles[lo + 1].time.microsecondsSinceEpoch;

    return xForIndex(lo + (target - a) / (b - a));
  }

  /// Converts a chart-relative horizontal position to an interpolated UTC time.
  DateTime timeForX(double x) {
    if (candles.isEmpty) {
      return DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    }

    if (candles.length == 1) return candles.first.time;
    final index =
        (x - priceRect.left) / priceRect.width * viewport.visibleCount +
        viewport.firstVisible -
        0.5;
    final base = index.floor().clamp(0, candles.length - 2);

    final a = candles[base].time.microsecondsSinceEpoch;
    final b = candles[base + 1].time.microsecondsSinceEpoch;
    return DateTime.fromMicrosecondsSinceEpoch(
      a + ((b - a) * (index - base)).round(),
      isUtc: true,
    );
  }

  /// Converts a vertical chart position to an exact decimal approximation.
  WiredChartDecimal priceForY(double y) {
    if (!y.isFinite) throw ArgumentError.value(y, 'y', 'Must be finite');

    return transform.priceForY(y.clamp(transform.top, transform.bottom));
  }

  /// Converts an exact source price to its chart-relative position.
  double yForPrice(WiredChartDecimal price) => transform.yForPrice(price);

  /// Converts a finite floating-point price (such as an overlay indicator
  /// value) to its chart-relative vertical position without decimal parsing.
  double yForDouble(double value) => transform.yForDouble(value);

  /// Finds the candle slot under [x], or null outside the available plot data.
  int? indexForX(double x) {
    if (x < priceRect.left || x > priceRect.right) return null;
    final index =
        ((x - priceRect.left) / priceRect.width * viewport.visibleCount +
                viewport.firstVisible)
            .floor();

    return index < 0 || index >= candles.length ? null : index;
  }

  /// Converts a persisted annotation anchor into chart-relative pixels.
  Offset positionForAnchor(WiredChartAnchor anchor) =>
      Offset(xForTime(anchor.time), yForPrice(anchor.price));
}

/// Draws price series, axes, indicator panes, and persisted annotations.
///
/// Decorative paths never change an OHLC boundary. Text and grids remain crisp.
/// Pointer inspection and selected drawing handles are painted by the widget.
final class ChartPainter extends CustomPainter {
  /// Creates a painter for an immutable [scene].
  ChartPainter(this.scene);

  /// Layout, data, and presentation being painted.
  final ChartScene scene;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = scene.style.background,
    );

    if (size.width < 24 || size.height < 24) return;
    _grid(canvas);
    canvas
      ..save()
      ..clipRect(scene.priceRect);

    if (scene.candles.isNotEmpty) {
      switch (scene.series) {
        case WiredPriceSeries.candlesticks:
          _candles(canvas);
        case WiredPriceSeries.bars:
          _bars(canvas);
        case WiredPriceSeries.line:
        case WiredPriceSeries.area:
          _priceLine(canvas);
      }

      var colorIndex = 0;

      for (final indicator in scene.overlays) {
        final result = scene.results[indicator]!;

        for (final line in result.lines) {
          _indicatorLine(
            canvas,
            line.values,
            scene.style.indicatorColor(colorIndex++),
            (value) {
              if (scene.scale == WiredChartPriceScale.logarithmic &&
                  value <= 0) {
                return null;
              }
              return scene.yForDouble(value);
            },
          );
        }
      }

      for (final annotation in scene.annotations) {
        _annotation(canvas, annotation);
      }
    }

    canvas.restore();

    for (var index = 0; index < scene.panes.length; index++) {
      _pane(canvas, index);
    }

    _axes(canvas);

    if (scene.candles.isEmpty) {
      _text(
        canvas,
        'No market data',
        scene.priceRect.center,
        maxWidth: scene.priceRect.width,
        align: Alignment.center,
      );
    }
  }

  void _grid(Canvas canvas) {
    final paint = Paint()
      ..color = scene.style.grid
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;
    final path = Path();

    for (var step = 0; step <= 4; step++) {
      final y =
          scene.transform.top +
          (scene.transform.bottom - scene.transform.top) * step / 4;
      path
        ..moveTo(scene.priceRect.left, y)
        ..lineTo(scene.priceRect.right, y);
    }

    final bottom = scene.plotBottom;
    final count = scene.timeTickCount;

    for (var step = 0; step <= count; step++) {
      final x = scene.priceRect.left + scene.priceRect.width * step / count;
      path
        ..moveTo(x, scene.priceRect.top)
        ..lineTo(x, bottom);
    }

    canvas.drawPath(path, paint);
  }

  void _bars(Canvas canvas) {
    final style = scene.style;
    final slotWidth = scene.priceRect.width / scene.viewport.visibleCount;
    final risePath = Path();
    final fallPath = Path();

    for (final candle in scene._buckets) {
      final x = scene.xForIndex(candle.centerIndex);
      final halfWidth =
          math.max(
            0.8,
            math.min(22, slotWidth * (candle.end - candle.start) * 0.68),
          ) *
          0.5;
      final open = scene.yForPrice(candle.open);
      final close = scene.yForPrice(candle.close);
      final high = scene.yForPrice(candle.high);
      final low = scene.yForPrice(candle.low);
      (candle.isBullish ? risePath : fallPath)
        ..moveTo(x, high)
        ..lineTo(x, low)
        ..moveTo(x - halfWidth, open)
        ..lineTo(x, open)
        ..moveTo(x, close)
        ..lineTo(x + halfWidth, close);
    }

    final ink = Paint()
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    canvas
      ..drawPath(risePath, ink..color = style.rise)
      ..drawPath(fallPath, ink..color = style.fall);
  }

  void _candles(Canvas canvas) {
    final style = scene.style;
    final handDrawn = style.handDrawn;
    final slotWidth = scene.priceRect.width / scene.viewport.visibleCount;
    final instrumentId = scene.instrument.id;
    final candles = scene.candles;

    final riseWicks = Path();
    final fallWicks = Path();
    final bgBodies = Path();
    final riseWashBodies = Path();
    final fallWashBodies = Path();
    final fallSolidBodies = Path();
    final riseOutlines = Path();
    final fallOutlines = Path();
    final riseHatches = Path();
    var hasHatches = false;
    final inked = scene._inked;

    for (final candle in scene._buckets) {
      final x = scene.xForIndex(candle.centerIndex);
      final width = math.max(
        0.8,
        math.min(22, slotWidth * (candle.end - candle.start) * 0.68),
      );
      final halfWidth = width * 0.5;
      final open = scene.yForPrice(candle.open);
      final close = scene.yForPrice(candle.close);
      final high = scene.yForPrice(candle.high);
      final low = scene.yForPrice(candle.low);
      final bullish = candle.isBullish;

      (bullish ? riseWicks : fallWicks)
        ..moveTo(x, high)
        ..lineTo(x, low);

      final top = math.min(open, close);
      final bottom = math.max(open, close);
      final left = x - halfWidth;
      final right = x + halfWidth;

      if (bottom == top) {
        (bullish ? riseOutlines : fallOutlines)
          ..moveTo(left, top)
          ..lineTo(right, top);
        continue;
      }

      final body = Rect.fromLTRB(left, top, right, bottom);
      bgBodies.addRect(body);
      (bullish ? riseWashBodies : fallWashBodies).addRect(body);

      final seed = _seed(
        instrumentId,
        candles[candle.start].time.microsecondsSinceEpoch,
      );

      // Direction never rests on hue alone: a falling body is filled in
      // solid, the way a trader's pen does, and a rising one stays open,
      // shaded with hatching.
      if (!bullish) {
        fallSolidBodies.addRect(body);
      } else if (handDrawn && width >= 4 && body.height >= 3) {
        _addHatch(riseHatches, body, seed);
        hasHatches = true;
      }

      // Only the side interiors wander. All four corners, price boundaries, and
      // wick endpoints retain exactly the same coordinates as crisp rendering.
      final outline = (bullish ? riseOutlines : fallOutlines)
        ..moveTo(left, top)
        ..lineTo(right, top)
        ..moveTo(left, bottom)
        ..lineTo(right, bottom);
      _addSide(outline, left, top, bottom, seed);
      _addSide(outline, right, top, bottom, seed + 1);
    }

    final strokePaint = Paint()
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    final fillPaint = Paint()..style = PaintingStyle.fill;
    final washAlpha = handDrawn ? 0.10 : 0.24;

    canvas
      ..drawPath(riseWicks, strokePaint..color = inked?.outline ?? style.rise)
      ..drawPath(fallWicks, strokePaint..color = inked?.outline ?? style.fall)
      ..drawPath(bgBodies, fillPaint..color = style.background)
      ..drawPath(
        riseWashBodies,
        fillPaint
          ..color = inked?.rise ?? style.rise.withValues(alpha: washAlpha),
      )
      ..drawPath(
        fallWashBodies,
        fillPaint..color = style.fall.withValues(alpha: washAlpha),
      )
      ..drawPath(
        fallSolidBodies,
        fillPaint..color = inked?.fall ?? style.fall.withValues(alpha: 0.85),
      );

    if (hasHatches) {
      canvas.drawPath(
        riseHatches,
        Paint()
          ..color = (inked?.outline ?? style.rise).withValues(
            alpha: inked == null ? 0.64 : 0.7,
          )
          ..strokeWidth = inked == null ? 0.65 : 1.2
          ..style = PaintingStyle.stroke,
      );
    }

    canvas
      ..drawPath(
        riseOutlines,
        strokePaint..color = inked?.outline ?? style.rise,
      )
      ..drawPath(
        fallOutlines,
        strokePaint..color = inked?.outline ?? style.fall,
      );
  }

  void _addSide(Path path, double x, double top, double bottom, int seed) {
    final height = bottom - top;
    if (!scene.style.handDrawn || height < 3) {
      path
        ..moveTo(x, top)
        ..lineTo(x, bottom);
      return;
    }

    final amount = scene.style.roughness * ((seed % 101) / 50 - 1);
    path
      ..moveTo(x, top)
      ..cubicTo(
        x + amount,
        top + height / 3,
        x - amount,
        top + height * 2 / 3,
        x,
        bottom,
      );
  }

  void _addHatch(Path path, Rect rect, int seed) {
    // Closed-form -45 degree diagonal lines with perpendicular spacing 4.5px
    // (intercept x + y steps by 4.5 * sqrt(2)). Clamping the quadratic control
    // point x within [0, width] keeps the entire curve inside the convex hull
    // of [rect] without per-candle save/clipRect/translate/restore calls.
    const step = 4.5 * math.sqrt2;
    final left = rect.left;
    final top = rect.top;
    final width = rect.width;
    final height = rect.height;
    final maxIntercept = width + height;
    final roughness = scene.style.roughness;
    var index = 1;

    for (var d = step; d < maxIntercept; d += step, index++) {
      final x0 = d > height ? d - height : 0.0;
      final y0 = d - x0;
      final x1 = d < width ? d : width;
      final y1 = d - x1;
      final drift = roughness * (((seed + index * 29) % 101) / 50 - 1);
      final controlX = ((x0 + x1) * 0.5 + drift).clamp(0.0, width);
      path
        ..moveTo(left + x0, top + y0)
        ..quadraticBezierTo(
          left + controlX,
          top + (y0 + y1) * 0.5,
          left + x1,
          top + y1,
        );
    }
  }

  void _priceLine(Canvas canvas) {
    final path = Path();
    final indices = scene._priceIndices;

    if (indices.isEmpty) return;
    final start = indices.first;
    final first = Offset(
      scene.xForIndex(start.toDouble()),
      scene.yForPrice(scene.candles[start].close),
    );
    path.moveTo(first.dx, first.dy);

    for (final index in indices.skip(1)) {
      path.lineTo(
        scene.xForIndex(index.toDouble()),
        scene.yForPrice(scene.candles[index].close),
      );
    }

    if (scene.series == WiredPriceSeries.area) {
      final fill = Path.from(path)
        ..lineTo(
          scene.xForIndex(indices.last.toDouble()),
          scene.priceRect.bottom,
        )
        ..lineTo(first.dx, scene.priceRect.bottom)
        ..close();
      canvas.drawPath(
        fill,
        Paint()..color = scene.style.rise.withValues(alpha: 0.13),
      );
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = scene.style.rise
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
  }

  void _indicatorLine(
    Canvas canvas,
    List<double?> values,
    Color color,
    double? Function(double) yForValue,
  ) {
    final path = Path();
    var connected = false;
    for (final index in [
      if (scene.start > 0 && scene.start <= values.length) scene.start - 1,
      ...scene.sampledValueIndices(values),
      if (scene.end >= 0 && scene.end < values.length) scene.end,
    ]) {
      final value = values[index];
      final y = value == null || !value.isFinite ? null : yForValue(value);

      if (y == null || !y.isFinite) {
        connected = false;
        continue;
      }

      final x = scene.xForIndex(index.toDouble());

      if (connected) {
        path.lineTo(x, y);
      } else {
        path.moveTo(x, y);
        connected = true;
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        // A hand-drawn chart inks its indicators at pen weight.
        ..strokeWidth = scene.style.handDrawn ? 2.2 : 1.35
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _pane(Canvas canvas, int index) {
    final pane = scene.panes[index];
    final rect = scene.paneRects[index];
    String title;
    String upperLabel;
    String lowerLabel;
    canvas
      ..drawLine(
        rect.topLeft,
        rect.topRight,
        Paint()
          ..color = scene.style.grid
          ..strokeWidth = 0.8,
      )
      ..save()
      ..clipRect(rect);
    // Keep the pane title above the plotted values, at any text scale.
    final labelHeight = _measure(
      '0',
      scene.textStyle.copyWith(fontSize: _paneFontSize),
      scene.textScaler,
    ).height;
    final content = Rect.fromLTRB(
      rect.left,
      rect.top + math.min(labelHeight + 6, rect.height * 0.35),
      rect.right,
      rect.bottom - math.min(5, rect.height * 0.1),
    );

    switch (pane) {
      case WiredVolumePane():
        final maximum = _volume(canvas, content);
        upperLabel = compactChartNumber(maximum.toDouble());
        lowerLabel = '0';
        title = scene.visibleBucketCount < scene.end - scene.start
            ? 'Volume · peak'
            : 'Volume';
      case WiredIndicatorPane():
        final result = scene.results[pane.indicator]!;
        final samples = <double>[
          for (final line in result.lines)
            for (final i in scene.sampledValueIndices(line.values))
              if (line.values[i] case final double value when value.isFinite)
                value,
          if (result.histogram case final histogram?)
            for (final i in scene.sampledValueIndices(histogram))
              if (histogram[i] case final double value when value.isFinite)
                value,
        ];
        var min = samples.isEmpty ? 0.0 : samples.reduce(math.min);
        var max = samples.isEmpty ? 1.0 : samples.reduce(math.max);

        if (result.histogram != null) {
          min = math.min(0, min);
          max = math.max(0, max);
        }

        upperLabel = compactChartNumber(max);
        lowerLabel = compactChartNumber(min);
        final magnitude = math.max(min.abs(), max.abs());
        final normalizedMin = magnitude == 0 ? 0.0 : min / magnitude;
        final normalizedMax = magnitude == 0 ? 0.0 : max / magnitude;
        double yForValue(double value) {
          if (min == max) return content.center.dy;
          final fraction =
              (value / magnitude - normalizedMin) /
              (normalizedMax - normalizedMin);
          return content.bottom - content.height * (0.08 + fraction * 0.84);
        }

        if (result.histogram case final histogram?) {
          final halfWidth =
              math.max(
                0.8,
                math.min(22, rect.width / scene.viewport.visibleCount * 0.68),
              ) *
              0.5;
          final zero = yForValue(0);
          final riseHist = Path();
          final fallHist = Path();

          for (final i in scene.sampledValueIndices(histogram)) {
            final value = histogram[i];

            if (value == null || !value.isFinite) continue;
            final x = scene.xForIndex(i.toDouble());
            final y = yForValue(value);
            (value >= 0 ? riseHist : fallHist).addRect(
              Rect.fromLTRB(
                x - halfWidth,
                math.min(y, zero),
                x + halfWidth,
                math.max(y, zero),
              ),
            );
          }

          final fillPaint = Paint()..style = PaintingStyle.fill;
          canvas
            ..drawPath(
              riseHist,
              fillPaint..color = scene.style.rise.withValues(alpha: 0.8),
            )
            ..drawPath(
              fallHist,
              fillPaint..color = scene.style.fall.withValues(alpha: 0.8),
            );
        }

        for (var line = 0; line < result.lines.length; line++) {
          _indicatorLine(
            canvas,
            result.lines[line].values,
            scene.style.indicatorColor(line),
            yForValue,
          );
        }

        title = pane.indicator.label;
    }

    // A pane shorter than its title stays untitled rather than letting the
    // title spill into the pane below.
    if (rect.height >= labelHeight + 4) {
      _text(
        canvas,
        title,
        rect.topLeft + const Offset(4, 3),
        fontSize: _paneFontSize,
        maxWidth: math.max(0, rect.width - 8),
      );
    }

    canvas.restore();

    // Both scale labels need their own line; a pane too short for two is
    // left unlabelled rather than drawing one over the other.
    if (scene.size.width >= 180 &&
        scene.size.height >= 80 &&
        rect.bottom - 1 - content.top >= labelHeight * 2 + 2) {
      final maxWidth = math.max<double>(
        0,
        scene.size.width - rect.right - _labelGap - _labelEdge,
      );
      _text(
        canvas,
        upperLabel,
        Offset(rect.right + _labelGap, content.top),
        fontSize: _paneFontSize,
        maxWidth: maxWidth,
      );
      _text(
        canvas,
        lowerLabel,
        Offset(rect.right + _labelGap, rect.bottom - 1),
        fontSize: _paneFontSize,
        maxWidth: maxWidth,
        align: Alignment.bottomLeft,
      );
    }
  }

  WiredChartDecimal _volume(Canvas canvas, Rect rect) {
    var maximum = WiredChartDecimal.zero;

    for (final bucket in scene._buckets) {
      if (bucket.peakVolume > maximum) {
        maximum = bucket.peakVolume;
      }
    }

    if (maximum.isZero) return maximum;

    final style = scene.style;
    final handDrawn = style.handDrawn;
    final slotWidth = rect.width / scene.viewport.visibleCount;
    final instrumentId = scene.instrument.id;
    final candles = scene.candles;

    final risePlain = Path();
    final fallPlain = Path();
    final riseWash = Path();
    final fallSolid = Path();
    final riseOutlines = Path();
    final fallOutlines = Path();
    final riseHatches = Path();
    var hasHatches = false;
    final inked = scene._inked;

    for (final candle in scene._buckets) {
      final width = math.max<double>(
        0.8,
        math.min(22, slotWidth * (candle.end - candle.start) * 0.68),
      );
      final halfWidth = width * 0.5;
      final x = scene.xForIndex(candle.centerIndex);

      final y = rect.bottom - candle.peakVolume.ratio(maximum) * rect.height;
      final bar = Rect.fromLTRB(
        x - halfWidth,
        y,
        x + halfWidth,
        rect.bottom,
      );
      final bullish = candle.isBullish;
      if (!handDrawn || width < 4 || bar.height < 3) {
        (bullish ? risePlain : fallPlain).addRect(bar);
        continue;
      }
      // Drawn like a candle body: a light wash, pen hatching, and sides
      // that wander a little, so the bars read as inked, not ruled.
      final seed = _seed(
        instrumentId,
        candles[candle.start].time.microsecondsSinceEpoch,
      );
      // Filled when falling and hatched when rising, like the candles.
      if (bullish) {
        riseWash.addRect(bar);
        _addHatch(riseHatches, bar, seed);
        hasHatches = true;
      } else {
        fallSolid.addRect(bar);
      }
      final outline = (bullish ? riseOutlines : fallOutlines)
        ..moveTo(bar.left, bar.top)
        ..lineTo(bar.right, bar.top);
      _addSide(outline, bar.left, bar.top, bar.bottom, seed);
      _addSide(outline, bar.right, bar.top, bar.bottom, seed + 1);
    }

    final fillPaint = Paint()..style = PaintingStyle.fill;
    canvas
      ..drawPath(
        risePlain,
        fillPaint..color = style.rise.withValues(alpha: 0.8),
      )
      ..drawPath(
        fallPlain,
        fillPaint..color = style.fall.withValues(alpha: 0.8),
      )
      ..drawPath(
        riseWash,
        fillPaint
          ..color =
              inked?.rise.withValues(alpha: 0.85) ??
              style.rise.withValues(alpha: 0.35),
      )
      ..drawPath(
        fallSolid,
        // Lighter than a candle body: the bars are far bigger, and at full
        // strength they would shout over the prices.
        fillPaint
          ..color =
              inked?.fall.withValues(alpha: 0.85) ??
              style.fall.withValues(alpha: 0.5),
      );

    if (hasHatches) {
      canvas.drawPath(
        riseHatches,
        Paint()
          ..color = (inked?.outline ?? style.rise).withValues(
            alpha: inked == null ? 0.64 : 0.55,
          )
          ..strokeWidth = inked == null ? 0.65 : 1.2
          ..style = PaintingStyle.stroke,
      );
    }

    if (handDrawn) {
      final strokePaint = Paint()
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke;
      // The bars stand on one line of the pen, which leaves zero where it is.
      if (inked != null) {
        final base = Path()
          ..moveTo(rect.left, rect.bottom)
          ..cubicTo(
            rect.left + rect.width / 3,
            rect.bottom - style.roughness * .6,
            rect.left + rect.width * 2 / 3,
            rect.bottom + style.roughness * .6,
            rect.right,
            rect.bottom,
          );
        canvas.drawPath(base, strokePaint..color = inked.outline);
      }
      canvas
        ..drawPath(
          riseOutlines,
          strokePaint..color = inked?.outline ?? style.rise,
        )
        ..drawPath(
          fallOutlines,
          strokePaint..color = inked?.outline ?? style.fall,
        );
    }

    return maximum;
  }

  void _annotation(Canvas canvas, WiredChartAnnotation annotation) {
    // A saved drawing can leave the valid domain after switching price scales.
    // It stays in the document and becomes visible again on a linear scale.
    if (scene.scale == WiredChartPriceScale.logarithmic &&
        annotation.anchors.any(
          (anchor) => anchor.price <= WiredChartDecimal.zero,
        )) {
      return;
    }
    final points = annotation.anchors.map(scene.positionForAnchor).toList();

    if (points.any((point) => !point.dx.isFinite || !point.dy.isFinite)) return;
    final ink = Paint()
      ..color = scene.style.foreground.withValues(alpha: 0.82)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    switch (annotation) {
      case WiredChartTrendLine():
        canvas.drawLine(points[0], points[1], ink);
      case WiredChartHorizontalLine():
        canvas.drawLine(
          Offset(scene.priceRect.left, points[0].dy),
          Offset(scene.priceRect.right, points[0].dy),
          ink,
        );
      case WiredChartRectangle():
        final rect = Rect.fromPoints(points[0], points[1]);
        canvas
          ..drawRect(
            rect,
            Paint()..color = scene.style.foreground.withValues(alpha: 0.035),
          )
          ..drawRect(rect, ink);
      case WiredChartText():
        break;
      case WiredChartFibonacci():
        final left = math.min(points[0].dx, points[1].dx);
        final right = math.max(points[0].dx, points[1].dx);

        for (final level in WiredChartFibonacci.levels) {
          final price = annotation.anchors[0].price.interpolate(
            annotation.anchors[1].price,
            level,
          );
          final y = scene.yForPrice(price);
          canvas.drawLine(
            Offset(left, y),
            Offset(right, y),
            ink..color = scene.style.foreground.withValues(alpha: 0.45),
          );
          _text(
            canvas,
            '${(level * 100).toStringAsFixed(1)}%',
            Offset(left + 3, y - 1),
            fontSize: _paneFontSize,
            align: Alignment.bottomLeft,
          );
        }
    }

    if (annotation.label.isNotEmpty) {
      _text(
        canvas,
        annotation.label,
        points[0] + const Offset(4, -2),
        align: Alignment.bottomLeft,
      );
    }
  }

  void _axes(Canvas canvas) {
    if (scene.size.width < 180 || scene.size.height < 80) return;
    final labelHeight = _measure('0', scene.textStyle, scene.textScaler).height;
    final spacing = (scene.transform.bottom - scene.transform.top) / 4;
    final labelWidth = math.max<double>(
      0,
      scene.size.width - scene.priceRect.right - _labelGap - _labelEdge,
    );
    // Thin out the five price ticks until neighbouring labels have room.
    var stride = 1;

    while (stride < 4 && spacing * stride < labelHeight + 2) {
      stride *= 2;
    }

    final centreOnly =
        scene.transform.min == scene.transform.max ||
        spacing * stride < labelHeight + 2;

    for (var step = 0; step <= 4; step++) {
      if (centreOnly ? step != 2 : step % stride != 0) continue;
      final y = scene.transform.top + spacing * step;
      final price = scene.priceForY(y);
      final label = scene.scale == WiredChartPriceScale.percentage
          ? _formatPercentage(scene.transform.valueForPrice(price))
          : _formatPrice(price, scene.instrument.priceDecimals);

      _text(
        canvas,
        label,
        Offset(scene.priceRect.right + _labelGap, y),
        maxWidth: labelWidth,
        align: Alignment.centerLeft,
      );
    }

    if (scene.candles.isEmpty) return;
    final count = scene.timeTickCount;
    final bottom = scene.plotBottom;
    final interval = scene.candles.length < 2
        ? Duration.zero
        : scene.candles.last.time.difference(scene.candles.first.time) ~/
              (scene.candles.length - 1);
    final firstTime = scene.timeForX(scene.priceRect.left);
    final lastTime = scene.timeForX(scene.priceRect.right);
    final crossesDay =
        firstTime.year != lastTime.year ||
        firstTime.month != lastTime.month ||
        firstTime.day != lastTime.day;
    final slot = scene.priceRect.width / count;

    String label(DateTime time) {
      final date =
          '${time.day.toString().padLeft(2, '0')}/${time.month.toString().padLeft(2, '0')}';
      final clock =
          '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
      return interval.inHours >= 24
          ? date
          : crossesDay
          ? '$date $clock'
          : clock;
    }

    final style = scene.textStyle.copyWith(fontSize: _timeFontSize);
    final ends = [label(firstTime), label(lastTime)];
    // One time in the middle of a narrow plot says nothing about how long the
    // plot spans, so it names both ends instead while there is room to.
    if (count == 1 &&
        ends.fold<double>(
              16,
              (width, end) =>
                  width + _measure(end, style, scene.textScaler).width,
            ) <=
            scene.priceRect.width) {
      for (final (i, end) in ends.indexed) {
        _text(
          canvas,
          end,
          Offset(
            i == 0 ? scene.priceRect.left : scene.priceRect.right,
            bottom + 8,
          ),
          fontSize: _timeFontSize,
          align: i == 0 ? Alignment.topLeft : Alignment.topRight,
        );
      }
    } else {
      for (var step = 0; step < count; step++) {
        final x = scene.priceRect.left + slot * (step + 0.5);
        _text(
          canvas,
          label(scene.timeForX(x)),
          Offset(x, bottom + 8),
          fontSize: _timeFontSize,
          maxWidth: slot,
          align: Alignment.topCenter,
        );
      }
    }

    _text(
      canvas,
      'UTC',
      Offset(scene.priceRect.right + _labelGap, bottom + 8),
      fontSize: _timeFontSize,
      maxWidth: labelWidth,
    );
  }

  /// Paints one line of label text with [align] of its box at [position].
  void _text(
    Canvas canvas,
    String text,
    Offset position, {
    double? fontSize,
    double maxWidth = double.infinity,
    Alignment align = Alignment.topLeft,
  }) {
    final style = scene.textStyle.copyWith(
      color: scene.style.foreground,
      fontSize: fontSize,
    );
    final painter = _cachedTextPainter(text, style, scene.textScaler, maxWidth);
    painter.paint(canvas, position - align.alongSize(painter.size));
  }

  static int _seed(String instrument, int timestamp) {
    var seed = timestamp % 2147483647;

    for (final unit in instrument.codeUnits) {
      seed = (seed * 31 + unit) % 2147483647;
    }

    return seed;
  }

  @override
  bool shouldRepaint(ChartPainter oldDelegate) =>
      !identical(scene, oldDelegate.scene);
}

/// Lower-pane title and scale label size before text scaling.
const double _paneFontSize = 13;

/// Time axis label size before text scaling.
const double _timeFontSize = 14;

/// Gap between the plot's right edge and its axis labels.
const double _labelGap = 7;

/// The paper a price label keeps between itself and the chart's end edge, so a
/// frame drawn around the chart never crowds it.
const double _labelEdge = 8;

const int _textSizeCacheLimit = 256;
final _textSizeCache = <(String, TextStyle, TextScaler), Size>{};

const int _textPainterCacheLimit = 128;
final _textPainterCache =
    <(String, TextStyle, TextScaler, double), TextPainter>{};

TextPainter _cachedTextPainter(
  String text,
  TextStyle style,
  TextScaler textScaler,
  double maxWidth,
) {
  final key = (text, style, textScaler, maxWidth);
  final cached = _textPainterCache.remove(key);
  if (cached != null) {
    _textPainterCache[key] = cached;
    return cached;
  }

  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    textScaler: textScaler,
    maxLines: 1,
    ellipsis: '…',
  )..layout(maxWidth: maxWidth);

  _textPainterCache[key] = painter;
  if (_textPainterCache.length > _textPainterCacheLimit) {
    final oldestKey = _textPainterCache.keys.first;
    _textPainterCache.remove(oldestKey)?.dispose();
  }

  return painter;
}

/// Measures one line of [text] as the painter would lay it out.
Size _measure(String text, TextStyle style, TextScaler textScaler) {
  final key = (text, style, textScaler);
  final cached = _textSizeCache.remove(key);
  if (cached != null) {
    _textSizeCache[key] = cached;
    return cached;
  }

  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    textScaler: textScaler,
    maxLines: 1,
  )..layout();
  final size = painter.size;
  painter.dispose();

  _textSizeCache[key] = size;
  if (_textSizeCache.length > _textSizeCacheLimit) {
    _textSizeCache.remove(_textSizeCache.keys.first);
  }

  return size;
}

/// Formats a price axis value to the instrument's decimals, switching to
/// four significant digits in scientific notation when that would be long.
String _formatPrice(WiredChartDecimal price, int decimals) {
  final fixed = price.toStringAsFixed(decimals);

  if (fixed.length <= 11) return fixed;
  final digits = price.coefficient.abs().toString();
  final significant = digits.padRight(4, '0').substring(0, 4);
  final exponent = digits.length - price.scale - 1;

  return '${price.isNegative ? '-' : ''}${significant[0]}.${significant.substring(1)}e$exponent';
}

String _formatPercentage(double value) => '${value.toStringAsFixed(2)}%';

/// Formats a pane scale value in at most about seven characters, so it fits
/// the gutter reserved for it.
@visibleForTesting
String compactChartNumber(double value) {
  if (!value.isFinite) return '—';

  final magnitude = value.abs();

  if (magnitude >= 999.95e12) return value.toStringAsExponential(1);

  // Round before choosing the unit so 999,999 reads 1.0M rather than 1000.0k.
  for (final (unit, suffix) in const [
    (1e12, 'T'),
    (1e9, 'B'),
    (1e6, 'M'),
    (1e3, 'k'),
  ]) {
    final floor = unit == 1e3 ? 999.5 : unit * 0.99995;
    if (magnitude >= floor) {
      return '${(value / unit).toStringAsFixed(1)}$suffix';
    }
  }

  if (value != 0 && magnitude < 0.0001) return value.toStringAsExponential(1);
  if (value != 0 && magnitude < 0.01) return value.toStringAsFixed(4);
  // Three figures are as many as an axis label needs.
  return value.toStringAsFixed(magnitude >= 100 ? 0 : 2);
}

// Cache aligned power-of-two intervals, so panning normally only scans new
// edge intervals. Each immutable snapshot owns bounded weakly-held caches.
const _bucketCacheLimit = 8192;
final _candleBucketCache = Expando<LinkedHashMap<(int, int), _CandleBucket>>();
final _valueBucketCache = Expando<LinkedHashMap<(int, int), List<int>>>();

int _bucketSpan(int start, int end, double width) {
  if (start >= end) return 1;
  var span = 1;
  final limit = math.max(1, width);
  final count = end - start;

  while (count / span > limit) {
    span *= 2;
  }

  return span;
}

List<_CandleBucket> _visibleBuckets(
  List<WiredChartCandle> candles,
  int start,
  int end,
  int span,
) {
  if (start >= end) return const [];

  if (span == 1) {
    return List<_CandleBucket>.generate(
      end - start,
      (offset) => _CandleBucket.single(candles[start + offset], start + offset),
      growable: false,
    );
  }

  final cache = _candleBucketCache[candles] ??= LinkedHashMap();
  final buckets = <_CandleBucket>[];

  for (var index = start; index < end;) {
    final next = math.min(end, (index ~/ span + 1) * span);
    final key = (index, next);
    final bucket =
        cache.remove(key) ?? _CandleBucket.read(candles, index, next);

    cache[key] = bucket;
    if (cache.length > _bucketCacheLimit) cache.remove(cache.keys.first);

    buckets.add(bucket);
    index = next;
  }

  return buckets;
}

List<int> _valueIndices(List<double?> values, List<_CandleBucket> buckets) {
  if (buckets.isEmpty) return const [];
  if (buckets.first.end - buckets.first.start == 1 &&
      buckets.last.end - buckets.last.start == 1 &&
      buckets.length == buckets.last.end - buckets.first.start) {
    final start = buckets.first.start;
    final stop = math.min(buckets.last.end, values.length);
    if (start >= stop) return const [];
    return List<int>.generate(stop - start, (i) => start + i, growable: false);
  }

  final cache = _valueBucketCache[values] ??= LinkedHashMap();
  final indices = <int>[];

  for (final bucket in buckets) {
    final start = bucket.start;
    final end = math.min(bucket.end, values.length);

    if (start >= end) continue;

    if (end - start == 1) {
      indices.add(start);

      continue;
    }

    final key = (start, end);
    var summary = cache.remove(key);

    if (summary == null) {
      int? minimum;
      int? maximum;

      for (var index = start; index < end; index++) {
        final value = values[index];

        if (value == null) continue;

        if (minimum == null || value < values[minimum]!) minimum = index;

        if (maximum == null || value > values[maximum]!) maximum = index;
      }

      summary = {start, end - 1, ?minimum, ?maximum}.toList()..sort();
    }

    cache[key] = summary;

    if (cache.length > _bucketCacheLimit) cache.remove(cache.keys.first);
    indices.addAll(summary);
  }

  return indices;
}

final class _CandleBucket {
  _CandleBucket(
    this.start,
    this.end,
    this.open,
    this.close,
    this.high,
    this.low,
    this.peakVolume,
    this.priceIndices,
  );

  factory _CandleBucket.single(WiredChartCandle candle, int index) =>
      _CandleBucket(
        index,
        index + 1,
        candle.open,
        candle.close,
        candle.high,
        candle.low,
        candle.volume,
        <int>[index],
      );

  factory _CandleBucket.read(
    List<WiredChartCandle> candles,
    int start,
    int end,
  ) {
    if (end - start == 1) {
      return _CandleBucket.single(candles[start], start);
    }
    var high = candles[start].high;
    var low = candles[start].low;
    var volume = candles[start].volume;
    var minimumClose = start;
    var maximumClose = start;

    for (var index = start + 1; index < end; index++) {
      final candle = candles[index];

      if (candle.high > high) high = candle.high;

      if (candle.low < low) low = candle.low;

      if (candle.volume > volume) volume = candle.volume;

      if (candle.close < candles[minimumClose].close) minimumClose = index;

      if (candle.close > candles[maximumClose].close) maximumClose = index;
    }
    return _CandleBucket(
      start,
      end,
      candles[start].open,
      candles[end - 1].close,
      high,
      low,
      volume,
      {start, end - 1, minimumClose, maximumClose}.toList()..sort(),
    );
  }

  final int start;
  final int end;
  final WiredChartDecimal open;
  final WiredChartDecimal close;
  final WiredChartDecimal high;
  final WiredChartDecimal low;
  final WiredChartDecimal peakVolume;
  final List<int> priceIndices;
  bool get isBullish => close >= open;
  double get centerIndex => (start + end - 1) / 2;
}

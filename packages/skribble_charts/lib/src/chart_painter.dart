import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:skribble_charts/src/chart_annotations.dart';
import 'package:skribble_charts/src/chart_data.dart';
import 'package:skribble_charts/src/chart_geometry.dart';
import 'package:skribble_charts/src/chart_indicators.dart';
import 'package:skribble_charts/src/chart_ink.dart';
import 'package:skribble_charts/src/chart_theme.dart';
import 'package:skribble_charts/src/chart_ticks.dart';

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
  /// gutters grow to fit the measured labels. [showLatestPrice] marks the last
  /// close across the plot and on the price axis.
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
    bool showLatestPrice = false,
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
      final timeHeight = _measure(
        '00:00',
        labelStyle.copyWith(fontSize: chartTimeFontSize),
        textScaler,
      ).height;
      bottomGutter = math.max(bottomGutter, (timeHeight + 16).ceilToDouble());
    }

    final plotHeight = math.max<double>(1, size.height - bottomGutter);
    final usableHeight = math.max<double>(1, plotHeight - top);
    // More panes take more of the chart, up to half, so each stays readable.
    final paneShare = panes.isEmpty
        ? 0.0
        : math.min(0.5, 0.27 + 0.08 * panes.length);
    final mainHeight = usableHeight * (1 - paneShare);

    // The names of the overlays stand above the prices, on room of their own.
    final legend = hasAxes && candles.isNotEmpty && overlays.isNotEmpty
        ? _legendRows(
            overlays,
            style,
            labelStyle,
            textScaler,
            // The price labels take at most two fifths of the width.
            size.width * 0.6 - left,
          )
        : const <_LegendEntry>[];
    final legendHeight = legend.isEmpty
        ? 0.0
        : legend.last.offset.dy + legend.last.size.height + 2;
    final namesOverlays = legendHeight > 0 && legendHeight < mainHeight * 0.3;

    // Add breathing room in pixels rather than extending decimal bounds.
    // Even source prices at the maximum supported precision remain drawable.
    final inset = mainHeight * (0.06 / 1.12);
    final transform = WiredChartPriceTransform(
      min: minPrice,
      max: maxPrice,
      top: top + inset + (namesOverlays ? legendHeight : 0),
      bottom: top + mainHeight - inset,
      scale: scale,
      reference: reference,
    );
    String priceLabel(WiredChartDecimal price) =>
        scale == WiredChartPriceScale.percentage && reference != null
        ? _formatPercentage(price.relativeChangeFrom(reference) * 100)
        : _formatPrice(price, instrument.priceDecimals);
    final labelHeight = _measure('0', labelStyle, textScaler).height;
    final priceTicks = hasAxes && candles.isNotEmpty
        ? _priceTicks(
            transform,
            labelHeight,
            decimals: instrument.priceDecimals,
            label: priceLabel,
          )
        : const <ChartTick>[];

    if (hasAxes) {
      // Reserve the measured width of the widest price or pane label, so long
      // prices, large text, and wide fonts stay inside the chart.
      final labelWidth = [
        _measure(priceLabel(minPrice), labelStyle, textScaler).width,
        _measure(priceLabel(maxPrice), labelStyle, textScaler).width,
        for (final tick in priceTicks)
          _measure(tick.label, labelStyle, textScaler).width,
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
    }

    final priceRect = Rect.fromLTWH(left, top, plotWidth, mainHeight);
    final paneRects = <Rect>[];
    final weight = panes.fold<double>(0, (total, pane) => total + pane.weight);
    var paneTop = priceRect.bottom;

    for (final pane in panes) {
      final height = usableHeight * paneShare * pane.weight / weight;
      paneRects.add(Rect.fromLTWH(left, paneTop, plotWidth, height));
      paneTop += height;
    }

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
      priceTicks: priceTicks,
      legend: namesOverlays ? legend : const [],
      showLatestPrice: showLatestPrice && hasAxes,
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
    required this.priceTicks,
    required this._legend,
    required this.showLatestPrice,
  });

  final List<_CandleBucket> _buckets;

  final List<_LegendEntry> _legend;

  /// Labelled prices and the grid lines they stand beside, from the lowest.
  final List<ChartTick> priceTicks;

  /// The room the names of the overlays take at the top of the plot.
  double get legendHeight => _legend.isEmpty
      ? 0
      : _legend.last.offset.dy + _legend.last.size.height + 2;

  /// Whether the last close is marked across the plot and on the price axis.
  final bool showLatestPrice;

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

  /// The washes candles are filled with at any width, or null in a crisp
  /// style. Too narrow for [_inked], they keep the colour and take a pen of
  /// their own direction instead of the ink.
  ({Color rise, Color fall})? get _washes =>
      style.outline == null || !style.handDrawn
      ? null
      : (
          rise: style.riseWash ?? style.rise,
          fall: style.fallWash ?? style.fall,
        );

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
                    '30 Sep 00:00',
                    textStyle.copyWith(fontSize: chartTimeFontSize),
                    textScaler,
                  ).width +
                  16,
            ))
        .floor(),
  );

  /// Where the grid marks round times, such as every ten minutes.
  List<double> get timeGrid => _timeAxis.grid;

  /// Labels of the time axis, each under its grid line. A plot with room for
  /// fewer than two round times names its ends or its middle instead.
  List<ChartLabel> get timeLabels => _timeAxis.labels;

  late final ({List<double> grid, List<ChartLabel> labels}) _timeAxis =
      _layOutTimes(this);

  /// The room each label of [priceTicks] takes beside the plot.
  Iterable<Rect> get priceLabelRects {
    final height = _measure('0', textStyle, textScaler).height;
    return priceTicks.map(
      (tick) => Rect.fromLTRB(
        priceRect.right + _labelGap - 1,
        tick.position - height / 2,
        size.width,
        tick.position + height / 2,
      ),
    );
  }

  /// The slip of the last close, while there is one.
  late final Rect? latestSlip = switch (latest) {
    null => null,
    (:final candle, :final y) => priceSlip(y)(
      chartSlipSize(this, priceLabel(candle.close), maxWidth: priceSlipWidth),
    ),
  };

  /// The widest a slip on the price axis can letter its price.
  double get priceSlipWidth =>
      math.max(0, size.width - priceRect.right - _labelGap - _slipPadding);

  /// Places a slip on the price axis with its lettering in line with the
  /// labels there, and its middle at [y].
  Rect Function(Size) priceSlip(double y) =>
      (slip) => Rect.fromLTWH(
        priceRect.right + _labelGap - _slipPadding,
        y - slip.height / 2,
        slip.width,
        slip.height,
      );

  /// Whether the plot runs past midnight, UTC.
  late final bool _crossesDay =
      candles.isNotEmpty &&
      !_sameDay(
        timeForX(priceRect.left),
        timeForX(priceRect.right),
      );

  /// The usual distance between candles.
  late final Duration _interval = candles.length < 2
      ? Duration.zero
      : candles.last.time.difference(candles.first.time) ~/
            (candles.length - 1);

  /// Names [time] on the axis of this plot: a clock time, a date, or both.
  String timeLabel(DateTime time) => _interval.inHours >= 24
      ? _dateLabel(time)
      : _crossesDay
      ? '${_dateLabel(time)} ${_clockLabel(time)}'
      : _clockLabel(time);

  /// Names [price] on this chart's axis.
  String priceLabel(WiredChartDecimal price) =>
      scale == WiredChartPriceScale.percentage
      ? _formatPercentage(transform.valueForPrice(price))
      : _formatPrice(price, instrument.priceDecimals);

  /// The last close and its place on the axis, while it is marked and inside
  /// the visible range of prices.
  late final ({WiredChartCandle candle, double y})? latest = () {
    if (!showLatestPrice || candles.isEmpty) return null;
    final candle = candles.last;
    if (candle.close < transform.min || candle.close > transform.max) {
      return null;
    }
    return (candle: candle, y: yForPrice(candle.close));
  }();

  /// Whether the last close is marked in the colour of a rise: always on a line
  /// or an area, which is drawn in it, and otherwise after a rising candle.
  bool get latestRises => switch (series) {
    WiredPriceSeries.line || WiredPriceSeries.area => true,
    WiredPriceSeries.candlesticks ||
    WiredPriceSeries.bars => candles.isEmpty || candles.last.isBullish,
  };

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

    if (scene.candles.isEmpty) {
      _empty(canvas);
      return;
    }

    canvas
      ..save()
      ..clipRect(scene.priceRect);
    _washes(canvas);
    canvas.restore();
    _paneWashes(canvas);
    _grid(canvas);
    canvas
      ..save()
      ..clipRect(scene.priceRect);
    // Drawings are taped to the paper, so no candle is ever under one.
    for (final annotation in scene.annotations) {
      _drawing(canvas, annotation);
    }
    _latestLine(canvas);

    switch (scene.series) {
      case WiredPriceSeries.candlesticks:
        _candles(canvas);
      case WiredPriceSeries.bars:
        _bars(canvas);
      case WiredPriceSeries.line:
      case WiredPriceSeries.area:
        _priceLine(canvas);
    }

    for (final (index, indicator) in scene.overlays.indexed) {
      _overlay(canvas, indicator, scene.style.indicatorColor(index));
    }

    _drawingLabels(canvas);

    canvas.restore();

    for (var index = 0; index < scene.panes.length; index++) {
      _pane(canvas, index);
    }

    _axes(canvas);
    _legend(canvas);
    _lastDot(canvas);
  }

  /// Height of a price overlay, or null where the scale cannot show [value].
  double? _overlayY(double value) =>
      scene.scale == WiredChartPriceScale.logarithmic && value <= 0
      ? null
      : scene.yForDouble(value);

  void _overlay(Canvas canvas, WiredChartIndicator indicator, Color color) {
    final lines = scene.results[indicator]!.lines;
    final bands = indicator is WiredBollingerBands;

    for (final (index, line) in lines.indexed) {
      _indicatorLine(
        canvas,
        line.values,
        color,
        _overlayY,
        // The edges of a band frame its middle, which is an average already.
        weight: bands && index == 1 ? 0.55 : 1,
      );
    }
  }

  /// Colours the paper under the grid: the hill below an area, the room inside
  /// a band, and marked ranges.
  void _washes(Canvas canvas) {
    final style = scene.style;

    if (scene.series == WiredPriceSeries.area) _hill(canvas);

    for (final (index, indicator) in scene.overlays.indexed) {
      if (indicator is! WiredBollingerBands) continue;
      final lines = scene.results[indicator]!.lines;
      _band(
        canvas,
        lines.first.values,
        lines.last.values,
        style.tint(style.indicatorColor(index), 0.13),
      );
    }

    for (final annotation in scene.annotations) {
      final points = _annotationPoints(annotation);
      if (points == null) continue;

      switch (annotation) {
        case WiredChartRectangle():
          canvas.drawRect(
            Rect.fromPoints(points[0], points[1]),
            Paint()
              ..color = style.tint(
                style.markerWash,
                style.isNight ? 0.24 : 0.42,
              ),
          );
        case WiredChartFibonacci():
          final washes = [
            style.fallWash ?? style.fall,
            style.markerWash,
            style.riseWash ?? style.rise,
            style.indicatorColor(1),
            style.indicatorColor(0),
            style.indicatorColor(3),
          ];
          final heights = _fibonacciHeights(annotation);
          for (var index = 0; index + 1 < heights.length; index++) {
            canvas.drawRect(
              Rect.fromPoints(
                Offset(points[0].dx, heights[index]),
                Offset(points[1].dx, heights[index + 1]),
              ),
              Paint()..color = style.tint(washes[index % washes.length], 0.24),
            );
          }
        case WiredChartTrendLine():
        case WiredChartHorizontalLine():
        case WiredChartText():
          break;
      }
    }
  }

  /// The room under the closing prices, soaked with marker and hatched.
  void _hill(Canvas canvas) {
    final style = scene.style;
    final line = _closes();
    if (line == null) return;
    final rect = scene.priceRect;
    final hill = Path.from(line.path)
      ..lineTo(line.last.dx, rect.bottom)
      ..lineTo(line.first.dx, rect.bottom)
      ..close();
    final wash = style.riseWash ?? style.rise;
    canvas.drawPath(hill, Paint()..color = style.tint(wash, 0.3));
    if (!style.handDrawn) return;

    final strokes = Path();
    const gap = 13.0;
    for (var x = rect.left - rect.height; x < rect.right; x += gap) {
      addPenLine(
        strokes,
        Offset(x, rect.bottom),
        Offset(x + rect.height, rect.top),
        style.roughness * 4,
        x.round(),
      );
    }
    canvas
      ..save()
      ..clipPath(hill)
      ..drawPath(
        strokes,
        Paint()
          ..color = style.tint(wash, style.isNight ? 0.42 : 0.52)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2,
      )
      ..restore();
  }

  void _band(
    Canvas canvas,
    List<double?> upper,
    List<double?> lower,
    Color color,
  ) {
    List<Offset> edge(List<double?> values) => [
      for (final index in _lineIndices(values))
        if (values[index] case final double value when value.isFinite)
          if (_overlayY(value) case final double y when y.isFinite)
            Offset(scene.xForIndex(index.toDouble()), y),
    ];
    final points = [...edge(upper), ...edge(lower).reversed];
    if (points.length < 4) return;
    canvas.drawPath(
      Path()..addPolygon(points, true),
      Paint()..color = color,
    );
  }

  /// A dashed line across the plot at the last close.
  void _latestLine(Canvas canvas) {
    final latest = scene.latest;
    if (latest == null) return;
    final dashes = Path();
    addDashes(
      dashes,
      Offset(scene.priceRect.left, latest.y),
      Offset(scene.priceRect.right, latest.y),
      on: 5,
    );
    canvas.drawPath(
      dashes,
      Paint()
        ..color = scene.latestRises ? scene.style.rise : scene.style.fall
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );
  }

  /// Three candles waiting for their prices, one of them in leaf, over a line
  /// that says so.
  void _empty(Canvas canvas) {
    final style = scene.style;
    final plot = scene.priceRect;
    const drawn = Size(120, 92);
    const gap = 12.0;
    final height = _measure('N', scene.textStyle, scene.textScaler).height;
    final scale = math.min(
      1.6,
      math.min(
        plot.width * 0.6 / drawn.width,
        (plot.height * 0.8 - gap - height) / drawn.height,
      ),
    );
    final drawing = scale >= 0.8;
    final top =
        plot.center.dy -
        (height + (drawing ? drawn.height * scale + gap : 0)) / 2;

    if (drawing) {
      canvas
        ..save()
        ..translate(plot.center.dx - drawn.width * scale / 2, top)
        ..scale(scale);
      _sprouting(canvas, drawn, style);
      canvas.restore();
    }

    _text(
      canvas,
      'No market data',
      Offset(
        plot.center.dx,
        top + height / 2 + (drawing ? drawn.height * scale + gap : 0),
      ),
      maxWidth: plot.width,
      align: Alignment.center,
    );
  }

  /// Three candles on a line of the pen, rising into a sprout.
  void _sprouting(Canvas canvas, Size size, WiredChartStyle style) {
    final ink = Paint()
      ..color = style.outline ?? style.foreground
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.4;
    final rise = Paint()..color = style.riseWash ?? style.rise;
    final fall = Paint()..color = style.fallWash ?? style.fall;
    final bow = style.handDrawn ? style.roughness * 2 : 0.0;
    final ground = Path();
    addPenLine(
      ground,
      Offset(4, size.height - 1),
      Offset(size.width - 4, size.height - 1),
      bow * 2,
      5,
    );
    canvas.drawPath(ground, ink);

    for (final (index, (top, height, rising)) in const [
      (48.0, 26.0, false),
      (38.0, 32.0, true),
      (28.0, 38.0, true),
    ].indexed) {
      final x = size.width / 2 + (index - 1) * 34;
      final body = Rect.fromLTWH(x - 10, top, 20, height);
      final box = penBox(body, 3, bow, index * 5 + 3);
      canvas
        ..drawLine(Offset(x, body.top - 9), Offset(x, body.top), ink)
        ..drawLine(Offset(x, body.bottom), Offset(x, body.bottom + 9), ink)
        ..drawPath(box, rising ? rise : fall);
      if (rising && style.handDrawn) {
        final hatch = Path();
        for (var y = body.top - 14; y < body.bottom; y += 6.5) {
          hatch
            ..moveTo(body.left, y + body.width)
            ..lineTo(body.right, y);
        }
        canvas
          ..save()
          ..clipPath(box)
          ..drawPath(hatch, ink)
          ..restore();
      }
      canvas.drawPath(box, ink);
    }

    // The last wick grows two leaves.
    final tip = Offset(size.width / 2 + 34, 19);
    for (final side in const [-1.0, 1.0]) {
      final leaf = Path()
        ..moveTo(tip.dx, tip.dy)
        ..quadraticBezierTo(
          tip.dx + side * 3,
          tip.dy - 13,
          tip.dx + side * 16,
          tip.dy - 13 - side,
        )
        ..quadraticBezierTo(
          tip.dx + side * 14,
          tip.dy - 1,
          tip.dx,
          tip.dy,
        )
        ..close();
      canvas
        ..drawPath(leaf, rise)
        ..drawPath(leaf, ink);
    }
  }

  /// The names of the overlays beside a stroke of their ink.
  void _legend(Canvas canvas) {
    for (final entry in scene._legend) {
      final origin = scene.priceRect.topLeft + entry.offset;
      _swatch(canvas, origin, entry.size.height, entry.color);
      _text(
        canvas,
        entry.label,
        origin + const Offset(_swatchWidth + _swatchGap, 0),
        fontSize: _paneFontSize,
      );
    }
  }

  void _swatch(Canvas canvas, Offset origin, double height, Color color) {
    canvas.drawLine(
      origin + Offset(1.5, height / 2 + 2),
      origin + Offset(_swatchWidth - 1.5, height / 2 - 1),
      Paint()
        ..color = color
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  void _grid(Canvas canvas) {
    final path = Path();
    final bottom = scene.plotBottom;

    for (final tick in scene.priceTicks) {
      path
        ..moveTo(scene.priceRect.left, tick.position)
        ..lineTo(scene.priceRect.right, tick.position);
    }

    // The lines stop short of the names at the top of the prices and of each
    // pane, so none runs through a word.
    final names = [
      (
        top: scene.priceRect.top + scene.legendHeight,
        bottom: scene.priceRect.bottom,
      ),
      for (final pane in scene.paneRects)
        (
          top: pane.top + (_hasTitle(pane) ? _paneLabelHeight + 4 : 0),
          bottom: pane.bottom,
        ),
    ];
    for (final x in scene.timeGrid) {
      for (final (:top, :bottom) in names) {
        path
          ..moveTo(x, top)
          ..lineTo(x, bottom);
      }
    }

    // The scale stands on a line of its own.
    path
      ..moveTo(scene.priceRect.right, scene.priceRect.top)
      ..lineTo(scene.priceRect.right, bottom);

    canvas.drawPath(
      path,
      Paint()
        ..color = scene.style.grid
        ..strokeWidth = 0.8
        ..style = PaintingStyle.stroke,
    );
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

    // As heavy as the slots have room for, and never lighter than a hairline.
    final ink = Paint()
      ..strokeWidth = style.handDrawn ? (slotWidth * 0.2).clamp(1.0, 2.6) : 1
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
    final washes = scene._washes;
    // Hatching a narrow body would only grey its colour.
    final hatched = washes == null || inked != null;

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
      // shaded with hatching. Where both are too narrow for that, the falling
      // one is far darker by day.
      if (!bullish) {
        fallSolidBodies.addRect(body);
      } else if (hatched && handDrawn && width >= 4 && body.height >= 3) {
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
          ..color = washes?.rise ?? style.rise.withValues(alpha: washAlpha),
      )
      ..drawPath(
        fallWashBodies,
        fillPaint..color = style.fall.withValues(alpha: washAlpha),
      )
      ..drawPath(
        fallSolidBodies,
        fillPaint
          ..color =
              inked?.fall ??
              style.fall.withValues(alpha: washes == null ? 0.85 : 1),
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

  /// The closing prices as one line, with where it starts and ends.
  ({Path path, Offset first, Offset last})? _closes() {
    final indices = scene._priceIndices;
    if (indices.isEmpty) return null;
    Offset point(int index) => Offset(
      scene.xForIndex(index.toDouble()),
      scene.yForPrice(scene.candles[index].close),
    );
    final first = point(indices.first);
    var last = first;
    final path = Path()..moveTo(first.dx, first.dy);

    for (final index in indices.skip(1)) {
      last = point(index);
      path.lineTo(last.dx, last.dy);
    }

    return (path: path, first: first, last: last);
  }

  void _priceLine(Canvas canvas) {
    final line = _closes();
    if (line == null) return;
    canvas.drawPath(
      line.path,
      Paint()
        ..color = scene.style.rise
        ..style = PaintingStyle.stroke
        // The price is the line of the chart, so it takes the fullest pen.
        ..strokeWidth = scene.style.handDrawn ? 2.6 : 1.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  /// A bead on the end of a line that reaches the last close.
  void _lastDot(Canvas canvas) {
    final style = scene.style;
    if (!style.handDrawn ||
        (scene.series != WiredPriceSeries.line &&
            scene.series != WiredPriceSeries.area) ||
        scene.end < scene.candles.length ||
        scene.start >= scene.end) {
      return;
    }
    final point = Offset(
      scene.xForIndex(scene.candles.length - 1),
      scene.yForPrice(scene.candles.last.close),
    );
    if (point.dx > scene.priceRect.right) return;
    canvas
      ..drawCircle(point, 4.5, Paint()..color = style.riseWash ?? style.rise)
      ..drawCircle(
        point,
        4.5,
        Paint()
          ..color = style.outline ?? style.rise
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
  }

  /// Every index of [values] to draw, with one beyond each edge of the plot.
  List<int> _lineIndices(List<double?> values) => [
    if (scene.start > 0 && scene.start <= values.length) scene.start - 1,
    ...scene.sampledValueIndices(values),
    if (scene.end >= 0 && scene.end < values.length) scene.end,
  ];

  void _indicatorLine(
    Canvas canvas,
    List<double?> values,
    Color color,
    double? Function(double) yForValue, {
    double weight = 1,
  }) {
    final path = Path();
    var connected = false;
    for (final index in _lineIndices(values)) {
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
        ..strokeWidth = (scene.style.handDrawn ? 2.2 : 1.35) * weight
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  /// Height of one line of a lower pane's lettering.
  late final double _paneLabelHeight = _measure(
    '0',
    scene.textStyle.copyWith(fontSize: _paneFontSize),
    scene.textScaler,
  ).height;

  /// The part of a pane that holds values, below its title at any text scale.
  bool _hasTitle(Rect pane) => pane.height >= _paneLabelHeight + 4;

  Rect _paneContent(Rect rect) => Rect.fromLTRB(
    rect.left,
    rect.top + math.min(_paneLabelHeight + 6, rect.height * 0.35),
    rect.right,
    rect.bottom - math.min(5, rect.height * 0.1),
  );

  /// The scale of each indicator pane, or null for a volume pane.
  late final List<_PaneScale?> _paneScales = [
    for (final (index, pane) in scene.panes.indexed)
      if (pane is WiredIndicatorPane)
        _paneScale(pane.indicator, _paneContent(scene.paneRects[index]))
      else
        null,
  ];

  _PaneScale _paneScale(WiredChartIndicator indicator, Rect content) {
    final result = scene.results[indicator]!;
    final samples = <double>[
      for (final line in result.lines)
        for (final i in scene.sampledValueIndices(line.values))
          if (line.values[i] case final double value when value.isFinite) value,
      if (result.histogram case final histogram?)
        for (final i in scene.sampledValueIndices(histogram))
          if (histogram[i] case final double value when value.isFinite) value,
    ];
    var min = samples.isEmpty ? 0.0 : samples.reduce(math.min);
    var max = samples.isEmpty ? 1.0 : samples.reduce(math.max);

    if (result.histogram != null) {
      min = math.min(0, min);
      max = math.max(0, max);
    }

    // Strength only means something against the levels it is read by.
    if (indicator is WiredRsi && samples.isNotEmpty) {
      min = math.min(_rsiLow, min);
      max = math.max(_rsiHigh, max);
    }

    return _PaneScale(min: min, max: max, content: content);
  }

  /// Tints the calm middle of a relative strength pane under its grid.
  void _paneWashes(Canvas canvas) {
    for (final (index, pane) in scene.panes.indexed) {
      final scale = _paneScales[index];
      if (scale == null ||
          pane is! WiredIndicatorPane ||
          pane.indicator is! WiredRsi) {
        continue;
      }
      final rect = scene.paneRects[index];
      canvas.drawRect(
        Rect.fromLTRB(
          rect.left,
          scale.y(_rsiHigh),
          rect.right,
          scale.y(_rsiLow),
        ),
        Paint()..color = scene.style.tint(scene.style.indicatorColor(0), 0.13),
      );
    }
  }

  void _pane(Canvas canvas, int index) {
    final pane = scene.panes[index];
    final rect = scene.paneRects[index];
    final style = scene.style;
    final labelHeight = _paneLabelHeight;
    final content = _paneContent(rect);
    final String title;
    var names = const <WiredIndicatorLine>[];
    var labels = <ChartTick>[];
    var guided = false;
    canvas
      ..drawLine(
        rect.topLeft,
        rect.topRight,
        Paint()
          ..color = style.grid
          ..strokeWidth = 0.8,
      )
      ..save()
      ..clipRect(rect);

    // The numbers at the two ends of a scale.
    List<ChartTick> ends(String upper, String lower) => [
      (position: rect.bottom - 1 - labelHeight / 2, label: lower),
      (position: content.top + labelHeight / 2, label: upper),
    ];

    switch (pane) {
      case WiredVolumePane():
        final maximum = _volume(canvas, content);
        labels = ends(compactChartNumber(maximum.toDouble()), '0');
        title = scene.visibleBucketCount < scene.end - scene.start
            ? 'Volume · peak'
            : 'Volume';
      case WiredIndicatorPane(:final indicator):
        final result = scene.results[indicator]!;
        final scale = _paneScales[index]!;

        if (result.histogram case final histogram?) {
          _histogram(canvas, histogram, rect, scale);
        }

        if (indicator is WiredRsi) {
          final guides = Path();
          for (final level in const [_rsiLow, _rsiHigh]) {
            final y = scale.y(level);
            addDashes(guides, Offset(rect.left, y), Offset(rect.right, y));
          }
          canvas.drawPath(
            guides,
            Paint()
              ..color = style.foreground.withValues(alpha: 0.55)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1,
          );
        }

        for (final (line, values) in result.lines.indexed) {
          _indicatorLine(
            canvas,
            values.values,
            style.indicatorColor(line),
            scale.y,
          );
        }

        title = indicator.label;
        if (result.lines.length > 1) names = result.lines;
        labels = ends(
          compactChartNumber(scale.max),
          compactChartNumber(scale.min),
        );
        if (indicator is WiredRsi) {
          final guides = [
            for (final level in const [_rsiLow, _rsiHigh])
              (position: scale.y(level), label: level.toStringAsFixed(0)),
          ];
          if (guides.first.position - guides.last.position >= labelHeight) {
            labels = guides;
            guided = true;
          }
        }
    }

    // A pane shorter than its title stays untitled rather than letting the
    // title spill into the pane below.
    if (_hasTitle(rect)) {
      _paneTitle(canvas, rect, title, names);
    }

    canvas.restore();

    // Both scale labels need their own line; a pane too short for two is
    // left unlabelled rather than drawing one over the other.
    if (scene.size.width >= 180 &&
        scene.size.height >= 80 &&
        (guided || rect.bottom - 1 - content.top >= labelHeight * 2 + 2)) {
      final maxWidth = math.max<double>(
        0,
        scene.size.width - rect.right - _labelGap - _labelEdge,
      );
      for (final tick in labels) {
        _text(
          canvas,
          tick.label,
          Offset(rect.right + _labelGap, tick.position),
          fontSize: _paneFontSize,
          maxWidth: maxWidth,
          align: Alignment.centerLeft,
        );
      }
    }
  }

  /// Names a pane, then each of its lines beside a stroke of its ink.
  void _paneTitle(
    Canvas canvas,
    Rect rect,
    String title,
    List<WiredIndicatorLine> lines,
  ) {
    final style = scene.textStyle.copyWith(fontSize: _paneFontSize);
    var position = rect.topLeft + const Offset(4, 3);
    final titled = _measure(title, style, scene.textScaler).width + _entryGap;

    double width(WiredIndicatorLine line) =>
        _swatchWidth +
        _swatchGap +
        _measure(line.label, style, scene.textScaler).width;
    // One name alone would leave the reader to guess the others.
    final room = lines.fold<double>(
      _entryGap * (lines.length - 1),
      (sum, line) => sum + width(line),
    );
    final named = lines.isNotEmpty && room <= rect.width - 8;
    // A narrow pane is known by the names of its lines.
    if (!named || titled + room <= rect.width - 8) {
      _text(
        canvas,
        title,
        position,
        fontSize: _paneFontSize,
        maxWidth: math.max(0, rect.width - 8),
      );
      position += Offset(titled, 0);
    }
    if (!named) return;

    for (final (index, line) in lines.indexed) {
      final size = _measure(line.label, style, scene.textScaler);
      _swatch(
        canvas,
        position,
        size.height,
        scene.style.indicatorColor(index),
      );
      _text(
        canvas,
        line.label,
        position + const Offset(_swatchWidth + _swatchGap, 0),
        fontSize: _paneFontSize,
      );
      position += Offset(width(line) + _entryGap, 0);
    }
  }

  /// Bars either side of zero, coloured in like the candles above them.
  void _histogram(
    Canvas canvas,
    List<double?> histogram,
    Rect rect,
    _PaneScale scale,
  ) {
    final style = scene.style;
    final inked = scene._inked;
    final halfWidth =
        math.max(
          0.8,
          math.min(22, rect.width / scene.viewport.visibleCount * 0.68),
        ) *
        0.5;
    final zero = scale.y(0);
    final rise = Path();
    final fall = Path();

    for (final i in scene.sampledValueIndices(histogram)) {
      final value = histogram[i];

      if (value == null || !value.isFinite) continue;
      final x = scene.xForIndex(i.toDouble());
      final y = scale.y(value);
      (value >= 0 ? rise : fall).addRect(
        Rect.fromLTRB(
          x - halfWidth,
          math.min(y, zero),
          x + halfWidth,
          math.max(y, zero),
        ),
      );
    }

    final fill = Paint()..style = PaintingStyle.fill;
    canvas
      ..drawPath(
        rise,
        fill..color = inked?.rise ?? style.rise.withValues(alpha: 0.8),
      )
      ..drawPath(
        fall,
        fill..color = inked?.fall ?? style.fall.withValues(alpha: 0.8),
      );
    if (inked == null) return;

    final ink = Paint()
      ..color = inked.outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas
      ..drawPath(rise, ink)
      ..drawPath(fall, ink)
      ..drawLine(Offset(rect.left, zero), Offset(rect.right, zero), ink);
  }

  /// Lighter by day than a candle body: the bars are far bigger, and at full
  /// strength they would shout over the prices. Night paper would muddy it.
  Color? _volumeWash(Color? wash) =>
      wash == null || scene.style.isNight ? wash : scene.style.tint(wash, 0.85);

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
    final washes = scene._washes;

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
        if (washes == null || inked != null) {
          _addHatch(riseHatches, bar, seed);
          hasHatches = true;
        }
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
              _volumeWash(washes?.rise) ?? style.rise.withValues(alpha: 0.35),
      )
      ..drawPath(
        fallSolid,
        fillPaint
          ..color =
              _volumeWash(washes?.fall) ?? style.fall.withValues(alpha: 0.5),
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

  /// Where a drawing's handles are, or null while the price scale cannot show
  /// it.
  List<Offset>? _annotationPoints(WiredChartAnnotation annotation) {
    // A saved drawing can leave the valid domain after switching price scales.
    // It stays in the document and becomes visible again on a linear scale.
    if (scene.scale == WiredChartPriceScale.logarithmic &&
        annotation.anchors.any(
          (anchor) => anchor.price <= WiredChartDecimal.zero,
        )) {
      return null;
    }
    final points = annotation.anchors.map(scene.positionForAnchor).toList();

    return points.any((point) => !point.dx.isFinite || !point.dy.isFinite)
        ? null
        : points;
  }

  List<double> _fibonacciHeights(WiredChartFibonacci annotation) => [
    for (final level in WiredChartFibonacci.levels)
      scene.yForPrice(
        annotation.anchors[0].price.interpolate(
          annotation.anchors[1].price,
          level,
        ),
      ),
  ];

  /// The ink of a drawing, without its label.
  void _drawing(Canvas canvas, WiredChartAnnotation annotation) {
    final points = _annotationPoints(annotation);
    if (points == null) return;
    final style = scene.style;
    final seed = _seed(annotation.id, 7);
    final ink = Paint()
      ..color = style.foreground
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.5;

    switch (annotation) {
      case WiredChartTrendLine():
        _ribbon(canvas, points[0], points[1], seed);
      case WiredChartHorizontalLine():
        _ribbon(
          canvas,
          Offset(scene.priceRect.left, points[0].dy),
          Offset(scene.priceRect.right, points[0].dy),
          seed,
        );
      case WiredChartRectangle():
        final rect = Rect.fromPoints(points[0], points[1]);
        // The corners are exact, and only the sides between them bow.
        final sides = Path();
        final amount = style.handDrawn ? style.roughness * 3 : 0.0;
        addPenLine(sides, rect.topLeft, rect.topRight, amount, seed);
        addPenLine(sides, rect.topRight, rect.bottomRight, amount, seed + 2);
        addPenLine(sides, rect.bottomRight, rect.bottomLeft, amount, seed + 4);
        addPenLine(sides, rect.bottomLeft, rect.topLeft, amount, seed + 6);
        // Yellow turns indigo in a night tint, so there the marker is the line.
        final marker = style.isNight ? style.marker : null;
        canvas.drawPath(sides, marker == null ? ink : (ink..color = marker));
      case WiredChartText():
        // The note hangs from its label, which is lettered over the prices.
        break;
      case WiredChartFibonacci():
        final left = math.min(points[0].dx, points[1].dx);
        final right = math.max(points[0].dx, points[1].dx);
        final amount = style.handDrawn ? style.roughness * 2 : 0.0;
        final levels = Path();
        for (final (index, y) in _fibonacciHeights(annotation).indexed) {
          addPenLine(
            levels,
            Offset(left, y),
            Offset(right, y),
            amount,
            seed + index,
          );
        }
        canvas.drawPath(levels, ink..strokeWidth = 1.1);
    }
  }

  /// The room each visible candle takes, or each stretch of a price line.
  late final List<Rect> _pricePlaces = () {
    final line =
        scene.series == WiredPriceSeries.line ||
        scene.series == WiredPriceSeries.area;
    final slot = scene.priceRect.width / scene.viewport.visibleCount;
    var previous = double.nan;

    return [
      for (final candle in scene._buckets)
        () {
          final x = scene.xForIndex(candle.centerIndex);
          final half = slot * (candle.end - candle.start) * (line ? 0.5 : 0.34);
          final close = scene.yForPrice(candle.close);
          final from = previous.isNaN ? close : previous;
          previous = close;

          return line
              ? Rect.fromLTRB(
                  x - half * 2,
                  math.min(from, close) - 2,
                  x,
                  math.max(from, close) + 2,
                )
              : Rect.fromLTRB(
                  x - half,
                  scene.yForPrice(candle.high),
                  x + half,
                  scene.yForPrice(candle.low),
                );
        }(),
    ];
  }();

  /// How much of the prices, and of the labels already [taken], a label at
  /// [place] would hide.
  double _hidden(Rect place, List<Rect> taken) {
    final room = place.inflate(3);
    var area = 0.0;
    for (final box in _pricePlaces.followedBy(taken)) {
      final both = box.intersect(room);
      if (both.width > 0 && both.height > 0) area += both.width * both.height;
    }

    return area;
  }

  /// The first of [places] that hides nothing, or the one that hides least.
  Rect _clearest(Iterable<Rect> places, List<Rect> taken) {
    final bounds = scene.priceRect.deflate(2);
    var least = double.infinity;
    var best = Rect.zero;
    for (final place in places) {
      final rect = keepWithin(place, bounds);
      final hidden = _hidden(rect, taken);
      if (hidden >= least) continue;
      least = hidden;
      best = rect;
      if (hidden == 0) break;
    }

    return best;
  }

  /// The labels of the drawings, over the prices, each where it hides as little
  /// as it can.
  void _drawingLabels(Canvas canvas) {
    final taken = <Rect>[];
    for (final annotation in scene.annotations) {
      final points = _annotationPoints(annotation);
      if (points == null) continue;
      if (annotation is WiredChartFibonacci) {
        _fibonacciLabels(canvas, annotation, points, taken);
      }
      if (annotation.label.isEmpty) continue;

      final size = chartSlipSize(
        scene,
        annotation.label,
        maxWidth: math.max(0, scene.priceRect.width - 4 - _slipPadding * 2),
      );
      final place = _clearest(_labelPlaces(annotation, points, size), taken);
      taken.add(place);
      if (annotation is WiredChartText) _stem(canvas, points[0], place);
      paintChartSlip(
        canvas,
        scene,
        annotation.label,
        place: (_) => place,
        within: scene.priceRect.deflate(2),
        fill: scene.style.markerWash,
      );
    }
  }

  /// Where a label of [size] can go beside its drawing, the likeliest first.
  Iterable<Rect> _labelPlaces(
    WiredChartAnnotation annotation,
    List<Offset> points,
    Size size,
  ) sync* {
    final point = points[0];

    switch (annotation) {
      case WiredChartTrendLine():
        // On the side its own line leaves free, at either end.
        final end = points[1];
        final falls = (end.dy - point.dy) * (end.dx - point.dx) > 0;
        final above = -size.height - 10;
        yield point + Offset(-4, falls ? above : 10) & size;
        yield end + Offset(4 - size.width, falls ? 10 : above) & size;
        yield point + Offset(-4, falls ? 10 : above) & size;
        yield end + Offset(4 - size.width, falls ? above : 10) & size;
      case WiredChartHorizontalLine():
        // On the line, or under one at the very top.
        final above = point.dy - size.height - 4;
        yield Offset(
              point.dx + 4,
              above < scene.priceRect.top ? point.dy + 4 : above,
            ) &
            size;
      case WiredChartRectangle():
        final rect = Rect.fromPoints(point, points[1]);
        final fits = rect.top - size.height - 4 >= scene.priceRect.top;
        for (final above in [fits, !fits]) {
          final top = above ? rect.top - size.height - 4 : rect.bottom + 4;
          yield Offset(rect.left, top) & size;
          yield Offset(rect.right - size.width, top) & size;
          yield Offset(rect.center.dx - size.width / 2, top) & size;
        }
      case WiredChartText():
        // Ever further up, then down, on a stem to the point.
        for (var stem = 10.0; stem <= 130; stem += 12) {
          for (final top in [point.dy - stem - size.height, point.dy + stem]) {
            if (top < scene.priceRect.top + 2 ||
                top + size.height > scene.priceRect.bottom - 2) {
              continue;
            }
            for (final before in [10.0, size.width - 10, size.width / 2]) {
              yield Offset(point.dx - before, top) & size;
            }
          }
        }
        yield point - Offset(10, size.height + 10) & size;
      case WiredChartFibonacci():
        yield point - Offset(0, size.height + 4) & size;
    }
  }

  /// Leads from a note's label to its point.
  void _stem(Canvas canvas, Offset point, Rect label) {
    final ink = Paint()
      ..color = scene.style.foreground
      ..strokeWidth = 1.5;
    canvas
      ..drawLine(point, Offset(point.dx, label.center.dy), ink)
      ..drawCircle(point, 2.8, ink);
  }

  /// Names the levels in one column, on whichever side hides least.
  void _fibonacciLabels(
    Canvas canvas,
    WiredChartFibonacci annotation,
    List<Offset> points,
    List<Rect> taken,
  ) {
    final left = math.min(points[0].dx, points[1].dx);
    final right = math.max(points[0].dx, points[1].dx);
    final plot = scene.priceRect;
    final names = [
      for (final level in WiredChartFibonacci.levels)
        '${(level * 100).toStringAsFixed(1)}%',
    ];
    final sizes = [
      for (final name in names)
        chartSlipSize(scene, name, fontSize: _paneFontSize),
    ];
    final widest = sizes.map((size) => size.width).reduce(math.max);
    final heights = _fibonacciHeights(annotation);

    List<({int level, Rect box})> column(double Function(Size) start) {
      final boxes = <({int level, Rect box})>[];
      // The ends and the middle come first where there is no room for all.
      for (final level in const [0, 6, 3, 4, 2, 1, 5]) {
        final size = sizes[level];
        final box =
            Offset(start(size), heights[level] - size.height / 2) & size;
        if (box.top < plot.top ||
            box.bottom > plot.bottom ||
            boxes.any((other) => other.box.inflate(1).overlaps(box))) {
          continue;
        }
        boxes.add((level: level, box: box));
      }

      return boxes;
    }

    final columns = [
      if (left - widest - 5 >= plot.left)
        column((size) => left - size.width - 5),
      if (right + widest + 5 <= plot.right) column((_) => right + 5),
      column((size) => right - size.width - 5),
      column((_) => left + 5),
    ];
    var least = double.infinity;
    var best = columns.first;
    for (final boxes in columns) {
      final hidden = boxes.fold<double>(
        0,
        (sum, label) => sum + _hidden(label.box, taken),
      );
      if (hidden >= least) continue;
      least = hidden;
      best = boxes;
    }

    for (final (:level, :box) in best) {
      taken.add(box);
      paintChartSlip(
        canvas,
        scene,
        names[level],
        place: (_) => box,
        within: plot,
        fill: scene.style.background,
        fontSize: _paneFontSize,
      );
    }
  }

  /// A strip of marker between two pen lines, centred exactly from [a] to [b].
  /// A chart without a marker draws one line instead.
  void _ribbon(Canvas canvas, Offset a, Offset b, int seed) {
    final style = scene.style;
    final marker = style.marker;
    final ink = Paint()
      ..color = style.foreground
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    if (marker == null) {
      canvas.drawLine(a, b, ink..strokeWidth = 1.8);
      return;
    }

    final span = b - a;
    final across = span.distance == 0
        ? Offset.zero
        : Offset(-span.dy, span.dx) / span.distance * 2.2;
    final edges = Path();
    final amount = style.handDrawn ? style.roughness * 2.4 : 0.0;
    addPenLine(edges, a + across, b + across, amount, seed);
    addPenLine(edges, a - across, b - across, amount, seed + 3);
    canvas
      ..drawLine(
        a,
        b,
        Paint()
          ..color = marker
          ..strokeWidth = 4.4,
      )
      ..drawPath(edges, ink..strokeWidth = 1.2);
  }

  void _axes(Canvas canvas) {
    if (scene.size.width < 180 || scene.size.height < 80) return;
    final latest = scene.latest;
    final labelHeight = _measure('0', scene.textStyle, scene.textScaler).height;
    final labelWidth = math.max<double>(
      0,
      scene.size.width - scene.priceRect.right - _labelGap - _labelEdge,
    );

    for (final tick in scene.priceTicks) {
      // The last price stands in for a label it would cover.
      if (latest != null &&
          (latest.y - tick.position).abs() < labelHeight + 2) {
        continue;
      }
      _text(
        canvas,
        tick.label,
        Offset(scene.priceRect.right + _labelGap, tick.position),
        maxWidth: labelWidth,
        align: Alignment.centerLeft,
      );
    }

    if (latest != null) {
      final style = scene.style;
      paintChartSlip(
        canvas,
        scene,
        scene.priceLabel(latest.candle.close),
        place: scene.priceSlip(latest.y),
        within: Offset.zero & scene.size,
        maxWidth: scene.priceSlipWidth,
        fill: scene.latestRises
            ? style.riseWash ?? style.rise
            : style.fallWash ?? style.fall,
      );
    }

    final bottom = scene.plotBottom;
    for (final box in scene.timeLabels) {
      _text(
        canvas,
        box.label,
        box.rect.topLeft,
        fontSize: chartTimeFontSize,
        maxWidth: box.rect.width + 1,
      );
    }

    _text(
      canvas,
      'UTC',
      Offset(scene.priceRect.right + _labelGap, bottom + 8),
      fontSize: chartTimeFontSize,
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

/// A labelled place along one axis.
typedef ChartTick = ({double position, String label});

/// Lettering and the room it takes.
typedef ChartLabel = ({Rect rect, String label});

/// The scale of one indicator pane.
class _PaneScale {
  _PaneScale({required this.min, required this.max, required this.content})
    : _magnitude = math.max(min.abs(), max.abs());

  final double min;
  final double max;
  final Rect content;
  final double _magnitude;

  /// Height of [value], measured in shares of the largest so that extreme
  /// values stay finite.
  double y(double value) {
    if (min == max) return content.center.dy;
    final low = min / _magnitude;
    final fraction = (value / _magnitude - low) / (max / _magnitude - low);

    return content.bottom - content.height * (0.08 + fraction * 0.84);
  }
}

/// The name of an overlay, placed from the top left of the price pane.
typedef _LegendEntry = ({
  Offset offset,
  Size size,
  Color color,
  String label,
});

/// Sets the names of [overlays] in rows no wider than [width].
List<_LegendEntry> _legendRows(
  List<WiredChartIndicator> overlays,
  WiredChartStyle style,
  TextStyle textStyle,
  TextScaler textScaler,
  double width,
) {
  final entries = <_LegendEntry>[];
  var offset = const Offset(4, 0);

  for (final (index, overlay) in overlays.indexed) {
    final text = _measure(
      overlay.label,
      textStyle.copyWith(fontSize: _paneFontSize),
      textScaler,
    );
    final size = Size(_swatchWidth + _swatchGap + text.width, text.height);
    if (offset.dx > 4 && offset.dx + size.width > width) {
      offset = Offset(4, offset.dy + size.height + 2);
    }
    entries.add((
      offset: offset,
      size: size,
      color: style.indicatorColor(index),
      label: overlay.label,
    ));
    offset += Offset(size.width + _entryGap, 0);
  }

  return entries;
}

TextPainter _slipText(
  ChartScene scene,
  String text,
  Color? color,
  double? fontSize,
  double maxWidth,
) => _cachedTextPainter(
  text,
  scene.textStyle.copyWith(color: color, fontSize: fontSize),
  scene.textScaler,
  maxWidth,
);

/// The size of a slip lettered with [text], before it is kept on the chart.
Size chartSlipSize(
  ChartScene scene,
  String text, {
  double? fontSize,
  double maxWidth = double.infinity,
}) =>
    _slipText(scene, text, null, fontSize, maxWidth).size +
    const Offset(_slipPadding * 2, 3);

/// Letters [text] on a slip of paper soaked in [fill] and held in by a pen
/// line. [place] says where a slip of its size goes, and [within] keeps it on
/// the chart.
void paintChartSlip(
  Canvas canvas,
  ChartScene scene,
  String text, {
  required Rect Function(Size size) place,
  required Rect within,
  required Color fill,
  double? fontSize,
  double maxWidth = double.infinity,
}) {
  final style = scene.style;
  final painter = _slipText(
    scene,
    text,
    style.inkOn(fill),
    fontSize,
    math.min(maxWidth, math.max(0, within.width - _slipPadding * 2)),
  );
  final rect = keepWithin(
    place(painter.size + const Offset(_slipPadding * 2, 3)),
    within,
  );
  final box = penBox(
    rect,
    6,
    style.handDrawn ? style.roughness * 2 : 0,
    text.length * 13 + rect.width.round(),
  );
  canvas
    ..drawPath(box, Paint()..color = fill)
    ..drawPath(
      box,
      Paint()
        ..color = style.foreground
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );
  painter.paint(canvas, rect.topLeft + const Offset(_slipPadding, 1.5));
}

/// Round prices with room between their labels, or evenly spaced ones where
/// the visible range is too small, or too flat, for round numbers.
List<ChartTick> _priceTicks(
  WiredChartPriceTransform transform,
  double labelHeight, {
  required int decimals,
  required String Function(WiredChartDecimal) label,
}) {
  final height = transform.bottom - transform.top;
  final percentage = transform.scale == WiredChartPriceScale.percentage;
  final low = transform.valueForPrice(transform.min);
  final high = transform.valueForPrice(transform.max);
  final count = (height / math.max(28, labelHeight * 1.6)).floor().clamp(1, 7);
  final finest = percentage ? 0.01 : math.pow(10, -decimals).toDouble();

  var most = const <ChartTick>[];
  if (low.isFinite && high.isFinite) {
    // Look among finer steps for enough round numbers to read between them.
    for (final parts in [count, count + 1, count * 2]) {
      final values =
          transform.scale == WiredChartPriceScale.logarithmic && high > low * 5
          ? _decades(low, high)
          : roundValues(low, high, parts, finest: finest);
      final ticks = <ChartTick>[];

      for (final value in values) {
        final y = percentage
            ? transform.bottom - (value - low) / (high - low) * height
            : transform.yForDouble(value);
        if (ticks.isNotEmpty && ticks.last.position - y < labelHeight + 1) {
          continue;
        }
        final name = percentage
            ? _formatPercentage(value)
            : label(WiredChartDecimal.parse(value.toStringAsFixed(decimals)));
        // Long prices in scientific notation can round to the same label.
        if (ticks.isNotEmpty && ticks.last.label == name) continue;
        ticks.add((position: y, label: name));
      }

      if (ticks.length > most.length) most = ticks;
      if (most.length >= 4) break;
    }
  }

  return most.length > 1 ? most : _evenTicks(transform, labelHeight, label);
}

/// 1, 2, and 5 times each power of ten between [low] and [high].
List<double> _decades(double low, double high) => [
  for (
    var power = (math.log(low) / math.ln10).floor();
    power <= (math.log(high) / math.ln10).ceil();
    power++
  )
    for (final step in const [1, 2, 5])
      if (step * math.pow(10.0, power).toDouble() case final value
          when value >= low && value <= high)
        value,
];

/// Up to five evenly spaced prices, thinned until their labels have room.
List<ChartTick> _evenTicks(
  WiredChartPriceTransform transform,
  double labelHeight,
  String Function(WiredChartDecimal) label,
) {
  final spacing = (transform.bottom - transform.top) / 4;
  var stride = 1;

  while (stride < 4 && spacing * stride < labelHeight + 2) {
    stride *= 2;
  }

  final centreOnly =
      transform.min == transform.max || spacing * stride < labelHeight + 2;

  return [
    for (var step = 4; step >= 0; step--)
      if (centreOnly ? step == 2 : step % stride == 0)
        (
          position: transform.top + spacing * step,
          label: label(transform.priceForY(transform.top + spacing * step)),
        ),
  ];
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String _dateLabel(DateTime time) => '${time.day} ${_months[time.month - 1]}';

String _clockLabel(DateTime time) =>
    '${time.hour.toString().padLeft(2, '0')}:'
    '${time.minute.toString().padLeft(2, '0')}';

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

({List<double> grid, List<ChartLabel> labels}) _layOutTimes(ChartScene scene) {
  final plot = scene.priceRect;
  final count = scene.timeTickCount;
  final empty = scene.candles.isEmpty;
  final hasAxes = scene.size.width >= 180 && scene.size.height >= 80;
  final even = [
    for (var step = 0; step < count; step++)
      plot.left + plot.width * (step + 0.5) / count,
  ];
  if (empty || !hasAxes) return (grid: even, labels: const []);
  final style = scene.textStyle.copyWith(fontSize: chartTimeFontSize);
  final top = scene.plotBottom + 8;
  Size measure(String label) => _measure(label, style, scene.textScaler);
  final first = scene.timeForX(plot.left);
  final last = scene.timeForX(plot.right);

  // A round time can fall where its label has no room, so look among finer
  // steps before giving up on them.
  final roomy = plot.width ~/ math.max(72, measure('00:00').width + 34);
  for (final parts in [
    if (roomy > 1) ...[roomy, roomy + 1, roomy * 2],
  ]) {
    final grid = <double>[];
    final labels = <ChartLabel>[];
    DateTime? named;

    for (final time in roundTimes(
      first,
      last,
      parts,
      interval: scene._interval,
    )) {
      final x = scene.xForTime(time);
      final midnight = time.hour == 0 && time.minute == 0 && time.second == 0;
      final label = scene._interval.inHours >= 24 || midnight
          ? _dateLabel(time)
          : scene._crossesDay && (named == null || !_sameDay(named, time))
          ? '${_dateLabel(time)} ${_clockLabel(time)}'
          : _clockLabel(time);
      final size = measure(label);
      final rect = Offset(x - size.width / 2, top) & size;
      if (labels.isNotEmpty && rect.left < labels.last.rect.right + 14) {
        continue;
      }
      if (x >= plot.left && x <= plot.right) grid.add(x);
      if (rect.left < 0 || rect.right > plot.right) continue;
      named = time;
      labels.add((rect: rect, label: label));
    }

    if (labels.length >= 2) return (grid: grid, labels: labels);
  }

  // One time in the middle of a narrow plot says nothing about how long the
  // plot spans, so it names both ends instead while there is room to.
  final ends = [scene.timeLabel(first), scene.timeLabel(last)];
  final sizes = [for (final end in ends) measure(end)];
  if (count <= 2 && sizes[0].width + sizes[1].width + 16 <= plot.width) {
    return (
      grid: [plot.left, plot.center.dx],
      labels: [
        (rect: Offset(plot.left, top) & sizes[0], label: ends[0]),
        (
          rect: Offset(plot.right - sizes[1].width, top) & sizes[1],
          label: ends[1],
        ),
      ],
    );
  }

  return (
    grid: even,
    labels: [
      for (final x in even)
        if (scene.timeLabel(scene.timeForX(x)) case final label)
          (
            rect: Rect.fromLTWH(
              math.max(
                0,
                x - math.min(measure(label).width, plot.width / count) / 2,
              ),
              top,
              math.min(measure(label).width, plot.width / count),
              measure(label).height,
            ),
            label: label,
          ),
    ],
  );
}

/// The levels relative strength is read by: below is oversold, above is
/// overbought.
const double _rsiLow = 30;
const double _rsiHigh = 70;

/// The stroke of ink beside the name of a line, and the room after it.
const double _swatchWidth = 16;
const double _swatchGap = 6;

/// The room between two names in a row.
const double _entryGap = 16;

/// The paper either side of the lettering on a slip.
const double _slipPadding = 6;

/// Lower-pane title and scale label size before text scaling.
const double _paneFontSize = 13;

/// Time axis label size before text scaling.
const double chartTimeFontSize = 14;

/// Gap between the plot's right edge and its axis labels.
const double _labelGap = 7;

/// The paper a price label keeps between itself and the chart's end edge, so a
/// frame drawn around the chart never crowds it.
const double _labelEdge = 14;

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

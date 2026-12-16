import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:skribble_charts/src/chart_data.dart';
import 'package:skribble_charts/src/chart_snapshot.dart';

/// A technical indicator calculated from closing prices.
@immutable
sealed class WiredChartIndicator {
  /// Creates an indicator description.
  const WiredChartIndicator();

  /// A concise label suitable for chart legends.
  String get label;

  /// Calculates values aligned one-for-one with [candles].
  ///
  /// Values that need more history are represented by `null`. Calculations use
  /// double precision after reading each exact candle close. Extreme magnitudes
  /// are scaled during calculation to avoid intermediate overflow. Inputs that
  /// overflow or underflow a double, and nonfinite outputs, throw [ArgumentError].
  WiredIndicatorResult calculate(List<WiredChartCandle> candles) {
    _validate();

    if (candles is ChartCandleSnapshot) {
      final incremental = _tryCalculateIncremental(
        candles,
        <WiredChartIndicator>[
          this,
        ],
      );
      if (incremental != null) {
        return incremental[this]!;
      }
    }

    return _calculate(_IndicatorInput(candles));
  }

  void _validate();

  WiredIndicatorResult _calculate(_IndicatorInput input);

  _IndicatorPrefixState _buildPrefixState(WiredChartChunkedList<double> closes);

  /// Encodes this indicator as a JSON-compatible map.
  Map<String, Object?> toJson();

  /// Decodes and validates an indicator description.
  ///
  /// Throws a [FormatException] when a required field is missing or invalid.
  static WiredChartIndicator fromJson(Map<String, Object?> json) {
    final type = json['type'];

    if (type is! String) {
      throw const FormatException('Indicator type must be a string');
    }

    return switch (type) {
      'sma' => WiredSma(period: _readPositiveInt(json, 'period')),
      'ema' => WiredEma(period: _readPositiveInt(json, 'period')),
      'rsi' => WiredRsi(period: _readPositiveInt(json, 'period')),
      'macd' => WiredMacd(
        fastPeriod: _readPositiveInt(json, 'fastPeriod'),
        slowPeriod: _readPositiveInt(json, 'slowPeriod'),
        signalPeriod: _readPositiveInt(json, 'signalPeriod'),
      ),
      'bollingerBands' => WiredBollingerBands(
        period: _readPositiveInt(json, 'period'),
        deviations: _readNonNegativeDouble(json, 'deviations'),
      ),
      _ => throw FormatException('Unknown indicator type: $type'),
    };
  }
}

/// Calculates several indicators with one validated close-price projection.
///
/// When [candles] is an immutable [ChartCandleSnapshot], finalized prefix state
/// is reused across live trailing corrections and bar appends so each update
/// evaluates only the trailing bar in O(1) time.
///
/// This is an internal rendering entry point. Call [WiredChartIndicator.calculate]
/// when calculating one indicator directly.
@internal
Map<WiredChartIndicator, WiredIndicatorResult> calculateWiredChartIndicators(
  List<WiredChartCandle> candles,
  Iterable<WiredChartIndicator> indicators,
) {
  final unique = <WiredChartIndicator>[];
  final seen = <WiredChartIndicator>{};

  for (final indicator in indicators) {
    if (seen.add(indicator)) {
      indicator._validate();
      unique.add(indicator);
    }
  }

  if (unique.isEmpty) {
    return const {};
  }

  if (candles is ChartCandleSnapshot) {
    final incremental = _tryCalculateIncremental(candles, unique);
    if (incremental != null) {
      return Map.unmodifiable(incremental);
    }
  }

  final input = _IndicatorInput(candles);

  return Map.unmodifiable({
    for (final indicator in unique) indicator: indicator._calculate(input),
  });
}

/// A simple moving average over the latest [period] closing prices.
final class WiredSma extends WiredChartIndicator {
  /// Creates a simple moving average description.
  const WiredSma({this.period = 20});

  /// Number of closing prices in each average.
  final int period;

  @override
  String get label => 'SMA $period';

  @override
  void _validate() => _validatePositivePeriod(period, 'period');

  @override
  WiredIndicatorResult _calculate(_IndicatorInput input) {
    final closes = input.closes;
    final values = _simpleMovingAverage(closes, period);

    return WiredIndicatorResult._trusted(
      lines: [
        WiredIndicatorLine._fromOwned(
          label: label,
          values: _restoreScale(values, input.scale),
        ),
      ],
    );
  }

  @override
  _IndicatorPrefixState _buildPrefixState(
    WiredChartChunkedList<double> closes,
  ) {
    final values = List<double?>.filled(closes.length, null);
    var sum = 0.0;

    for (var index = 0; index < closes.length; index++) {
      sum += closes[index];

      if (index >= period) {
        sum -= closes[index - period];
      }

      if (index >= period - 1) {
        final avg = sum / period;
        _validateFiniteValue(avg, label, index);
        values[index] = avg;
      }
    }

    return _SmaPrefixState(
      label: label,
      period: period,
      prefixValues: WiredChartChunkedList<double?>.fromSlice(
        values,
        values.length,
      ),
      rollingSum: sum,
    );
  }

  @override
  Map<String, Object?> toJson() => {'type': 'sma', 'period': period};

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is WiredSma && period == other.period;

  @override
  int get hashCode => Object.hash(WiredSma, period);
}

/// An exponential moving average seeded by a simple moving average.
final class WiredEma extends WiredChartIndicator {
  /// Creates an exponential moving average description.
  const WiredEma({this.period = 20});

  /// Number of closing prices used by the smoothing factor.
  final int period;

  @override
  String get label => 'EMA $period';

  @override
  void _validate() => _validatePositivePeriod(period, 'period');

  @override
  WiredIndicatorResult _calculate(_IndicatorInput input) {
    final closes = input.closes;
    final values = _exponentialMovingAverage(closes, period);

    return WiredIndicatorResult._trusted(
      lines: [
        WiredIndicatorLine._fromOwned(
          label: label,
          values: _restoreScale(values, input.scale),
        ),
      ],
    );
  }

  @override
  _IndicatorPrefixState _buildPrefixState(
    WiredChartChunkedList<double> closes,
  ) {
    final length = closes.length;
    final values = List<double?>.filled(length, null);
    var seedSum = 0.0;
    double? lastEma;

    if (length < period) {
      for (var index = 0; index < length; index++) {
        seedSum += closes[index];
      }
    } else {
      for (var index = 0; index < period; index++) {
        seedSum += closes[index];
      }
      var average = seedSum / period;
      _validateFiniteValue(average, label, period - 1);
      values[period - 1] = average;
      final multiplier = 2 / (period + 1);

      for (var index = period; index < length; index++) {
        average += (closes[index] - average) * multiplier;
        _validateFiniteValue(average, label, index);
        values[index] = average;
      }
      lastEma = average;
    }

    return _EmaPrefixState(
      label: label,
      period: period,
      prefixValues: WiredChartChunkedList<double?>.fromSlice(values, length),
      seedSum: seedSum,
      lastEma: lastEma,
    );
  }

  @override
  Map<String, Object?> toJson() => {'type': 'ema', 'period': period};

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is WiredEma && period == other.period;

  @override
  int get hashCode => Object.hash(WiredEma, period);
}

/// Wilder's relative strength index over closing-price changes.
final class WiredRsi extends WiredChartIndicator {
  /// Creates a relative strength index description.
  const WiredRsi({this.period = 14});

  /// Number of price changes used by Wilder smoothing.
  final int period;

  @override
  String get label => 'RSI $period';

  @override
  void _validate() => _validatePositivePeriod(period, 'period');

  @override
  WiredIndicatorResult _calculate(_IndicatorInput input) {
    final closes = input.closes;
    final values = List<double?>.filled(closes.length, null);

    if (closes.length <= period) {
      return WiredIndicatorResult._trusted(
        lines: [WiredIndicatorLine._fromOwned(label: label, values: values)],
      );
    }

    var averageGain = 0.0;
    var averageLoss = 0.0;

    for (var index = 1; index <= period; index++) {
      final change = closes[index] - closes[index - 1];
      averageGain += math.max(change, 0);
      averageLoss += math.max(-change, 0);
    }

    averageGain /= period;
    averageLoss /= period;
    values[period] = _relativeStrengthIndex(averageGain, averageLoss);

    for (var index = period + 1; index < closes.length; index++) {
      final change = closes[index] - closes[index - 1];
      final gain = math.max(change, 0);
      final loss = math.max(-change, 0);

      averageGain = (averageGain * (period - 1) + gain) / period;
      averageLoss = (averageLoss * (period - 1) + loss) / period;
      values[index] = _relativeStrengthIndex(averageGain, averageLoss);
    }

    return WiredIndicatorResult._trusted(
      lines: [WiredIndicatorLine._fromOwned(label: label, values: values)],
    );
  }

  @override
  _IndicatorPrefixState _buildPrefixState(
    WiredChartChunkedList<double> closes,
  ) {
    final length = closes.length;
    final values = List<double?>.filled(length, null);
    var averageGain = 0.0;
    var averageLoss = 0.0;

    if (length > 1) {
      final seedLimit = math.min(length - 1, period);
      for (var index = 1; index <= seedLimit; index++) {
        final change = closes[index] - closes[index - 1];
        averageGain += math.max(change, 0);
        averageLoss += math.max(-change, 0);
      }
      if (length > period) {
        averageGain /= period;
        averageLoss /= period;
        final seedRsi = _relativeStrengthIndex(averageGain, averageLoss);
        _validateFiniteValue(seedRsi, label, period);
        values[period] = seedRsi;

        for (var index = period + 1; index < length; index++) {
          final change = closes[index] - closes[index - 1];
          final gain = math.max(change, 0);
          final loss = math.max(-change, 0);
          averageGain = (averageGain * (period - 1) + gain) / period;
          averageLoss = (averageLoss * (period - 1) + loss) / period;
          final rsi = _relativeStrengthIndex(averageGain, averageLoss);
          _validateFiniteValue(rsi, label, index);
          values[index] = rsi;
        }
      }
    }

    return _RsiPrefixState(
      label: label,
      period: period,
      prefixValues: WiredChartChunkedList<double?>.fromSlice(values, length),
      averageGain: averageGain,
      averageLoss: averageLoss,
      lastClose: length > 0 ? closes[length - 1] : null,
    );
  }

  @override
  Map<String, Object?> toJson() => {'type': 'rsi', 'period': period};

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is WiredRsi && period == other.period;

  @override
  int get hashCode => Object.hash(WiredRsi, period);
}

/// Moving average convergence divergence with a signal line and histogram.
final class WiredMacd extends WiredChartIndicator {
  /// Creates a MACD description.
  const WiredMacd({
    this.fastPeriod = 12,
    this.slowPeriod = 26,
    this.signalPeriod = 9,
  });

  /// Period of the faster exponential moving average.
  final int fastPeriod;

  /// Period of the slower exponential moving average.
  final int slowPeriod;

  /// Period of the exponential average over MACD values.
  final int signalPeriod;

  @override
  String get label => 'MACD $fastPeriod, $slowPeriod, $signalPeriod';

  @override
  void _validate() {
    _validatePositivePeriod(fastPeriod, 'fastPeriod');
    _validatePositivePeriod(slowPeriod, 'slowPeriod');
    _validatePositivePeriod(signalPeriod, 'signalPeriod');
  }

  @override
  WiredIndicatorResult _calculate(_IndicatorInput input) {
    final closes = input.closes;
    final fast = _exponentialMovingAverage(closes, fastPeriod);
    final slow = _exponentialMovingAverage(closes, slowPeriod);
    final macd = List<double?>.filled(closes.length, null);

    for (var index = 0; index < closes.length; index++) {
      final fastValue = fast[index];
      final slowValue = slow[index];

      if (fastValue != null && slowValue != null) {
        macd[index] = fastValue - slowValue;
      }
    }

    final signal = _emaOfNullable(macd, signalPeriod);
    final histogram = List<double?>.filled(closes.length, null);

    for (var index = 0; index < closes.length; index++) {
      final macdValue = macd[index];
      final signalValue = signal[index];

      if (macdValue != null && signalValue != null) {
        histogram[index] = macdValue - signalValue;
      }
    }

    return WiredIndicatorResult._fromOwned(
      lines: [
        WiredIndicatorLine._fromOwned(
          label: 'MACD',
          values: _restoreScale(macd, input.scale),
        ),
        WiredIndicatorLine._fromOwned(
          label: 'Signal',
          values: _restoreScale(signal, input.scale),
        ),
      ],
      histogram: _restoreScale(histogram, input.scale),
    );
  }

  @override
  _IndicatorPrefixState _buildPrefixState(
    WiredChartChunkedList<double> closes,
  ) {
    final length = closes.length;
    final macdValues = List<double?>.filled(length, null);
    final signalValues = List<double?>.filled(length, null);
    final histogramValues = List<double?>.filled(length, null);

    var fastSeedSum = 0.0;
    double? fastLastEma;
    final fastMultiplier = 2 / (fastPeriod + 1);

    var slowSeedSum = 0.0;
    double? slowLastEma;
    final slowMultiplier = 2 / (slowPeriod + 1);

    var signalSeen = 0;
    var signalSeedSum = 0.0;
    double? signalLastEma;
    final signalMultiplier = 2 / (signalPeriod + 1);

    for (var index = 0; index < length; index++) {
      final close = closes[index];

      double? fastValue;
      if (index < fastPeriod - 1) {
        fastSeedSum += close;
      } else if (index == fastPeriod - 1) {
        fastSeedSum += close;
        fastLastEma = fastSeedSum / fastPeriod;
        fastValue = fastLastEma;
      } else {
        fastLastEma = fastLastEma! + (close - fastLastEma) * fastMultiplier;
        fastValue = fastLastEma;
      }

      double? slowValue;
      if (index < slowPeriod - 1) {
        slowSeedSum += close;
      } else if (index == slowPeriod - 1) {
        slowSeedSum += close;
        slowLastEma = slowSeedSum / slowPeriod;
        slowValue = slowLastEma;
      } else {
        slowLastEma = slowLastEma! + (close - slowLastEma) * slowMultiplier;
        slowValue = slowLastEma;
      }

      double? macdValue;
      if (fastValue != null && slowValue != null) {
        macdValue = fastValue - slowValue;
        _validateFiniteValue(macdValue, 'MACD', index);
        macdValues[index] = macdValue;
      }

      double? signalValue;
      if (macdValue != null) {
        signalSeen++;
        if (signalSeen < signalPeriod) {
          signalSeedSum += macdValue;
        } else if (signalSeen == signalPeriod) {
          signalSeedSum += macdValue;
          signalLastEma = signalSeedSum / signalPeriod;
          signalValue = signalLastEma;
          _validateFiniteValue(signalValue, 'Signal', index);
          signalValues[index] = signalValue;
        } else {
          signalLastEma =
              signalLastEma! + (macdValue - signalLastEma) * signalMultiplier;
          signalValue = signalLastEma;
          _validateFiniteValue(signalValue, 'Signal', index);
          signalValues[index] = signalValue;
        }
      }

      if (macdValue != null && signalValue != null) {
        final hist = macdValue - signalValue;
        _validateFiniteValue(hist, 'histogram', index);
        histogramValues[index] = hist;
      }
    }

    return _MacdPrefixState(
      fastPeriod: fastPeriod,
      slowPeriod: slowPeriod,
      signalPeriod: signalPeriod,
      macdValues: WiredChartChunkedList<double?>.fromSlice(macdValues, length),
      signalValues: WiredChartChunkedList<double?>.fromSlice(
        signalValues,
        length,
      ),
      histogramValues: WiredChartChunkedList<double?>.fromSlice(
        histogramValues,
        length,
      ),
      fastSeedSum: fastSeedSum,
      fastLastEma: fastLastEma,
      slowSeedSum: slowSeedSum,
      slowLastEma: slowLastEma,
      signalSeen: signalSeen,
      signalSeedSum: signalSeedSum,
      signalLastEma: signalLastEma,
    );
  }

  @override
  Map<String, Object?> toJson() => {
    'type': 'macd',
    'fastPeriod': fastPeriod,
    'slowPeriod': slowPeriod,
    'signalPeriod': signalPeriod,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WiredMacd &&
          fastPeriod == other.fastPeriod &&
          slowPeriod == other.slowPeriod &&
          signalPeriod == other.signalPeriod;

  @override
  int get hashCode => Object.hash(
    WiredMacd,
    fastPeriod,
    slowPeriod,
    signalPeriod,
  );
}

/// A moving average surrounded by population-standard-deviation bands.
final class WiredBollingerBands extends WiredChartIndicator {
  /// Creates a Bollinger Bands description.
  const WiredBollingerBands({this.period = 20, this.deviations = 2.0});

  /// Number of closing prices in each rolling population.
  final int period;

  /// Population-standard-deviation multiplier for the outer bands.
  final double deviations;

  @override
  String get label => 'Bollinger Bands $period, $deviations';

  @override
  void _validate() {
    _validatePositivePeriod(period, 'period');
    _validateDeviations(deviations);
  }

  @override
  WiredIndicatorResult _calculate(_IndicatorInput input) {
    final closes = input.closes;
    final upper = List<double?>.filled(closes.length, null);
    final middle = List<double?>.filled(closes.length, null);
    final lower = List<double?>.filled(closes.length, null);
    final window = _RollingPopulation();

    for (var index = 0; index < closes.length; index++) {
      window.add(closes[index]);

      if (window.length > period) {
        window.remove(closes[index - period]);
      }

      if (window.length == period) {
        final mean = window.mean;
        final distance = math.sqrt(window.variance) * deviations;
        upper[index] = mean + distance;
        middle[index] = mean;
        lower[index] = mean - distance;
      }
    }

    return WiredIndicatorResult._trusted(
      lines: [
        WiredIndicatorLine._fromOwned(
          label: 'Upper',
          values: _restoreScale(upper, input.scale),
        ),
        WiredIndicatorLine._fromOwned(
          label: 'Middle',
          values: _restoreScale(middle, input.scale),
        ),
        WiredIndicatorLine._fromOwned(
          label: 'Lower',
          values: _restoreScale(lower, input.scale),
        ),
      ],
    );
  }

  @override
  _IndicatorPrefixState _buildPrefixState(
    WiredChartChunkedList<double> closes,
  ) {
    final length = closes.length;
    final upper = List<double?>.filled(length, null);
    final middle = List<double?>.filled(length, null);
    final lower = List<double?>.filled(length, null);
    final window = _RollingPopulation();

    for (var index = 0; index < length; index++) {
      window.add(closes[index]);

      if (window.length > period) {
        window.remove(closes[index - period]);
      }

      if (window.length == period) {
        final mean = window.mean;
        final distance = math.sqrt(window.variance) * deviations;
        final u = mean + distance;
        final l = mean - distance;
        _validateFiniteValue(u, 'Upper', index);
        _validateFiniteValue(mean, 'Middle', index);
        _validateFiniteValue(l, 'Lower', index);
        upper[index] = u;
        middle[index] = mean;
        lower[index] = l;
      }
    }

    return _BollingerPrefixState(
      period: period,
      deviations: deviations,
      upperValues: WiredChartChunkedList<double?>.fromSlice(upper, length),
      middleValues: WiredChartChunkedList<double?>.fromSlice(middle, length),
      lowerValues: WiredChartChunkedList<double?>.fromSlice(lower, length),
      popLength: window.length,
      popMean: window.mean,
      popSumSq: window._sumOfSquaredDistances,
    );
  }

  @override
  Map<String, Object?> toJson() => {
    'type': 'bollingerBands',
    'period': period,
    'deviations': deviations,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WiredBollingerBands &&
          period == other.period &&
          deviations == other.deviations;

  @override
  int get hashCode => Object.hash(WiredBollingerBands, period, deviations);
}

final _prefixCache = Expando<_PrefixIndicatorCache>(
  'skribble chart indicator prefix cache',
);

bool _isUnscaledMagnitude(double magnitude) =>
    magnitude == 0 || (magnitude >= 1e-100 && magnitude <= 1e100);

Map<WiredChartIndicator, WiredIndicatorResult>? _tryCalculateIncremental(
  ChartCandleSnapshot snapshot,
  List<WiredChartIndicator> indicators,
) {
  final tail = snapshot.tail;
  if (tail == null) {
    const emptyInput = _IndicatorInput._(<double>[], 1);
    return <WiredChartIndicator, WiredIndicatorResult>{
      for (final indicator in indicators)
        indicator: indicator._calculate(emptyInput),
    };
  }

  final prefix = snapshot.prefix;
  final prefixCache = _getOrBuildPrefixCache(prefix);
  final tailClose = _finiteClose(tail, prefix.length);

  final combinedMaxAbs = math.max(prefixCache.maxAbs, tailClose.abs());
  if (!prefixCache.isUnscaled || !_isUnscaledMagnitude(combinedMaxAbs)) {
    return null;
  }

  final results = <WiredChartIndicator, WiredIndicatorResult>{};
  for (final indicator in indicators) {
    final state = prefixCache.states[indicator] ??= indicator._buildPrefixState(
      prefixCache.rawCloses,
    );
    results[indicator] = state.evaluateWithTail(
      prefixCache.rawCloses,
      tailClose,
    );
  }

  return results;
}

_PrefixIndicatorCache _getOrBuildPrefixCache(
  WiredChartChunkedList<WiredChartCandle> prefix,
) {
  final existing = _prefixCache[prefix];
  if (existing != null) return existing;

  final parent = prefix.parentPrefix?.target;
  final appended = prefix.appendedValue;
  if (parent != null && appended != null) {
    final parentCache = _prefixCache[parent];
    if (parentCache != null) {
      final appendedClose = _finiteClose(appended, parent.length);
      final nextMaxAbs = math.max(parentCache.maxAbs, appendedClose.abs());
      final nextUnscaled =
          parentCache.isUnscaled && _isUnscaledMagnitude(nextMaxAbs);
      final nextCloses = parentCache.rawCloses.append(appendedClose);
      final nextStates = <WiredChartIndicator, _IndicatorPrefixState>{};
      if (nextUnscaled) {
        for (final entry in parentCache.states.entries) {
          nextStates[entry.key] = entry.value.advance(
            parentCache.rawCloses,
            appendedClose,
          );
        }
      }
      final advanced = _PrefixIndicatorCache(
        rawCloses: nextCloses,
        maxAbs: nextMaxAbs,
        isUnscaled: nextUnscaled,
        states: nextStates,
      );
      _prefixCache[prefix] = advanced;
      return advanced;
    }
  }

  final length = prefix.length;
  final closes = List<double>.filled(length, 0);
  var maxAbs = 0.0;
  for (var index = 0; index < length; index++) {
    final close = _finiteClose(prefix[index], index);
    closes[index] = close;
    final absClose = close.abs();
    if (absClose > maxAbs) maxAbs = absClose;
  }

  final built = _PrefixIndicatorCache(
    rawCloses: WiredChartChunkedList<double>.fromSlice(closes, length),
    maxAbs: maxAbs,
    isUnscaled: _isUnscaledMagnitude(maxAbs),
    states: <WiredChartIndicator, _IndicatorPrefixState>{},
  );
  _prefixCache[prefix] = built;
  return built;
}

final class _PrefixIndicatorCache {
  _PrefixIndicatorCache({
    required this.rawCloses,
    required this.maxAbs,
    required this.isUnscaled,
    required this.states,
  });

  final WiredChartChunkedList<double> rawCloses;
  final double maxAbs;
  final bool isUnscaled;
  final Map<WiredChartIndicator, _IndicatorPrefixState> states;
}

abstract final class _IndicatorPrefixState {
  WiredIndicatorResult evaluateWithTail(
    WiredChartChunkedList<double> prefixCloses,
    double tailClose,
  );

  _IndicatorPrefixState advance(
    WiredChartChunkedList<double> prefixCloses,
    double nextClose,
  );
}

final class _SmaPrefixState extends _IndicatorPrefixState {
  _SmaPrefixState({
    required this.label,
    required this.period,
    required this.prefixValues,
    required this.rollingSum,
  });

  final String label;
  final int period;
  final WiredChartChunkedList<double?> prefixValues;
  final double rollingSum;

  (double, double?) _step(
    WiredChartChunkedList<double> prefixCloses,
    double value,
  ) {
    final index = prefixCloses.length;
    var nextSum = rollingSum + value;
    if (index >= period) {
      nextSum -= prefixCloses[index - period];
    }
    final nextValue = index >= period - 1 ? nextSum / period : null;
    _validateFiniteValue(nextValue, label, index);
    return (nextSum, nextValue);
  }

  @override
  WiredIndicatorResult evaluateWithTail(
    WiredChartChunkedList<double> prefixCloses,
    double tailClose,
  ) {
    final (_, tailValue) = _step(prefixCloses, tailClose);
    return WiredIndicatorResult._trusted(
      lines: [
        WiredIndicatorLine._trusted(
          label: label,
          values: WiredChartTailList<double?>(prefixValues, tailValue),
        ),
      ],
    );
  }

  @override
  _IndicatorPrefixState advance(
    WiredChartChunkedList<double> prefixCloses,
    double nextClose,
  ) {
    final (nextSum, nextValue) = _step(prefixCloses, nextClose);
    return _SmaPrefixState(
      label: label,
      period: period,
      prefixValues: prefixValues.append(nextValue),
      rollingSum: nextSum,
    );
  }
}

final class _EmaPrefixState extends _IndicatorPrefixState {
  _EmaPrefixState({
    required this.label,
    required this.period,
    required this.prefixValues,
    required this.seedSum,
    required this.lastEma,
  });

  final String label;
  final int period;
  final WiredChartChunkedList<double?> prefixValues;
  final double seedSum;
  final double? lastEma;

  (double, double?, double?) _step(
    WiredChartChunkedList<double> prefixCloses,
    double value,
  ) {
    final index = prefixCloses.length;
    if (index < period - 1) {
      return (seedSum + value, null, null);
    }
    if (index == period - 1) {
      final nextSeed = seedSum + value;
      final avg = nextSeed / period;
      _validateFiniteValue(avg, label, index);
      return (nextSeed, avg, avg);
    }
    final multiplier = 2 / (period + 1);
    final avg = lastEma! + (value - lastEma!) * multiplier;
    _validateFiniteValue(avg, label, index);
    return (seedSum, avg, avg);
  }

  @override
  WiredIndicatorResult evaluateWithTail(
    WiredChartChunkedList<double> prefixCloses,
    double tailClose,
  ) {
    final (_, _, tailValue) = _step(prefixCloses, tailClose);
    return WiredIndicatorResult._trusted(
      lines: [
        WiredIndicatorLine._trusted(
          label: label,
          values: WiredChartTailList<double?>(prefixValues, tailValue),
        ),
      ],
    );
  }

  @override
  _IndicatorPrefixState advance(
    WiredChartChunkedList<double> prefixCloses,
    double nextClose,
  ) {
    final (nextSeed, nextLastEma, nextValue) = _step(prefixCloses, nextClose);
    return _EmaPrefixState(
      label: label,
      period: period,
      prefixValues: prefixValues.append(nextValue),
      seedSum: nextSeed,
      lastEma: nextLastEma,
    );
  }
}

final class _RsiPrefixState extends _IndicatorPrefixState {
  _RsiPrefixState({
    required this.label,
    required this.period,
    required this.prefixValues,
    required this.averageGain,
    required this.averageLoss,
    required this.lastClose,
  });

  final String label;
  final int period;
  final WiredChartChunkedList<double?> prefixValues;
  final double averageGain;
  final double averageLoss;
  final double? lastClose;

  (double, double, double?) _step(
    WiredChartChunkedList<double> prefixCloses,
    double value,
  ) {
    final index = prefixCloses.length;
    if (index == 0) {
      return (0.0, 0.0, null);
    }
    final change = value - lastClose!;
    final gain = math.max(change, 0);
    final loss = math.max(-change, 0);

    if (index < period) {
      return (averageGain + gain, averageLoss + loss, null);
    }
    if (index == period) {
      final nextGain = (averageGain + gain) / period;
      final nextLoss = (averageLoss + loss) / period;
      final rsi = _relativeStrengthIndex(nextGain, nextLoss);
      _validateFiniteValue(rsi, label, index);
      return (nextGain, nextLoss, rsi);
    }
    final nextGain = (averageGain * (period - 1) + gain) / period;
    final nextLoss = (averageLoss * (period - 1) + loss) / period;
    final rsi = _relativeStrengthIndex(nextGain, nextLoss);
    _validateFiniteValue(rsi, label, index);
    return (nextGain, nextLoss, rsi);
  }

  @override
  WiredIndicatorResult evaluateWithTail(
    WiredChartChunkedList<double> prefixCloses,
    double tailClose,
  ) {
    final (_, _, tailValue) = _step(prefixCloses, tailClose);
    return WiredIndicatorResult._trusted(
      lines: [
        WiredIndicatorLine._trusted(
          label: label,
          values: WiredChartTailList<double?>(prefixValues, tailValue),
        ),
      ],
    );
  }

  @override
  _IndicatorPrefixState advance(
    WiredChartChunkedList<double> prefixCloses,
    double nextClose,
  ) {
    final (nextGain, nextLoss, nextValue) = _step(prefixCloses, nextClose);
    return _RsiPrefixState(
      label: label,
      period: period,
      prefixValues: prefixValues.append(nextValue),
      averageGain: nextGain,
      averageLoss: nextLoss,
      lastClose: nextClose,
    );
  }
}

final class _MacdStep {
  const _MacdStep({
    required this.macdValue,
    required this.signalValue,
    required this.histogramValue,
    required this.fastSeedSum,
    required this.fastLastEma,
    required this.slowSeedSum,
    required this.slowLastEma,
    required this.signalSeen,
    required this.signalSeedSum,
    required this.signalLastEma,
  });

  final double? macdValue;
  final double? signalValue;
  final double? histogramValue;
  final double fastSeedSum;
  final double? fastLastEma;
  final double slowSeedSum;
  final double? slowLastEma;
  final int signalSeen;
  final double signalSeedSum;
  final double? signalLastEma;
}

final class _MacdPrefixState extends _IndicatorPrefixState {
  _MacdPrefixState({
    required this.fastPeriod,
    required this.slowPeriod,
    required this.signalPeriod,
    required this.macdValues,
    required this.signalValues,
    required this.histogramValues,
    required this.fastSeedSum,
    required this.fastLastEma,
    required this.slowSeedSum,
    required this.slowLastEma,
    required this.signalSeen,
    required this.signalSeedSum,
    required this.signalLastEma,
  });

  final int fastPeriod;
  final int slowPeriod;
  final int signalPeriod;
  final WiredChartChunkedList<double?> macdValues;
  final WiredChartChunkedList<double?> signalValues;
  final WiredChartChunkedList<double?> histogramValues;
  final double fastSeedSum;
  final double? fastLastEma;
  final double slowSeedSum;
  final double? slowLastEma;
  final int signalSeen;
  final double signalSeedSum;
  final double? signalLastEma;

  _MacdStep _step(WiredChartChunkedList<double> prefixCloses, double value) {
    final index = prefixCloses.length;

    var nextFastSeed = fastSeedSum;
    var nextFastEma = fastLastEma;
    double? fastValue;
    if (index < fastPeriod - 1) {
      nextFastSeed += value;
    } else if (index == fastPeriod - 1) {
      nextFastSeed += value;
      nextFastEma = nextFastSeed / fastPeriod;
      fastValue = nextFastEma;
    } else {
      nextFastEma =
          nextFastEma! + (value - nextFastEma) * (2 / (fastPeriod + 1));
      fastValue = nextFastEma;
    }

    var nextSlowSeed = slowSeedSum;
    var nextSlowEma = slowLastEma;
    double? slowValue;
    if (index < slowPeriod - 1) {
      nextSlowSeed += value;
    } else if (index == slowPeriod - 1) {
      nextSlowSeed += value;
      nextSlowEma = nextSlowSeed / slowPeriod;
      slowValue = nextSlowEma;
    } else {
      nextSlowEma =
          nextSlowEma! + (value - nextSlowEma) * (2 / (slowPeriod + 1));
      slowValue = nextSlowEma;
    }

    final macdValue = fastValue != null && slowValue != null
        ? fastValue - slowValue
        : null;
    _validateFiniteValue(macdValue, 'MACD', index);

    var nextSignalSeen = signalSeen;
    var nextSignalSeed = signalSeedSum;
    var nextSignalEma = signalLastEma;
    double? signalValue;
    if (macdValue != null) {
      nextSignalSeen++;
      if (nextSignalSeen < signalPeriod) {
        nextSignalSeed += macdValue;
      } else if (nextSignalSeen == signalPeriod) {
        nextSignalSeed += macdValue;
        nextSignalEma = nextSignalSeed / signalPeriod;
        signalValue = nextSignalEma;
      } else {
        nextSignalEma =
            nextSignalEma! +
            (macdValue - nextSignalEma) * (2 / (signalPeriod + 1));
        signalValue = nextSignalEma;
      }
    }
    _validateFiniteValue(signalValue, 'Signal', index);

    final histogramValue = macdValue != null && signalValue != null
        ? macdValue - signalValue
        : null;
    _validateFiniteValue(histogramValue, 'histogram', index);

    return _MacdStep(
      macdValue: macdValue,
      signalValue: signalValue,
      histogramValue: histogramValue,
      fastSeedSum: nextFastSeed,
      fastLastEma: nextFastEma,
      slowSeedSum: nextSlowSeed,
      slowLastEma: nextSlowEma,
      signalSeen: nextSignalSeen,
      signalSeedSum: nextSignalSeed,
      signalLastEma: nextSignalEma,
    );
  }

  @override
  WiredIndicatorResult evaluateWithTail(
    WiredChartChunkedList<double> prefixCloses,
    double tailClose,
  ) {
    final step = _step(prefixCloses, tailClose);
    return WiredIndicatorResult._trusted(
      lines: [
        WiredIndicatorLine._trusted(
          label: 'MACD',
          values: WiredChartTailList<double?>(macdValues, step.macdValue),
        ),
        WiredIndicatorLine._trusted(
          label: 'Signal',
          values: WiredChartTailList<double?>(signalValues, step.signalValue),
        ),
      ],
      histogram: WiredChartTailList<double?>(
        histogramValues,
        step.histogramValue,
      ),
    );
  }

  @override
  _IndicatorPrefixState advance(
    WiredChartChunkedList<double> prefixCloses,
    double nextClose,
  ) {
    final step = _step(prefixCloses, nextClose);
    return _MacdPrefixState(
      fastPeriod: fastPeriod,
      slowPeriod: slowPeriod,
      signalPeriod: signalPeriod,
      macdValues: macdValues.append(step.macdValue),
      signalValues: signalValues.append(step.signalValue),
      histogramValues: histogramValues.append(step.histogramValue),
      fastSeedSum: step.fastSeedSum,
      fastLastEma: step.fastLastEma,
      slowSeedSum: step.slowSeedSum,
      slowLastEma: step.slowLastEma,
      signalSeen: step.signalSeen,
      signalSeedSum: step.signalSeedSum,
      signalLastEma: step.signalLastEma,
    );
  }
}

final class _BollingerPrefixState extends _IndicatorPrefixState {
  _BollingerPrefixState({
    required this.period,
    required this.deviations,
    required this.upperValues,
    required this.middleValues,
    required this.lowerValues,
    required this.popLength,
    required this.popMean,
    required this.popSumSq,
  });

  final int period;
  final double deviations;
  final WiredChartChunkedList<double?> upperValues;
  final WiredChartChunkedList<double?> middleValues;
  final WiredChartChunkedList<double?> lowerValues;
  final int popLength;
  final double popMean;
  final double popSumSq;

  (_RollingPopulation, double?, double?, double?) _step(
    WiredChartChunkedList<double> prefixCloses,
    double value,
  ) {
    final index = prefixCloses.length;
    final window = _RollingPopulation.copy(popLength, popMean, popSumSq)
      ..add(value);
    if (window.length > period) {
      window.remove(prefixCloses[index - period]);
    }
    double? u;
    double? m;
    double? l;
    if (window.length == period) {
      m = window.mean;
      final distance = math.sqrt(window.variance) * deviations;
      u = m + distance;
      l = m - distance;
      _validateFiniteValue(u, 'Upper', index);
      _validateFiniteValue(m, 'Middle', index);
      _validateFiniteValue(l, 'Lower', index);
    }
    return (window, u, m, l);
  }

  @override
  WiredIndicatorResult evaluateWithTail(
    WiredChartChunkedList<double> prefixCloses,
    double tailClose,
  ) {
    final (_, u, m, l) = _step(prefixCloses, tailClose);
    return WiredIndicatorResult._trusted(
      lines: [
        WiredIndicatorLine._trusted(
          label: 'Upper',
          values: WiredChartTailList<double?>(upperValues, u),
        ),
        WiredIndicatorLine._trusted(
          label: 'Middle',
          values: WiredChartTailList<double?>(middleValues, m),
        ),
        WiredIndicatorLine._trusted(
          label: 'Lower',
          values: WiredChartTailList<double?>(lowerValues, l),
        ),
      ],
    );
  }

  @override
  _IndicatorPrefixState advance(
    WiredChartChunkedList<double> prefixCloses,
    double nextClose,
  ) {
    final (window, u, m, l) = _step(prefixCloses, nextClose);
    return _BollingerPrefixState(
      period: period,
      deviations: deviations,
      upperValues: upperValues.append(u),
      middleValues: middleValues.append(m),
      lowerValues: lowerValues.append(l),
      popLength: window.length,
      popMean: window.mean,
      popSumSq: window._sumOfSquaredDistances,
    );
  }
}

final class _IndicatorInput {
  factory _IndicatorInput(List<WiredChartCandle> candles) {
    final closes = _finiteCloses(candles);

    return _IndicatorInput._(closes, _normalizeCloses(closes));
  }

  const _IndicatorInput._(this.closes, this.scale);

  final List<double> closes;
  final double scale;
}

/// The aligned line and optional histogram values produced by an indicator.
@immutable
final class WiredIndicatorResult {
  /// Creates an immutable indicator result; nonfinite histogram values throw.
  WiredIndicatorResult({
    required List<WiredIndicatorLine> lines,
    List<double?>? histogram,
  }) : lines = List.unmodifiable(lines),
       histogram = histogram == null ? null : List.unmodifiable(histogram) {
    if (histogram != null) _validateFiniteValues(histogram, 'histogram');
  }

  WiredIndicatorResult._fromOwned({
    required List<WiredIndicatorLine> lines,
    List<double?>? histogram,
  }) : lines = List.unmodifiable(lines),
       histogram = histogram == null
           ? null
           : UnmodifiableListView<double?>(histogram) {
    if (histogram != null) _validateFiniteValues(histogram, 'histogram');
  }

  WiredIndicatorResult._trusted({
    required List<WiredIndicatorLine> lines,
    this.histogram,
  }) : lines = List.unmodifiable(lines);

  /// Indicator lines in legend and paint order.
  final List<WiredIndicatorLine> lines;

  /// Optional histogram values aligned with the input candles.
  final List<double?>? histogram;
}

/// One named sequence of indicator values aligned with the input candles.
@immutable
final class WiredIndicatorLine {
  /// Creates an immutable indicator line; nonfinite values throw.
  WiredIndicatorLine({required this.label, required List<double?> values})
    : values = List.unmodifiable(values) {
    _validateFiniteValues(values, label);
  }

  WiredIndicatorLine._fromOwned({
    required this.label,
    required List<double?> values,
  }) : values = UnmodifiableListView<double?>(values) {
    _validateFiniteValues(values, label);
  }

  const WiredIndicatorLine._trusted({
    required this.label,
    required this.values,
  });

  /// Text shown for this line in legends and accessibility output.
  final String label;

  /// Values aligned with input candles, with `null` during warmup.
  final List<double?> values;
}

double _finiteClose(WiredChartCandle candle, int index) {
  final close = candle.close.toDouble();

  if (!close.isFinite || (close == 0 && !candle.close.isZero)) {
    throw ArgumentError.value(
      close,
      'candles[$index].close',
      'Indicator inputs require a finite double without underflow',
    );
  }

  return close;
}

List<double> _finiteCloses(List<WiredChartCandle> candles) {
  final closes = List<double>.filled(candles.length, 0);

  for (var index = 0; index < candles.length; index++) {
    closes[index] = _finiteClose(candles[index], index);
  }

  return closes;
}

// Normal market values retain their original arithmetic and rounding. Scaling
// only extreme magnitudes leaves ample room for squared distances and seeds.
double _normalizeCloses(List<double> closes) {
  var magnitude = 0.0;

  for (final close in closes) {
    magnitude = math.max(magnitude, close.abs());
  }

  if (magnitude == 0 || (magnitude >= 1e-100 && magnitude <= 1e100)) return 1;

  for (var index = 0; index < closes.length; index++) {
    closes[index] /= magnitude;
  }

  return magnitude;
}

List<double?> _restoreScale(List<double?> values, double scale) {
  if (scale == 1) return values;
  for (var index = 0; index < values.length; index++) {
    final value = values[index];
    if (value != null) {
      values[index] = value * scale;
    }
  }
  return values;
}

void _validateFiniteValue(double? value, String label, int index) {
  if (value != null && !value.isFinite) {
    throw ArgumentError.value(
      value,
      '$label[$index]',
      'Indicator output exceeds double precision',
    );
  }
}

void _validateFiniteValues(List<double?> values, String label) {
  for (var index = 0; index < values.length; index++) {
    final value = values[index];

    if (value != null && !value.isFinite) {
      throw ArgumentError.value(
        value,
        '$label[$index]',
        'Indicator output exceeds double precision',
      );
    }
  }
}

List<double?> _simpleMovingAverage(List<double> values, int period) {
  final averages = List<double?>.filled(values.length, null);
  var sum = 0.0;

  for (var index = 0; index < values.length; index++) {
    sum += values[index];

    if (index >= period) {
      sum -= values[index - period];
    }

    if (index >= period - 1) {
      averages[index] = sum / period;
    }
  }

  return averages;
}

List<double?> _exponentialMovingAverage(List<double> values, int period) {
  final averages = List<double?>.filled(values.length, null);

  if (values.length < period) {
    return averages;
  }

  var seed = 0.0;

  for (var index = 0; index < period; index++) {
    seed += values[index];
  }

  var average = seed / period;
  final multiplier = 2 / (period + 1);
  averages[period - 1] = average;

  for (var index = period; index < values.length; index++) {
    average += (values[index] - average) * multiplier;
    averages[index] = average;
  }

  return averages;
}

List<double?> _emaOfNullable(List<double?> values, int period) {
  final averages = List<double?>.filled(values.length, null);
  var seen = 0;
  var seed = 0.0;
  var average = 0.0;
  final multiplier = 2 / (period + 1);

  for (var index = 0; index < values.length; index++) {
    final value = values[index];

    if (value == null) {
      continue;
    }

    seen++;

    if (seen <= period) {
      seed += value;

      if (seen == period) {
        average = seed / period;
        averages[index] = average;
      }

      continue;
    }

    average += (value - average) * multiplier;
    averages[index] = average;
  }

  return averages;
}

double _relativeStrengthIndex(double averageGain, double averageLoss) {
  if (averageGain == 0 && averageLoss == 0) {
    return 50;
  }

  if (averageLoss == 0) {
    return 100;
  }

  if (averageGain == 0) {
    return 0;
  }

  final relativeStrength = averageGain / averageLoss;

  return 100 - 100 / (1 + relativeStrength);
}

void _validatePositivePeriod(int period, String name) {
  if (period <= 0) {
    throw ArgumentError.value(period, name, 'Must be greater than zero');
  }
}

void _validateDeviations(double deviations) {
  if (!deviations.isFinite || deviations < 0) {
    throw ArgumentError.value(
      deviations,
      'deviations',
      'Must be finite and non-negative',
    );
  }
}

int _readPositiveInt(Map<String, Object?> json, String name) {
  final value = json[name];

  if (value is! int || value <= 0) {
    throw FormatException('$name must be a positive integer');
  }

  return value;
}

double _readNonNegativeDouble(Map<String, Object?> json, String name) {
  final value = json[name];

  if (value is! num) {
    throw FormatException('$name must be a number');
  }

  final result = value.toDouble();

  if (!result.isFinite || result < 0) {
    throw FormatException('$name must be finite and non-negative');
  }

  return result;
}

class _RollingPopulation {
  _RollingPopulation();

  _RollingPopulation.copy(
    this._length,
    this._mean,
    this._sumOfSquaredDistances,
  );

  var _length = 0;
  var _mean = 0.0;
  var _sumOfSquaredDistances = 0.0;

  int get length => _length;

  double get mean => _mean;

  double get variance {
    if (_length == 0) {
      return 0;
    }

    // Floating-point removal can leave a tiny negative residual for a flat
    // window. Variance is non-negative by definition.
    return math.max(0, _sumOfSquaredDistances / _length);
  }

  void add(double value) {
    _length++;
    final delta = value - _mean;
    _mean += delta / _length;
    final nextDelta = value - _mean;
    _sumOfSquaredDistances += delta * nextDelta;
  }

  void remove(double value) {
    if (_length == 1) {
      _length = 0;
      _mean = 0;
      _sumOfSquaredDistances = 0;

      return;
    }

    final nextLength = _length - 1;
    final nextMean = (_length * _mean - value) / nextLength;
    _sumOfSquaredDistances -= (value - _mean) * (value - nextMean);
    _length = nextLength;
    _mean = nextMean;
  }
}

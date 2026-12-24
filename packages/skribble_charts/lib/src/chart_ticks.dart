import 'dart:math' as math;

/// The smallest step of 1, 2, 2.5, or 5 times a power of ten that cuts [range]
/// into at most [count] parts and is a whole number of [finest], if given.
double roundStep(double range, int count, {double finest = 0}) {
  final rough = math.max(range / math.max(1, count), finest);
  final power = math
      .pow(10, (math.log(rough) / math.ln10 + 1e-9).floor())
      .toDouble();

  for (final step in const [1, 2, 2.5, 5]) {
    // A quarter of the finest unit cannot be written down.
    if (step == 2.5 && finest > 0 && power < finest * 9) continue;
    if (step * power >= rough * (1 - 1e-9)) return step * power;
  }

  return power * 10;
}

/// Every multiple of a round step from [min] to [max].
///
/// Returns nothing when the two are too close together for a double to tell
/// their multiples apart.
List<double> roundValues(
  double min,
  double max,
  int count, {
  double finest = 0,
}) {
  final range = max - min;
  final size = math.max(min.abs(), max.abs());
  if (!range.isFinite || range <= size * 1e-9) return const [];
  final step = roundStep(range, count, finest: finest);
  if (!step.isFinite || step <= 0) return const [];

  return [
    for (
      var index = (min / step - 1e-9).ceil();
      index <= (max / step + 1e-9).floor();
      index++
    )
      index * step,
  ];
}

const _minute = 60;
const int _hour = 60 * _minute;
const int _day = 24 * _hour;

/// Steps people count time in, in seconds.
const List<int> _timeSteps = [
  1, 2, 5, 10, 15, 30, //
  _minute, 2 * _minute, 5 * _minute, 10 * _minute, 15 * _minute, 30 * _minute,
  _hour, 2 * _hour, 3 * _hour, 4 * _hour, 6 * _hour, 12 * _hour,
  _day, 2 * _day, 7 * _day, 14 * _day, 28 * _day, 91 * _day, 182 * _day,
  364 * _day,
];

/// Round UTC times from [first] to [last], such as every ten minutes or every
/// Monday, cutting the range into at most [count] parts.
///
/// No step is finer than [interval], the usual distance between candles.
List<DateTime> roundTimes(
  DateTime first,
  DateTime last,
  int count, {
  Duration interval = Duration.zero,
}) {
  final start = first.microsecondsSinceEpoch / Duration.microsecondsPerSecond;
  final end = last.microsecondsSinceEpoch / Duration.microsecondsPerSecond;
  final range = end - start;
  if (range <= 0) return const [];
  final finest = math.max(
    range / math.max(1, count),
    interval.inMicroseconds / Duration.microsecondsPerSecond,
  );
  final step = _timeSteps.where((step) => step >= finest).firstOrNull;
  if (step == null) return const [];
  // Weeks start on a Monday, and the epoch was a Thursday.
  final origin = step >= 7 * _day ? 4 * _day : 0;

  return [
    for (
      var index = ((start - origin) / step - 1e-9).ceil();
      index <= ((end - origin) / step + 1e-9).floor();
      index++
    )
      DateTime.fromMicrosecondsSinceEpoch(
        (index * step + origin) * Duration.microsecondsPerSecond,
        isUtc: true,
      ),
  ];
}

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:skribble/skribble.dart' show WiredPalette;
import 'package:skribble_charts/src/chart_theme.dart';

/// Colours mixed for one chart from its style.
extension ChartInk on WiredChartStyle {
  /// Whether the chart is on night paper.
  bool get isNight => background.computeLuminance() < 0.18;

  /// The marker, or a pale wash of ink on a chart that has none.
  Color get markerWash => marker ?? tint(foreground, 0.14);

  /// [amount] of [wash] soaked into the chart's paper.
  Color tint(Color wash, double amount) => isNight && wash != foreground
      ? WiredPalette.nightTint(wash, background, amount: amount)
      : WiredPalette.mix(wash, background, amount);

  /// Whichever of ink and paper reads better on [wash].
  Color inkOn(Color wash) {
    double contrast(Color ink) {
      final a = ink.computeLuminance() + 0.05;
      final b = wash.computeLuminance() + 0.05;
      return a > b ? a / b : b / a;
    }

    return contrast(foreground) >= contrast(background)
        ? foreground
        : background;
  }
}

/// How far a side of [seed] bows out of true, from -1 to 1.
double _bow(int seed) => ((seed * 37 + 11) % 101) / 50 - 1;

/// Adds a pen line from [a] to [b] that starts and ends exactly there and bows
/// at most [amount] pixels on the way.
void addPenLine(Path path, Offset a, Offset b, double amount, int seed) {
  final span = b - a;
  final length = span.distance;
  path.moveTo(a.dx, a.dy);
  if (amount == 0 || length < 3) {
    path.lineTo(b.dx, b.dy);
    return;
  }

  final across = Offset(-span.dy, span.dx) / length * amount;
  final first = a + span / 3 + across * _bow(seed);
  final second = a + span * 2 / 3 + across * _bow(seed + 1);
  path.cubicTo(first.dx, first.dy, second.dx, second.dy, b.dx, b.dy);
}

/// Adds dashes along the straight line from [a] to [b].
void addDashes(Path path, Offset a, Offset b, {double on = 6, double off = 5}) {
  final length = (b - a).distance;
  if (length == 0) return;
  final along = (b - a) / length;
  for (var from = 0.0; from < length; from += on + off) {
    final start = a + along * from;
    final end = a + along * math.min(length, from + on);
    path
      ..moveTo(start.dx, start.dy)
      ..lineTo(end.dx, end.dy);
  }
}

/// A box drawn by hand: corners of [radius], and sides that bow a little.
Path penBox(Rect rect, double radius, double amount, int seed) {
  final r = math.min(radius, rect.shortestSide / 2);
  double bow(int side) => _bow(seed + side * 7) * amount;

  return Path()
    ..moveTo(rect.left + r, rect.top)
    ..quadraticBezierTo(
      rect.center.dx,
      rect.top + bow(0),
      rect.right - r,
      rect.top,
    )
    ..quadraticBezierTo(rect.right, rect.top, rect.right, rect.top + r)
    ..quadraticBezierTo(
      rect.right + bow(1),
      rect.center.dy,
      rect.right,
      rect.bottom - r,
    )
    ..quadraticBezierTo(rect.right, rect.bottom, rect.right - r, rect.bottom)
    ..quadraticBezierTo(
      rect.center.dx,
      rect.bottom + bow(2),
      rect.left + r,
      rect.bottom,
    )
    ..quadraticBezierTo(rect.left, rect.bottom, rect.left, rect.bottom - r)
    ..quadraticBezierTo(
      rect.left + bow(3),
      rect.center.dy,
      rect.left,
      rect.top + r,
    )
    ..quadraticBezierTo(rect.left, rect.top, rect.left + r, rect.top)
    ..close();
}

/// Moves [rect] by the shortest way that brings it inside [bounds].
Rect keepWithin(Rect rect, Rect bounds) {
  double shift(double start, double end, double from, double to) =>
      start < from || end - start >= to - from
      ? from - start
      : end > to
      ? to - end
      : 0;

  return rect.translate(
    shift(rect.left, rect.right, bounds.left, bounds.right),
    shift(rect.top, rect.bottom, bounds.top, bounds.bottom),
  );
}

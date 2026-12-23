import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// How far [color] is from [hue] round the colour wheel, in degrees.
///
/// Internal to the library.
double wiredHueGap(Color color, double hue) {
  final gap = (HSVColor.fromColor(color).hue - hue).abs() % 360;
  return math.min(gap, 360 - gap);
}

/// The one of [washes] nearest to [hue], so a drawing finds its own yellow or
/// green in any colourway. The first wins a tie.
///
/// Internal to the library.
Color wiredNearestHue(Iterable<Color> washes, double hue) => washes.reduce(
  (a, b) => wiredHueGap(b, hue) < wiredHueGap(a, hue) ? b : a,
);

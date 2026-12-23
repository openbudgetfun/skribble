import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// How far a control's own icons grow with the reader's text size.
const double _largest = 1.6;

/// The size of an icon that stands beside text, [size] at the normal text
/// size.
///
/// Internal to the library. An icon grows along with the words next to it, up
/// to [_largest] times, so a warning or a chevron never looks lost beside large
/// text. It does not shrink with small text.
double wiredIconSize(BuildContext context, double size) =>
    size * _growth(context, _largest);

/// How far a control's own drawing grows with the reader's text size.
const double _largestControl = 1.4;

/// The size of a control that is not made of text, such as a checkbox or a
/// switch, [size] at the normal text size.
///
/// Internal to the library. It grows along with the words beside it, up to
/// [_largestControl] times, which leaves a narrow row room for them.
double wiredControlSize(BuildContext context, double size) =>
    size * _growth(context, _largestControl);

double _growth(BuildContext context, double largest) => math.min(
  largest,
  math.max(1, MediaQuery.textScalerOf(context).scale(16) / 16),
);

/// Grows the icons of [child] that take the ambient size, as [wiredIconSize]
/// does, and inks the ones that take the ambient colour in [color].
class WiredScaledIcons extends StatelessWidget {
  /// Scales the ambient icons under [child].
  const WiredScaledIcons({super.key, required this.child, this.color});

  /// The widgets whose icons scale.
  final Widget child;

  /// The icons' ink. Null keeps the ambient colour.
  final Color? color;

  @override
  Widget build(BuildContext context) => IconTheme.merge(
    data: IconThemeData(
      size: wiredIconSize(context, IconTheme.of(context).size ?? 24),
      color: color,
    ),
    child: child,
  );
}

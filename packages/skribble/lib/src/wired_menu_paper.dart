import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'design_tokens.g.dart';
import 'rough/rough_border.dart';
import 'rough/skribble_rough.dart';
import 'wired_theme.dart';

/// The hand-drawn edge of a menu that Material opens: the control pen in full
/// ink around rounded corners, as on every sheet that floats over the page.
RoughOutlinedBorder wiredMenuShape(WiredThemeData theme) => WiredMenuShape(
  side: BorderSide(
    color: theme.borderColor,
    width: theme.controlStrokeWidth,
  ),
  drawConfig: theme.drawConfig,
);

/// The space between an open menu's edge and its first and last items.
const EdgeInsets kWiredMenuPadding = EdgeInsets.symmetric(vertical: 6);

/// A menu's outline, cut along the outside of the pen.
///
/// Internal to the library. Material clips a menu to its shape. Clipped along
/// the middle of the pen, as other borders are, the ink would lose half its
/// width and its soft edge.
class WiredMenuShape extends RoughOutlinedBorder {
  /// Creates the outline of a menu.
  const WiredMenuShape({
    super.side,
    super.borderRadius = const BorderRadius.all(
      Radius.circular(kSkribbleRadiusInput),
    ),
    super.drawConfig,
  });

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final reach = side.width / 2;
    final inset = math.max(0.0, roughInkInset(side.width, drawConfig) - reach);
    return Path()..addRRect(
      borderRadius
          .add(BorderRadius.circular(reach))
          .resolve(textDirection)
          .toRRect(rect.deflate(math.min(inset, rect.shortestSide / 2))),
    );
  }

  @override
  WiredMenuShape copyWith({
    BorderSide? side,
    BorderRadius? borderRadius,
    int? seed,
  }) => WiredMenuShape(
    side: side ?? this.side,
    borderRadius: borderRadius ?? this.borderRadius,
    drawConfig: drawConfig,
  );
}

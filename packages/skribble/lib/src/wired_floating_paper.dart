import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'design_tokens.g.dart';
import 'wired_base.dart';
import 'wired_theme.dart';

/// The sheet of paper everything that floats over the page is written on:
/// dialogs, menus, pickers, and snack bars.
///
/// Internal to the library. The paper and its ink are drawn as one shape, so
/// they share their corners and no paper shows outside the line, and the edge
/// takes the control pen in full ink, because it has to hold its own against
/// whatever is drawn on the page below.
class WiredFloatingPaper extends HookWidget {
  /// Creates a sheet that hugs [child].
  const WiredFloatingPaper({
    super.key,
    required this.child,
    this.radius = const BorderRadius.all(Radius.circular(kSkribbleRadiusCard)),
    this.color,
    this.margin = EdgeInsets.zero,
  });

  /// What is written on the sheet.
  final Widget child;

  /// The sheet's corners.
  final BorderRadius radius;

  /// The colour of the paper. Null uses the theme's own.
  final Color? color;

  /// Space between the edge of this widget and the ink.
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return Stack(
      children: [
        // The sheet follows the content's size. As a sizing child, a canvas
        // takes all the room it is offered, which is the whole screen inside
        // a route.
        Positioned.fill(
          child: Padding(
            padding: margin,
            child: WiredCanvas(
              painter: WiredRoundedRectangleBase(
                borderRadius: radius,
                strokeWidth: theme.controlStrokeWidth,
                fillColor: color ?? theme.fillColor,
                borderColor: theme.borderColor,
              ),
              fillerType: RoughFilter.solidFiller,
            ),
          ),
        ),
        child,
      ],
    );
  }
}

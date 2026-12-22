import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'design_tokens.g.dart';
import 'wired_base.dart';
import 'wired_theme.dart';

/// A dialog on a sheet of paper with a hand-drawn, rounded border.
///
/// Reads fill color from the nearest [WiredTheme] ancestor. The dialog hugs
/// its [child]: the border is drawn around the content, never stretched to
/// the height of the screen.
class WiredDialog extends HookWidget {
  /// The content of the dialog.
  final Widget child;

  /// Padding around the content.
  final EdgeInsetsGeometry? padding;

  /// Creates a dialog with a hand-drawn border.
  const WiredDialog({super.key, required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);

    return Dialog(
      // The paper is drawn with the ink, so the two share their corners.
      backgroundColor: const Color(0x00000000),
      elevation: 0,
      child: Stack(
        children: [
          // The border follows the content's size. As a sizing child, a
          // canvas takes all the room it is offered, which is the whole
          // screen inside a dialog route.
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(5.0),
              child: WiredCanvas(
                painter: WiredRoundedRectangleBase(
                  borderRadius: const BorderRadius.all(
                    Radius.circular(kSkribbleRadiusCard),
                  ),
                  strokeWidth: theme.controlStrokeWidth,
                  fillColor: theme.fillColor,
                  borderColor: theme.borderColor,
                ),
                fillerType: RoughFilter.solidFiller,
              ),
            ),
          ),
          Padding(padding: padding ?? const EdgeInsets.all(20.0), child: child),
        ],
      ),
    );
  }
}

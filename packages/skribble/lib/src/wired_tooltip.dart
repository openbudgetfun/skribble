import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'motion/wired_draw.dart';
import 'motion/wired_ink_response.dart';
import 'rough/skribble_rough.dart';
import 'wired_base.dart';
import 'wired_theme.dart';

/// A tooltip with a hand-drawn border.
class WiredTooltip extends HookWidget {
  /// The widget the tooltip is attached to.
  final Widget child;

  /// The text shown in the tooltip.
  final String message;

  /// See [Tooltip.waitDuration].
  final Duration? waitDuration;

  /// See [Tooltip.showDuration].
  final Duration? showDuration;

  /// Creates a hand-drawn tooltip showing [message] for [child].
  const WiredTooltip({
    super.key,
    required this.child,
    required this.message,
    this.waitDuration,
    this.showDuration,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return Tooltip(
      message: message,
      waitDuration: waitDuration,
      showDuration: showDuration,
      padding: kWiredInkPadding,
      decoration: RoughBoxDecoration(
        progress: WiredDrawTransition.progressOf(context),
        pressure: WiredInkResponse.pressureOf(context),
        drawConfig: theme.drawConfig,
        shape: RoughBoxShape.roundedRectangle,
        borderRadius: BorderRadius.circular(8),
        borderStyle: RoughDrawingStyle(
          width: theme.controlStrokeWidth,
          color: theme.borderColor,
        ),
        fillStyle: RoughDrawingStyle(color: theme.fillColor),
        filler: SolidFiller(
          FillerConfig.build(drawConfig: theme.drawConfig),
        ),
      ),
      textStyle: TextStyle(color: theme.textColor, fontSize: 14),
      child: child,
    );
  }
}

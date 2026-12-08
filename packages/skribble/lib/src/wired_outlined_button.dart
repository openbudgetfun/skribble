import 'package:flutter/material.dart';

import 'motion/wired_draw.dart';
import 'motion/wired_ink_response.dart';
import 'rough/skribble_rough.dart';
import 'wired_button_base.dart';
import 'wired_theme.dart';

/// An outlined button with a thick hand-drawn border and no fill.
class WiredOutlinedButton extends WiredButtonBase {
  /// <!-- {=dartRoughBorderRadius|trim|linePrefix:"  /// "} -->
  /// Corner radii drawn with the theme's roughness. Use [BorderRadius.zero]
  /// for square corners.
  /// <!-- {/dartRoughBorderRadius} -->
  final BorderRadius borderRadius;

  /// Creates an outlined button. See [WiredButtonBase] for the shared
  /// parameters.
  const WiredOutlinedButton({
    super.key,
    required super.child,
    super.onPressed,
    super.semanticLabel,
    super.inkInteraction,
    this.borderRadius = const BorderRadius.all(Radius.circular(10)),
    super.seed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);

    return buildWiredButton(
      decorationBuilder: (context) => RoughBoxDecoration(
        seed: seed ?? 1,
        progress: WiredDrawTransition.progressOf(context),
        pressure: WiredInkResponse.pressureOf(context),
        drawConfig: theme.drawConfig,
        shape: borderRadius == BorderRadius.zero
            ? RoughBoxShape.rectangle
            : RoughBoxShape.roundedRectangle,
        borderRadius: borderRadius,
        borderStyle: RoughDrawingStyle(
          width: theme.strokeWidth,
          // A disabled button's outline fades with its label.
          color: onPressed == null
              ? theme.disabledTextColor
              : theme.borderColor,
        ),
      ),
      textStyle: TextButton.styleFrom(
        foregroundColor: theme.textColor,
        disabledForegroundColor: theme.disabledTextColor,
      ),
    );
  }
}

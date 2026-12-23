import 'package:flutter/material.dart';

import 'design_tokens.g.dart';
import 'motion/wired_draw.dart';
import 'motion/wired_ink_response.dart';
import 'rough/skribble_rough.dart';
import 'wired_button_base.dart';
import 'wired_theme.dart';

/// An outlined button with a hand-drawn border and no fill.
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
    this.borderRadius = const BorderRadius.all(
      Radius.circular(kSkribbleRadiusButton),
    ),
    super.seed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);

    return buildWiredButton(
      decorationBuilder: (context) => RoughBoxDecoration(
        progress: WiredDrawTransition.progressOf(context),
        pressure: WiredInkResponse.pressureOf(context),
        wash: WiredInkResponse.washOf(context),
        washColor: theme.pressedColor(),
        drawConfig: inkConfig(theme),
        shape: borderRadius == BorderRadius.zero
            ? RoughBoxShape.rectangle
            : RoughBoxShape.roundedRectangle,
        borderRadius: borderRadius,
        borderStyle: RoughDrawingStyle(
          width: theme.controlStrokeWidth,
          color: onPressed == null
              ? theme.disabledBorderColor
              : theme.outlinedButtonBorderColor,
        ),
        // Bare paper, so the button stands out from a tinted panel.
        fillStyle: onPressed == null
            ? null
            : RoughDrawingStyle(color: theme.fillColor),
        filler: onPressed == null
            ? null
            : SolidFiller(FillerConfig.build(drawConfig: theme.drawConfig)),
      ),
      borderRadius: borderRadius,
      textStyle: TextButton.styleFrom(
        foregroundColor: theme.textColor,
        disabledForegroundColor: theme.disabledTextColor,
      ),
    );
  }
}

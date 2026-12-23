import 'package:flutter/material.dart';

import 'design_tokens.g.dart';
import 'motion/wired_draw.dart';
import 'motion/wired_ink_response.dart';
import 'rough/skribble_rough.dart';
import 'wired_button_base.dart';
import 'wired_theme.dart';

/// An elevated button: a paper face that stands off the page on a block of
/// ink. A disabled one lies flat, with no shadow and a faded outline.
class WiredElevatedButton extends WiredButtonBase {
  /// <!-- {=dartRoughBorderRadius|trim|linePrefix:"  /// "} -->
  /// Corner radii drawn with the theme's roughness. Use [BorderRadius.zero]
  /// for square corners.
  /// <!-- {/dartRoughBorderRadius} -->
  final BorderRadius borderRadius;

  /// Creates an elevated button. See [WiredButtonBase] for the shared
  /// parameters.
  const WiredElevatedButton({
    super.key,
    required super.child,
    super.onPressed,
    super.semanticLabel,
    super.inkInteraction,
    super.seed,
    this.borderRadius = const BorderRadius.all(
      Radius.circular(kSkribbleRadiusButton),
    ),
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);

    return buildWiredButton(
      // A disabled button lies flat on the page: no shadow under it.
      backgroundBuilder: onPressed == null
          ? null
          : (context) => Positioned(
              left: 3,
              top: 3,
              right: -3,
              bottom: -3,
              child: Container(
                decoration: RoughBoxDecoration(
                  progress: WiredDrawTransition.progressOf(context),
                  pressure: WiredInkResponse.pressureOf(context),
                  drawConfig: inkConfig(theme),
                  shape: borderRadius == BorderRadius.zero
                      ? RoughBoxShape.rectangle
                      : RoughBoxShape.roundedRectangle,
                  borderRadius: borderRadius,
                  borderStyle: RoughDrawingStyle(
                    width: theme.controlStrokeWidth,
                    color: theme.controlBorderColor,
                  ),
                  fillStyle: RoughDrawingStyle(
                    color: theme.controlBorderColor,
                  ),
                  filler: SolidFiller(
                    FillerConfig.build(drawConfig: theme.drawConfig),
                  ),
                ),
              ),
            ),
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
              : theme.controlBorderColor,
        ),
        fillStyle: RoughDrawingStyle(color: theme.fillColor),
        // A disabled button lies flat: no shadow, and the page shows through.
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

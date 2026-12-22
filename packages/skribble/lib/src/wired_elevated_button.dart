import 'package:flutter/material.dart';

import 'design_tokens.g.dart';
import 'motion/wired_draw.dart';
import 'motion/wired_ink_response.dart';
import 'rough/skribble_rough.dart';
import 'wired_button_base.dart';
import 'wired_theme.dart';

/// An elevated button: a paper face over a pencilled offset shadow. A disabled
/// one lies flat, with no shadow and a faded outline.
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
              left: 2,
              top: 2,
              right: -2,
              bottom: -2,
              child: Container(
                decoration: RoughBoxDecoration(
                  seed: seed ?? 1,
                  progress: WiredDrawTransition.progressOf(context),
                  pressure: WiredInkResponse.pressureOf(context),
                  drawConfig: theme.drawConfig,
                  shape: borderRadius == BorderRadius.zero
                      ? RoughBoxShape.rectangle
                      : RoughBoxShape.roundedRectangle,
                  borderRadius: borderRadius,
                  borderStyle: RoughDrawingStyle(
                    width: 0.5,
                    color: theme.borderColor.withValues(alpha: 0.7),
                  ),
                  fillStyle: RoughDrawingStyle(
                    color: theme.borderColor.withValues(alpha: 0.7),
                  ),
                  filler: HachureFiller(FillerConfig.build(hachureGap: 3)),
                ),
              ),
            ),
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
          width: theme.controlStrokeWidth,
          color: onPressed == null
              ? theme.disabledBorderColor
              : theme.controlBorderColor,
        ),
        fillStyle: RoughDrawingStyle(color: theme.fillColor),
        filler: SolidFiller(FillerConfig.build(drawConfig: theme.drawConfig)),
      ),
      textStyle: TextButton.styleFrom(
        foregroundColor: theme.textColor,
        disabledForegroundColor: theme.disabledTextColor,
      ),
    );
  }
}

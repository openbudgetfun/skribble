import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'design_tokens.g.dart';
import 'motion/wired_draw.dart';
import 'motion/wired_ink_response.dart';
import 'rough/skribble_rough.dart';
import 'wired_button_base.dart';
import 'wired_palette.dart';
import 'wired_theme.dart';

/// A hand-drawn filled button, corresponding to Flutter's [FilledButton].
///
/// The button is coloured in with the theme's `accentColor` inside a sketchy
/// hand-drawn border, like a sticker stamped with a bold marker: the one
/// thing on the screen to press. Pass [fillColor] for another colour, such
/// as `theme.accentAt(2)`.
class WiredFilledButton extends WiredButtonBase {
  /// Fill color. Defaults to the theme's `accentColor`.
  final Color? fillColor;

  /// Text/icon color. Defaults to whichever of the theme's text and paper
  /// colours contrasts more with the fill.
  final Color? foregroundColor;

  /// <!-- {=dartRoughBorderRadius|trim|linePrefix:"  /// "} -->
  /// Corner radii drawn with the theme's roughness. Use [BorderRadius.zero]
  /// for square corners.
  /// <!-- {/dartRoughBorderRadius} -->
  final BorderRadius borderRadius;

  /// Creates a filled button. See [WiredButtonBase] for the shared
  /// parameters.
  const WiredFilledButton({
    super.key,
    required super.child,
    super.onPressed,
    this.fillColor,
    this.foregroundColor,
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
    final enabled = onPressed != null;
    final wash = fillColor ?? theme.accentColor;
    // A disabled button keeps a pale trace of its wash, so it reads as the
    // same button switched off rather than as the loud action.
    final fill = enabled ? wash : WiredPalette.mix(wash, theme.fillColor, 0.3);
    final fg =
        foregroundColor ?? _contrasting(fill, theme.textColor, theme.fillColor);

    return buildWiredButton(
      decorationBuilder: (context) => RoughBoxDecoration(
        progress: WiredDrawTransition.progressOf(context),
        pressure: WiredInkResponse.pressureOf(context),
        drawConfig: inkConfig(theme),
        shape: borderRadius == BorderRadius.zero
            ? RoughBoxShape.rectangle
            : RoughBoxShape.roundedRectangle,
        borderRadius: borderRadius,
        borderStyle: RoughDrawingStyle(
          width: theme.strokeWidth,
          color: enabled ? theme.borderColor : theme.disabledBorderColor,
        ),
        fillStyle: RoughDrawingStyle(color: fill),
        filler: SolidFiller(FillerConfig.build(drawConfig: theme.drawConfig)),
      ),
      textStyle: TextButton.styleFrom(
        foregroundColor: fg,
        // The label is picked for the pale disabled fill, then softened.
        disabledForegroundColor: fg.withValues(alpha: 0.66),
      ),
      // The one loud action's label is set a step heavier, so it keeps its
      // contrast on the accent wash at small sizes. Switched off, it whispers.
      labelWeight: enabled ? FontWeight.bold : FontWeight.w500,
    );
  }
}

/// Whichever of [a] and [b] has the higher contrast ratio against [fill].
Color _contrasting(Color fill, Color a, Color b) {
  double ratio(Color c) {
    final l1 = fill.computeLuminance();
    final l2 = c.computeLuminance();
    return (math.max(l1, l2) + 0.05) / (math.min(l1, l2) + 0.05);
  }

  return ratio(a) >= ratio(b) ? a : b;
}

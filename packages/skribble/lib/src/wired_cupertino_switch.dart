import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'wired_activatable.dart';
import 'wired_base.dart';
import 'wired_icon_scale.dart';
import 'wired_tap_target.dart';
import 'wired_theme.dart';
import 'wired_thumb_animation.dart';

/// A hand-drawn switch corresponding to Flutter's `CupertinoSwitch`.
///
/// Provides the same API as `CupertinoSwitch` with a sketchy hand-drawn
/// track and thumb using rough rounded rectangles and circles.
class WiredCupertinoSwitch extends HookWidget {
  /// Whether this switch is on or off.
  final bool value;

  /// Called when the switch is toggled.
  final ValueChanged<bool>? onChanged;

  /// The color used when the switch is on.
  final Color? activeTrackColor;

  /// The color used when the switch is off.
  final Color? inactiveTrackColor;

  /// The color of the thumb.
  final Color? thumbColor;

  /// Accepted for parity with `CupertinoSwitch.applyTheme`; currently has no
  /// effect, because the switch always takes its colours from the nearest
  /// `WiredTheme`.
  final bool applyTheme;

  /// <!-- {=dartSemanticLabel|trim|linePrefix:"  /// "} -->
  /// Semantic label for accessibility.
  /// <!-- {/dartSemanticLabel} -->
  final String? semanticLabel;

  /// How much room the control claims for taps. [WiredTapTargetSize.padded],
  /// the default, pads it to at least 48 by 48 logical pixels around the
  /// drawing; [WiredTapTargetSize.shrinkWrap] claims only the drawing.
  final WiredTapTargetSize tapTargetSize;

  static const double _trackWidth = 52.0;
  static const double _trackHeight = 32.0;
  static const double _thumbSize = 28.0;

  /// Creates a hand-drawn Cupertino-style switch.
  const WiredCupertinoSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.activeTrackColor,
    this.inactiveTrackColor,
    this.thumbColor,
    this.applyTheme = false,
    this.semanticLabel,
    this.tapTargetSize = WiredTapTargetSize.padded,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    // Large text beside it takes the switch along.
    final trackWidth = wiredControlSize(context, _trackWidth);
    final trackHeight = wiredControlSize(context, _trackHeight);
    final thumbSize = wiredControlSize(context, _thumbSize);
    final animation = useWiredThumbOffset(
      context: context,
      value: value,
      begin: 2,
      end: trackWidth - thumbSize - 2,
    );

    final enabled = onChanged != null;
    final effectiveActiveColor = activeTrackColor ?? theme.activeColor;
    final effectiveInactiveColor = inactiveTrackColor ?? theme.fillColor;
    final effectiveThumbColor = thumbColor ?? theme.fillColor;

    return Semantics(
      container: true,
      label: semanticLabel,
      toggled: value,
      enabled: enabled,
      child: WiredTapTarget(
        size: tapTargetSize,
        child: WiredActivatable(
          onActivate: enabled ? () => onChanged!(!value) : null,
          ringRadius: trackHeight / 2,
          child: buildWiredElement(
            child: SizedBox(
              width: trackWidth,
              height: trackHeight,
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  // Track
                  SizedBox(
                    width: trackWidth,
                    height: trackHeight,
                    child: WiredCanvas(
                      washColor: enabled
                          ? theme.pressedColor(
                              value
                                  ? effectiveActiveColor
                                  : effectiveInactiveColor,
                            )
                          : null,
                      painter: WiredRoundedRectangleBase(
                        strokeWidth: value
                            ? theme.strokeWidth
                            : theme.controlStrokeWidth,
                        borderRadius: BorderRadius.circular(trackHeight / 2),
                        fillColor: value
                            ? effectiveActiveColor
                            : effectiveInactiveColor,
                        borderColor: switch ((enabled, value)) {
                          (true, true) => theme.borderColor,
                          (true, false) => theme.controlBorderColor,
                          (false, true) => theme.disabledTextColor,
                          (false, false) => theme.disabledBorderColor,
                        },
                      ),
                      // A disabled switch keeps no wash, like WiredSwitch.
                      fillerType: enabled
                          ? RoughFilter.solidFiller
                          : RoughFilter.noFiller,
                    ),
                  ),
                  // Thumb
                  Positioned(
                    left: animation,
                    child: SizedBox(
                      width: thumbSize,
                      height: thumbSize,
                      child: WiredCanvas(
                        painter: WiredCircleBase(
                          strokeWidth: enabled || value
                              ? theme.strokeWidth
                              : theme.controlStrokeWidth,
                          // Paper that lets the panel through, so it does not
                          // look ready to slide.
                          fillColor: enabled
                              ? effectiveThumbColor
                              : effectiveThumbColor.withValues(alpha: .35),
                          borderColor: switch ((enabled, value)) {
                            (true, _) => theme.borderColor,
                            (false, true) => theme.disabledTextColor,
                            (false, false) => theme.disabledBorderColor,
                          },
                        ),
                        fillerType: RoughFilter.solidFiller,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'wired_activatable.dart';
import 'wired_base.dart';
import 'wired_focus_frame.dart';
import 'wired_icon_scale.dart';
import 'wired_tap_target.dart';
import 'wired_theme.dart';
import 'wired_thumb_animation.dart';

/// A switch widget with a hand-drawn appearance, mirroring Flutter's Switch API.
class WiredSwitch extends HookWidget {
  /// Whether the switch is on.
  final bool value;

  /// Called with the new value when the switch is tapped or activated with
  /// Enter or Space.
  ///
  /// Null disables the switch: taps are ignored, it leaves focus traversal,
  /// and the track outline and knob draw in the theme's disabled color with no
  /// active wash.
  final ValueChanged<bool>? onChanged;

  /// The track's fill while on. Defaults to the theme's `activeColor`.
  final Color? activeColor;

  /// The track's fill while off. Defaults to the theme's `fillColor`.
  final Color? inactiveColor;

  /// <!-- {=dartSemanticLabel|trim|linePrefix:"  /// "} -->
  /// Semantic label for accessibility.
  /// <!-- {/dartSemanticLabel} -->
  final String? semanticLabel;

  /// How much room the control claims for taps. [WiredTapTargetSize.padded],
  /// the default, pads it to at least 48 by 48 logical pixels around the
  /// drawing; [WiredTapTargetSize.shrinkWrap] claims only the drawing.
  final WiredTapTargetSize tapTargetSize;

  /// Creates a hand-drawn switch. It draws 60 by 24 logical pixels and, by
  /// default, takes taps across a 60 by 48 area.
  const WiredSwitch({
    super.key,
    required this.value,
    this.onChanged,
    this.activeColor,
    this.inactiveColor,
    this.semanticLabel,
    this.tapTargetSize = WiredTapTargetSize.padded,
  });

  static const double _trackWidth = 60.0;
  static const double _trackHeight = 24.0;
  static const double _thumbSize = 24.0;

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
      begin: 0,
      end: trackWidth - thumbSize,
    );

    final enabled = onChanged != null;
    final effectiveActiveColor = activeColor ?? theme.activeColor;
    final effectiveInactiveColor = inactiveColor ?? theme.fillColor;
    return Semantics(
      container: true,
      label: semanticLabel,
      toggled: value,
      enabled: onChanged != null,
      child: WiredTapTarget(
        size: tapTargetSize,
        child: WiredActivatable(
          enabled: onChanged != null,
          onActivate: onChanged == null ? null : () => onChanged!(!value),
          ringRadius: trackHeight / 2,
          ringGap: kWiredSmallRingGap,
          child: SizedBox(
            width: trackWidth,
            height: thumbSize,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.centerLeft,
              children: [
                SizedBox(
                  width: trackWidth,
                  height: trackHeight,
                  child: WiredCanvas(
                    washColor: enabled
                        ? theme.pressedColor(
                            value ? effectiveActiveColor : inactiveColor,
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
                    // The off track is bare paper unless a colour is given.
                    // A disabled switch keeps no wash at all.
                    fillerType: enabled
                        ? RoughFilter.solidFiller
                        : RoughFilter.noFiller,
                  ),
                ),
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
                        diameterRatio: 1,
                        fillColor: theme.fillColor,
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
    );
  }
}

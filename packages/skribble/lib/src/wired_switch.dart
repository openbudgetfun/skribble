import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'wired_activatable.dart';
import 'wired_base.dart';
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
    final animation = useWiredThumbOffset(
      context: context,
      value: value,
      begin: 0,
      end: _trackWidth - _thumbSize,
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
          child: SizedBox(
            width: _trackWidth,
            height: _thumbSize,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.centerLeft,
              children: [
                SizedBox(
                  width: _trackWidth,
                  height: _trackHeight,
                  child: WiredCanvas(
                    painter: WiredRoundedRectangleBase(
                      strokeWidth: value
                          ? theme.strokeWidth
                          : theme.controlStrokeWidth,
                      borderRadius: BorderRadius.circular(12),
                      fillColor: value
                          ? effectiveActiveColor
                          : effectiveInactiveColor,
                      borderColor: !enabled
                          ? theme.disabledTextColor
                          : value
                          ? theme.borderColor
                          : theme.controlBorderColor,
                    ),
                    // The off track stays bare paper unless a colour is
                    // given. A disabled switch keeps no wash at all.
                    fillerType: enabled && (value || inactiveColor != null)
                        ? RoughFilter.solidFiller
                        : RoughFilter.noFiller,
                  ),
                ),
                Positioned(
                  left: animation,
                  child: SizedBox(
                    width: _thumbSize,
                    height: _thumbSize,
                    child: WiredCanvas(
                      painter: WiredCircleBase(
                        strokeWidth: theme.strokeWidth,
                        diameterRatio: 1,
                        fillColor: theme.fillColor,
                        borderColor: enabled
                            ? theme.borderColor
                            : theme.disabledTextColor,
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

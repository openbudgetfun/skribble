import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'wired_base.dart';
import 'wired_focus_frame.dart';
import 'wired_host_states.dart';
import 'wired_icon_scale.dart';
import 'wired_theme.dart';
import 'wired_track_pen.dart';

/// A hand-drawn slider corresponding to Flutter's `CupertinoSlider`.
///
/// Provides the same API as `CupertinoSlider` with a sketchy hand-drawn
/// track and rounded thumb.
///
/// The slider reports a slider role, its value, and increase and decrease
/// actions to assistive technology. Each action moves one division, or a
/// tenth of the range when [divisions] is null. Under right-to-left text the
/// minimum sits at the right.
class WiredCupertinoSlider extends HookWidget {
  /// The currently selected value, between [min] and [max].
  final double value;

  /// Called during a drag, a tap, or an accessibility action when the value
  /// changes. Null disables the slider.
  final ValueChanged<double>? onChanged;

  /// Called when the user starts dragging.
  final ValueChanged<double>? onChangeStart;

  /// Called when the user stops dragging.
  final ValueChanged<double>? onChangeEnd;

  /// Minimum selectable value.
  final double min;

  /// Maximum selectable value.
  final double max;

  /// Number of discrete divisions. Null for continuous.
  final int? divisions;

  /// The active color of the track and thumb.
  final Color? activeColor;

  /// The inactive color of the track.
  final Color? inactiveColor;

  /// The color of the thumb. Defaults to the theme's paper.
  final Color? thumbColor;

  /// <!-- {=dartSemanticLabelOptional|trim|linePrefix:"  /// "} -->
  /// Optional semantic label for accessibility.
  /// <!-- {/dartSemanticLabelOptional} -->
  final String? semanticLabel;

  static const double _trackHeight = 4.0;
  static const double _thumbSize = 28.0;
  static const double _sliderHeight = kWiredButtonHeight;

  /// Creates a hand-drawn Cupertino-style slider.
  const WiredCupertinoSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.onChangeStart,
    this.onChangeEnd,
    this.min = 0.0,
    this.max = 1.0,
    this.divisions,
    this.activeColor,
    this.inactiveColor,
    this.thumbColor,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final enabled = onChanged != null;
    final effectiveInactiveColor =
        inactiveColor ?? theme.tintAt(1, amount: .16);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    // A one-value range has nowhere to travel; keep the thumb at the start
    // instead of dividing by zero.
    final fraction = max > min
        ? ((value - min) / (max - min)).clamp(0.0, 1.0)
        : 0.0;
    final step = _step;

    void nudge(double delta) {
      final next = (value + delta).clamp(min, max);
      if (next != value) onChanged!(next);
    }

    // Large text beside it takes the thumb along.
    final thumb = wiredControlSize(context, _thumbSize);
    return Semantics(
      container: true,
      slider: true,
      label: semanticLabel,
      enabled: enabled,
      value: _describe(value),
      increasedValue: _describe((value + step).clamp(min, max)),
      decreasedValue: _describe((value - step).clamp(min, max)),
      onIncrease: enabled ? () => nudge(step) : null,
      onDecrease: enabled ? () => nudge(-step) : null,
      child: buildWiredElement(
        child: WiredHostStates(
          enabled: enabled,
          onStep: (direction) => nudge(step * direction),
          child: SizedBox(
            height: math.max(_sliderHeight, thumb),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final trackWidth = constraints.maxWidth;
                final travel = math.max(0.0, trackWidth - thumb);
                // Under right-to-left text the minimum sits at the right.
                final thumbLeft = (isRtl ? 1 - fraction : fraction) * travel;
                final activeLeft = isRtl ? thumbLeft + thumb / 2 : 0.0;
                final activeWidth = isRtl
                    ? math.max(0.0, trackWidth - activeLeft)
                    : thumbLeft + thumb / 2;

                return GestureDetector(
                  onHorizontalDragStart: enabled
                      ? (details) {
                          final newValue = _valueFromPosition(
                            details.localPosition.dx,
                            trackWidth,
                            thumb: thumb,
                            isRtl: isRtl,
                          );
                          onChangeStart?.call(newValue);
                          onChanged!(newValue);
                        }
                      : null,
                  onHorizontalDragUpdate: enabled
                      ? (details) {
                          final newValue = _valueFromPosition(
                            details.localPosition.dx,
                            trackWidth,
                            thumb: thumb,
                            isRtl: isRtl,
                          );
                          onChanged!(newValue);
                        }
                      : null,
                  onHorizontalDragEnd: enabled
                      ? (_) => onChangeEnd?.call(value)
                      : null,
                  onTapDown: enabled
                      ? (details) {
                          final newValue = _valueFromPosition(
                            details.localPosition.dx,
                            trackWidth,
                            thumb: thumb,
                            isRtl: isRtl,
                          );
                          onChanged!(newValue);
                        }
                      : null,
                  child: Stack(
                    // The focus ring reaches past the thumb.
                    clipBehavior: Clip.none,
                    alignment: Alignment.centerLeft,
                    children: [
                      // Inactive track
                      Positioned(
                        left: 0,
                        right: 0,
                        child: SizedBox(
                          height: _trackHeight,
                          child: WiredCanvas(
                            painter: WiredRoundedRectangleBase(
                              strokeWidth: theme.controlStrokeWidth,
                              borderRadius: BorderRadius.circular(2),
                              fillColor: effectiveInactiveColor,
                              borderColor: enabled
                                  ? theme.controlBorderColor
                                  : theme.disabledTextColor,
                            ),
                            fillerType: RoughFilter.noFiller,
                          ),
                        ),
                      ),
                      // Active track
                      Positioned(
                        left: activeLeft,
                        width: activeWidth,
                        child: SizedBox(
                          height: kWiredTrackBar,
                          child: WiredCanvas(
                            drawConfig: wiredTrackConfig(theme),
                            painter: wiredTrackBar(
                              theme,
                              color: activeColor,
                              enabled: enabled,
                            ),
                            fillerType: enabled
                                ? RoughFilter.solidFiller
                                : RoughFilter.noFiller,
                          ),
                        ),
                      ),
                      // Thumb
                      Positioned(
                        left: thumbLeft,
                        child: SizedBox(
                          width: thumb,
                          height: thumb,
                          child: WiredFocusFrame(
                            radius: thumb / 2,
                            gap: kWiredSmallRingGap,
                            child: WiredCanvas(
                              washColor: enabled
                                  ? theme.pressedColor(thumbColor)
                                  : null,
                              painter: WiredCircleBase(
                                strokeWidth: enabled
                                    ? theme.strokeWidth
                                    : theme.controlStrokeWidth,
                                fillColor: thumbColor ?? theme.fillColor,
                                borderColor: enabled
                                    ? theme.borderColor
                                    : theme.disabledTextColor,
                              ),
                              fillerType: RoughFilter.solidFiller,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// The distance one keyboard or assistive-technology step moves: one
  /// division, or a tenth of the range when continuous.
  double get _step => (max - min) / (divisions ?? 10);

  String _describe(double v) => v.toStringAsFixed(1);

  double _valueFromPosition(
    double dx,
    double trackWidth, {
    required double thumb,
    required bool isRtl,
  }) {
    final travel = trackWidth - thumb;
    if (travel <= 0 || max <= min) return min;

    var fraction = ((dx - thumb / 2) / travel).clamp(0.0, 1.0);
    if (isRtl) fraction = 1 - fraction;
    var newValue = min + fraction * (max - min);

    if (divisions != null && divisions! > 0) {
      // Snap to the nearest division counted from [min], not from zero, so
      // a range such as 1–4 in two steps lands on 1, 2.5, and 4.
      final step = (max - min) / divisions!;
      newValue = min + ((newValue - min) / step).round() * step;
    }

    return newValue.clamp(min, max);
  }
}

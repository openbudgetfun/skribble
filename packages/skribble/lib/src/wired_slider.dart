import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'wired_base.dart';
import 'wired_focus_frame.dart';
import 'wired_host_states.dart';
import 'wired_icon_scale.dart';
import 'wired_tap_target.dart';
import 'wired_theme.dart';
import 'wired_track_pen.dart';

/// A hand-drawn slider, corresponding to Flutter's `Slider`.
///
/// Renders a sketchy track line with a hand-drawn circle thumb.
/// Supports [divisions], [label], and custom [min]/[max] range.
///
/// It stands [kWiredMinTapTarget] tall, so a finger finds the thumb and a label
/// above it stays clear of the ink. Give it a shorter `SizedBox` in a dense
/// layout.
///
/// The slider is wrapped in [Semantics] for accessibility, providing
/// screen readers with the current value and range information.
///
/// See also:
///  * `WiredRangeSlider`, for a dual-handle variant.
///  * `WiredCupertinoSlider`, for Cupertino styling.
class WiredSlider extends HookWidget {
  /// How far the ink runs past the middle of the thumb at each end, so the
  /// track starts where a thumb at its lowest value does.
  static const double _overhang = 9;

  /// The currently selected value, between [min] and [max].
  final double value;

  /// The number of discrete steps between [min] and [max], or null for
  /// continuous values.
  final int? divisions;

  /// A label drawn above the thumb while the slider is being interacted with.
  final String? label;

  /// The value at the left end of the track.
  final double min;

  /// The value at the right end of the track.
  final double max;

  /// Called with a candidate value while the slider is dragged or stepped.
  ///
  /// Returns whether the new value is accepted: returning false keeps the
  /// rendered value unchanged. This mirrors the other Wired inputs, whose
  /// change callbacks also return a bool (Material's `Slider.onChanged` is a
  /// plain `ValueChanged<double>`); see the API consistency notes in the
  /// widget catalog. Null disables the slider.
  final bool Function(double)? onChanged;

  /// <!-- {=dartSemanticLabelOptional|trim|linePrefix:"  /// "} -->
  /// Optional semantic label for accessibility.
  /// <!-- {/dartSemanticLabelOptional} -->
  final String? semanticLabel;

  /// Creates a hand-drawn slider. [min] defaults to 0 and [max] to 1.
  const WiredSlider({
    super.key,
    required this.value,
    this.divisions,
    this.label,
    this.min = 0.0,
    this.max = 1.0,
    this.onChanged,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final enabled = onChanged != null;
    final ink = enabled ? theme.borderColor : theme.disabledTextColor;
    final thumb = wiredControlSize(context, 24);
    final currentSliderValue = useState(value);
    useEffect(() {
      currentSliderValue.value = value;
      return null;
    }, [value]);

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: semanticLabel,
      slider: true,
      enabled: onChanged != null,
      value: currentSliderValue.value.toStringAsFixed(1),
      increasedValue:
          (currentSliderValue.value + (max - min) / (divisions ?? 10))
              .clamp(min, max)
              .toStringAsFixed(1),
      decreasedValue:
          (currentSliderValue.value - (max - min) / (divisions ?? 10))
              .clamp(min, max)
              .toStringAsFixed(1),
      onIncrease: onChanged == null
          ? null
          : () {
              final step = (max - min) / (divisions ?? 10);
              final newValue = (currentSliderValue.value + step).clamp(
                min,
                max,
              );
              if (onChanged?.call(newValue) ?? false) {
                currentSliderValue.value = newValue;
              }
            },
      onDecrease: onChanged == null
          ? null
          : () {
              final step = (max - min) / (divisions ?? 10);
              final newValue = (currentSliderValue.value - step).clamp(
                min,
                max,
              );
              if (onChanged?.call(newValue) ?? false) {
                currentSliderValue.value = newValue;
              }
            },
      child: WiredHostStates(
        enabled: enabled,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: thumb / 2),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // A zero-width slot (a collapsed panel, an entrance animation at
              // its first frame) has no track to lay the thumb on. Material's
              // Slider asserts while painting in that case, so bail out before
              // building it.
              if (constraints.maxWidth <= 0) {
                return const SizedBox.shrink();
              }

              final fraction = max == min
                  ? 0.0
                  : (currentSliderValue.value - min) / (max - min);
              final rtl = Directionality.of(context) == TextDirection.rtl;
              final visualFraction = rtl ? 1 - fraction : fraction;
              return Stack(
                // The padding outside reserves space for both endpoint thumbs.
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  // The rest of the track, one line of the pen from the thumb on.
                  Positioned(
                    left: rtl ? -_overhang : constraints.maxWidth * fraction,
                    right: rtl ? constraints.maxWidth * fraction : -_overhang,
                    height: theme.inkExtent,
                    child: WiredCanvas(
                      drawConfig: wiredTrackConfig(theme),
                      painter: WiredLineBase(
                        x1: 0,
                        y1: theme.inkExtent / 2,
                        x2: double.infinity,
                        y2: theme.inkExtent / 2,
                        strokeWidth: enabled
                            ? theme.strokeWidth
                            : theme.controlStrokeWidth,
                        borderColor: ink,
                      ),
                      fillerType: RoughFilter.hatchFiller,
                    ),
                  ),
                  // The chosen part, coloured in between two lines, so its end
                  // shows against any panel.
                  Positioned(
                    left: rtl
                        ? constraints.maxWidth * visualFraction
                        : -_overhang,
                    width: constraints.maxWidth * fraction + _overhang,
                    height: kWiredTrackBar,
                    child: WiredCanvas(
                      drawConfig: wiredTrackConfig(theme),
                      painter: wiredTrackBar(theme, enabled: enabled),
                      fillerType: enabled
                          ? RoughFilter.solidFiller
                          : RoughFilter.noFiller,
                    ),
                  ),
                  Positioned(
                    left: constraints.maxWidth * visualFraction - thumb / 2,
                    child: SizedBox(
                      height: thumb,
                      width: thumb,
                      child: WiredFocusFrame(
                        radius: thumb / 2,
                        gap: kWiredSmallRingGap,
                        child: WiredCanvas(
                          washColor: enabled ? theme.pressedColor() : null,
                          painter: WiredCircleBase(
                            strokeWidth: enabled
                                ? theme.strokeWidth
                                : theme.controlStrokeWidth,
                            diameterRatio: .98,
                            fillColor: theme.fillColor,
                            borderColor: ink,
                          ),
                          fillerType: RoughFilter.solidFiller,
                        ),
                      ),
                    ),
                  ),
                  // Flutter's slider is only as tall as its track once it draws
                  // no thumb, so the whole thumb and the room for a finger round
                  // it are claimed here.
                  SizedBox(
                    height: kWiredMinTapTarget,
                    child: SliderTheme(
                      data: SliderThemeData(
                        trackShape: CustomTrackShape(),
                        // Material greys a slider that is off. The ink says so.
                        disabledActiveTrackColor: Colors.transparent,
                        disabledInactiveTrackColor: Colors.transparent,
                        disabledActiveTickMarkColor: Colors.transparent,
                        disabledInactiveTickMarkColor: Colors.transparent,
                        thumbShape: SliderComponentShape.noThumb,
                        overlayShape: SliderComponentShape.noOverlay,
                      ),
                      child: Slider(
                        value: currentSliderValue.value,
                        min: min,
                        max: max,
                        activeColor: Colors.transparent,
                        inactiveColor: Colors.transparent,
                        divisions: divisions,
                        label: label,
                        onChanged: onChanged == null
                            ? null
                            : (value) {
                                bool result = false;
                                if (onChanged != null) {
                                  result = onChanged!(value);
                                }

                                if (result) {
                                  currentSliderValue.value = value;
                                }
                              },
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// A slider track shape that removes the default horizontal padding,
/// letting the track span the full width of the slider.
class CustomTrackShape extends RoundedRectSliderTrackShape {
  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final double trackHeight = sliderTheme.trackHeight!;
    final double trackLeft = offset.dx;
    final double trackTop =
        offset.dy + (parentBox.size.height - trackHeight) / 2;
    final double trackWidth = parentBox.size.width;

    return Rect.fromLTWH(trackLeft, trackTop, trackWidth, trackHeight);
  }
}

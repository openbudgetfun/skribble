import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'rough/skribble_rough.dart';
import 'wired_base.dart';
import 'wired_theme.dart';

/// A dual-handle range slider with hand-drawn track and thumbs.
///
/// The range slider is wrapped in [Semantics] for accessibility, providing
/// screen readers with the current range values.
class WiredRangeSlider extends HookWidget {
  /// The currently selected endpoints.
  final RangeValues values;

  /// The value at the left end of the track.
  final double min;

  /// The value at the right end of the track.
  final double max;

  /// The number of discrete steps between [min] and [max], or null for
  /// continuous values.
  final int? divisions;

  /// Labels drawn above each thumb while it is being interacted with.
  final RangeLabels? labels;

  /// Called with candidate [RangeValues] while either thumb moves.
  ///
  /// Returns whether the new endpoints are accepted: returning false keeps the
  /// rendered range unchanged. This mirrors the other Wired inputs, whose
  /// change callbacks also return a bool (Material's `RangeSlider.onChanged`
  /// is a plain `ValueChanged<RangeValues>`); see the API consistency notes in
  /// the widget catalog. Null disables the slider.
  final bool Function(RangeValues)? onChanged;

  /// <!-- {=dartSemanticLabelOptional|trim|linePrefix:"  /// "} -->
  /// Optional semantic label for accessibility.
  /// <!-- {/dartSemanticLabelOptional} -->
  final String? semanticLabel;

  /// Creates a range slider. [min] defaults to 0 and [max] to 1.
  const WiredRangeSlider({
    super.key,
    required this.values,
    this.min = 0.0,
    this.max = 1.0,
    this.divisions,
    this.labels,
    this.onChanged,
    this.semanticLabel,
  });

  /// Creates a range from numeric endpoints without importing Material values.
  /// [start] and [end] are the selected endpoints between [min] and [max].
  /// [onChanged] returns true to accept the new endpoints. Other options match
  /// the unnamed constructor.
  factory WiredRangeSlider.between({
    Key? key,
    required double start,
    required double end,
    double min = 0,
    double max = 1,
    int? divisions,
    bool Function(double start, double end)? onChanged,
    String? semanticLabel,
  }) => WiredRangeSlider(
    key: key,
    values: RangeValues(start, end),
    min: min,
    max: max,
    divisions: divisions,
    onChanged: onChanged == null
        ? null
        : (values) => onChanged(values.start, values.end),
    semanticLabel: semanticLabel,
  );

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final currentValues = useState(values);
    useEffect(() {
      currentValues.value = values;
      return null;
    }, [values]);

    return Semantics(
      label: semanticLabel,
      slider: true,
      enabled: onChanged != null,
      value:
          '${currentValues.value.start.toStringAsFixed(1)} to ${currentValues.value.end.toStringAsFixed(1)}',
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            height: 1,
            width: double.infinity,
            child: WiredCanvas(
              painter: WiredLineBase(
                x1: 0,
                y1: 0,
                x2: double.infinity,
                y2: 0,
                strokeWidth: theme.strokeWidth,
                borderColor: theme.borderColor,
              ),
              fillerType: RoughFilter.noFiller,
            ),
          ),
          SliderTheme(
            data: SliderThemeData(
              trackHeight: 18,
              rangeTrackShape: _WiredRangeTrackShape(theme),
              activeTrackColor: Colors.transparent,
              inactiveTrackColor: Colors.transparent,
              thumbColor: Colors.transparent,
              overlayColor: Colors.transparent,
              rangeThumbShape: _WiredRangeThumbShape(theme),
            ),
            child: RangeSlider(
              values: currentValues.value,
              min: min,
              max: max,
              divisions: divisions,
              labels: labels,
              onChanged: onChanged == null
                  ? null
                  : (newValues) {
                      final result = onChanged?.call(newValues) ?? false;
                      if (result) {
                        currentValues.value = newValues;
                      }
                    },
            ),
          ),
        ],
      ),
    );
  }
}

/// Washes the chosen part of the track in the theme's `activeColor`, like
/// `WiredSlider`, between the two thumbs.
class _WiredRangeTrackShape extends RoundedRectRangeSliderTrackShape {
  _WiredRangeTrackShape(this.theme);

  final WiredThemeData theme;

  RoughDrawing? _drawing;
  Size? _drawingSize;

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset startThumbCenter,
    required Offset endThumbCenter,
    bool isEnabled = false,
    bool isDiscrete = false,
    required TextDirection textDirection,
    double additionalActiveTrackHeight = 2,
  }) {
    final track = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    final left = startThumbCenter.dx < endThumbCenter.dx
        ? startThumbCenter.dx
        : endThumbCenter.dx;
    final right = startThumbCenter.dx < endThumbCenter.dx
        ? endThumbCenter.dx
        : startThumbCenter.dx;
    // The preferred rect can come back zero tall (Material's newer track
    // geometry), so the wash takes the theme's track height itself.
    final height = sliderTheme.trackHeight ?? 18;
    final size = Size((right - left).roundToDouble(), height);
    if (size.width < 1) return;
    if (_drawing == null || _drawingSize != size) {
      _drawingSize = size;
      _drawing =
          WiredRoundedRectangleBase(
            strokeWidth: theme.strokeWidth,
            borderRadius: BorderRadius.circular(size.height / 2),
            fillColor: theme.activeColor,
            borderColor: theme.activeColor,
          ).prepare(
            size,
            theme.drawConfig,
            SolidFiller(FillerConfig.build(drawConfig: theme.drawConfig)),
          );
    }
    final canvas = context.canvas;
    canvas.save();
    canvas.translate(left, track.center.dy - height / 2);
    _drawing!.paint(canvas);
    canvas.restore();
  }
}

class _WiredRangeThumbShape extends RangeSliderThumbShape {
  final WiredThemeData theme;

  _WiredRangeThumbShape(this.theme);

  late final RoughDrawing _drawing =
      WiredCircleBase(
        borderColor: theme.borderColor,
        fillColor: theme.fillColor,
        strokeWidth: theme.strokeWidth,
      ).prepare(
        const Size(28, 28),
        theme.drawConfig,
        SolidFiller(FillerConfig.build(drawConfig: theme.drawConfig)),
      );

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => const Size(28, 28);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    bool isDiscrete = false,
    bool isEnabled = true,
    bool? isOnTop,
    required SliderThemeData sliderTheme,
    TextDirection? textDirection,
    Thumb? thumb,
    bool? isPressed,
  }) {
    final canvas = context.canvas;
    canvas.save();
    canvas.translate(center.dx - 14, center.dy - 14);
    _drawing.paint(canvas);
    canvas.restore();
  }
}

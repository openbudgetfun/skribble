import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'rough/skribble_rough.dart';
import 'wired_base.dart';
import 'wired_theme.dart';
import 'wired_track_pen.dart';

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
          SliderTheme(
            data: SliderThemeData(
              trackHeight: kWiredTrackBar,
              rangeTrackShape: _WiredRangeTrackShape(theme),
              activeTrackColor: Colors.transparent,
              inactiveTrackColor: Colors.transparent,
              thumbColor: Colors.transparent,
              overlayColor: Colors.transparent,
              rangeThumbShape: _WiredRangeThumbShape(theme),
              overlayShape: const _TouchRoom(),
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

/// Rules the track in one line and colours the chosen part, between the two
/// thumbs, over it in the theme's `activeColor`, like `WiredSlider`.
class _WiredRangeTrackShape extends RoundedRectRangeSliderTrackShape {
  _WiredRangeTrackShape(this.theme);

  final WiredThemeData theme;

  RoughDrawing? _drawing;
  Size? _drawingSize;
  RoughDrawing? _line;
  double? _lineWidth;

  /// How far the line runs on past the thumbs' ends of travel, as
  /// `WiredSlider`'s does.
  static const double _overhang = 9;

  /// Rules the whole track, under the chosen part.
  void _paintLine(Canvas canvas, Rect travel) {
    final track = Rect.fromLTRB(
      travel.left - _overhang,
      travel.top,
      travel.right + _overhang,
      travel.bottom,
    );
    final width = track.width.roundToDouble();
    if (width < 1) return;
    if (_line == null || _lineWidth != width) {
      _lineWidth = width;
      final reach = theme.inkExtent;
      final config = wiredTrackConfig(theme);
      _line =
          WiredLineBase(
            x1: 0,
            y1: reach / 2,
            x2: double.infinity,
            y2: reach / 2,
            strokeWidth: theme.strokeWidth,
            borderColor: theme.borderColor,
          ).prepare(
            Size(width, reach),
            config,
            NoFiller(FillerConfig.build(drawConfig: config)),
          );
    }
    canvas
      ..save()
      ..translate(track.left, track.center.dy - theme.inkExtent / 2);
    _line!.paint(canvas);
    canvas.restore();
  }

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
    final height = sliderTheme.trackHeight ?? kWiredTrackBar;
    final size = Size((right - left).roundToDouble(), height);
    _paintLine(context.canvas, track);
    if (size.width < 1) return;
    if (_drawing == null || _drawingSize != size) {
      _drawingSize = size;
      _drawing = wiredTrackBar(theme).prepare(
        size,
        wiredTrackConfig(theme),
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

/// Keeps a finger's height round thumbs that travel to within half their own
/// width of the slider's edges, and draws nothing.
class _TouchRoom extends SliderComponentShape {
  const _TouchRoom();

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size(_thumbSize, 48);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {}
}

/// The box round a thumb, the same as `WiredSlider`'s.
const double _thumbSize = 24;

class _WiredRangeThumbShape extends RangeSliderThumbShape {
  final WiredThemeData theme;

  _WiredRangeThumbShape(this.theme);

  late final RoughDrawing _drawing =
      WiredCircleBase(
        borderColor: theme.borderColor,
        diameterRatio: .98,
        fillColor: theme.fillColor,
        strokeWidth: theme.strokeWidth,
      ).prepare(
        const Size.square(_thumbSize),
        theme.drawConfig,
        SolidFiller(FillerConfig.build(drawConfig: theme.drawConfig)),
      );

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size.square(_thumbSize);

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
    canvas.translate(center.dx - _thumbSize / 2, center.dy - _thumbSize / 2);
    _drawing.paint(canvas);
    canvas.restore();
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'motion/wired_ink_response.dart';
import 'rough/skribble_rough.dart';
import 'wired_base.dart';
import 'wired_focus_frame.dart';
import 'wired_host_states.dart';
import 'wired_icon_scale.dart';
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

    final enabled = onChanged != null;

    return Semantics(
      label: semanticLabel,
      slider: true,
      enabled: onChanged != null,
      value:
          '${currentValues.value.start.toStringAsFixed(1)} to ${currentValues.value.end.toStringAsFixed(1)}',
      child: WiredHostStates(
        enabled: enabled,
        child: Builder(
          builder: (context) => ValueListenableBuilder(
            valueListenable: WiredInkResponse.focusOf(context)!,
            builder: (context, focused, child) {
              final hand = _RangeHand(
                theme,
                thumbSize: wiredControlSize(context, 24),
                showRing: focused,
              );
              return SliderTheme(
                data: SliderThemeData(
                  trackHeight: kWiredTrackBar,
                  rangeTrackShape: _WiredRangeTrackShape(
                    theme,
                    enabled: enabled,
                  ),
                  activeTrackColor: Colors.transparent,
                  inactiveTrackColor: Colors.transparent,
                  disabledActiveTrackColor: Colors.transparent,
                  disabledInactiveTrackColor: Colors.transparent,
                  disabledActiveTickMarkColor: Colors.transparent,
                  disabledInactiveTickMarkColor: Colors.transparent,
                  thumbColor: Colors.transparent,
                  overlayColor: Colors.transparent,
                  rangeThumbShape: _WiredRangeThumbShape(
                    theme,
                    hand,
                    enabled: enabled,
                  ),
                  overlayShape: hand,
                ),
                child: child!,
              );
            },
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
        ),
      ),
    );
  }
}

/// Rules the track in one line and colours the chosen part, between the two
/// thumbs, over it in the theme's `activeColor`, like `WiredSlider`.
class _WiredRangeTrackShape extends RoundedRectRangeSliderTrackShape {
  _WiredRangeTrackShape(this.theme, {required this.enabled});

  final WiredThemeData theme;
  final bool enabled;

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
            strokeWidth: enabled ? theme.strokeWidth : theme.controlStrokeWidth,
            borderColor: enabled ? theme.borderColor : theme.disabledTextColor,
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
      final config = FillerConfig.build(drawConfig: theme.drawConfig);
      _drawing = wiredTrackBar(theme, enabled: enabled).prepare(
        size,
        wiredTrackConfig(theme),
        enabled ? SolidFiller(config) : NoFiller(config),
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
/// width of the slider's edges, and draws the focus ring under the one that has
/// the keyboard.
///
/// Material paints this under a thumb just before the thumb itself, at full
/// strength for keyboard focus and fading in for a pointer. The fade is passed
/// on to [_WiredRangeThumbShape], which colours the thumb with it.
class _RangeHand extends SliderComponentShape {
  _RangeHand(this.theme, {required this.thumbSize, required this.showRing});

  final WiredThemeData theme;

  /// The box round a thumb, the same as `WiredSlider`'s.
  final double thumbSize;

  /// Whether the slider is being used with the keyboard.
  final bool showRing;

  final Map<Offset, double> _washes = {};

  late final WiredFocusRing _ring = WiredFocusRing(
    theme: theme,
    radius: thumbSize / 2,
  );

  /// How strongly the pointer is on the thumb at [center], from 0 to 1.
  double takeWash(Offset center) => _washes.remove(center) ?? 0;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => Size(thumbSize, 48);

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
  }) {
    if (activationAnimation is! AlwaysStoppedAnimation<double>) {
      _washes[center] = activationAnimation.value;
    } else if (showRing) {
      _ring.paint(
        context.canvas,
        Rect.fromCircle(center: center, radius: thumbSize / 2),
      );
    }
  }
}

class _WiredRangeThumbShape extends RangeSliderThumbShape {
  final WiredThemeData theme;

  _WiredRangeThumbShape(this.theme, this.hand, {required this.enabled});

  final _RangeHand hand;
  final bool enabled;

  late final Color _pressed = theme.pressedColor();

  late final RoughDrawing _drawing =
      WiredCircleBase(
        borderColor: enabled ? theme.borderColor : theme.disabledTextColor,
        diameterRatio: .98,
        fillColor: theme.fillColor,
        strokeWidth: enabled ? theme.strokeWidth : theme.controlStrokeWidth,
      ).prepare(
        Size.square(hand.thumbSize),
        theme.drawConfig,
        SolidFiller(FillerConfig.build(drawConfig: theme.drawConfig)),
      );

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      Size.square(hand.thumbSize);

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
    canvas.translate(
      center.dx - hand.thumbSize / 2,
      center.dy - hand.thumbSize / 2,
    );
    _drawing.paint(
      canvas,
      washColor: _pressed,
      wash: enabled ? hand.takeWash(center) : 0,
    );
    canvas.restore();
  }
}

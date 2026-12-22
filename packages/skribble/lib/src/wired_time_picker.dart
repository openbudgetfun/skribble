import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'rough/skribble_rough.dart';
import 'wired_base.dart';
import 'wired_theme.dart';

/// A time picker with a hand-drawn clock face.
///
/// Drag the hour or minute field up or down to change it, or focus it and
/// press the up and down arrow keys. Screen readers announce each field by
/// name and value and can raise or lower it with their adjust gestures.
class WiredTimePicker extends HookWidget {
  /// The time shown first. Defaults to the current time.
  final TimeOfDay? initialTime;

  /// Called with the new time whenever the hour or minute changes.
  final ValueChanged<TimeOfDay>? onTimeSelected;

  /// <!-- {=dartSemanticLabelOptional|trim|linePrefix:"  /// "} -->
  /// Optional semantic label for accessibility.
  /// <!-- {/dartSemanticLabelOptional} -->
  final String? semanticLabel;

  /// Creates a time picker with a hand-drawn clock face.
  const WiredTimePicker({
    super.key,
    this.initialTime,
    this.onTimeSelected,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final time = useState(initialTime ?? TimeOfDay.now());

    return Semantics(
      label: semanticLabel ?? 'Time picker',
      container: true,
      child: buildWiredElement(
        child: SizedBox(
          width: 280,
          height: 340,
          child: Column(
            children: [
              // Time display. Large text shrinks the fields to fit the
              // picker's width instead of pushing them past its edge.
              Padding(
                padding: const EdgeInsets.all(16),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _TimeField(
                        value: time.value.hour,
                        onChanged: (h) {
                          time.value = TimeOfDay(
                            hour: h,
                            minute: time.value.minute,
                          );
                          onTimeSelected?.call(time.value);
                        },
                        max: 23,
                        label: 'Hour',
                      ),
                      Text(
                        ' : ',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: theme.textColor,
                        ),
                      ),
                      _TimeField(
                        value: time.value.minute,
                        onChanged: (m) {
                          time.value = TimeOfDay(
                            hour: time.value.hour,
                            minute: m,
                          );
                          onTimeSelected?.call(time.value);
                        },
                        max: 59,
                        label: 'Minute',
                      ),
                    ],
                  ),
                ),
              ),
              // Clock face
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: _ClockFace(time: time.value),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimeField extends HookWidget {
  final int value;
  final ValueChanged<int> onChanged;
  final int max;

  /// The field's name for screen readers, such as `Hour`.
  final String label;

  const _TimeField({
    required this.value,
    required this.onChanged,
    required this.max,
    required this.label,
  });

  int _stepped(int delta) => (value + delta + max + 1) % (max + 1);

  static String _digits(int value) => value.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final focused = useState(false);
    void step(int delta) => onChanged(_stepped(delta));

    return Semantics(
      label: label,
      value: _digits(value),
      increasedValue: _digits(_stepped(1)),
      decreasedValue: _digits(_stepped(-1)),
      onIncrease: () => step(1),
      onDecrease: () => step(-1),
      excludeSemantics: true,
      child: FocusableActionDetector(
        onShowFocusHighlight: (value) => focused.value = value,
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.arrowUp): _StepIntent(1),
          SingleActivator(LogicalKeyboardKey.arrowDown): _StepIntent(-1),
        },
        actions: {
          _StepIntent: CallbackAction<_StepIntent>(
            onInvoke: (intent) {
              step(intent.delta);
              return null;
            },
          ),
        },
        child: GestureDetector(
          onVerticalDragUpdate: (details) {
            if (details.delta.dy < -2) {
              step(1);
            } else if (details.delta.dy > 2) {
              step(-1);
            }
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 72, minHeight: 56),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: WiredCanvas(
                    painter: WiredRoundedRectangleBase(
                      borderRadius: BorderRadius.circular(10),
                      // A keyboard focus shows as a heavier pen.
                      strokeWidth: focused.value
                          ? theme.strokeWidth
                          : theme.controlStrokeWidth,
                      fillColor: theme.fillColor,
                      borderColor: focused.value
                          ? theme.borderColor
                          : theme.controlBorderColor,
                    ),
                    fillerType: RoughFilter.solidFiller,
                  ),
                ),
                // The digits keep the ink's breathing room as text grows.
                Padding(
                  padding: kWiredInkPadding,
                  child: Text(
                    _digits(value),
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: theme.textColor,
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

/// Moves a time field by [delta].
class _StepIntent extends Intent {
  const _StepIntent(this.delta);

  final int delta;
}

class _ClockFace extends HookWidget {
  final TimeOfDay time;

  const _ClockFace({required this.time});

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = min(constraints.maxWidth, constraints.maxHeight);
        final face = theme.tintAt(1, amount: 0.22);
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // A sky-tinted face, so the clock reads as a drawn object
              // rather than an empty ring.
              WiredCanvas(
                painter: WiredCircleBase(
                  strokeWidth: theme.strokeWidth,
                  diameterRatio: 0.95,
                  fillColor: face,
                  borderColor: theme.borderColor,
                ),
                fillerType: RoughFilter.solidFiller,
              ),
              // Hour ticks.
              CustomPaint(
                size: Size(size, size),
                painter: _TickPainter(
                  color: theme.inkOn(face).textColor,
                  strokeWidth: theme.strokeWidth,
                ),
              ),
              // 12, 3, 6 and 9.
              for (final (hour, label) in const [
                (0, '12'),
                (3, '3'),
                (6, '6'),
                (9, '9'),
              ])
                Align(
                  alignment: Alignment(
                    sin(hour * pi / 6) * 0.76,
                    -cos(hour * pi / 6) * 0.76,
                  ),
                  child: ExcludeSemantics(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: (size * 0.09).clamp(12.0, 20.0),
                        fontWeight: FontWeight.bold,
                        color: theme.inkOn(face).textColor,
                      ),
                    ),
                  ),
                ),
              // Hour hand
              CustomPaint(
                size: Size(size, size),
                painter: _HandPainter(
                  angle: (time.hour % 12 + time.minute / 60) * 30 * pi / 180,
                  length: size * 0.18,
                  strokeWidth: 4,
                  color: theme.borderColor,
                ),
              ),
              // Minute hand, with a bright knob to drag that stops short of
              // the numerals.
              CustomPaint(
                size: Size(size, size),
                painter: _HandPainter(
                  angle: time.minute * 6 * pi / 180,
                  length: size * 0.3,
                  strokeWidth: 3,
                  color: theme.borderColor,
                  knob: theme.accentColor,
                ),
              ),
              // Center dot
              SizedBox(
                width: 10,
                height: 10,
                child: WiredCanvas(
                  painter: WiredCircleBase(
                    strokeWidth: theme.strokeWidth,
                    fillColor: theme.borderColor,
                    diameterRatio: 0.9,
                    borderColor: theme.borderColor,
                  ),
                  fillerType: RoughFilter.hachureFiller,
                  fillerConfig: FillerConfig.build(hachureGap: 1.0),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Short pen ticks at every hour except the four with numerals.
class _TickPainter extends CustomPainter {
  _TickPainter({required this.color, required this.strokeWidth});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    for (var hour = 0; hour < 12; hour++) {
      if (hour % 3 == 0) continue;
      final direction = Offset(sin(hour * pi / 6), -cos(hour * pi / 6));
      canvas.drawLine(
        center + direction * radius * 0.78,
        center + direction * radius * 0.86,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_TickPainter oldDelegate) =>
      color != oldDelegate.color || strokeWidth != oldDelegate.strokeWidth;
}

class _HandPainter extends CustomPainter {
  final double angle;
  final double length;
  final double strokeWidth;

  final Color color;

  /// The colour of the round handle at the hand's end, or null for none.
  final Color? knob;

  _HandPainter({
    required this.angle,
    required this.length,
    required this.strokeWidth,
    required this.color,
    this.knob,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    // Offset by -pi/2 so 0 degrees points up
    final adjustedAngle = angle - pi / 2;
    final end = Offset(
      center.dx + length * cos(adjustedAngle),
      center.dy + length * sin(adjustedAngle),
    );
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(center, end, paint);
    if (knob case final knob?) {
      final radius = size.shortestSide * .026;
      canvas
        ..drawCircle(end, radius, Paint()..color = knob)
        ..drawCircle(end, radius, paint..strokeWidth = strokeWidth * .6);
    }
  }

  @override
  bool shouldRepaint(_HandPainter oldDelegate) =>
      angle != oldDelegate.angle ||
      length != oldDelegate.length ||
      color != oldDelegate.color ||
      knob != oldDelegate.knob;
}

/// A hand-drawn time picker dialog with Cancel/Confirm actions.
class _WiredTimePickerDialog extends HookWidget {
  const _WiredTimePickerDialog({this.initialTime});

  final TimeOfDay? initialTime;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final selected = useState<TimeOfDay>(
      initialTime ?? TimeOfDay.now(),
    );

    return Dialog(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: WiredTimePicker(
              initialTime: selected.value,
              onTimeSelected: (time) => selected.value = time,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Cancel',
                    style: TextStyle(color: theme.disabledTextColor),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(selected.value),
                  child: Text('OK', style: TextStyle(color: theme.textColor)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Shows a hand-drawn time picker dialog.
///
/// Returns the selected [TimeOfDay] when the user confirms, or `null` if
/// the dialog is dismissed or cancelled.
///
/// ```dart
/// final time = await showWiredTimePicker(
///   context: context,
///   initialTime: TimeOfDay.now(),
/// );
/// if (time != null) {
///   debugPrint('Selected ${time.format(context)}');
/// }
/// ```
Future<TimeOfDay?> showWiredTimePicker({
  required BuildContext context,
  TimeOfDay? initialTime,
}) {
  return showDialog<TimeOfDay>(
    context: context,
    builder: (context) => _WiredTimePickerDialog(initialTime: initialTime),
  );
}

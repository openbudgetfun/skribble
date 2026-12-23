import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'rough/skribble_rough.dart';
import 'wired_activatable.dart';
import 'wired_base.dart';
import 'wired_dialog.dart';
import 'wired_doodle.dart';
import 'wired_doodle_kind.dart';
import 'wired_filled_button.dart';
import 'wired_hue.dart';
import 'wired_outlined_button.dart';
import 'wired_palette.dart';
import 'wired_theme.dart';

/// The two halves of a time, either of which the clock face can set.
enum _TimePart { hour, minute }

/// A time picker with a hand-drawn clock face.
///
/// The hour is picked first, marked with the theme's `markerColor`, and its
/// hand carries a bright knob. Tap the minutes to pick those instead, then turn
/// the hand round the clock face. The sun or the moon beside the time says which
/// half of the day it is, and a tap on it trades one for the other; the face
/// takes the colour of the sky. Dragging a field up or down changes it too, as
/// do the up and down arrow keys while it has focus. Screen readers announce each field by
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
    final active = useState(_TimePart.hour);
    void pick(TimeOfDay picked) {
      if (picked == time.value) return;
      time.value = picked;
      onTimeSelected?.call(picked);
    }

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
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  children: [
                    // As wide as the sun, so the time stands over the middle
                    // of the clock.
                    const SizedBox(width: 52),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _TimeField(
                              value: time.value.hour,
                              active: active.value == _TimePart.hour,
                              onActivate: () => active.value = _TimePart.hour,
                              onChanged: (h) =>
                                  pick(time.value.replacing(hour: h)),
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
                              active: active.value == _TimePart.minute,
                              onActivate: () => active.value = _TimePart.minute,
                              onChanged: (m) =>
                                  pick(time.value.replacing(minute: m)),
                              max: 59,
                              label: 'Minute',
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 52,
                      child: _Sky(
                        hour: time.value.hour,
                        onFlip: () => pick(
                          time.value.replacing(
                            hour: (time.value.hour + 12) % 24,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Clock face
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: _ClockFace(
                    time: time.value,
                    active: active.value,
                    onChanged: pick,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Whether the sun is up at [hour], on a spring day.
bool _isDay(int hour) => hour >= 6 && hour < 18;

/// The sun or the moon beside the time. The clock face holds twelve hours, so
/// this says which half of the day they fall in, and a press trades one for
/// the other.
class _Sky extends HookWidget {
  const _Sky({required this.hour, required this.onFlip});

  final int hour;
  final VoidCallback onFlip;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final day = _isDay(hour);
    return Semantics(
      button: true,
      label: 'Daylight',
      value: day ? 'Day' : 'Night',
      onTap: onFlip,
      excludeSemantics: true,
      child: WiredActivatable(
        onActivate: onFlip,
        child: SizedBox.square(
          dimension: 48,
          child: Center(
            child: WiredDoodle(
              kind: day ? WiredDoodleKind.sun : WiredDoodleKind.moon,
              size: 40,
              fillColor: theme.accentLike(WiredPalette.sunshine),
              strokeWidth: theme.controlStrokeWidth,
            ),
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

  /// Whether the clock face sets this half of the time.
  final bool active;

  /// Called when this half is touched or focused.
  final VoidCallback onActivate;

  /// The field's name for screen readers, such as `Hour`.
  final String label;

  const _TimeField({
    required this.value,
    required this.onChanged,
    required this.max,
    required this.active,
    required this.onActivate,
    required this.label,
  });

  int _stepped(int delta) => (value + delta + max + 1) % (max + 1);

  static String _digits(int value) => value.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final focused = useState(false);
    void step(int delta) {
      onActivate();
      onChanged(_stepped(delta));
    }

    final paper = active ? theme.markerColor : theme.fillColor;

    return Semantics(
      label: label,
      value: _digits(value),
      selected: active,
      onTap: onActivate,
      increasedValue: _digits(_stepped(1)),
      decreasedValue: _digits(_stepped(-1)),
      onIncrease: () => step(1),
      onDecrease: () => step(-1),
      excludeSemantics: true,
      child: FocusableActionDetector(
        onShowFocusHighlight: (value) => focused.value = value,
        onFocusChange: (value) {
          if (value) onActivate();
        },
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
          onTap: onActivate,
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
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: WiredCanvas(
                    painter: WiredRoundedRectangleBase(
                      borderRadius: BorderRadius.circular(10),
                      // The half being set takes the marker and the full pen.
                      strokeWidth: active || focused.value
                          ? theme.strokeWidth
                          : theme.controlStrokeWidth,
                      fillColor: paper,
                      borderColor: active || focused.value
                          ? theme.borderColor
                          : theme.controlBorderColor,
                    ),
                    fillerType: RoughFilter.solidFiller,
                  ),
                ),
                if (focused.value)
                  const Positioned(
                    left: -kWiredFocusRingGap,
                    top: -kWiredFocusRingGap,
                    right: -kWiredFocusRingGap,
                    bottom: -kWiredFocusRingGap,
                    child: IgnorePointer(child: WiredFocusRing()),
                  ),
                // The digits keep the ink's breathing room as text grows.
                Padding(
                  padding: kWiredInkPadding,
                  child: Text(
                    _digits(value),
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: theme.onColor(paper),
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

  /// Which hand a touch turns.
  final _TimePart active;

  final ValueChanged<TimeOfDay> onChanged;

  const _ClockFace({
    required this.time,
    required this.active,
    required this.onChanged,
  });

  /// Turns the active hand to point at [touch], a point on a face [size] wide.
  void _turnTo(Offset touch, double size) {
    final from = touch - Offset(size / 2, size / 2);
    // Too near the middle to say where it points.
    if (from.distance < size * .08) return;
    final turn = ((from.direction + pi / 2) / (2 * pi)) % 1;
    onChanged(
      switch (active) {
        // The face holds twelve hours, so the half of the day stays.
        _TimePart.hour => time.replacing(
          hour: (turn * 12).round() % 12 + (time.hour >= 12 ? 12 : 0),
        ),
        _TimePart.minute => time.replacing(minute: (turn * 60).round() % 60),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = min(constraints.maxWidth, constraints.maxHeight);
        // The face takes the colour of the sky at that hour, paler than a
        // panel of the same wash, so it shows on one.
        final wash = wiredNearestHue(
          theme.accents,
          _isDay(time.hour) ? 200 : 262,
        );
        final paper = theme.fillColor.computeLuminance() < .2
            ? WiredPalette.nightTint(wash, theme.fillColor, amount: .1)
            : WiredPalette.mix(wash, theme.fillColor, .16);
        void turn(Offset touch) => _turnTo(touch, size);
        final face = SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              WiredCanvas(
                painter: WiredCircleBase(
                  strokeWidth: theme.strokeWidth,
                  diameterRatio: 0.95,
                  fillColor: paper,
                  borderColor: theme.borderColor,
                ),
                fillerType: RoughFilter.solidFiller,
              ),
              // Hour ticks.
              CustomPaint(
                size: Size(size, size),
                painter: _TickPainter(
                  color: theme.textColor,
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
                        color: theme.textColor,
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
                  knob: active == _TimePart.hour ? theme.markerColor : null,
                ),
              ),
              // Minute hand, which stops short of the numerals. The hand a
              // touch turns has a bright knob.
              CustomPaint(
                size: Size(size, size),
                painter: _HandPainter(
                  angle: time.minute * 6 * pi / 180,
                  length: size * 0.27,
                  strokeWidth: 3,
                  color: theme.borderColor,
                  knob: active == _TimePart.minute ? theme.markerColor : null,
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
        // Screen readers set the time in the two fields.
        return GestureDetector(
          excludeFromSemantics: true,
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) => turn(details.localPosition),
          // Both ways, so a scroll view never takes a drag away from the hand.
          onVerticalDragUpdate: (details) => turn(details.localPosition),
          onHorizontalDragUpdate: (details) => turn(details.localPosition),
          child: face,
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
      final radius = size.shortestSide * .032;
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
    final selected = useState<TimeOfDay>(
      initialTime ?? TimeOfDay.now(),
    );

    return WiredDialog(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: SizedBox(
        width: 280,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: WiredTimePicker(
                initialTime: selected.value,
                onTimeSelected: (time) => selected.value = time,
              ),
            ),
            const SizedBox(height: 12),
            OverflowBar(
              alignment: MainAxisAlignment.end,
              overflowAlignment: OverflowBarAlignment.end,
              spacing: 12,
              overflowSpacing: 8,
              children: [
                WiredOutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                WiredFilledButton(
                  onPressed: () => Navigator.of(context).pop(selected.value),
                  child: const Text('OK'),
                ),
              ],
            ),
          ],
        ),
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
  return showWiredDialog<TimeOfDay>(
    context: context,
    builder: (context) => _WiredTimePickerDialog(initialTime: initialTime),
  );
}

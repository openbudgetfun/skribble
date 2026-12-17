import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'wired_base.dart';
import 'wired_theme.dart';

/// A hand-drawn calendar date picker that wraps Flutter's
/// [CalendarDatePicker] for full API parity.
///
/// Provides the same parameters as [CalendarDatePicker] while adding
/// a sketchy rounded-rectangle border around the picker.
class WiredCalendarDatePicker extends HookWidget {
  /// The initially selected date.
  final DateTime initialDate;

  /// The earliest selectable date.
  final DateTime firstDate;

  /// The latest selectable date.
  final DateTime lastDate;

  /// Called when the user selects a date.
  final ValueChanged<DateTime> onDateChanged;

  /// Called when the displayed month changes.
  final ValueChanged<DateTime>? onDisplayedMonthChanged;

  /// The initial calendar mode (day or year).
  final DatePickerMode initialCalendarMode;

  /// Optional predicate to control which dates are selectable.
  final bool Function(DateTime)? selectableDayPredicate;

  /// Creates a hand-drawn calendar date picker.
  const WiredCalendarDatePicker({
    super.key,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    required this.onDateChanged,
    this.onDisplayedMonthChanged,
    this.initialCalendarMode = DatePickerMode.day,
    this.selectableDayPredicate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return buildWiredElement(
      child: Stack(
        children: [
          Positioned.fill(
            child: WiredCanvas(
              painter: WiredRoundedRectangleBase(
                strokeWidth: theme.surfaceStrokeWidth,
                borderRadius: BorderRadius.circular(16),
                borderColor: theme.surfaceBorderColor(),
              ),
              fillerType: RoughFilter.noFiller,
            ),
          ),
          Padding(
            // Narrow at the sides, so the month name has room on a phone.
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
            // The selected day and year are marked with the highlighter,
            // as every selection in skribble is. The month name is set in
            // full ink, tightly, so it reads and fits on a phone.
            child: Theme(
              data: Theme.of(context).copyWith(
                textTheme: Theme.of(context).textTheme.copyWith(
                  titleSmall: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: theme.textColor,
                    letterSpacing: 0,
                  ),
                ),
                datePickerTheme: DatePickerThemeData(
                  // The month, its arrows, and the weekday initials are in
                  // full ink, like WiredCalendar's header.
                  subHeaderForegroundColor: theme.textColor,
                  toggleButtonTextStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0,
                  ),
                  weekdayStyle: TextStyle(
                    color: theme.textColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  dayStyle: const TextStyle(fontSize: 16),
                  // The selected day gets the same highlighter swipe as
                  // WiredCalendar, not a circle, and today is not ringed.
                  dayShape: const WidgetStatePropertyAll(_MarkerSwipeBorder()),
                  todayBorder: BorderSide.none,
                  dayBackgroundColor: _marked(theme.markerColor),
                  dayForegroundColor: _markedInk(theme),
                  yearBackgroundColor: _marked(theme.markerColor),
                  yearForegroundColor: _markedInk(theme),
                  todayBackgroundColor: _marked(theme.markerColor),
                  todayForegroundColor: _markedInk(theme),
                ),
              ),
              child: CalendarDatePicker(
                initialDate: initialDate,
                firstDate: firstDate,
                lastDate: lastDate,
                onDateChanged: onDateChanged,
                onDisplayedMonthChanged: onDisplayedMonthChanged,
                initialCalendarMode: initialCalendarMode,
                selectableDayPredicate: selectableDayPredicate,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// [marker] behind selected days and years, nothing behind the rest.
WidgetStateProperty<Color?> _marked(Color marker) =>
    WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected) ? marker : null,
    );

/// The ink on the marker for selected days and years, the theme's ink for
/// the rest, and the faded ink for days that cannot be picked.
WidgetStateProperty<Color?> _markedInk(WiredThemeData theme) =>
    WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) return theme.onMarkerColor;
      if (states.contains(WidgetState.disabled)) return theme.disabledTextColor;
      return theme.textColor;
    });

/// A highlighter swipe across a day cell: a broad, slightly tilted band
/// with chiselled ends, the shape `WiredHighlight` leaves behind a number.
class _MarkerSwipeBorder extends OutlinedBorder {
  const _MarkerSwipeBorder({super.side});

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  Path _swipe(Rect rect) {
    // A rounded band two thirds as tall as the cell, tipped a few degrees
    // like a quick pass of a chisel marker.
    final band = Rect.fromCenter(
      center: rect.center,
      width: rect.width * 0.96,
      height: rect.height * 0.68,
    );
    final tilt = Matrix4.identity()
      ..translateByDouble(rect.center.dx, rect.center.dy, 0, 1)
      ..rotateZ(-0.06)
      ..translateByDouble(-rect.center.dx, -rect.center.dy, 0, 1);
    return (Path()..addRRect(
          RRect.fromRectAndCorners(
            band,
            topLeft: Radius.circular(band.height * 0.5),
            bottomLeft: Radius.circular(band.height * 0.3),
            topRight: Radius.circular(band.height * 0.3),
            bottomRight: Radius.circular(band.height * 0.5),
          ),
        ))
        .transform(tilt.storage);
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => _swipe(rect);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => _swipe(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    canvas.drawPath(_swipe(rect), side.toPaint());
  }

  @override
  ShapeBorder scale(double t) => _MarkerSwipeBorder(side: side.scale(t));

  @override
  _MarkerSwipeBorder copyWith({BorderSide? side}) =>
      _MarkerSwipeBorder(side: side ?? this.side);
}

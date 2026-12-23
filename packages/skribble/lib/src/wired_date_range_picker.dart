import 'package:flutter/material.dart' show DateTimeRange;
import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'wired_activatable.dart';
import 'wired_dialog.dart';
import 'wired_filled_button.dart';
import 'wired_month_grid.dart';
import 'wired_outlined_button.dart';
import 'wired_theme.dart';

/// Default header shown above the month grid of a
/// [WiredDateRangePickerDialog] until the range is complete.
const String _kRangeHeaderHint = 'Select range';

const List<String> _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const List<String> _shortMonths = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// The height of one week in the grid.
const double _kWeekHeight = 46;

DateTime _dateOf(DateTime d) => DateTime(d.year, d.month, d.day);

String _formatShort(DateTime d) =>
    '${_shortMonths[d.month - 1]} ${d.day}, ${d.year}';

/// The range in as few words as say it: a month or a year both ends share is
/// written once.
String _formatRange(DateTime start, DateTime end) {
  if (start.year != end.year) {
    return '${_formatShort(start)} – ${_formatShort(end)}';
  }
  if (start.month == end.month && start.day == end.day) {
    return _formatShort(start);
  }
  final from = '${_shortMonths[start.month - 1]} ${start.day}';
  return start.month == end.month
      ? '$from – ${end.day}, ${end.year}'
      : '$from – ${_formatShort(end)}';
}

/// A hand-drawn dialog for selecting a date range, analogous to Material's
/// `showDateRangePicker`.
///
/// The month is laid out as `WiredCalendar`'s is. Both ends of the range are
/// swiped with the marker, and a band of the theme's `activeColor` joins them,
/// as it does on a range slider. Days outside [firstDate]..[lastDate] (and days
/// from neighbouring months) are dimmed and disabled.
///
/// Prefer showing it via [showWiredDateRangePicker], which pops the completed
/// range (or `null`) through the route:
///
/// ```dart
/// final range = await showWiredDateRangePicker(
///   context: context,
///   initialDateRange: DateTimeRange(
///     start: DateTime(2026, 6, 5),
///     end: DateTime(2026, 6, 12),
///   ),
/// );
/// ```
///
/// See also:
///  * `WiredDatePicker`, the single-date dialog equivalent.
///  * `WiredCalendar`, the month grid this dialog follows.
class WiredDateRangePickerDialog extends HookWidget {
  /// Pre-selected range shown when the dialog opens.
  final DateTimeRange<DateTime>? initialDateRange;

  /// The earliest selectable date. Defaults to the first day of the month of
  /// [initialDateRange] (or the current month when no range is given).
  final DateTime? firstDate;

  /// The latest selectable date. Defaults to one year after [firstDate].
  final DateTime? lastDate;

  /// Optional semantic label describing the dialog for accessibility.
  final String? semanticLabel;

  /// Creates a hand-drawn date range picker dialog.
  const WiredDateRangePickerDialog({
    super.key,
    this.initialDateRange,
    this.firstDate,
    this.lastDate,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);

    // Selection state: `start` is set on the first tap; `end` on the second.
    final start = useState<DateTime?>(initialDateRange?.start);
    final end = useState<DateTime?>(initialDateRange?.end);

    // The displayed month defaults to the month of the initial range (or the
    // first selectable date when no range is given).
    final anchorCandidate = _dateOf(
      initialDateRange?.start ?? firstDate ?? DateTime.now(),
    );
    final displayedMonth = useState(anchorCandidate);

    final first = _dateOf(
      firstDate ?? DateTime(anchorCandidate.year, anchorCandidate.month, 1),
    );
    final last = _dateOf(
      lastDate ?? DateTime(first.year + 1, first.month, first.day),
    );

    final firstMonth = DateTime(first.year, first.month, 1);
    final lastMonth = DateTime(last.year, last.month, 1);
    final displayedStartOfMonth = DateTime(
      displayedMonth.value.year,
      displayedMonth.value.month,
      1,
    );

    void selectDay(DateTime day) {
      final s = start.value;
      final e = end.value;

      if (s != null && e != null) {
        // A complete range is on display; start a new selection.
        start.value = day;
        end.value = null;

        return;
      }

      if (s == null || _dateOf(day).isBefore(_dateOf(s))) {
        start.value = day;
      } else {
        end.value = day;
      }
    }

    final from = start.value;
    final to = end.value;
    final complete = from != null && to != null;

    void turn(int months) => displayedMonth.value = DateTime(
      displayedStartOfMonth.year,
      displayedStartOfMonth.month + months,
      1,
    );

    return Semantics(
      label: semanticLabel ?? 'Date range picker',
      container: true,
      child: WiredDialog(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 20),
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: SizedBox(
          width: 330,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 4),
                  child: Text(
                    from == null
                        ? _kRangeHeaderHint
                        : to == null
                        ? '${_formatShort(from)} – ...'
                        : _formatRange(from, to),
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: theme.textColor,
                    ),
                  ),
                ),
                WiredMonthHeader(
                  title:
                      '${_months[displayedStartOfMonth.month - 1]} '
                      '${displayedStartOfMonth.year}',
                  onPrevious: displayedStartOfMonth.isAfter(firstMonth)
                      ? () => turn(-1)
                      : null,
                  onNext: displayedStartOfMonth.isBefore(lastMonth)
                      ? () => turn(1)
                      : null,
                ),
                const WiredWeekdayRow(),
                // Room for the longest month, so the arrows and the actions
                // stay put as the pages turn.
                SizedBox(
                  height: _kWeekHeight * 6,
                  child: Column(
                    children: [
                      for (final week in _weeksOf(displayedStartOfMonth))
                        _Week(
                          days: week,
                          month: displayedStartOfMonth.month,
                          start: from == null ? null : _dateOf(from),
                          end: to == null ? null : _dateOf(to),
                          first: first,
                          last: last,
                          onSelect: selectDay,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // The actions stack, end-aligned, when a narrow screen or
                // large text leaves no room for them side by side.
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: OverflowBar(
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
                        onPressed: complete
                            ? () => Navigator.of(context).pop(
                                DateTimeRange<DateTime>(start: from, end: to),
                              )
                            : null,
                        child: const Text('OK'),
                      ),
                    ],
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

/// The weeks [month] spreads over, from Sunday, filled out with the days of
/// the months on either side.
List<List<DateTime>> _weeksOf(DateTime month) {
  final leading = month.weekday % 7;
  final days = DateTime(month.year, month.month + 1, 0).day;
  return [
    for (var week = 0; week < ((leading + days) / 7).ceil(); week++)
      [
        // Calendar arithmetic, not milliseconds: adding 24-hour steps across a
        // daylight-saving change lands on the wrong date.
        for (var day = 0; day < 7; day++)
          DateTime(month.year, month.month, 1 - leading + week * 7 + day),
      ],
  ];
}

/// Seven days, over the band that joins the ends of the range.
class _Week extends HookWidget {
  const _Week({
    required this.days,
    required this.month,
    required this.start,
    required this.end,
    required this.first,
    required this.last,
    required this.onSelect,
  });

  final List<DateTime> days;
  final int month;
  final DateTime? start;
  final DateTime? end;
  final DateTime first;
  final DateTime last;
  final void Function(DateTime day) onSelect;

  bool _joined(DateTime day) {
    final (start, end) = (this.start, this.end);
    return start != null &&
        end != null &&
        start != end &&
        !day.isBefore(start) &&
        !day.isAfter(end);
  }

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final from = days.indexWhere(_joined);
    return CustomPaint(
      painter: from < 0
          ? null
          : _BandPainter(
              from: from,
              to: days.lastIndexWhere(_joined),
              opens: days[from] == start,
              closes: days[days.lastIndexWhere(_joined)] == end,
              color: theme.activeColor,
              rtl: Directionality.of(context) == TextDirection.rtl,
            ),
      child: SizedBox(
        height: _kWeekHeight,
        child: Row(
          children: [
            for (final day in days) Expanded(child: _day(theme, day)),
          ],
        ),
      ),
    );
  }

  Widget _day(WiredThemeData theme, DateTime day) {
    final isEnd = day == start || day == end;
    final enabled =
        day.month == month && !day.isBefore(first) && !day.isAfter(last);
    return Semantics(
      button: enabled,
      selected: isEnd,
      label: 'Select ${_formatShort(day)}',
      // The label already says the date; the digit inside is not read again.
      excludeSemantics: true,
      onTap: enabled ? () => onSelect(day) : null,
      child: WiredActivatable(
        onActivate: enabled ? () => onSelect(day) : null,
        showRing: false,
        // The number shrinks rather than wrapping when a narrow dialog or
        // large text leaves the cell too small for it.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: WiredDayCell(
            '${day.day}',
            width: 44,
            height: _kWeekHeight,
            selected: isEnd,
            color: switch ((_joined(day), enabled)) {
              (true, _) => theme.onActiveColor,
              (_, true) => theme.textColor,
              _ => theme.disabledTextColor,
            },
          ),
        ),
      ),
    );
  }
}

/// One pass of a broad marker behind the days of a week that the range takes
/// in. It runs from the middle of the first to the middle of the last, and off
/// both sides of the page in the weeks between.
class _BandPainter extends CustomPainter {
  const _BandPainter({
    required this.from,
    required this.to,
    required this.opens,
    required this.closes,
    required this.color,
    required this.rtl,
  });

  final int from;
  final int to;

  /// Whether the range starts in this week.
  final bool opens;

  /// Whether the range ends in this week.
  final bool closes;

  final Color color;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final day = size.width / 7;
    final height = size.height * .6;
    final (endsLeft, endsRight) = rtl ? (closes, opens) : (opens, closes);
    var left = day * (from + (opens ? .5 : 0));
    var right = day * (to + (closes ? .5 : 1));
    if (rtl) (left, right) = (size.width - right, size.width - left);
    final middle = size.height / 2;
    // A round-ended stroke, a little higher where the hand lifts off.
    final reach = height / 2;
    canvas.drawPath(
      Path()
        ..moveTo(left + (endsLeft ? 0 : reach), middle + .8)
        ..quadraticBezierTo(
          (left + right) / 2,
          middle + 1.4,
          right - (endsRight ? 0 : reach),
          middle - .8,
        ),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = height
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_BandPainter oldDelegate) =>
      from != oldDelegate.from ||
      to != oldDelegate.to ||
      opens != oldDelegate.opens ||
      closes != oldDelegate.closes ||
      color != oldDelegate.color ||
      rtl != oldDelegate.rtl;
}

/// Shows a hand-drawn date range picker dialog.
///
/// Returns the selected [DateTimeRange<DateTime>] once the user confirms with
/// OK, or
/// `null` when the dialog is dismissed (Cancel).
Future<DateTimeRange<DateTime>?> showWiredDateRangePicker({
  required BuildContext context,
  DateTimeRange<DateTime>? initialDateRange,
  DateTime? firstDate,
  DateTime? lastDate,
  String? semanticLabel,
}) {
  return showWiredDialog<DateTimeRange<DateTime>>(
    context: context,
    builder: (context) => WiredDateRangePickerDialog(
      initialDateRange: initialDateRange,
      firstDate: firstDate,
      lastDate: lastDate,
      semanticLabel: semanticLabel,
    ),
  );
}

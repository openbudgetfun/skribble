import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'wired_month_grid.dart';
import 'wired_theme.dart';

/// A full month calendar with hand-drawn cell borders.
///
/// Today is underlined, and the currently [selected] date is marked with a
/// highlighter swipe. Changing
/// [selected] from the parent moves the mark, and the calendar shows that
/// date's month. Tapping a day selects it and calls [onSelected] with the
/// new value.
///
/// Every day is a button for screen readers, named by its full date, such
/// as `Monday, June 15, 2026`, and reporting whether it is selected. For the
/// keyboard the month is one stop: the arrow keys move from day to day, and
/// Enter or Space picks one.
///
/// See also:
///  * `WiredCalendarDatePicker`, which adds bounds and a choice of years.
///  * `WiredDatePicker`, which shows a date picker dialog.
class WiredCalendar extends HookWidget {
  /// The selected date, or null for none. Accepts any string
  /// `DateTime.tryParse` reads, such as `20260915` or `2026-09-15`.
  final String? selected;

  /// Called with the tapped date as `YYYYMMDD`.
  final void Function(String selected)? onSelected;

  /// Creates a hand-drawn month calendar.
  const WiredCalendar({super.key, this.selected, this.onSelected});

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final selectedDate = useState<String?>(selected);
    final firstOfMonthDate = useState(_monthOf(_parse(selected)));

    // A new value from the parent replaces the selection and brings its
    // month into view; the calendar's own taps already match it.
    useEffect(() {
      if (selected != selectedDate.value) {
        selectedDate.value = selected;
        firstOfMonthDate.value = _monthOf(_parse(selected));
      }
      return null;
    }, [selected]);

    final weeks = useMemoized(
      () => _computeCalendar(
        firstOfMonthDate.value,
        _parse(selectedDate.value),
        theme,
      ),
      [firstOfMonthDate.value, selectedDate.value, theme],
    );
    final date = firstOfMonthDate.value;
    void select(String value) {
      if (selectedDate.value == value) return;
      selectedDate.value = value;
      onSelected?.call(value);
    }

    final picked = _parse(selectedDate.value);

    return Container(
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          WiredMonthHeader(
            title: '${_months[date.month - 1]} ${date.year}',
            onPrevious: () {
              final d = firstOfMonthDate.value;
              firstOfMonthDate.value = DateTime(d.year, d.month - 1, 1);
            },
            onNext: () {
              final d = firstOfMonthDate.value;
              firstOfMonthDate.value = DateTime(d.year, d.month + 1, 1);
            },
          ),
          const SizedBox(height: 4),
          const WiredWeekdayRow(),
          Expanded(
            child: WiredMonthKeys(
              // On the picked day when it is in view, or else on the first.
              landing: picked != null && _monthOf(picked) == date
                  ? picked
                  : date,
              onMove: (day) {
                firstOfMonthDate.value = _monthOf(day);
                return true;
              },
              onPick: (day) => select(_format(day)),
              builder: (context, cursor) => _buildWeekdaysUI(
                weeks: weeks,
                cursor: cursor == null ? null : _format(cursor),
                onSelect: (cell) => select(cell.value),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Parses a `YYYYMMDD` value, or returns null when [value] is null or not a
/// date.
DateTime? _parse(String? value) {
  if (value == null) return null;
  final parsed = DateTime.tryParse(value);
  return parsed == null
      ? null
      : DateTime(parsed.year, parsed.month, parsed.day);
}

/// The first day of [date]'s month, or of the current month.
DateTime _monthOf(DateTime? date) {
  final d = date ?? DateTime.now();
  return DateTime(d.year, d.month, 1);
}

List<CalendarCell> _computeCalendar(
  DateTime month,
  DateTime? selected,
  WiredThemeData theme,
) {
  final firstDayInMonth = DateTime(month.year, month.month, 1);
  final leading = firstDayInMonth.weekday % 7;
  final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
  final amountOfWeeks = ((leading + daysInMonth) / 7).ceil();
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  return [
    for (var index = 0; index < amountOfWeeks * 7; index++)
      () {
        // Calendar arithmetic, not milliseconds: a day is not always 24
        // hours long, and adding 24-hour steps across a daylight-saving
        // change lands on the wrong date.
        final day = DateTime(month.year, month.month, 1 - leading + index);
        final inMonth = day.month == firstDayInMonth.month;
        return CalendarCell(
          value: _format(day),
          text: day.day.toString(),
          selected: selected != null && day == selected,
          today: day == today,
          dimmed: !inMonth,
          // Quieter, but still a day to tap, so it stays legible.
          color: inMonth ? theme.textColor : theme.disabledTextColor,
          semanticLabel:
              '${_weekdays[day.weekday % 7]}, '
              '${_months[day.month - 1]} ${day.day}, ${day.year}',
        );
      }(),
  ];
}

Widget _buildWeekdaysUI({
  required List<CalendarCell> weeks,
  required String? cursor,
  required void Function(CalendarCell) onSelect,
}) {
  // Rows keep a day's height however wide the month is, so a wide calendar
  // spreads its days across rather than stretching each week into a tall
  // square band.
  return GridView(
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 7,
      mainAxisExtent: 52,
    ),
    children: [
      for (final week in weeks)
        WiredDaySemantics(
          selected: week.selected,
          focused: week.value == cursor,
          label: week.semanticLabel ?? week.text,
          onTap: () => onSelect(week),
          child: WiredDayTap(
            onTap: () => onSelect(week),
            child: WiredDayCell(
              week.text,
              selected: week.selected,
              today: week.today,
              focused: week.value == cursor,
              color: week.color,
            ),
          ),
        ),
    ],
  );
}

String _format(DateTime d) {
  return '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';
}

/// As `WiredCalendarDatePicker` heads its columns in English.
const _weekdays = [
  'Sunday',
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
];
const _months = [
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

/// A data object representing a single cell in a `WiredCalendar` grid.
///
/// Each cell has a display [text], a [value] for selection callbacks,
/// and flags for [selected], [dimmed], and [disabled] states.
class CalendarCell {
  /// The cell's date as `YYYYMMDD`.
  final String value;

  /// The day number shown in the cell.
  final String text;

  /// Whether the cell is the selected date.
  final bool selected;

  /// Whether the cell belongs to a neighbouring month.
  final bool dimmed;

  /// Whether the cell is the current date, which is underlined.
  final bool today;

  /// Whether the cell cannot be selected.
  final bool disabled;

  /// The colour of [text].
  final Color? color;

  /// The full date read by screen readers, such as `Monday, June 15, 2026`.
  /// Null falls back to [text].
  final String? semanticLabel;

  /// Creates a cell for the day [text], selected by [value].
  CalendarCell({
    required this.value,
    required this.text,
    required this.selected,
    required this.dimmed,
    this.color,
    this.disabled = false,
    this.today = false,
    this.semanticLabel,
  });
}

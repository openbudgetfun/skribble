import 'package:flutter/material.dart'
    show DatePickerMode, MaterialLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'design_tokens.g.dart';
import 'motion/wired_motion.dart';
import 'wired_base.dart';
import 'wired_month_grid.dart';
import 'wired_theme.dart';

/// A hand-drawn calendar date picker, with the parameters of Flutter's
/// `CalendarDatePicker`.
///
/// It heads its month, writes its days, and swipes the marker over the
/// picked one exactly as `WiredCalendar` does, on a sheet of paper with
/// rounded corners. Tap the month's name to pick a year.
///
/// The days are one stop for the Tab key: the arrow keys move between them
/// and across months, and Enter or Space picks one. Days before [firstDate],
/// after [lastDate], or refused by [selectableDayPredicate] are faded.
///
/// See also:
///  * `WiredCalendar`, a month without the bounds or the years.
///  * `showWiredDatePicker`, which shows a date picker dialog.
class WiredCalendarDatePicker extends HookWidget {
  /// The initially selected date.
  final DateTime initialDate;

  /// The earliest selectable date.
  final DateTime firstDate;

  /// The latest selectable date.
  final DateTime lastDate;

  /// Called when the user selects a date.
  final ValueChanged<DateTime> onDateChanged;

  /// Called with the first day of the month when the displayed month changes.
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
    final words = MaterialLocalizations.of(context);
    final first = _dayOf(firstDate);
    final last = _dayOf(lastDate);
    final picked = useState(_dayOf(initialDate));
    final month = useState(DateTime(initialDate.year, initialDate.month));
    final years = useState(initialCalendarMode == DatePickerMode.year);
    // The day the keyboard is on, while the days have its focus.
    final cursor = useState<DateTime?>(null);

    bool selectable(DateTime day) =>
        !day.isBefore(first) &&
        !day.isAfter(last) &&
        (selectableDayPredicate?.call(day) ?? true);

    void show(DateTime target) {
      final next = DateTime(target.year, target.month);
      if (next == month.value) return;
      month.value = next;
      onDisplayedMonthChanged?.call(next);
    }

    void pick(DateTime day) {
      if (!selectable(day)) return;
      picked.value = day;
      onDateChanged(day);
    }

    final previous = DateTime(month.value.year, month.value.month - 1);
    final next = DateTime(month.value.year, month.value.month + 1);
    final canGoBack = !previous.isBefore(DateTime(first.year, first.month));
    final canGoOn = !next.isAfter(DateTime(last.year, last.month));

    void turn({required bool forward}) {
      if (forward ? canGoOn : canGoBack) show(forward ? next : previous);
    }

    void pickYear(int year) {
      final days = DateTime(year, month.value.month + 1, 0).day;
      var day = DateTime(
        year,
        month.value.month,
        picked.value.day.clamp(1, days),
      );
      if (day.isBefore(first)) day = first;
      if (day.isAfter(last)) day = last;
      years.value = false;
      show(day);
      pick(day);
    }

    // The keyboard lands on the picked day when it is in view, or else on the
    // first of the month.
    final landing =
        DateTime(picked.value.year, picked.value.month) == month.value
        ? picked.value
        : month.value;

    KeyEventResult onKey(FocusNode node, KeyEvent event) {
      if (event is KeyUpEvent) return KeyEventResult.ignored;
      final on = cursor.value ?? landing;
      final forward = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
      final step = switch (event.logicalKey) {
        LogicalKeyboardKey.arrowLeft => -forward,
        LogicalKeyboardKey.arrowRight => forward,
        LogicalKeyboardKey.arrowUp => -7,
        LogicalKeyboardKey.arrowDown => 7,
        _ => null,
      };
      if (step != null) {
        // Calendar arithmetic: a day is not always 24 hours long.
        final day = DateTime(on.year, on.month, on.day + step);
        if (!day.isBefore(first) && !day.isAfter(last)) {
          show(day);
          cursor.value = day;
        }
        return KeyEventResult.handled;
      }
      if (event.logicalKey == LogicalKeyboardKey.enter ||
          event.logicalKey == LogicalKeyboardKey.space) {
        pick(on);
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }

    return buildWiredElement(
      child: Stack(
        children: [
          Positioned.fill(
            child: WiredCanvas(
              painter: WiredRoundedRectangleBase(
                strokeWidth: theme.surfaceStrokeWidth,
                borderRadius: BorderRadius.circular(kSkribbleRadiusCard),
                fillColor: theme.fillColor,
                borderColor: theme.surfaceBorderColor(),
              ),
              fillerType: RoughFilter.solidFiller,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                WiredMonthHeader(
                  title: words.formatMonthYear(month.value),
                  titleHint: words.selectYearSemanticsLabel,
                  open: years.value,
                  onTitle: () => years.value = !years.value,
                  showArrows: !years.value,
                  previousLabel: words.previousMonthTooltip,
                  nextLabel: words.nextMonthTooltip,
                  onPrevious: canGoBack ? () => turn(forward: false) : null,
                  onNext: canGoOn ? () => turn(forward: true) : null,
                ),
                const SizedBox(height: 4),
                if (years.value)
                  _Years(
                    first: first.year,
                    last: last.year,
                    picked: month.value.year,
                    onPick: pickYear,
                  )
                else
                  Focus(
                    debugLabel: 'WiredCalendarDatePicker days',
                    onFocusChange: (focused) =>
                        cursor.value = focused ? landing : null,
                    onKeyEvent: onKey,
                    child: AnimatedSwitcher(
                      duration: WiredMotion.enabledOf(context)
                          ? const Duration(milliseconds: 180)
                          : Duration.zero,
                      child: _Days(
                        key: ValueKey(month.value),
                        month: month.value,
                        picked: picked.value,
                        cursor: cursor.value,
                        selectable: selectable,
                        onPick: pick,
                        onTurn: turn,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

DateTime _dayOf(DateTime date) => DateTime(date.year, date.month, date.day);

/// The weekday initials and the days of one month.
class _Days extends HookWidget {
  const _Days({
    super.key,
    required this.month,
    required this.picked,
    required this.cursor,
    required this.selectable,
    required this.onPick,
    required this.onTurn,
  });

  final DateTime month;
  final DateTime picked;

  /// The day the keyboard is on, or null when it is elsewhere.
  final DateTime? cursor;
  final bool Function(DateTime day) selectable;
  final ValueChanged<DateTime> onPick;
  final void Function({required bool forward}) onTurn;

  @override
  Widget build(BuildContext context) {
    final words = MaterialLocalizations.of(context);
    final firstWeekday = words.firstDayOfWeekIndex;
    final english = Localizations.localeOf(context).languageCode == 'en';
    final leading = (month.weekday % 7 - firstWeekday) % 7;
    final count = DateTime(month.year, month.month + 1, 0).day;
    final weeks = ((leading + count) / 7).ceil();
    return GestureDetector(
      // A swipe turns the page, as on a phone's own calendar.
      onHorizontalDragEnd: (details) {
        final speed = details.primaryVelocity ?? 0;
        if (speed.abs() < 200) return;
        final rtl = Directionality.of(context) == TextDirection.rtl;
        onTurn(forward: (speed < 0) != rtl);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          WiredWeekdayRow(
            names: [
              for (var day = 0; day < 7; day++)
                // Flutter only translates the initials.
                (english
                    ? kWiredWeekdays
                    : words.narrowWeekdays)[(firstWeekday + day) % 7],
            ],
          ),
          for (var week = 0; week < weeks; week++)
            Row(
              children: [
                for (var column = 0; column < 7; column++)
                  Expanded(
                    child: switch (week * 7 + column - leading + 1) {
                      final day && >= 1 when day <= count => _day(
                        context,
                        DateTime(month.year, month.month, day),
                      ),
                      _ => const SizedBox(height: _rowHeight),
                    },
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _day(BuildContext context, DateTime day) {
    final theme = WiredTheme.of(context);
    final words = MaterialLocalizations.of(context);
    final enabled = selectable(day);
    final today = day == _dayOf(DateTime.now());
    final number = words.formatDecimal(day.day);
    return Semantics(
      button: true,
      enabled: enabled,
      selected: day == picked,
      label:
          '$number, ${words.formatFullDate(day)}'
          '${today ? ', ${words.currentDateLabel}' : ''}',
      excludeSemantics: true,
      onTap: enabled ? () => onPick(day) : null,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? () => onPick(day) : null,
          child: WiredDayCell(
            number,
            height: _rowHeight,
            selected: day == picked,
            today: today,
            focused: day == cursor,
            color: enabled ? theme.textColor : theme.disabledTextColor,
          ),
        ),
      ),
    );
  }
}

/// The height of a week, which keeps every day a comfortable target.
const double _rowHeight = 48;

/// The years to choose from, three to a row, opening on the picked one.
class _Years extends HookWidget {
  const _Years({
    required this.first,
    required this.last,
    required this.picked,
    required this.onPick,
  });

  final int first;
  final int last;
  final int picked;
  final ValueChanged<int> onPick;

  static const _columns = 3;
  static const double _extent = 52;
  static const double _height = _extent * 6;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final words = MaterialLocalizations.of(context);
    final rows = ((last - first + 1) / _columns).ceil();
    final scroll = useScrollController(
      initialScrollOffset:
          ((picked - first) ~/ _columns * _extent - _extent * 2)
              .clamp(0, (rows * _extent - _height).clamp(0, double.infinity))
              .toDouble(),
    );
    return SizedBox(
      height: _height,
      child: GridView.builder(
        controller: scroll,
        padding: EdgeInsets.zero,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: _columns,
          mainAxisExtent: _extent,
        ),
        itemCount: last - first + 1,
        itemBuilder: (context, index) {
          final year = first + index;
          return Semantics(
            button: true,
            selected: year == picked,
            child: WiredYearCell(
              words.formatYear(DateTime(year)),
              selected: year == picked,
              today: year == DateTime.now().year,
              color: theme.textColor,
              onTap: () => onPick(year),
            ),
          );
        },
      ),
    );
  }
}

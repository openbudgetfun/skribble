import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'motion/wired_motion.dart';
import 'wired_base.dart';

import 'wired_picker_band.dart';
import 'wired_theme.dart';

/// A hand-drawn date picker corresponding to Flutter's [CupertinoDatePicker].
///
/// It takes the same modes, bounds and callback, and orders and names its
/// columns by the ambient [CupertinoLocalizations]. The wheels are skribble's
/// own: every row is written at one size and each column keeps one edge, with
/// a swipe of the marker across the selected row.
///
/// Days that a month does not have, and moments outside [minimumDate] and
/// [maximumDate], are faint. A wheel left on one rolls back to the nearest
/// that is allowed, and [onDateTimeChanged] never reports one.
class WiredCupertinoDatePicker extends HookWidget {
  /// Called when the selected date/time changes.
  final ValueChanged<DateTime> onDateTimeChanged;

  /// The initial date/time to display.
  final DateTime? initialDateTime;

  /// The minimum selectable date.
  final DateTime? minimumDate;

  /// The maximum selectable date.
  final DateTime? maximumDate;

  /// Minimum year for the picker.
  final int minimumYear;

  /// Maximum year for the picker.
  final int? maximumYear;

  /// The mode of the date picker (date, time, dateAndTime).
  final CupertinoDatePickerMode mode;

  /// Whether to use 24-hour format for time.
  final bool use24hFormat;

  /// Height of each item in the picker wheels.
  final double itemExtent;

  /// Total height of the picker.
  final double height;

  /// Border radius of the outer container.
  final BorderRadius borderRadius;

  /// Creates a hand-drawn date picker.
  const WiredCupertinoDatePicker({
    super.key,
    required this.onDateTimeChanged,
    this.initialDateTime,
    this.minimumDate,
    this.maximumDate,
    this.minimumYear = 1,
    this.maximumYear,
    this.mode = CupertinoDatePickerMode.dateAndTime,
    this.use24hFormat = false,
    this.itemExtent = 40,
    this.height = 216,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
  });

  /// The widest the picker grows. Every mode shares it, so pickers stacked in
  /// a form line up.
  static const double _maximumWidth = 414;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    // The paper goes under the wheels and the ink over them, so the rows fade
    // out before they reach the line.
    Widget frame({required bool filled}) => WiredCanvas(
      painter: WiredRoundedRectangleBase(
        strokeWidth: theme.surfaceStrokeWidth,
        borderRadius: borderRadius,
        fillColor: theme.fillColor,
        borderColor: theme.surfaceBorderColor(),
      ),
      fillerType: filled ? RoughFilter.solidFiller : RoughFilter.noFiller,
    );
    return buildWiredElement(
      // The columns belong together, so a wide slot centres the picker
      // instead of pulling its days, months, and years apart.
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maximumWidth),
          child: SizedBox(
            height: height,
            child: Stack(
              children: [
                Positioned.fill(child: frame(filled: true)),
                Center(child: WiredPickerBand(itemExtent: itemExtent)),
                Positioned.fill(
                  // A slot may leave the picker less than [height].
                  child: LayoutBuilder(
                    builder: (context, box) => _window(box.maxHeight),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(child: frame(filled: false)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The wheels in a picker [tall] pixels high, inside the ink.
  Widget _window(double tall) {
    // As many whole rows as fit either side of the selected one, then paper.
    final rows = math.max(
      ((tall / 2 - 3) / itemExtent - .35).floorToDouble(),
      0.0,
    );
    final gone = itemExtent * (rows + .6);
    return Stack(
      children: [
        // Cut off where the last rows have faded into the paper.
        Center(
          child: ClipRect(
            child: SizedBox(
              height: math.min(gone * 2, tall),
              child: OverflowBox(
                minHeight: tall,
                maxHeight: tall,
                child: ClipRRect(
                  clipper: WiredPickerWindow(borderRadius: borderRadius),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: _BandInk(
                      band: itemExtent - 6,
                      child: _DateWheels(this),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: WiredPickerFade(
            clear: itemExtent * (rows + .35),
            gone: gone,
            borderRadius: borderRadius,
          ),
        ),
      ],
    );
  }
}

/// What one wheel turns through.
enum _Part { date, year, month, day, hour, minute, half }

/// The wheels of a [WiredCupertinoDatePicker], and the moment they are on.
class _DateWheels extends HookWidget {
  const _DateWheels(this.picker);

  final WiredCupertinoDatePicker picker;

  static const double _fontSize = 18;

  /// The least room on each side of a column.
  static const double _gap = 10;

  bool get _dated => picker.mode == CupertinoDatePickerMode.date;

  bool get _monthly => picker.mode == CupertinoDatePickerMode.monthYear;

  static int _daysIn(int year, int month) => DateTime(year, month + 1, 0).day;

  /// The moment to open on, inside the bounds.
  DateTime _start() {
    final wanted = picker.initialDateTime ?? DateTime.now();
    final (first, last) = (picker.minimumDate, picker.maximumDate);
    if (first != null && wanted.isBefore(first)) return first;
    if (last != null && wanted.isAfter(last)) return last;
    return wanted;
  }

  /// Whether the picker may report [moment], to the precision of its mode.
  bool _allows(DateTime moment) {
    final next = _monthly
        ? DateTime(moment.year, moment.month + 1)
        : _dated
        ? DateTime(moment.year, moment.month, moment.day + 1)
        : moment.add(const Duration(minutes: 1));
    return (picker.minimumDate?.isBefore(next) ?? true) &&
        !(picker.maximumDate?.isBefore(moment) ?? false) &&
        moment.year >= picker.minimumYear &&
        moment.year <= (picker.maximumYear ?? moment.year);
  }

  /// The columns, in the order the reader's language writes them.
  List<_Part> _order(CupertinoLocalizations words) {
    final time = [
      _Part.hour,
      _Part.minute,
      if (!picker.use24hFormat) _Part.half,
    ];
    switch (picker.mode) {
      case CupertinoDatePickerMode.time:
        return time;
      case CupertinoDatePickerMode.date:
        return switch (words.datePickerDateOrder) {
          DatePickerDateOrder.mdy => [_Part.month, _Part.day, _Part.year],
          DatePickerDateOrder.dmy => [_Part.day, _Part.month, _Part.year],
          DatePickerDateOrder.ymd => [_Part.year, _Part.month, _Part.day],
          DatePickerDateOrder.ydm => [_Part.year, _Part.day, _Part.month],
        };
      case CupertinoDatePickerMode.monthYear:
        return switch (words.datePickerDateOrder) {
          DatePickerDateOrder.mdy ||
          DatePickerDateOrder.dmy => [_Part.month, _Part.year],
          _ => [_Part.year, _Part.month],
        };
      case CupertinoDatePickerMode.dateAndTime:
        return switch (words.datePickerDateTimeOrder) {
          DatePickerDateTimeOrder.time_dayPeriod_date => [...time, _Part.date],
          DatePickerDateTimeOrder.dayPeriod_time_date => [
            ...time.reversed.where((part) => part == _Part.half),
            _Part.hour,
            _Part.minute,
            _Part.date,
          ],
          DatePickerDateTimeOrder.date_dayPeriod_time => [
            _Part.date,
            if (!picker.use24hFormat) _Part.half,
            _Part.hour,
            _Part.minute,
          ],
          DatePickerDateTimeOrder.date_time_dayPeriod => [_Part.date, ...time],
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final words = CupertinoLocalizations.of(context);
    final parts = _order(words);
    final opened = useMemoized(_start);
    final hours = picker.use24hFormat ? 24 : 12;

    // Where each wheel stands. A looping wheel counts past its last row, so
    // these are positions, not values.
    final rows = useState({
      _Part.date: 0,
      _Part.year: opened.year - picker.minimumYear,
      _Part.month: opened.month - 1,
      _Part.day: opened.day - 1,
      _Part.hour: opened.hour,
      _Part.minute: opened.minute,
      _Part.half: opened.hour ~/ 12,
    });
    final wheels = useMemoized(
      () => {
        for (final part in _Part.values)
          part: FixedExtentScrollController(initialItem: rows.value[part]!),
      },
    );
    useEffect(
      () => () {
        for (final wheel in wheels.values) {
          wheel.dispose();
        }
      },
      [wheels],
    );

    int? length(_Part part) => switch (part) {
      _Part.date => null,
      _Part.year => switch (picker.maximumYear) {
        null => null,
        final last => last - picker.minimumYear + 1,
      },
      _Part.month => 12,
      _Part.day => 31,
      _Part.hour => hours,
      _Part.minute => 60,
      _Part.half => 2,
    };

    // The day that the date wheel shows on [row].
    DateTime dayAt(int row) =>
        DateTime(opened.year, opened.month, opened.day + row);

    int hourOf(Map<_Part, int> at) => picker.use24hFormat
        ? at[_Part.hour]! % 24
        : at[_Part.hour]! % 12 + at[_Part.half]! * 12;

    // The moment the wheels show, or null for a day the month does not have.
    DateTime? momentAt(Map<_Part, int> at) {
      final day = dayAt(at[_Part.date]!);
      final year = picker.minimumYear + at[_Part.year]!;
      final month = at[_Part.month]! % 12 + 1;
      final date = at[_Part.day]! % 31 + 1;
      return switch (picker.mode) {
        CupertinoDatePickerMode.date =>
          date > _daysIn(year, month) ? null : DateTime(year, month, date),
        CupertinoDatePickerMode.monthYear => DateTime(year, month),
        CupertinoDatePickerMode.time ||
        CupertinoDatePickerMode.dateAndTime => DateTime(
          day.year,
          day.month,
          day.day,
          hourOf(at),
          at[_Part.minute]! % 60,
        ),
      };
    }

    // Rolls the wheels that stand on something they may not to the nearest
    // moment they may, once they have all come to rest.
    void settle() {
      if (!context.mounted) return;
      final resting = parts.every(
        (part) =>
            wheels[part]!.hasClients &&
            !wheels[part]!.position.isScrollingNotifier.value,
      );
      final at = rows.value;
      final moment = momentAt(at);
      if (!resting || (moment != null && _allows(moment))) return;
      final year = picker.minimumYear + at[_Part.year]!;
      final month = at[_Part.month]! % 12 + 1;
      var wanted = moment ?? DateTime(year, month, _daysIn(year, month));
      if (picker.minimumDate case final first? when wanted.isBefore(first)) {
        wanted = first;
      }
      if (picker.maximumDate case final last? when wanted.isAfter(last)) {
        wanted = last;
      }
      final target = {
        _Part.date: DateTime.utc(wanted.year, wanted.month, wanted.day)
            .difference(DateTime.utc(opened.year, opened.month, opened.day))
            .inDays,
        _Part.year: wanted.year - picker.minimumYear,
        _Part.month: wanted.month - 1,
        _Part.day: wanted.day - 1,
        _Part.hour: wanted.hour % hours,
        _Part.minute: wanted.minute,
        _Part.half: wanted.hour ~/ 12,
      };
      for (final part in parts) {
        final from = at[part]!;
        var to = target[part]!;
        if (_loops(part)) {
          // The short way round.
          final turn = length(part)!;
          final step = (to - from) % turn;
          to = from + (step > turn / 2 ? step - turn : step);
        }
        if (to == from) continue;
        if (WiredMotion.enabledOf(context)) {
          wheels[part]!.animateToItem(
            to,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          );
        } else {
          wheels[part]!.jumpToItem(to);
        }
      }
    }

    void turned(_Part part) {
      final row = wheels[part]!.selectedItem;
      final before = rows.value[part]!;
      if (row == before) return;
      final at = {...rows.value, part: row};
      // Past noon or midnight on a 12-hour wheel, the other half begins.
      if (part == _Part.hour && !picker.use24hFormat) {
        final crossed = (row / 12).floor() - (before / 12).floor();
        if (crossed.isOdd) {
          final half = 1 - at[_Part.half]!;
          if (WiredMotion.enabledOf(context)) {
            wheels[_Part.half]!.animateToItem(
              half,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
            );
          } else {
            wheels[_Part.half]!.jumpToItem(half);
          }
          at[_Part.half] = half;
        }
      }
      rows.value = at;
      final moment = momentAt(at);
      if (moment != null && _allows(moment)) picker.onDateTimeChanged(moment);
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // What [part] writes on [row], and how a screen reader says it.
    (String, String?) line(_Part part, int row) {
      switch (part) {
        case _Part.date:
          final day = dayAt(row);
          return day == today
              ? (words.todayLabel, null)
              : (words.datePickerMediumDate(day).trim(), null);
        case _Part.year:
          return (words.datePickerYear(picker.minimumYear + row), null);
        case _Part.month:
          return (words.datePickerMonth(row % 12 + 1), null);
        case _Part.day:
          return (words.datePickerDayOfMonth(row % 31 + 1), null);
        case _Part.hour:
          final hour = picker.use24hFormat
              ? row % 24
              : row % 12 == 0
              ? 12
              : row % 12;
          return (
            words.datePickerHour(hour),
            words.datePickerHourSemanticsLabel(hour),
          );
        case _Part.minute:
          return (
            words.datePickerMinute(row % 60),
            words.datePickerMinuteSemanticsLabel(row % 60),
          );
        case _Part.half:
          return (
            row == 0
                ? words.anteMeridiemAbbreviation
                : words.postMeridiemAbbreviation,
            null,
          );
      }
    }

    // Whether [part] could stand on [row] with the other wheels as they are.
    bool open(_Part part, int row) {
      final moment = momentAt({...rows.value, part: row});
      return moment != null && _allows(moment);
    }

    final style = DefaultTextStyle.of(context).style.merge(
      TextStyle(
        fontFamily: theme.qualifiedFontFamily,
        fontFamilyFallback: theme.fontFamilyFallback,
        fontSize: _fontSize,
        height: 1.2,
        fontWeight: FontWeight.normal,
        color: theme.textColor,
      ),
    );
    final direction = Directionality.of(context);
    // The widest thing each column writes, so its rows share one edge and
    // the group sits in the middle of the band.
    final widths = useMemoized(() {
      double measure(String text) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          textDirection: direction,
          maxLines: 1,
        )..layout();
        final width = painter.width;
        painter.dispose();
        return width;
      }

      Iterable<int> samples(_Part part) => switch (part) {
        // A year of days covers every weekday and month.
        _Part.date => [for (var i = 0; i < 366; i += 5) i, 0, 1, 2, 3, 4, 6],
        _Part.year => [rows.value[part]!],
        _ => Iterable.generate(length(part)!),
      };
      return {
        for (final part in parts)
          part: samples(part)
              .map((row) => measure(line(part, row).$1))
              .fold(0.0, math.max)
              .ceilToDouble(),
      };
    }, [words, style, direction, picker.mode, picker.use24hFormat]);

    return LayoutBuilder(
      builder: (context, box) {
        final needed = [
          for (final part in parts) widths[part]! + _gap * 2,
        ].fold(0.0, (sum, width) => sum + width);
        // A narrow slot writes smaller rather than cutting a column off.
        final scale = math.min(1.0, box.maxWidth / needed);
        final spare = math.max(0.0, box.maxWidth - needed) / parts.length;
        Widget wheel(_Part part) => NotificationListener<ScrollEndNotification>(
          // Another mode has other wheels, not the same ones turned to it.
          key: ValueKey(part),
          onNotification: (_) {
            // The position is still marked as scrolling while it reports the
            // end, so look again when the frame is done.
            SchedulerBinding.instance.addPostFrameCallback((_) => settle());
            return false;
          },
          child: SizedBox(
            width: (widths[part]! + _gap * 2) * scale + spare,
            child: WiredPickerInk(
              child: _loops(part)
                  ? CupertinoPicker(
                      scrollController: wheels[part],
                      itemExtent: picker.itemExtent,
                      diameterRatio: 4,
                      squeeze: 1,
                      looping: true,
                      selectionOverlay: null,
                      onSelectedItemChanged: (_) => turned(part),
                      children: [
                        for (var row = 0; row < length(part)!; row++)
                          _row(
                            line(part, row),
                            style: style,
                            width: widths[part]!,
                            scale: scale,
                            numeral: part != _Part.month,
                            open: open(part, row),
                          ),
                      ],
                    )
                  : CupertinoPicker.builder(
                      scrollController: wheels[part],
                      itemExtent: picker.itemExtent,
                      diameterRatio: 4,
                      squeeze: 1,
                      selectionOverlay: null,
                      onSelectedItemChanged: (_) => turned(part),
                      childCount: length(part),
                      itemBuilder: (context, row) {
                        if (part != _Part.date && row < 0) return null;
                        return _row(
                          line(part, row),
                          style: style,
                          width: widths[part]!,
                          scale: scale,
                          numeral: false,
                          open: part == _Part.half || open(part, row),
                        );
                      },
                    ),
            ),
          ),
        );
        // Rows have a fixed height, so the wheels hold their text at the size
        // it was designed for, as iOS pickers do.
        return MediaQuery.withNoTextScaling(
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              dragDevices: {
                ...ScrollConfiguration.of(context).dragDevices,
                PointerDeviceKind.mouse,
              },
            ),
            child: Row(children: [for (final part in parts) wheel(part)]),
          ),
        );
      },
    );
  }

  /// Whether [part] comes round again after its last row.
  static bool _loops(_Part part) => switch (part) {
    _Part.month || _Part.day || _Part.hour || _Part.minute => true,
    _Part.date || _Part.year || _Part.half => false,
  };

  /// One row: words start at the column's edge and numbers end at it.
  Widget _row(
    (String, String?) line, {
    required TextStyle style,
    required double width,
    required double scale,
    required bool numeral,
    required bool open,
  }) {
    final (text, spoken) = line;
    final ink = style.color!;
    return Center(
      child: SizedBox(
        width: width * scale,
        child: Text(
          text,
          semanticsLabel: spoken,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.visible,
          textAlign: numeral ? TextAlign.end : TextAlign.start,
          style: style.copyWith(
            fontSize: _fontSize * scale,
            color: open ? ink : ink.withValues(alpha: ink.a * .4),
          ),
        ),
      ),
    );
  }
}

/// Writes the rows on the marker band in the marker's own ink and the rest
/// in the theme's, so a row changes colour exactly at the band's edge.
class _BandInk extends HookWidget {
  const _BandInk({required this.band, required this.child});

  /// The height of the band across the middle.
  final double band;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final on = theme.onMarkerColor;
    final off = theme.textColor;
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (rect) {
        final half = rect.height == 0 ? 0.0 : band / rect.height / 2;
        final (top, bottom) = (0.5 - half, 0.5 + half);
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [off, off, on, on, off, off],
          stops: [0, top, top, bottom, bottom, 1],
        ).createShader(rect);
      },
      child: child,
    );
  }
}

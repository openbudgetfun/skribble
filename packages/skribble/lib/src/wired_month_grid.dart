import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'generated/skribble_glyphs.g.dart';
import 'motion/wired_ink_response.dart';
import 'wired_activatable.dart';
import 'wired_chevron.dart';
import 'wired_day_mark.dart';
import 'wired_focus_frame.dart';
import 'wired_icon.dart';
import 'wired_icon_scale.dart';
import 'wired_theme.dart';

/// The head of a month: its name at the start and both arrows at the end.
///
/// Internal to the library. Every calendar heads its month with it.
class WiredMonthHeader extends HookWidget {
  /// Creates a header reading [title].
  const WiredMonthHeader({
    super.key,
    required this.title,
    required this.onPrevious,
    required this.onNext,
    this.onTitle,
    this.titleHint,
    this.open = false,
    this.showArrows = true,
    this.previousLabel = 'Previous month',
    this.nextLabel = 'Next month',
  });

  /// The month and year, such as `June 2026`.
  final String title;

  /// Turns back a month. Null draws a faded arrow.
  final VoidCallback? onPrevious;

  /// Turns to the next month. Null draws a faded arrow.
  final VoidCallback? onNext;

  /// Opens the years, with a chevron beside [title]. Null writes the title
  /// alone.
  final VoidCallback? onTitle;

  /// What [onTitle] does, for a screen reader.
  final String? titleHint;

  /// Whether the years are open, which turns the chevron up.
  final bool open;

  /// Whether to draw the arrows.
  final bool showArrows;

  /// The previous arrow's name for a screen reader.
  final String previousLabel;

  /// The next arrow's name for a screen reader.
  final String nextLabel;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final onTitle = this.onTitle;
    // The month shrinks to one line rather than stacking its words.
    Widget name = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: theme.textColor,
            ),
          ),
          if (onTitle != null) ...[
            const SizedBox(width: 4),
            RotatedBox(
              quarterTurns: open ? 2 : 0,
              child: WiredSvgIcon(
                data: SkribbleGlyphs.chevronDown,
                size: wiredIconSize(context, 20),
                color: theme.textColor,
              ),
            ),
          ],
        ],
      ),
    );
    name = Semantics(liveRegion: true, child: name);
    if (onTitle != null) {
      name = Semantics(
        container: true,
        button: true,
        expanded: open,
        hint: titleHint,
        child: WiredActivatable(
          onActivate: onTitle,
          showRing: false,
          // A full touch target around the name.
          child: WiredBacking(
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: SizedBox(
              height: 48,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: 1,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: name,
                ),
              ),
            ),
          ),
        ),
      );
    }
    return Padding(
      padding: EdgeInsetsDirectional.only(start: onTitle == null ? 12 : 4),
      child: SizedBox(
        height: 48,
        child: Row(
          children: [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: name,
              ),
            ),
            if (showArrows) ...[
              const SizedBox(width: 8),
              _MonthArrow(next: false, label: previousLabel, onTap: onPrevious),
              _MonthArrow(next: true, label: nextLabel, onTap: onNext),
            ],
          ],
        ),
      ),
    );
  }
}

/// A pen-drawn chevron in a full 48-pixel tap target.
class _MonthArrow extends HookWidget {
  const _MonthArrow({
    required this.next,
    required this.label,
    required this.onTap,
  });

  final bool next;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Semantics(
      container: true,
      button: true,
      enabled: onTap != null,
      label: label,
      child: WiredActivatable(
        onActivate: onTap,
        showRing: false,
        child: WiredBacking(
          radius: 20,
          margin: const EdgeInsets.all(4),
          child: SizedBox.square(
            dimension: 48,
            child: CustomPaint(
              painter: WiredChevronPainter(
                next: next != rtl,
                color: onTap == null
                    ? theme.disabledBorderColor
                    : theme.textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The English short names of the days, from Sunday.
///
/// Internal to the library. Seven initials would be easier to fit, but S and T
/// each stand for two days.
const List<String> kWiredWeekdays = [
  'Sun',
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
];

/// The names of the weekdays over the columns of a month.
///
/// Internal to the library. Every calendar heads its columns with it.
class WiredWeekdayRow extends HookWidget {
  /// Creates a row of seven [names], in the order the weeks run.
  const WiredWeekdayRow({super.key, this.names = kWiredWeekdays});

  /// The seven short names.
  final List<String> names;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      children: [
        for (final name in names)
          Expanded(
            // A narrow screen or large text shrinks the name rather than
            // breaking it over two lines.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: WiredDayCell(name, bold: true, width: 40, height: 40),
            ),
          ),
      ],
    ),
  );
}

/// One day of a month, with the marker swiped over it when it is picked.
///
/// Internal to the library. Every calendar writes its days with it.
class WiredDayCell extends HookWidget {
  /// Creates a cell reading [text].
  const WiredDayCell(
    this.text, {
    super.key,
    this.selected = false,
    this.today = false,
    this.focused = false,
    this.bold = false,
    this.color,
    this.width = 45,
    this.height = 50,
  });

  /// The number of the day.
  final String text;

  /// Whether the marker is swiped over it.
  final bool selected;

  /// Whether it is underlined as today.
  final bool today;

  /// Whether the keyboard is on it.
  final bool focused;

  /// Whether it is written in bold, as the weekday initials are.
  final bool bold;

  /// The ink of [text]. Null writes it in the theme's.
  final Color? color;

  /// The width of the cell.
  final double width;

  /// The height of the cell.
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final label = SizedBox(
      width: width,
      height: height,
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: bold || selected ? FontWeight.bold : FontWeight.w500,
            fontSize: bold ? 14 : 16,
            color: selected ? theme.onMarkerColor : color ?? theme.textColor,
          ),
        ),
      ),
    );
    final reaction = WiredInkResponse.washOf(context);
    final paper = selected ? theme.markerColor : null;
    final pressed = theme.pressedColor(paper);
    Widget mark(double wash) => DecoratedBox(
      decoration: ShapeDecoration(
        color: Color.lerp(paper ?? pressed.withValues(alpha: 0), pressed, wash),
        shape: WiredDayMark(
          // The picked day is an inked swipe of the marker.
          ring: selected
              ? BorderSide(color: theme.borderColor, width: theme.strokeWidth)
              : BorderSide.none,
          side: today && !selected
              ? BorderSide(
                  color: theme.textColor,
                  width: theme.controlStrokeWidth,
                )
              : BorderSide.none,
        ),
      ),
      child: label,
    );
    return Center(
      child: WiredFocusFrame(
        focused: focused ? true : null,
        radius: 14,
        // Inside the cell, so it never crosses into the next day.
        gap: kWiredInsideRingGap,
        child: reaction == null
            ? mark(0)
            : AnimatedBuilder(
                animation: reaction,
                builder: (context, _) => mark(reaction.value),
              ),
      ),
    );
  }
}

/// Lets the keyboard into a month. The month is one stop for Tab. The arrow
/// keys move a cursor from day to day, on into the next month or back into the
/// one before, and Enter or Space picks the day it is on.
///
/// Internal to the library.
class WiredMonthKeys extends HookWidget {
  /// Wraps the month that [builder] makes.
  const WiredMonthKeys({
    super.key,
    required this.landing,
    required this.onMove,
    required this.onPick,
    required this.builder,
  });

  /// The day the cursor starts on.
  final DateTime landing;

  /// Brings a day into view as the cursor moves to it. Returns false to keep
  /// the cursor where it is.
  final bool Function(DateTime day) onMove;

  /// Picks the day under the cursor.
  final ValueChanged<DateTime> onPick;

  /// Builds the month with the cursor on a day, or on none while the keyboard
  /// is elsewhere.
  final Widget Function(BuildContext context, DateTime? cursor) builder;

  @override
  Widget build(BuildContext context) {
    final cursor = useState<DateTime?>(null);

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
        if (onMove(day)) cursor.value = day;
        return KeyEventResult.handled;
      }
      if (event.logicalKey == LogicalKeyboardKey.enter ||
          event.logicalKey == LogicalKeyboardKey.space) {
        onPick(on);
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }

    return Focus(
      debugLabel: 'WiredMonthKeys',
      // The day under the cursor says that it has the focus.
      includeSemantics: false,
      onFocusChange: (focused) => cursor.value = focused ? landing : null,
      onKeyEvent: onKey,
      child: builder(context, cursor.value),
    );
  }
}

/// A day as a screen reader meets it: a button with a full date for a name,
/// which says whether it is picked and whether the keyboard is on it.
///
/// Internal to the library.
class WiredDaySemantics extends StatelessWidget {
  /// Names the day that [child] draws.
  const WiredDaySemantics({
    super.key,
    required this.label,
    required this.selected,
    required this.focused,
    required this.onTap,
    required this.child,
  });

  /// The full date.
  final String label;

  /// Whether the day is picked.
  final bool selected;

  /// Whether the keyboard's cursor is on it.
  final bool focused;

  /// Picks the day. Null for one that can't be picked.
  final VoidCallback? onTap;

  /// The day as drawn.
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    enabled: onTap != null,
    selected: selected,
    focusable: onTap != null,
    focused: focused,
    label: label,
    // The label already says the number inside.
    excludeSemantics: true,
    onTap: onTap,
    child: child,
  );
}

/// Picks a day under the pointer, and passes its hover and press down to the
/// [WiredDayCell] inside.
///
/// Internal to the library. It takes no focus: a month is one stop for the
/// keyboard, and the arrow keys move within it.
class WiredDayTap extends HookWidget {
  /// Makes [child] pick a day. A null [onTap] leaves it inert.
  const WiredDayTap({super.key, required this.onTap, required this.child});

  /// Picks the day.
  final VoidCallback? onTap;

  /// The day.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final onTap = this.onTap;
    if (onTap == null) return child;
    return WiredInkResponse(
      builder: (context, states) {
        void press({required bool down}) =>
            states.update(WidgetState.pressed, down);
        return MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => states.update(WidgetState.hovered, true),
          onExit: (_) => states.update(WidgetState.hovered, false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            onTapDown: (_) => press(down: true),
            onTapUp: (_) => press(down: false),
            onTapCancel: () => press(down: false),
            child: child,
          ),
        );
      },
    );
  }
}

/// One year in a grid of years, marked like a [WiredDayCell].
///
/// Internal to the library.
class WiredYearCell extends HookWidget {
  /// Creates a cell reading [text].
  const WiredYearCell(
    this.text, {
    super.key,
    required this.onTap,
    this.selected = false,
    this.today = false,
    this.color,
  });

  /// The year.
  final String text;

  /// Picks the year.
  final VoidCallback onTap;

  /// Whether the marker is swiped over it.
  final bool selected;

  /// Whether it is underlined as this year.
  final bool today;

  /// The ink of [text]. Null writes it in the theme's.
  final Color? color;

  @override
  Widget build(BuildContext context) => Center(
    child: WiredActivatable(
      onActivate: onTap,
      showRing: false,
      child: ColoredBox(
        color: const Color(0x00000000),
        child: WiredDayCell(
          text,
          width: 72,
          height: 48,
          selected: selected,
          today: today,
          color: color,
        ),
      ),
    ),
  );
}

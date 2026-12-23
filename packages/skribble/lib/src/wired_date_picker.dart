import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'wired_base.dart';
import 'wired_calendar.dart';
import 'wired_dialog.dart';
import 'wired_floating_paper.dart';

/// The month's name, the weekdays, and six weeks of 52 pixels, in the
/// calendar's own padding.
const double _kHeight = 10 + 48 + 4 + 40 + 6 * 52 + 10;

/// A date picker dialog with hand-drawn styling, extending the calendar pattern.
///
/// The date picker is a labelled [Semantics] container; each day inside it
/// is a button that reports whether it is selected.
class WiredDatePicker extends HookWidget {
  /// The date selected when the picker opens. Only the year, month, and day
  /// are used. Null selects nothing and shows the current month.
  final DateTime? initialDate;

  /// Called with the date the user taps, at midnight local time.
  final void Function(DateTime)? onDateSelected;

  /// <!-- {=dartSemanticLabelOptional|trim|linePrefix:"  /// "} -->
  /// Optional semantic label for accessibility.
  /// <!-- {/dartSemanticLabelOptional} -->
  final String? semanticLabel;

  /// Whether the picker draws its own sheet of paper. False leaves it bare,
  /// for a dialog or a card that is already one.
  final bool paper;

  /// Creates a hand-drawn date picker.
  const WiredDatePicker({
    super.key,
    this.initialDate,
    this.onDateSelected,
    this.semanticLabel,
    this.paper = true,
  });

  @override
  Widget build(BuildContext context) {
    final selectedDateStr = useState<String?>(
      initialDate != null ? _formatDate(initialDate!) : null,
    );

    final calendar = WiredCalendar(
      selected: selectedDateStr.value,
      onSelected: (selected) {
        selectedDateStr.value = selected;
        final dt = DateTime.tryParse(selected);
        if (dt != null) {
          onDateSelected?.call(dt);
        }
      },
    );

    return Semantics(
      label: semanticLabel ?? 'Date picker',
      container: true,
      child: buildWiredElement(
        child: SizedBox(
          width: 320,
          // Six weeks, the most a month can spread over, so no week is cut
          // off and the arrows stay put from month to month.
          height: _kHeight,
          child: paper ? WiredFloatingPaper(child: calendar) : calendar,
        ),
      ),
    );
  }

  static String _formatDate(DateTime d) {
    return '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';
  }
}

/// Shows a hand-drawn date picker dialog.
Future<DateTime?> showWiredDatePicker({
  required BuildContext context,
  DateTime? initialDate,
}) {
  return showWiredDialog<DateTime>(
    context: context,
    builder: (context) => WiredDialog(
      padding: const EdgeInsets.all(8),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: WiredDatePicker(
        initialDate: initialDate ?? DateTime.now(),
        onDateSelected: (date) => Navigator.of(context).pop(date),
        paper: false,
      ),
    ),
  );
}

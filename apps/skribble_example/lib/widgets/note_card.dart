import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';

import 'package:skribble_example/models/note.dart';
import 'package:skribble_example/widgets/word_garden.dart';

/// A reusable card widget for displaying a note preview in the list.
///
/// Shows the note title in bold, the first lines of its content, and the
/// date, on a card washed with the note's colour from the theme, like a
/// sticky note. Labels take the ink that reads on that wash in day and
/// night themes. A note updated today wears a small "new" sticker.
class NoteCard extends HookWidget {
  /// Creates a card for [note].
  const NoteCard({
    required this.note,
    super.key,
    this.onTap,
    this.onDelete,
    this.words,
  });

  /// The note to show.
  final Note note;

  /// Called when the card is tapped.
  final VoidCallback? onTap;

  /// Called by the separate delete button. Omit to hide it.
  final VoidCallback? onDelete;

  /// How many words the garden in the corner flowers with. Defaults to those
  /// in the [note].
  final int? words;

  /// The day it was written as a friend would say it: "Today", then the name
  /// of the day for a week, and the date after that.
  String _when(BuildContext context, DateTime now) {
    final day = note.updatedAt;
    final ago = DateTime.utc(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime.utc(day.year, day.month, day.day)).inDays;
    return switch (ago) {
      0 => 'Today',
      1 => 'Yesterday',
      > 1 && < 7 => const [
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday',
        'Sunday',
      ][day.weekday - 1],
      _ => MaterialLocalizations.of(context).formatShortDate(day),
    };
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isUpdatedToday =
        note.updatedAt.year == now.year &&
        note.updatedAt.month == now.month &&
        note.updatedAt.day == now.day;

    final title = note.title.isEmpty ? 'Untitled' : note.title;
    final date = _when(context, now);
    final theme = WiredTheme.of(context);
    final wash = theme.accentAt(note.wash);
    final ink = theme.onColor(wash);

    return WiredCard(
      color: wash,
      height: null,
      seed: note.wash + 1,
      padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 8, 4),
      // Only the title yields space to delete. The preview spans the card.
      child: Stack(
        clipBehavior: Clip.none,
        alignment: AlignmentDirectional.topEnd,
        children: [
          MergeSemantics(
            child: WiredListTile(
              onTap: onTap,
              showDivider: false,
              title: Padding(
                padding: EdgeInsetsDirectional.only(
                  end: onDelete == null ? 0 : 48,
                ),
                child: ConstrainedBox(
                  // The tile adds 12 above the title and 6 before the preview.
                  constraints: BoxConstraints(
                    minHeight: onDelete == null ? 0 : 30,
                  ),
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (note.content.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      note.content,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      // A thin hand needs a little weight on a vivid wash.
                      style: TextStyle(
                        color: ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  Padding(
                    // Beside the garden, which grows up from the card's foot.
                    padding: const EdgeInsetsDirectional.only(
                      top: 8,
                      end: WordGarden.width,
                    ),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          date,
                          style: TextStyle(
                            fontSize: 15,
                            color: ink,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (isUpdatedToday)
                          WiredHighlight(
                            color: theme.markerColor,
                            child: Text(
                              'new',
                              style: TextStyle(
                                color: theme.onMarkerColor,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          PositionedDirectional(
            end: 12,
            // Rooted in the line of ink round the card.
            bottom: -2.5,
            child: IgnorePointer(
              child: WordGarden(
                words:
                    words ?? WordGarden.count('${note.title} ${note.content}'),
                wash: note.wash,
              ),
            ),
          ),
          if (onDelete != null)
            // A bare drawing on the wash itself. A ring round it would shout
            // over the note's own words.
            WiredIconButton.bare(
              icon: Icons.delete_outline,
              iconSize: 26,
              color: theme.onColor(wash),
              semanticLabel: 'Delete $title',
              onPressed: onDelete,
            ),
        ],
      ),
    );
  }
}

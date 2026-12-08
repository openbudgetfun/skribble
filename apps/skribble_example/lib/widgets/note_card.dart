import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';

import 'package:skribble_example/models/note.dart';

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
  });

  /// The note to show.
  final Note note;

  /// Called when the card is tapped.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isUpdatedToday =
        note.updatedAt.year == now.year &&
        note.updatedAt.month == now.month &&
        note.updatedAt.day == now.day;

    final dateString =
        '${note.updatedAt.month}/${note.updatedAt.day}/${note.updatedAt.year}';

    final theme = WiredTheme.of(context);
    return WiredCard(
      // A solid wash, never pencil strokes, so no line crosses the text.
      color: theme.accentAt(note.wash),
      height: null,
      seed: note.wash + 1,
      // A little more room at the sides, so a clipped line's ellipsis keeps
      // its distance from the ink.
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Builder(
        // The card inks its content for the wash; read that ink here.
        builder: (context) {
          final ink = WiredTheme.of(context);
          return WiredListTile(
            onTap: onTap,
            showDivider: false,
            title: Text(
              note.title.isEmpty ? 'Untitled' : note.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (note.content.isNotEmpty)
                  Text(
                    note.content,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: ink.textColor),
                  ),
                const SizedBox(height: 4),
                Text(
                  dateString,
                  style: TextStyle(fontSize: 13, color: ink.textColor),
                ),
              ],
            ),
            trailing: isUpdatedToday
                ? WiredCard(
                    color: ink.fillColor,
                    height: null,
                    seed: 7,
                    borderRadius: const BorderRadius.all(Radius.circular(12)),
                    child: Text(
                      'new',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: ink.textColor,
                      ),
                    ),
                  )
                : null,
          );
        },
      ),
    );
  }
}

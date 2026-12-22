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
    this.onDelete,
  });

  /// The note to show.
  final Note note;

  /// Called when the card is tapped.
  final VoidCallback? onTap;

  /// Called by the separate delete button. Omit to hide it.
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isUpdatedToday =
        note.updatedAt.year == now.year &&
        note.updatedAt.month == now.month &&
        note.updatedAt.day == now.day;

    final title = note.title.isEmpty ? 'Untitled' : note.title;
    final date = MaterialLocalizations.of(context)
        .formatShortDate(note.updatedAt);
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
        alignment: AlignmentDirectional.topEnd,
        children: [
          MergeSemantics(
            child: WiredListTile(
              onTap: onTap,
              showDivider: false,
              title: Padding(
                padding: EdgeInsetsDirectional.only(
                  end: onDelete == null ? 0 : 44,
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
                  const SizedBox(height: 8),
                  Wrap(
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
                ],
              ),
            ),
          ),
          if (onDelete != null)
            // Drawn straight onto the note, so the title leads.
            WiredTheme(
              data: theme.inkOn(wash).copyWith(fillColor: wash),
              child: WiredIconButton(
                icon: Icons.delete_outline,
                semanticLabel: 'Delete $title',
                onPressed: onDelete,
              ),
            ),
        ],
      ),
    );
  }
}

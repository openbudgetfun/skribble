import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_example/models/note.dart';
import 'package:skribble_example/widgets/meadow_page.dart';
import 'package:skribble_example/widgets/note_card.dart';
import 'package:skribble_example/widgets/panel_title.dart';
import 'package:skribble_example/widgets/tinted_card.dart';
import 'package:skribble_example/widgets/word_garden.dart';

/// The names of the theme's washes a note can be coloured in with, in the
/// order of `WiredThemeData.accentAt`. A new note starts in mint.
const _washNames = [
  'Bubblegum',
  'Sky',
  'Sunshine',
  'Mint',
  'Grape',
  'Tangerine',
];

/// The note editing page.
///
/// Uses [WiredInput] for the title, [WiredTextArea] for content, and a
/// paintbox of [WiredIconButton]s for the note's wash. Opened with a
/// [Note] as the route argument it edits that note; opened without one it
/// writes a new note. Either way it pops with the saved note.
class EditPage extends HookWidget {
  /// Creates the note editor page.
  const EditPage({super.key});

  @override
  Widget build(BuildContext context) {
    final existingNote = ModalRoute.of(context)?.settings.arguments as Note?;
    final isNew = existingNote == null;

    // Hooks own the controllers, so they are disposed with the page.
    final titleController = useTextEditingController(
      text: existingNote?.title ?? '',
    );
    final contentController = useTextEditingController(
      text: existingNote?.content ?? '',
    );
    final selectedWash = useState(existingNote?.wash ?? 3);
    final theme = WiredTheme.of(context);
    // The preview card redraws as the title and text change.
    useListenable(Listenable.merge([titleController, contentController]));

    void save() {
      final note = isNew
          ? Note.create(
              title: titleController.text,
              content: contentController.text,
              wash: selectedWash.value,
            )
          : existingNote.copyWith(
              title: titleController.text,
              content: contentController.text,
              wash: selectedWash.value,
            );
      Navigator.pop(context, note);
    }

    final label = TextStyle(
      color: theme.textColor,
      fontSize: 16,
      fontWeight: FontWeight.bold,
    );

    return WiredScaffold(
      appBar: WiredAppBar(
        // The back button's ink stands over the page's left edge.
        contentWidth: 728,
        leading: WiredIconButton(
          icon: Icons.arrow_back,
          onPressed: () => Navigator.pop(context),
          semanticLabel: 'Go back',
        ),
        title: Text(isNew ? 'New note' : 'Edit note'),
      ),
      body: MeadowPage(
        maxWidth: 720,
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
        seed: 7,
        children: [
          // The sheet you write on stays sky blue. The preview below it takes
          // the note's colour as you pick it.
          TintedCard(
            wash: 1,
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PanelTitle(
                  isNew ? 'Write it down' : 'Change your mind',
                  wash: 1,
                  doodle: WiredDoodleKind.flower,
                ),
                const SizedBox(height: 14),
                WiredInput(
                  controller: titleController,
                  labelText: 'Title',
                  labelStyle: label,
                  hintText: 'Name your note',
                ),
                const SizedBox(height: 12),
                WiredTextArea(
                  controller: contentController,
                  labelText: 'Note',
                  labelStyle: label,
                  hintText: 'What is on your mind?',
                  maxLines: 12,
                ),
                const SizedBox(height: 12),
                Padding(
                  // In line with the fields' ink.
                  padding: const EdgeInsetsDirectional.only(start: 3),
                  child: Text('Colour', style: label),
                ),
                _WashPicker(
                  selected: selectedWash.value,
                  onSelected: (wash) => selectedWash.value = wash,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            // In line with the card's ink.
            padding: const EdgeInsetsDirectional.only(start: 3),
            child: Text('Preview', style: label),
          ),
          const SizedBox(height: 8),
          NoteCard(
            note: (existingNote ?? Note.create()).copyWith(
              title: titleController.text,
              // A blank note shows where its words will go.
              content:
                  titleController.text.isEmpty && contentController.text.isEmpty
                  ? 'Your words will bloom here.'
                  : contentController.text,
              wash: selectedWash.value,
            ),
            words: WordGarden.count(
              '${titleController.text} ${contentController.text}',
            ),
          ),
          const SizedBox(height: 16),
          ConstrainedBox(
            // As tall as the fields above it.
            constraints: const BoxConstraints(minHeight: 48),
            child: WiredFilledButton(
              onPressed: save,
              child: Text(isNew ? 'Create note' : 'Save changes'),
            ),
          ),
        ],
      ),
    );
  }
}

/// A paintbox: a pot of each wash with its name under it. The pot the note is
/// coloured from has a tick and the full pen, on its own colour.
class _WashPicker extends HookWidget {
  const _WashPicker({required this.selected, required this.onSelected});

  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final columns = (box.maxWidth / (92 * scale)).floor().clamp(2, 6);
      return Wrap(
        runSpacing: 4,
        children: [
          for (final (index, name) in _washNames.indexed)
            SizedBox(
              // Whole rows: six in a line, or two lines of three.
              width: box.maxWidth / (columns >= 6 ? 6 : math.min(columns, 3)),
              child: _PaintPot(
                name: name,
                wash: index,
                picked: selected == index,
                onPressed: () => onSelected(index),
              ),
            ),
        ],
      );
    },
  );
}

/// One wash of the paintbox.
class _PaintPot extends StatelessWidget {
  const _PaintPot({
    required this.name,
    required this.wash,
    required this.picked,
    required this.onPressed,
  });

  final String name;
  final int wash;
  final bool picked;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Column(
    // Every pot and name starts where the fields above them do.
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      MergeSemantics(
        child: Semantics(
          selected: picked,
          child: WiredIconButton.filledTonal(
            icon: Icons.check,
            iconSize: 26,
            // Only the picked pot is ticked.
            iconColor: picked ? null : const Color(0x00000000),
            isSelected: picked ? true : null,
            fillColor: WiredTheme.of(context).accentAt(wash),
            semanticLabel: name,
            onPressed: onPressed,
          ),
        ),
      ),
      GestureDetector(
        excludeFromSemantics: true,
        onTap: onPressed,
        child: ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 5),
            child: Text(
              name,
              style: TextStyle(
                fontSize: 15,
                height: 1.2,
                fontWeight: picked ? FontWeight.bold : null,
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

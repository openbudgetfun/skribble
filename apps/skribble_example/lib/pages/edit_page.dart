import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_example/models/note.dart';
import 'package:skribble_example/widgets/meadow_page.dart';
import 'package:skribble_example/widgets/note_card.dart';
import 'package:skribble_example/widgets/tinted_card.dart';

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
/// row of [WiredChoiceChip] widgets for the note's wash. Opened with a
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
    final wash = theme.accentAt(selectedWash.value);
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
          // The sheet you write on takes the note's colour as you pick it.
          TintedCard(
            wash: selectedWash.value,
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    WiredInput(
                      controller: titleController,
                      labelText: 'Title',
                      labelStyle: label,
                      hintText: 'Name your note',
                    ),
                    const SizedBox(height: 16),
                    WiredTextArea(
                      controller: contentController,
                      labelText: 'Note',
                      labelStyle: label,
                      hintText: 'What is on your mind?',
                      maxLines: 12,
                      minLines: 4,
                    ),
                    const SizedBox(height: 20),
                    Padding(
                      // In line with the chips' ink.
                      padding: const EdgeInsetsDirectional.only(start: 3),
                      child: Text('Colour', style: label),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final (index, name) in _washNames.indexed)
                          WiredChoiceChip(
                            // Neighbouring chips of the same size get their
                            // own seeds, so their wobbles don't read as copies.
                            seed: index + 1,
                            selected: selectedWash.value == index,
                            onSelected: (_) => selectedWash.value = index,
                            label: Row(
                              mainAxisSize: MainAxisSize.min,
                              spacing: 6,
                              children: [
                                Container(
                                  width: 18,
                                  height: 18,
                                  decoration: BoxDecoration(
                                    color: theme.accentAt(index),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: selectedWash.value == index
                                          ? theme.onMarkerColor
                                          : theme.borderColor,
                                    ),
                                  ),
                                ),
                                Text(name),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                PositionedDirectional(
                  top: 0,
                  end: 2,
                  child: WiredDoodle(
                    kind: WiredDoodleKind.flower,
                    size: 32,
                    seed: selectedWash.value + 1,
                    strokeWidth: theme.controlStrokeWidth,
                    fillColor: wash,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            // In line with the card's ink.
            padding: const EdgeInsetsDirectional.only(start: 3),
            child: Text('Preview', style: label),
          ),
          const SizedBox(height: 8),
          NoteCard(
            note: (existingNote ?? Note.create()).copyWith(
              title: titleController.text,
              content: contentController.text,
              wash: selectedWash.value,
            ),
          ),
          const SizedBox(height: 32),
          WiredFilledButton(
            onPressed: save,
            child: Text(isNew ? 'Create note' : 'Save changes'),
          ),
        ],
      ),
    );
  }
}

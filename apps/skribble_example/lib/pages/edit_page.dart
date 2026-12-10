import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';

import 'package:skribble_example/models/note.dart';
import 'package:skribble_example/widgets/note_card.dart';

/// The names of the theme's washes a note can be coloured in with, in the
/// order of `WiredThemeData.accentAt`. The first is the default.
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
    final selectedWash = useState(existingNote?.wash ?? 0);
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

    return WiredScaffold(
      appBar: WiredAppBar(
        leading: WiredIconButton(
          icon: Icons.arrow_back,
          size: 40,
          onPressed: () => Navigator.pop(context),
          semanticLabel: 'Go back',
        ),
        title: Text(isNew ? 'New note' : 'Edit note'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                WiredInput(
                  controller: titleController,
                  hintText: 'Note title...',
                ),
                const SizedBox(height: 16),
                WiredTextArea(
                  controller: contentController,
                  hintText: 'Write your thoughts...',
                  maxLines: 12,
                  minLines: 6,
                ),
                const SizedBox(height: 20),
                Text(
                  'Colour',
                  style: TextStyle(
                    color: theme.textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (index, name) in _washNames.indexed)
                      // A colour is picked with its own wash, so the
                      // selected chip shows the colour it names.
                      WiredTheme(
                        data: theme.copyWith(
                          markerColor: theme.accentAt(index),
                        ),
                        child: WiredChoiceChip(
                          // Neighbouring chips of the same size get their
                          // own seeds, so their wobbles don't read as copies.
                          seed: index + 1,
                          selected: selectedWash.value == index,
                          onSelected: (_) => selectedWash.value = index,
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // On its own wash the swatch would vanish, so
                              // the picked colour shows a tick instead.
                              if (selectedWash.value == index)
                                WiredIcon(
                                  icon: Icons.check,
                                  size: 16,
                                  color: theme.onColor(theme.accentAt(index)),
                                )
                              else
                                Container(
                                  width: 14,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: theme.accentAt(index),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: theme.borderColor,
                                    ),
                                  ),
                                ),
                              const SizedBox(width: 6),
                              Text(name),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Preview',
                  style: TextStyle(
                    color: theme.textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                NoteCard(
                  note: (existingNote ?? Note.create()).copyWith(
                    title: titleController.text,
                    content: contentController.text,
                    wash: selectedWash.value,
                  ),
                ),
                const SizedBox(height: 24),
                WiredFilledButton(
                  onPressed: save,
                  child: Text(isNew ? 'Create note' : 'Save changes'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

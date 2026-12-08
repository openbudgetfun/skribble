import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';

import 'package:skribble_example/models/note.dart';
import 'package:skribble_example/widgets/drawer_menu.dart';
import 'package:skribble_example/widgets/note_card.dart';

/// The main notes list page.
///
/// Displays all notes as [WiredCard] items in a scrollable list with a
/// [WiredSearchBar] for filtering, a [WiredFloatingActionButton] for
/// creating new notes, and a [WiredDrawer] accessible via the app bar.
/// Swiping a note away deletes it, and the snack bar offers to undo.
///
/// The notes live in this page's state, so they last as long as the app
/// runs. A real app would load and save them through a repository.
class HomePage extends HookWidget {
  /// Creates the notes list page.
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // useMemoized builds the sample notes once, not on every rebuild.
    final notes = useState(useMemoized(_sampleNotes));
    final searchQuery = useState('');
    final searchController = useTextEditingController();

    final filteredNotes = useMemoized(() {
      if (searchQuery.value.isEmpty) return notes.value;
      final query = searchQuery.value.toLowerCase();
      return notes.value.where((note) {
        return note.title.toLowerCase().contains(query) ||
            note.content.toLowerCase().contains(query);
      }).toList();
    }, [notes.value, searchQuery.value]);

    Future<void> createNote() async {
      final result = await Navigator.pushNamed(context, '/edit');
      if (result is Note) notes.value = [...notes.value, result];
    }

    Future<void> editNote(Note note) async {
      final result = await Navigator.pushNamed(
        context,
        '/edit',
        arguments: note,
      );
      if (result is Note) {
        notes.value = [
          for (final n in notes.value)
            if (n.id == result.id) result else n,
        ];
      }
    }

    void deleteNote(Note note) {
      final index = notes.value.indexWhere((n) => n.id == note.id);
      notes.value = [
        for (final n in notes.value)
          if (n.id != note.id) n,
      ];

      // Look the messenger up now: the dismissed card's context is gone by
      // the time anyone taps "Undo".
      final messenger = ScaffoldMessenger.of(context);
      showWiredSnackBar(
        context,
        content: WiredSnackBarContent(
          action: WiredTextButton(
            onPressed: () {
              notes.value = [...notes.value]
                ..insert(index.clamp(0, notes.value.length), note);
              messenger.hideCurrentSnackBar();
            },
            child: const Text('Undo'),
          ),
          child: const Text('Note deleted'),
        ),
      );
    }

    Widget notesColumn() => Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: WiredSearchBar(
            controller: searchController,
            hintText: 'Search notes...',
            onChanged: (value) => searchQuery.value = value,
          ),
        ),
        Expanded(
          child: filteredNotes.isEmpty
              ? _EmptyNotes(searching: searchQuery.value.isNotEmpty)
              : LayoutBuilder(
                  builder: (context, box) {
                    final columns = box.maxWidth >= 720 ? 2 : 1;
                    Widget card(int index) {
                      final note = filteredNotes[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: WiredEntrance.staggered(
                          index: index,
                          child: WiredDismissible(
                            dismissKey: ValueKey(note.id),
                            direction: DismissDirection.endToStart,
                            onDismissed: (_) => deleteNote(note),
                            child: NoteCard(
                              note: note,
                              onTap: () => editNote(note),
                            ),
                          ),
                        ),
                      );
                    }

                    return ListView(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
                      children: [
                        _NotesHeading(count: filteredNotes.length),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final (c, indexes) in _balance(
                              filteredNotes,
                              columns,
                            ).indexed) ...[
                              if (c > 0) const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  children: [
                                    for (final i in indexes) card(i),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                        const _SwipeHint(),
                      ],
                    );
                  },
                ),
        ),
      ],
    );

    return WiredScaffold(
      appBar: WiredAppBar(
        // The Builder's context sits below the scaffold, which
        // Scaffold.of needs to find the drawer.
        leading: Builder(
          builder: (context) => WiredIconButton(
            icon: Icons.menu,
            size: 40,
            onPressed: () => Scaffold.of(context).openDrawer(),
            semanticLabel: 'Open menu',
          ),
        ),
        title: const Text('Sketch Notes'),
      ),
      drawer: const DrawerMenu(),
      // On a phone the notes stack in one column; on a wide screen they
      // sit in two, like sticky notes on a board, within a readable width.
      // The new-note button sits at the corner of that column, not the
      // window, and spells out its label when there is room.
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: LayoutBuilder(
            builder: (context, page) => Stack(
              children: [
                Positioned.fill(child: notesColumn()),
                PositionedDirectional(
                  end: 16,
                  bottom: 16,
                  child: page.maxWidth >= 720
                      ? WiredFloatingActionButton.extended(
                          icon: Icons.add,
                          // The button reads as its semantic label alone,
                          // not the label twice over.
                          label: const ExcludeSemantics(
                            child: Text('New note'),
                          ),
                          semanticLabel: 'Create new note',
                          onPressed: createNote,
                        )
                      : WiredFloatingActionButton(
                          icon: Icons.add,
                          semanticLabel: 'Create new note',
                          onPressed: createNote,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Deals [notes] into [columns] columns, each note going to the column
/// that is shortest so far, so a board of sticky notes ends level instead
/// of leaving a hole under one column. Heights are estimated from the
/// length of each note's text.
List<List<int>> _balance(List<Note> notes, int columns) {
  final result = [for (var c = 0; c < columns; c++) <int>[]];
  final heights = List<double>.filled(columns, 0);
  for (var i = 0; i < notes.length; i++) {
    var shortest = 0;
    for (var c = 1; c < columns; c++) {
      if (heights[c] < heights[shortest]) shortest = c;
    }
    result[shortest].add(i);
    heights[shortest] += 3 + (notes[i].content.length / 56).ceil().clamp(1, 3);
  }
  return result;
}

/// "Your notes", marked with the highlighter, and how many there are.
class _NotesHeading extends HookWidget {
  const _NotesHeading({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        // The highlighter bleeds past the words, so the heading steps in
        // until the marker's edge lines up with the cards below.
        Semantics(
          header: true,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 8),
            child: WiredHighlight(
              color: theme.markerColor,
              child: const Text(
                'Your notes',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
        const Spacer(),
        Text(
          count == 1 ? '1 note' : '$count notes',
          style: TextStyle(color: theme.disabledTextColor, fontSize: 14),
        ),
      ],
    );
  }
}

/// A sky-tinted tip card under the last note, with a few doodles, so the
/// board ends on a little colour and ink instead of bare paper.
class _SwipeHint extends HookWidget {
  const _SwipeHint();

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    // A soft sky tint on day paper; on night paper a night tint that still
    // glows sky blue, with the full wash in its outline.
    final night = theme.fillColor.computeLuminance() < 0.2;
    final wash = night
        ? WiredPalette.nightTint(theme.accentAt(1), theme.fillColor)
        : theme.tintAt(1);
    final ink = theme.inkOn(wash);
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 16),
      child: WiredTheme(
        data: night ? theme.copyWith(borderColor: theme.accentAt(1)) : theme,
        child: WiredCard(
          height: 0,
          color: wash,
          child: WiredThemeScope(
            data: ink,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  WiredDoodle(
                    kind: WiredDoodleKind.sun,
                    size: 40,
                    seed: 2,
                    color: ink.borderColor,
                    fillColor: theme.markerColor,
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tips',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Tap a note to edit it, or swipe it left to delete '
                          'it. Pick a colour for each new note.',
                          style: TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  WiredDoodle(
                    kind: WiredDoodleKind.sparkle,
                    size: 28,
                    seed: 3,
                    color: ink.borderColor,
                    fillColor: theme.accentAt(0),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A boiling doodle and a line of text where the list would be.
class _EmptyNotes extends HookWidget {
  const _EmptyNotes({required this.searching});

  final bool searching;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            WiredBoil(
              child: WiredDoodle(
                kind: searching
                    ? WiredDoodleKind.scribble
                    : WiredDoodleKind.sparkle,
                size: 72,
                color: theme.borderColor,
                fillColor: theme.markerColor,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              searching
                  ? 'No notes match your search.'
                  : 'No notes yet. Tap + to create one!',
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.textColor, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}

/// The notes a first launch starts with.
List<Note> _sampleNotes() {
  final now = DateTime.now();
  return [
    Note(
      id: 'sample-1',
      title: 'Welcome to Sketch Notes',
      content:
          'This is a hand-drawn notes app built with the skribble design '
          'system. Every element you see has a sketchy, hand-drawn feel!',
      wash: 0,
      createdAt: now.subtract(const Duration(days: 2)),
      updatedAt: now.subtract(const Duration(days: 2)),
    ),
    Note(
      id: 'sample-2',
      title: 'Shopping List',
      content: 'Milk, eggs, bread, butter, coffee beans, sketchbook',
      wash: 3,
      createdAt: now.subtract(const Duration(days: 1)),
      updatedAt: now.subtract(const Duration(days: 1)),
    ),
    Note(
      id: 'sample-3',
      title: 'Project Ideas',
      content:
          'Build a weather app with hand-drawn clouds and sunshine '
          'animations. Use the skribble canvas for custom drawings.',
      wash: 1,
      createdAt: now.subtract(const Duration(hours: 3)),
      updatedAt: now,
    ),
    Note(
      id: 'sample-4',
      title: 'Reading List',
      content:
          'Drawing on the Right Side of the Brain, The Sketchnote Handbook',
      wash: 4,
      createdAt: now.subtract(const Duration(days: 4)),
      updatedAt: now.subtract(const Duration(days: 4)),
    ),
    Note(
      id: 'sample-5',
      title: 'Weekend Plans',
      content: 'Picnic in the park, fill a page of doodles, call Grandma',
      wash: 5,
      createdAt: now.subtract(const Duration(days: 5)),
      updatedAt: now.subtract(const Duration(days: 5)),
    ),
  ];
}

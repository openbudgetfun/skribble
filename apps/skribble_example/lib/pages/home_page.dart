import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_example/models/note.dart';
import 'package:skribble_example/widgets/drawer_menu.dart';
import 'package:skribble_example/widgets/meadow_page.dart';
import 'package:skribble_example/widgets/note_card.dart';
import 'package:skribble_example/widgets/tinted_card.dart';

/// The main notes list page.
///
/// Displays all notes as [WiredCard] items in a scrollable list with a
/// [WiredSearchBar] for filtering, a [WiredFloatingActionButton] for
/// creating new notes, and a [WiredDrawer] accessible via the app bar.
/// Swipe or press a note's delete button to remove it. The snack bar
/// offers to undo either action.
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
      if (result is Note) notes.value = [result, ...notes.value];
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
        // Leave time to reach Undo by keyboard or screen reader.
        duration: const Duration(seconds: 10),
        content: WiredSnackBarContent(
          action: WiredTextButton(
            onPressed: () {
              // Ignore a second activation while the snack bar fades.
              if (notes.value.any((n) => n.id == note.id)) return;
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
        _Board(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: LayoutBuilder(
            builder: (context, box) => Row(
              children: [
                Expanded(
                  child: WiredSearchBar(
                    controller: searchController,
                    hintText: 'Search notes...',
                    onChanged: (value) => searchQuery.value = value,
                  ),
                ),
                const SizedBox(width: 12),
                WiredFloatingActionButton.extended(
                  icon: Icons.add,
                  isExtended: box.maxWidth >= 480,
                  label: const ExcludeSemantics(child: Text('New note')),
                  semanticLabel: 'Create new note',
                  inkInteraction: WiredInkInteraction.redraw,
                  onPressed: createNote,
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: filteredNotes.isEmpty
              ? _EmptyNotes(searching: searchQuery.value.isNotEmpty)
              : LayoutBuilder(
                  builder: (context, box) {
                    final columns = switch (box.maxWidth) {
                      >= 1000 => 3,
                      >= 720 => 2,
                      _ => 1,
                    };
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
                              onDelete: () => deleteNote(note),
                            ),
                          ),
                        ),
                      );
                    }

                    return MeadowPage(
                      maxWidth: _boardWidth,
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                      seed: 4,
                      children: [
                        _NotesHeading(count: filteredNotes.length),
                        const SizedBox(height: 16),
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
                                    for (final i in indexes)
                                      // The tips are the last note on the
                                      // board.
                                      if (i < filteredNotes.length)
                                        card(i)
                                      else
                                        _Tips(tall: columns == 3),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    );
                  },
                ),
        ),
      ],
    );

    return WiredScaffold(
      appBar: WiredAppBar(
        // The menu button's ink stands over the page's left edge.
        contentWidth: _boardWidth + 8,
        // The Builder's context sits below the scaffold, which
        // Scaffold.of needs to find the drawer.
        leading: Builder(
          builder: (context) => WiredIconButton(
            icon: Icons.menu,
            onPressed: () => Scaffold.of(context).openDrawer(),
            semanticLabel: 'Open menu',
          ),
        ),
        title: const Text('Sketch Notes'),
      ),
      drawer: const DrawerMenu(),
      // On a phone the notes stack in one column; on a wide screen they
      // sit side by side, like sticky notes on a board, within a readable
      // width. Search and create stay together above the scrolling board.
      body: notesColumn(),
    );
  }
}

/// The widest the board of notes grows.
const double _boardWidth = 1040;

/// Centres [child] over the board of notes.
class _Board extends HookWidget {
  const _Board({required this.padding, required this.child});

  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _boardWidth),
        child: child,
      ),
    ),
  );
}

/// Deals [notes], and the tips after them, into [columns] columns, each going
/// to the column that is shortest so far, so a board of sticky notes ends
/// level instead of leaving a hole under one column. Heights are estimated
/// from the length of each note's text. The tips are the index past the last
/// note.
List<List<int>> _balance(List<Note> notes, int columns) {
  final result = [for (var c = 0; c < columns; c++) <int>[]];
  final heights = List<double>.filled(columns, 0);
  for (var i = 0; i <= notes.length; i++) {
    var shortest = 0;
    for (var c = 1; c < columns; c++) {
      if (heights[c] < heights[shortest]) shortest = c;
    }
    result[shortest].add(i);
    if (i == notes.length) break;
    final charactersPerLine = columns == 3 ? 38 : 56;
    heights[shortest] +=
        3 + (notes[i].content.length / charactersPerLine).ceil().clamp(1, 2);
  }
  return result;
}

/// "Your notes", marked with the highlighter, and how many there are, in the
/// sky of a spring morning.
class _NotesHeading extends HookWidget {
  const _NotesHeading({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 640;
        return WiredMeadow(
          seed: 3,
          height: 0,
          groundHeight: wide ? 84 : 64,
          clouds: wide,
          trees: wide ? 2 : 0,
          padding: EdgeInsets.fromLTRB(16, wide ? 20 : 14, 16, 4),
          child: Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: 1,
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 8,
              children: [
                Semantics(
                  header: true,
                  child: WiredHighlight(
                    color: theme.markerColor,
                    child: Text(
                      'Your notes',
                      style: TextStyle(
                        fontSize: wide ? 28 : 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Text(
                  count == 1 ? '1 note' : '$count notes',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// What the board can do, on a sky-tinted note of its own after the others.
class _Tips extends HookWidget {
  const _Tips({required this.tall});

  /// Whether it stands as tall as a note beside it.
  final bool tall;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return TintedCard(
      wash: 1,
      padding: EdgeInsets.zero,
      child: Container(
        constraints: BoxConstraints(minHeight: tall ? 142 : 0),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            WiredDoodle(
              kind: WiredDoodleKind.sun,
              size: 52,
              seed: 2,
              fillColor: theme.markerColor,
            ),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tips',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Tap a note to edit it. Swipe it left, or tap its '
                    'bin, to delete it.',
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// An open meadow and a line of text where the list would be.
class _EmptyNotes extends HookWidget {
  const _EmptyNotes({required this.searching});

  final bool searching;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: WiredMeadow(
            seed: 6,
            height: 280,
            groundHeight: 100,
            trees: 1,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 16),
                WiredBoil(
                  child: WiredDoodle(
                    kind: searching
                        ? WiredDoodleKind.scribble
                        : WiredDoodleKind.sparkle,
                    fillColor: theme.markerColor,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  searching
                      ? 'No notes match your search.'
                      : 'No notes yet. Tap + to create one!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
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

/// The notes a first launch starts with, newest first, as a notebook opens on
/// its latest page.
List<Note> _sampleNotes() {
  final now = DateTime.now();
  return [
    Note(
      id: 'sample-3',
      title: 'Project ideas',
      content: 'A weather app with drifting clouds and a smiling sun.',
      wash: 1,
      createdAt: now.subtract(const Duration(hours: 3)),
      updatedAt: now,
    ),
    Note(
      id: 'sample-2',
      title: 'Shopping list',
      content: 'Tulip bulbs, strawberries, bread, coffee beans, a new pencil',
      wash: 3,
      createdAt: now.subtract(const Duration(days: 1)),
      updatedAt: now.subtract(const Duration(days: 1)),
    ),
    Note(
      id: 'sample-1',
      title: 'Welcome to Sketch Notes',
      content:
          'A little notebook, drawn by hand from the first line to the last '
          'daisy.',
      wash: 0,
      createdAt: now.subtract(const Duration(days: 2)),
      updatedAt: now.subtract(const Duration(days: 2)),
    ),
    Note(
      id: 'sample-4',
      title: 'Reading list',
      content: 'The Secret Garden, then The Sketchnote Handbook on the train',
      wash: 4,
      createdAt: now.subtract(const Duration(days: 4)),
      updatedAt: now.subtract(const Duration(days: 4)),
    ),
    Note(
      id: 'sample-5',
      title: 'Weekend plans',
      content: 'Picnic in the park, plant the window boxes, call Grandma',
      wash: 5,
      createdAt: now.subtract(const Duration(days: 5)),
      updatedAt: now.subtract(const Duration(days: 5)),
    ),
  ];
}

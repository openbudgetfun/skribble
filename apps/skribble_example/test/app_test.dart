import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import 'package:skribble_example/app.dart';
import 'package:skribble_example/models/note.dart';
import 'package:skribble_example/models/sketch_settings.dart';
import 'package:skribble_example/pages/edit_page.dart';
import 'package:skribble_example/widgets/drawer_menu.dart';
import 'package:skribble_example/widgets/note_card.dart';
import 'package:skribble_example/widgets/word_garden.dart';

/// Wraps [child] in a [WiredMaterialApp] on day paper.
Widget _wrapInApp(Widget child) {
  return WiredMaterialApp(
    wiredTheme: dayPaper(roughness: 1.2),
    home: child,
  );
}

/// Create a sample [Note] for testing purposes.
Note _sampleNote({
  String id = 'test-1',
  String title = 'Test Title',
  String content = 'Test content for the note.',
  int wash = 0,
  DateTime? updatedAt,
}) {
  final now = DateTime.now();
  return Note(
    id: id,
    title: title,
    content: content,
    wash: wash,
    createdAt: now,
    updatedAt: updatedAt ?? now,
  );
}

/// Pumps the whole app and pushes [route] over the notes list.
Future<NavigatorState> _pumpAppAt(WidgetTester tester, String route) async {
  await tester.pumpWidget(const SketchNotesApp());
  await tester.pumpAndSettle();
  final navigator = tester.state<NavigatorState>(find.byType(Navigator));
  if (route != '/') {
    navigator.pushNamed(route);
    await tester.pumpAndSettle();
  }
  return navigator;
}

/// Writes a note on the edit page and saves it.
Future<void> _writeNote(WidgetTester tester, String title) async {
  await tester.tap(find.bySemanticsLabel('Create new note'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField).first, title);
  // Let the focused field scroll itself into view first, so it doesn't pull
  // the page back up after the save button is brought on screen.
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Create note'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Create note'));
  await tester.pumpAndSettle();
}

/// The settings the app is drawn with right now.
SketchSettings _settings(WidgetTester tester) =>
    SketchSettingsScope.of(tester.element(find.byType(Navigator))).value;

void main() {
  group('SketchNotesApp', () {
    testWidgets('home page shows the title and the sample notes', (
      tester,
    ) async {
      await _pumpAppAt(tester, '/');

      expect(find.text('Sketch Notes'), findsOneWidget);
      expect(find.text('Welcome to Sketch Notes'), findsOneWidget);
      expect(find.text('Shopping list'), findsOneWidget);
      expect(find.text('Project ideas'), findsOneWidget);
      expect(find.bySemanticsLabel('Create new note'), findsOneWidget);
    });

    testWidgets('the create button opens a blank edit page', (tester) async {
      await _pumpAppAt(tester, '/');

      await tester.tap(find.bySemanticsLabel('Create new note'));
      await tester.pumpAndSettle();

      expect(find.text('New note'), findsOneWidget);
      expect(find.text('Create note'), findsOneWidget);
    });

    testWidgets('a new note joins the list', (tester) async {
      await _pumpAppAt(tester, '/');

      await _writeNote(tester, 'Buy ink');

      expect(find.text('Buy ink'), findsOneWidget);
      expect(find.text('Create note'), findsNothing);
    });

    testWidgets('tapping a note edits it in place', (tester) async {
      await _pumpAppAt(tester, '/');

      await tester.tap(find.text('Shopping list'));
      await tester.pumpAndSettle();
      expect(find.text('Edit note'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'Groceries');
      // Put the keyboard away so the caret no longer pins the scroll.
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Save changes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();

      expect(find.text('Groceries'), findsOneWidget);
      expect(find.text('Shopping list'), findsNothing);
    });

    testWidgets('delete and undo are independent screen reader actions', (
      tester,
    ) async {
      await _pumpAppAt(tester, '/');
      final delete = find.bySemanticsLabel('Delete Shopping list');
      expect(tester.getSize(delete), const Size.square(48));
      expect(tester.getSemantics(delete), isSemantics(isButton: true));
      final edit = tester.getSemantics(find.text('Shopping list'));
      expect(edit, isSemantics(isButton: true));
      expect(edit.label, isNot(contains('Delete')));

      tester.semantics.tap(find.semantics.byLabel('Delete Shopping list'));
      await tester.pumpAndSettle();
      expect(find.text('Shopping list'), findsNothing);
      expect(find.text('Edit note'), findsNothing);

      tester.semantics.tap(find.semantics.byLabel('Undo'));
      await tester.pumpAndSettle();
      expect(find.text('Shopping list'), findsOneWidget);
    });

    testWidgets('Tab from a note reaches delete and Enter removes it', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(400, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pumpAppAt(tester, '/');
      Focus.of(tester.element(find.text('Shopping list'))).requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.bySemanticsLabel('Delete Shopping list')),
        isSemantics(isFocused: true),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Shopping list'), findsNothing);

      await tester.tap(find.text('Undo'));
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(find.text('Shopping list'), findsOneWidget);
      expect(find.text('5 notes'), findsOneWidget);
    });

    testWidgets('swiping a note away deletes it, and undo restores it', (
      tester,
    ) async {
      // A phone, so the notes stack in one column.
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pumpAppAt(tester, '/');

      await tester.drag(find.text('Shopping list'), const Offset(-600, 0));
      await tester.pumpAndSettle();
      expect(find.text('Shopping list'), findsNothing);
      expect(find.text('Note deleted'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();

      expect(find.text('Shopping list'), findsOneWidget);
      // It returns to its old place, between the other two.
      final welcome = tester.getTopLeft(find.text('Welcome to Sketch Notes'));
      final shopping = tester.getTopLeft(find.text('Shopping list'));
      final ideas = tester.getTopLeft(find.text('Project ideas'));
      expect(ideas.dy, lessThan(shopping.dy));
      expect(shopping.dy, lessThan(welcome.dy));
    });
  });

  group('Note model', () {
    test('Note.create generates unique IDs', () {
      final note1 = Note.create(title: 'A');
      final note2 = Note.create(title: 'B');
      expect(note1.id, isNot(equals(note2.id)));
    });

    test('Note.create defaults to the first wash and stamps both times', () {
      final before = DateTime.now();
      final note = Note.create(title: 'Defaults');
      expect(note.wash, 0);
      expect(note.content, isEmpty);
      expect(note.createdAt.isBefore(before), isFalse);
      expect(note.updatedAt, note.createdAt);
    });

    test('copyWith replaces only the given fields and keeps the identity', () {
      final note = Note.create(
        title: 'Title',
        content: 'Content',
        wash: 3,
      );
      final updated = note.copyWith(content: 'New content');
      expect(updated.title, 'Title');
      expect(updated.content, 'New content');
      expect(updated.wash, 3);
      expect(updated.id, note.id);
      expect(updated.createdAt, note.createdAt);
    });

    test('copyWith with wash changes only the wash', () {
      final note = Note.create(title: 'A', content: 'B');
      final updated = note.copyWith(wash: 1);
      expect(updated.wash, 1);
      expect(updated.title, 'A');
      expect(updated.content, 'B');
    });
  });

  group('SketchSettings', () {
    test('defaults to day parchment, gentle wobble, and medium text', () {
      const settings = SketchSettings();
      expect(settings.night, isFalse);
      expect(settings.roughness, 1.2);
      expect(settings.textSize, NoteTextSize.medium);
    });

    test('copyWith and equality cover every field', () {
      const settings = SketchSettings();
      final changed = settings.copyWith(textSize: NoteTextSize.large);
      expect(changed, isNot(settings));
      expect(changed.copyWith(textSize: NoteTextSize.medium), settings);
      expect(
        settings.copyWith(night: true).hashCode,
        isNot(settings.hashCode),
      );
    });
  });

  group('Home page', () {
    testWidgets('search bar is present with hint text', (tester) async {
      await _pumpAppAt(tester, '/');
      expect(find.text('Search notes...'), findsOneWidget);
    });

    testWidgets('search filters notes by title', (tester) async {
      await _pumpAppAt(tester, '/');

      await tester.enterText(find.byType(TextField).first, 'Shopping');
      await tester.pumpAndSettle();

      expect(find.text('Shopping list'), findsOneWidget);
      expect(find.text('Welcome to Sketch Notes'), findsNothing);
      expect(find.text('Project ideas'), findsNothing);
    });

    testWidgets('search filters notes by content', (tester) async {
      await _pumpAppAt(tester, '/');

      await tester.enterText(find.byType(TextField).first, 'coffee beans');
      await tester.pumpAndSettle();

      expect(find.text('Shopping list'), findsOneWidget);
      expect(find.text('Welcome to Sketch Notes'), findsNothing);
      expect(find.text('Project ideas'), findsNothing);
    });

    testWidgets('a search that matches nothing says so', (tester) async {
      await _pumpAppAt(tester, '/');

      await tester.enterText(find.byType(TextField).first, 'xyznonexistent');
      // The empty-state doodle boils forever, so pump past the transition
      // instead of waiting for it to settle.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('No notes match your search.'), findsOneWidget);
    });

    testWidgets('the menu button opens the drawer', (tester) async {
      await _pumpAppAt(tester, '/');

      await tester.tap(find.bySemanticsLabel('Open menu'));
      await tester.pumpAndSettle();

      expect(find.text('All notes'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('"All notes" closes the drawer and keeps new notes', (
      tester,
    ) async {
      await _pumpAppAt(tester, '/');
      await _writeNote(tester, 'Keep me');

      await tester.tap(find.bySemanticsLabel('Open menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('All notes'));
      await tester.pumpAndSettle();

      expect(find.text('All notes'), findsNothing);
      expect(find.text('Keep me'), findsOneWidget);
    });

    testWidgets('the drawer opens settings and the about dialog', (
      tester,
    ) async {
      final navigator = await _pumpAppAt(tester, '/');

      await tester.tap(find.bySemanticsLabel('Open menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Dark mode'), findsOneWidget);

      navigator.pop();
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Open menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('About'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'A hand-drawn notes app built with the skribble design system.',
        ),
        findsOneWidget,
      );
    });
  });

  group('Edit page', () {
    testWidgets('renders title and content input fields for new note', (
      tester,
    ) async {
      await tester.pumpWidget(_wrapInApp(const EditPage()));
      await tester.pumpAndSettle();

      expect(find.text('New note'), findsOneWidget);
      expect(find.text('Name your note'), findsOneWidget);
      expect(find.text('What is on your mind?'), findsOneWidget);
      expect(find.text('Create note'), findsOneWidget);
      expect(find.bySemanticsLabel('Go back'), findsOneWidget);
    });

    testWidgets('the paintbox shows every pot by name', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_wrapInApp(const EditPage()));
      await tester.pumpAndSettle();

      expect(find.text('Colour'), findsOneWidget);
      for (final name in [
        'Bubblegum',
        'Sky',
        'Sunshine',
        'Mint',
        'Grape',
        'Tangerine',
      ]) {
        expect(find.text(name), findsOneWidget);
        // Once to a screen reader, from the pot.
        expect(find.bySemanticsLabel(name), findsOneWidget);
      }
      semantics.dispose();
    });

    testWidgets('choosing a colour picks its pot and saves it', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _pumpAppAt(tester, '/');
      await tester.tap(find.bySemanticsLabel('Create new note'));
      await tester.pumpAndSettle();

      SemanticsNode pot(String name) =>
          tester.getSemantics(find.bySemanticsLabel(name));
      expect(pot('Mint'), isSemantics(isButton: true, isSelected: true));

      await tester.tap(find.text('Sky'));
      await tester.pump();
      expect(pot('Sky'), isSemantics(isSelected: true));
      expect(pot('Mint'), isSemantics(isSelected: false));

      await tester.enterText(find.byType(TextField).first, 'Blue sky');
      await tester.tap(find.text('Create note'));
      await tester.pumpAndSettle();

      final card = tester.widget<NoteCard>(
        find.ancestor(
          of: find.text('Blue sky'),
          matching: find.byType(NoteCard),
        ),
      );
      expect(card.note.wash, 1);
      semantics.dispose();
    });

    testWidgets('the preview comes into flower as the note is written', (
      tester,
    ) async {
      await tester.pumpWidget(_wrapInApp(const EditPage()));
      await tester.pumpAndSettle();
      int words() => tester.widget<WordGarden>(find.byType(WordGarden)).words;
      expect(words(), 0);
      await tester.enterText(find.byType(EditableText).first, 'Picnic plans');
      await tester.pump();
      expect(words(), 2);
      await tester.enterText(find.byType(EditableText).last, 'Lemonade');
      await tester.pump();
      expect(words(), 3);
      await tester.pumpAndSettle();
    });

    testWidgets(
      'editing an existing note pre-fills fields and shows Edit title',
      (tester) async {
        final existingNote = _sampleNote(
          title: 'My Existing Note',
          content: 'Existing content here.',
        );

        await tester.pumpWidget(
          WiredMaterialApp(
            wiredTheme: dayPaper(roughness: 1.2),
            onGenerateRoute: (settings) => MaterialPageRoute(
              settings: RouteSettings(arguments: existingNote),
              builder: (_) => const EditPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Edit note'), findsOneWidget);
        expect(find.text('Save changes'), findsOneWidget);
        final texts = tester
            .widgetList<EditableText>(find.byType(EditableText))
            .map((e) => e.controller.text);
        expect(texts, contains('My Existing Note'));
        expect(texts, contains('Existing content here.'));
      },
    );
  });

  group('Settings page', () {
    testWidgets('renders its sections and controls', (tester) async {
      await _pumpAppAt(tester, '/settings');

      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('Information'), findsOneWidget);
      expect(find.text('Dark mode'), findsOneWidget);
      expect(find.text('Indigo ink in the sunshine'), findsOneWidget);
      expect(find.text('Roughness'), findsOneWidget);
      expect(find.text('Playful'), findsOneWidget);
      expect(
        find.text('How much every line wobbles'),
        findsOneWidget,
      );
      expect(find.byType(WiredSlider), findsOneWidget);
      expect(find.text('Text size'), findsOneWidget);
      expect(find.text('Version 1.0.0'), findsOneWidget);
    });

    testWidgets('section titles are headings for screen readers', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _pumpAppAt(tester, '/settings');

      expect(
        tester.getSemantics(find.text('Appearance')),
        isSemantics(label: 'Appearance', isHeader: true),
      );
      semantics.dispose();
    });

    testWidgets('dark mode redraws the whole app on night paper', (
      tester,
    ) async {
      final navigator = await _pumpAppAt(tester, '/settings');
      // The card's own theme sits on its tint; the page's is the paper.
      final page = find.byType(Scaffold).last;
      final day = WiredTheme.of(tester.element(page));

      await tester.tap(find.byType(WiredSwitch));
      await tester.pumpAndSettle();

      final night = WiredTheme.of(tester.element(page));
      expect(night.fillColor, isNot(day.fillColor));
      expect(night.fillColor, nightPaper(roughness: 1.2).fillColor);
      expect(find.text('White ink under the moon'), findsOneWidget);

      // The home page underneath is on night paper too.
      navigator.pop();
      await tester.pumpAndSettle();
      expect(
        WiredTheme.of(tester.element(find.byType(Scaffold).first)).fillColor,
        night.fillColor,
      );
    });

    testWidgets('the roughness slider changes the app theme', (tester) async {
      await _pumpAppAt(tester, '/settings');
      final slider = tester.getRect(find.byType(WiredSlider));
      await tester.tapAt(Offset(slider.right - 14, slider.center.dy));
      await tester.pumpAndSettle();

      final theme = WiredTheme.of(tester.element(find.text('Dark mode')));
      expect(theme.roughness, greaterThan(2));
      expect(find.text('Playful'), findsNothing);
      expect(find.text('Expressive'), findsOneWidget);
    });

    testWidgets('text size scales the text across the app', (tester) async {
      await _pumpAppAt(tester, '/settings');
      double scale() => MediaQuery.textScalerOf(
        tester.element(find.text('Dark mode')),
      ).scale(14);
      expect(scale(), 14);

      await tester.tap(find.text('Large'));
      await tester.pumpAndSettle();
      expect(_settings(tester).textSize, NoteTextSize.large);
      expect(scale(), closeTo(14 * 1.3, 0.01));

      await tester.tap(find.text('Small'));
      await tester.pumpAndSettle();
      expect(scale(), closeTo(14 * 0.9, 0.01));
    });

    testWidgets('text size multiplies the system text size', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _pumpAppAt(tester, '/settings');

      await tester.ensureVisible(find.text('Large'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Large'));
      await tester.pumpAndSettle();

      final scaler = MediaQuery.textScalerOf(
        tester.element(find.text('Dark mode')),
      );
      expect(scaler.scale(14), closeTo(14 * 2 * 1.3, 0.01));
    });

    testWidgets('the about tile opens the about dialog', (tester) async {
      await _pumpAppAt(tester, '/settings');

      await tester.tap(find.text('About'));
      await tester.pumpAndSettle();

      expect(find.text('Sketch Notes'), findsWidgets);
      expect(
        find.text(
          'A hand-drawn notes app built with the skribble design system.',
        ),
        findsOneWidget,
      );
    });
  });

  group('NoteCard widget', () {
    testWidgets('renders note title', (tester) async {
      final note = _sampleNote(title: 'My Note Title');
      await tester.pumpWidget(_wrapInApp(NoteCard(note: note)));
      await tester.pumpAndSettle();

      expect(find.text('My Note Title'), findsOneWidget);
    });

    testWidgets('shows content preview', (tester) async {
      final note = _sampleNote(content: 'Short content.');
      await tester.pumpWidget(_wrapInApp(NoteCard(note: note)));
      await tester.pumpAndSettle();

      expect(find.text('Short content.'), findsOneWidget);
    });

    testWidgets('preview below delete uses the full width and opens the note', (
      tester,
    ) async {
      final note = _sampleNote(title: 'List', content: 'Shopping ' * 20);
      var edits = 0;
      var deletes = 0;
      await tester.pumpWidget(
        _wrapInApp(
          Center(
            child: SizedBox(
              width: 320,
              child: NoteCard(
                note: note,
                onTap: () => edits++,
                onDelete: () => deletes++,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final delete = tester.getRect(find.bySemanticsLabel('Delete List'));
      final preview = tester.getRect(find.text(note.content));
      expect(delete.size, const Size.square(48));
      expect(tester.getCenter(find.byType(WiredSvgIcon)), delete.center);
      expect(preview.top, greaterThanOrEqualTo(delete.bottom));
      expect(preview.right, greaterThan(delete.center.dx));
      await tester.tapAt(Offset(delete.center.dx, preview.center.dy));
      expect(edits, 1);
      expect(deletes, 0);
      await tester.tapAt(delete.topLeft + const Offset(4, 4));
      expect(deletes, 1);
      expect(edits, 1);
    });

    testWidgets('clips long content to two lines with an ellipsis', (
      tester,
    ) async {
      final note = _sampleNote(content: 'A' * 400);
      await tester.pumpWidget(_wrapInApp(NoteCard(note: note)));
      await tester.pumpAndSettle();

      final preview = tester.widget<Text>(find.text('A' * 400));
      expect(preview.maxLines, 2);
      expect(preview.overflow, TextOverflow.ellipsis);
    });

    testWidgets("washes the card in the note's colour", (tester) async {
      final note = _sampleNote(wash: 3);
      await tester.pumpWidget(_wrapInApp(NoteCard(note: note)));
      await tester.pumpAndSettle();

      final theme = dayPaper(roughness: 1.2);
      final card = tester.widget<WiredCard>(find.byType(WiredCard).first);
      expect(card.color, theme.accentAt(3));
    });

    testWidgets('shows "Untitled" when title is empty', (tester) async {
      final note = _sampleNote(title: '');
      await tester.pumpWidget(_wrapInApp(NoteCard(note: note)));
      await tester.pumpAndSettle();

      expect(find.text('Untitled'), findsOneWidget);
    });

    testWidgets('shows "new" badge when updated today', (tester) async {
      final note = _sampleNote(updatedAt: DateTime.now());
      await tester.pumpWidget(_wrapInApp(NoteCard(note: note)));
      await tester.pumpAndSettle();

      expect(find.text('new'), findsOneWidget);
    });

    testWidgets('does not show badge when updated in the past', (tester) async {
      final note = _sampleNote(updatedAt: DateTime(2020));
      await tester.pumpWidget(_wrapInApp(NoteCard(note: note)));
      await tester.pumpAndSettle();

      expect(find.text('new'), findsNothing);
    });

    testWidgets('displays formatted date', (tester) async {
      final note = _sampleNote(updatedAt: DateTime(2025, 3, 15));
      await tester.pumpWidget(_wrapInApp(NoteCard(note: note)));
      await tester.pumpAndSettle();

      expect(find.text('Mar 15, 2025'), findsOneWidget);
    });

    testWidgets('onTap callback fires when tapped', (tester) async {
      var tapped = false;
      final note = _sampleNote();
      await tester.pumpWidget(
        _wrapInApp(NoteCard(note: note, onTap: () => tapped = true)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Test Title'));
      await tester.pumpAndSettle();

      expect(tapped, isTrue);
    });
  });

  group('DrawerMenu widget', () {
    /// Pumps a scaffold with the drawer and opens it.
    Future<void> pumpOpenDrawer(WidgetTester tester) async {
      await tester.pumpWidget(
        _wrapInApp(
          WiredScaffold(
            drawer: const DrawerMenu(),
            body: Builder(
              builder: (context) => WiredButton(
                onPressed: () => Scaffold.of(context).openDrawer(),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
    }

    testWidgets('renders the header and every item', (tester) async {
      await pumpOpenDrawer(tester);

      expect(find.text('Sketch Notes'), findsOneWidget);
      expect(find.byType(WiredAvatar), findsOneWidget);
      expect(find.text('All notes'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('About'), findsOneWidget);
    });
  });
}

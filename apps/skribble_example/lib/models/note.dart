import 'package:flutter/widgets.dart';

/// A note in the Sketch Notes app.
///
/// Notes are immutable: editing one produces a copy with [copyWith], and the
/// home page swaps the copy into its list.
@immutable
class Note {
  /// Creates a note from all of its fields.
  const Note({
    required this.id,
    required this.title,
    required this.content,
    required this.wash,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Creates a new note with a generated ID based on the current time.
  factory Note.create({
    String title = '',
    String content = '',
    int wash = 0,
  }) {
    final now = DateTime.now();
    final id = '${now.millisecondsSinceEpoch}-${now.microsecond}';
    return Note(
      id: id,
      title: title,
      content: content,
      wash: wash,
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Identifies the note across edits, so the list can replace it in place.
  final String id;

  /// The heading; the card shows "Untitled" while it is empty.
  final String title;

  /// The body text.
  final String content;

  /// Which of the theme's washes the note's card is coloured in with: an
  /// index for `WiredThemeData.accentAt`, so the same note glows on night
  /// paper and day paper alike.
  final int wash;

  /// When the note was first written.
  final DateTime createdAt;

  /// When the note last changed; the card shows a "new" badge on the same day.
  final DateTime updatedAt;

  /// Returns a copy with the given fields replaced. [updatedAt] defaults to
  /// now, because every copy is an edit.
  Note copyWith({
    String? title,
    String? content,
    int? wash,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      wash: wash ?? this.wash,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';

/// A paper note that says what a picker is set to, with a doodle to match.
class PickedNote extends HookWidget {
  /// Creates a note.
  const PickedNote({
    required this.value,
    required this.caption,
    required this.doodle,
    required this.wash,
    super.key,
    this.heading,
  });

  /// A small line above the [value], such as a weekday.
  final String? heading;

  /// What was picked, in large letters.
  final String value;

  /// A friendly word about it.
  final String caption;

  /// The drawing at the top of the note.
  final WiredDoodleKind doodle;

  /// Which of the theme's washes colours the [doodle].
  final int wash;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return WiredCard(
      height: null,
      color: theme.fillColor,
      seed: wash + 7,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          WiredDoodle(
            kind: doodle,
            size: 72,
            seed: wash + 3,
            strokeWidth: theme.controlStrokeWidth,
            fillColor: theme.accentAt(wash),
          ),
          const SizedBox(height: 8),
          if (heading case final heading?)
            Text(heading, textAlign: TextAlign.center),
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 28,
              height: 1.25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(caption, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

/// A demo with a [note] standing beside it, where there is room for both.
///
/// Pickers read best at a phone's width. On a wide screen the note keeps them
/// company; on a phone the picker has the panel to itself.
class BesideNote extends HookWidget {
  /// Creates a demo [width] wide with a [note] beside it.
  const BesideNote({
    required this.width,
    required this.note,
    required this.child,
    super.key,
    this.height,
  });

  /// The widest the [child] grows.
  final double width;

  /// The height of the [child], or null for its own.
  final double? height;

  /// The note, shown when it has at least 136 pixels.
  final Widget note;

  /// The demo.
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final demo = SizedBox(height: height, child: child);
      final room = constraints.maxWidth - width - 20;
      if (room < 136) {
        // With no note the demo has the panel to itself.
        return Center(heightFactor: 1, child: demo);
      }
      return Row(
        children: [
          SizedBox(width: width, child: demo),
          const SizedBox(width: 20),
          Expanded(child: note),
        ],
      );
    },
  );
}

/// The name of [date]'s weekday.
String weekdayName(DateTime date) => const [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
][date.weekday - 1];

/// The name of the [month], counted from 1.
String monthName(int month) => const [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
][month - 1];

/// What to do outdoors at [hour], with a doodle and a wash to match.
({String caption, WiredDoodleKind doodle, int wash}) hourIdea(int hour) =>
    switch (hour) {
      < 6 => (
        caption: 'The garden is asleep',
        doodle: WiredDoodleKind.moon,
        wash: 2,
      ),
      < 11 => (
        caption: 'Hear the birds first',
        doodle: WiredDoodleKind.bird,
        wash: 1,
      ),
      < 17 => (
        caption: 'Lunch on the lawn',
        doodle: WiredDoodleKind.sun,
        wash: 2,
      ),
      < 21 => (
        caption: 'Water the pots',
        doodle: WiredDoodleKind.sprout,
        wash: 3,
      ),
      _ => (
        caption: 'Count the stars',
        doodle: WiredDoodleKind.moon,
        wash: 2,
      ),
    };

/// What is out in the garden in [month], counted from 1, with a doodle and a
/// wash to match.
({String caption, WiredDoodleKind doodle, int wash}) monthIdea(int month) =>
    switch (month) {
      1 || 2 => (
        caption: 'Snowdrops are up',
        doodle: WiredDoodleKind.sprout,
        wash: 3,
      ),
      3 || 4 => (
        caption: 'Tulips are out',
        doodle: WiredDoodleKind.flower,
        wash: 0,
      ),
      5 || 6 => (
        caption: 'Butterflies are back',
        doodle: WiredDoodleKind.butterfly,
        wash: 1,
      ),
      7 || 8 => (
        caption: 'Long, sunny days',
        doodle: WiredDoodleKind.sun,
        wash: 2,
      ),
      9 || 10 => (
        caption: 'Mushrooms and leaves',
        doodle: WiredDoodleKind.mushroom,
        wash: 5,
      ),
      _ => (
        caption: 'Plant bulbs for spring',
        doodle: WiredDoodleKind.leaf,
        wash: 3,
      ),
    };

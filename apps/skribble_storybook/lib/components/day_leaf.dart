import 'package:flutter/material.dart' show MaterialLocalizations;
import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';

import 'package:skribble_storybook/components/component_showcase.dart';

/// One day torn off a desk calendar: the month on a band of the
/// sky, and the day in
/// large numerals under it.
class DayLeaf extends HookWidget {
  /// Creates a leaf for [day].
  const DayLeaf({required this.day, super.key});

  /// The day it shows.
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final words = MaterialLocalizations.of(context);
    return Semantics(
      label: words.formatFullDate(day),
      excludeSemantics: true,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: SizedBox(
          width: 84,
          child: DemoPage(
            height: 96,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ColoredBox(
                  color: theme.activeColor,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 7, 4, 3),
                    child: Text(
                      // "Apr 25" gives the short month.
                      words.formatShortMonthDay(day).split(' ').first,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: theme.onActiveColor,
                        fontSize: 14,
                        height: 1.3,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      words.formatDecimal(day.day),
                      style: const TextStyle(
                        fontSize: 32,
                        height: 1.2,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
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

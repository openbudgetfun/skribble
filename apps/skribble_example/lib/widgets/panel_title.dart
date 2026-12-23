import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';

/// The name at the head of a panel, in a swipe of the panel's own wash, with a
/// little drawing in the corner.
///
/// Every panel in the app starts with one, so settings, a new note and the
/// tips read as pages of the same notebook.
class PanelTitle extends HookWidget {
  /// Creates a heading that reads [title].
  const PanelTitle(
    this.title, {
    required this.wash,
    required this.doodle,
    super.key,
  });

  /// The panel's name.
  final String title;

  /// Which of the theme's washes marks it.
  final int wash;

  /// What is drawn in the corner.
  final WiredDoodleKind doodle;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final colour = theme.accentAt(wash);
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Semantics(
              // Its own node, so the heading is not merged into the card.
              container: true,
              header: true,
              child: WiredHighlight(
                color: colour,
                seed: wash,
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ),
        WiredDoodle(
          kind: doodle,
          size: 36,
          seed: wash + 1,
          strokeWidth: theme.controlStrokeWidth,
          fillColor: colour,
        ),
      ],
    );
  }
}

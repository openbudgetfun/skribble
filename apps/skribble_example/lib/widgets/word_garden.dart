import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';

/// A sprout that grows into a bunch of flowers as a note is written, one for
/// each of its first few [words].
///
/// It is decoration, so screen readers pass over it.
class WordGarden extends HookWidget {
  /// Creates a garden for a note of so many [words].
  const WordGarden({required this.words, super.key});

  /// How many flowers it can hold.
  static const int size = 5;

  /// How tall the tallest flower stands.
  static const double height = 30;

  /// How many words the note has so far.
  final int words;

  /// How many words there are in [text].
  static int count(String text) => RegExp(r'\S+').allMatches(text).length;

  /// Where each flower stands from the end of the row, and how tall, in the
  /// order they come up: the first where the sprout was, and the rest around
  /// it.
  static const List<({double end, double tall})> _plot = [
    (end: 26.0, tall: 30.0),
    (end: 45.0, tall: 24.0),
    (end: 8.0, tall: 25.0),
    (end: 63.0, tall: 28.0),
    (end: 80.0, tall: 21.0),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return ExcludeSemantics(
      child: SizedBox(
        width: 100,
        height: height,
        child: Stack(
          children: [
            for (final (index, (:end, :tall)) in _plot.indexed)
              PositionedDirectional(
                end: end,
                bottom: 0,
                width: 20,
                height: tall,
                child: _Growing(
                  up: index < words,
                  child: _Flower(
                    // Every wash but the leaves' own.
                    wash: theme.accentAt(index < 3 ? index : index + 1),
                    seed: index + 1,
                  ),
                ),
              ),
            PositionedDirectional(
              end: _plot.first.end - 1,
              bottom: 0,
              child: _Growing(up: words == 0, child: const _Leaves(size: 22)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Springs [child] out of the ground, or lets it back in.
class _Growing extends HookWidget {
  const _Growing({required this.up, required this.child});

  final bool up;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: up ? 1 : 0,
    alignment: Alignment.bottomCenter,
    curve: up ? WiredCurves.bouncy : Curves.easeOut,
    duration: !WiredMotion.enabledOf(context)
        ? Duration.zero
        : up
        ? const Duration(milliseconds: 700)
        : const Duration(milliseconds: 120),
    child: child,
  );
}

/// A blossom of one [wash] on a stem with two leaves.
class _Flower extends HookWidget {
  const _Flower({required this.wash, required this.seed});

  final Color wash;
  final int seed;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.bottomCenter,
    children: [
      const _Leaves(size: 17),
      Align(
        alignment: Alignment.topCenter,
        child: WiredDoodle(
          kind: WiredDoodleKind.flower,
          size: 18,
          seed: seed,
          strokeWidth: 1.4,
          color: WiredTheme.of(context).onColor(wash),
          fillColor: wash,
        ),
      ),
    ],
  );
}

class _Leaves extends HookWidget {
  const _Leaves({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final green = theme.accentAt(3);
    return WiredDoodle(
      kind: WiredDoodleKind.sprout,
      size: size,
      strokeWidth: 1.4,
      color: theme.onColor(green),
      fillColor: green,
    );
  }
}

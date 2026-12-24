import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';

/// A sprout that grows into a bunch of flowers as a note is written, one for
/// each of its first few [words].
///
/// It is decoration, so screen readers pass over it.
class WordGarden extends HookWidget {
  /// Creates a garden for a note of so many [words].
  const WordGarden({required this.words, required this.wash, super.key});

  /// How many flowers it can hold.
  static const int size = 3;

  /// How wide a full garden is.
  static const double width = 50;

  /// How tall the tallest flower stands.
  static const double height = 36;

  /// How many words the note has so far.
  final int words;

  /// The note's own wash. No flower is of the same one, and notes of another
  /// wash grow their flowers in another order and to other heights.
  final int wash;

  /// How many words there are in [text].
  static int count(String text) => RegExp(r'\S+').allMatches(text).length;

  /// How far each flower stands from the end of the row, in the order they
  /// come up: the first where the sprout was, and the rest around it.
  static const List<double> _plot = [15, 30, 0];

  /// How tall each stands, and how wide it opens, so a bunch is never a row of
  /// three alike.
  static const List<(double, double)> _sizes = [(36, 20), (22, 15), (29, 17)];

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    // The leaves are mint, so no flower is.
    final washes = [
      for (var i = 1; i < theme.accents.length; i++)
        if ((wash + i) % theme.accents.length != 3) wash + i,
    ];
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          children: [
            for (final (index, end) in _plot.indexed)
              PositionedDirectional(
                end: end,
                bottom: 0,
                width: 20,
                height: _sizes[(index + wash) % size].$1,
                child: _Growing(
                  up: index < words,
                  child: _Flower(
                    bloom: _sizes[(index + wash) % size].$2,
                    wash: theme.accentAt(washes[index % washes.length]),
                    seed: index + wash,
                  ),
                ),
              ),
            PositionedDirectional(
              end: _plot.first - 1,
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
  const _Flower({required this.wash, required this.seed, required this.bloom});

  final Color wash;
  final int seed;

  /// How wide it opens.
  final double bloom;

  @override
  Widget build(BuildContext context) {
    final ink = WiredTheme.of(context).onColor(wash);
    return CustomPaint(
      // From the ground to the middle of the bloom, however tall it stands.
      painter: _StemPainter(
        ink,
        bend: seed.isEven ? 1.6 : -1.6,
        top: bloom / 2,
      ),
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          const _Leaves(size: 15),
          Align(
            alignment: Alignment.topCenter,
            child: WiredDoodle(
              kind: WiredDoodleKind.flower,
              size: bloom,
              seed: seed,
              strokeWidth: 1.4,
              color: ink,
              fillColor: wash,
            ),
          ),
        ],
      ),
    );
  }
}

/// A stem with a little [bend] in it, up to [top] from the top.
class _StemPainter extends CustomPainter {
  const _StemPainter(this.color, {required this.bend, required this.top});

  final Color color;
  final double bend;
  final double top;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.width / 2;
    canvas.drawPath(
      Path()
        ..moveTo(middle, size.height - 1.5)
        ..quadraticBezierTo(
          middle + bend,
          (size.height + top) / 2,
          middle,
          top,
        ),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.4,
    );
  }

  @override
  bool shouldRepaint(_StemPainter old) =>
      color != old.color || bend != old.bend || top != old.top;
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

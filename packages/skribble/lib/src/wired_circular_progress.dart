import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'wired_base.dart';
import 'wired_theme.dart';

/// A circular progress indicator: a hand-drawn ring coloured in with the
/// theme's `activeColor` as far as the work has come, like `WiredProgress`
/// bent round.
///
/// Give [value] from 0 to 1 to show how far along something is; leave it
/// null while the amount is unknown and the arc spins instead. The spin
/// stops as soon as a value arrives.
class WiredCircularProgress extends HookWidget {
  /// How far along, from 0 to 1, or null when unknown.
  final double? value;

  /// The width and height of the indicator.
  final double size;

  /// The width of the progress arc.
  final double strokeWidth;

  /// Accessible description, such as "Uploading photos".
  final String? semanticLabel;

  /// Creates a hand-drawn circular progress indicator.
  const WiredCircularProgress({
    super.key,
    this.value,
    this.size = 48.0,
    this.strokeWidth = 8,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final isIndeterminate = value == null;
    final controller = useAnimationController(
      duration: const Duration(seconds: 2),
    );

    useEffect(() {
      // A determinate arc holds still: a spinner left running would keep
      // scheduling frames for a value that no longer changes.
      if (isIndeterminate) {
        controller.repeat();
      } else {
        controller.stop();
      }
      return null;
    }, [isIndeterminate]);

    final rotation = useAnimation(controller) * 2 * pi;
    return Semantics(
      label: semanticLabel,
      value: isIndeterminate ? null : '${(value!.clamp(0, 1) * 100).round()}%',
      // The spin repaints on its own, without the page around it.
      child: buildWiredElement(
        child: SizedBox(
          width: size,
          height: size,
          // WiredProgress bent into a ring: a paper track between two inked
          // circles, with the finished part coloured in.
          child: CustomPaint(
            painter: _RingPainter(
              progress: isIndeterminate ? 0.3 : value!.clamp(0, 1).toDouble(),
              rotation: isIndeterminate ? rotation : 0,
              strokeWidth: strokeWidth,
              color: theme.activeColor,
              trackColor: theme.fillColor,
              ink: theme.borderColor,
              inkWidth: theme.controlStrokeWidth,
              roughness: theme.drawConfig.roughness,
              seed: theme.drawConfig.seed,
            ),
          ),
        ),
      ),
    );
  }
}

/// Paints the ring. Its two edges wander a little, as a circle drawn by hand
/// does, and the colour follows the same edges, so ink and marker always
/// meet.
class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.rotation,
    required this.strokeWidth,
    required this.color,
    required this.trackColor,
    required this.ink,
    required this.inkWidth,
    required this.roughness,
    required this.seed,
  });

  final double progress;
  final double rotation;
  final double strokeWidth;

  /// The finished part.
  final Color color;

  /// The paper under it.
  final Color trackColor;

  /// The outlines.
  final Color ink;
  final double inkWidth;
  final double roughness;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final room = max(0.0, size.shortestSide / 2 - inkWidth);
    // The wander stays well inside the band, so the edges never cross.
    final wander = min(room * .035, strokeWidth * .12) * min(roughness, 2);
    final outer = room - wander * 1.5;
    final inner = max(0.0, outer - strokeWidth);

    Offset edge(double radius, double angle, int hand) {
      final phase = (seed + hand) * 1.7;
      final r =
          radius +
          wander *
              (.45 * sin(2 * angle + phase) +
                  .55 * sin(3 * angle + 2.3 * phase));
      return centre + Offset(cos(angle), sin(angle)) * max(0, r);
    }

    /// An edge from [start] through [sweep], in steps a pen would smooth over.
    List<Offset> run(double radius, int hand, double start, double sweep) {
      final steps = max(2, (sweep.abs() * 12).ceil());
      return [
        for (var i = 0; i <= steps; i++)
          edge(radius, start + sweep * i / steps, hand),
      ];
    }

    Path band(double start, double sweep) => Path()
      ..addPolygon([
        ...run(outer, 1, start, sweep),
        ...run(inner, 2, start, sweep).reversed,
      ], true);

    const top = -pi / 2;
    canvas.drawPath(band(top, 2 * pi), Paint()..color = trackColor);
    if (progress > 0) {
      canvas.drawPath(
        band(top + rotation, 2 * pi * progress),
        Paint()..color = color,
      );
    }

    final pen = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = inkWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // A stroke across the band at each end of the finished part, so the value
    // never rests on the colour alone.
    if (progress > 0 && progress < 1) {
      for (final angle in [
        top + rotation,
        top + rotation + 2 * pi * progress,
      ]) {
        canvas.drawLine(edge(inner, angle, 2), edge(outer, angle, 1), pen);
      }
    }
    for (final (radius, hand) in [(outer, 1), (inner, 2)]) {
      if (radius <= inkWidth) continue;
      canvas.drawPath(
        Path()..addPolygon(run(radius, hand, top, 2 * pi), true),
        pen,
      );
      // The pen comes round to where it began and runs on a little past it.
      final start = top - .1 * hand;
      final tail = run(radius, hand, start, .7);
      canvas.drawPath(
        Path()..addPolygon([
          for (final (i, point) in tail.indexed)
            point +
                (point - centre) /
                    max(1, radius) *
                    (wander * .9 * sin(pi * i / (tail.length - 1))),
        ], false),
        pen,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      rotation != oldDelegate.rotation ||
      strokeWidth != oldDelegate.strokeWidth ||
      color != oldDelegate.color ||
      trackColor != oldDelegate.trackColor ||
      ink != oldDelegate.ink ||
      inkWidth != oldDelegate.inkWidth ||
      roughness != oldDelegate.roughness ||
      seed != oldDelegate.seed;
}

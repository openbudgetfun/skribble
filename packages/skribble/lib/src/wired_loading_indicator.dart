import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'wired_loader.dart';
import 'wired_theme.dart';

/// A hand-drawn loading indicator with organic animation.
///
/// Displays a sketchy circular spinner that rotates with a slightly
/// irregular motion, fitting the skribble hand-drawn aesthetic.
///
/// ## Example
///
/// ```dart
/// WiredLoadingIndicator(
///   size: 32,
///   color: Colors.blue,
/// )
/// ```
class WiredLoadingIndicator extends HookWidget {
  /// The size of the loading indicator in logical pixels.
  final double size;

  /// The color of the loading indicator. Defaults to theme border color.
  final Color? color;

  /// The stroke width of the hand-drawn circle.
  final double strokeWidth;

  /// Creates a hand-drawn loading indicator.
  const WiredLoadingIndicator({
    super.key,
    this.size = 24.0,
    this.color,
    this.strokeWidth = 2.0,
  });

  @override
  Widget build(BuildContext context) => WiredLoader(
    size: size,
    color: color ?? WiredTheme.of(context).borderColor,
    strokeWidth: strokeWidth,
    duration: const Duration(milliseconds: 1200),
  );
}

/// A slim, hand-drawn circular progress indicator, like `WiredSlider`'s track
/// bent round.
///
/// A ribbon in the theme's `activeColor`, edged in ink, runs round a thin ink
/// circle as far as [value], or sweeps while [value] is null. The sweep stops
/// once a value arrives. `WiredCircularProgress` is the broader ring.
///
/// ## Example
///
/// ```dart
/// WiredCircularProgressIndicator(
///   value: 0.7, // 70% complete
///   size: 48,
/// )
/// ```
class WiredCircularProgressIndicator extends HookWidget {
  /// The progress value from 0.0 to 1.0, or null for indeterminate.
  final double? value;

  /// The size of the progress indicator in logical pixels.
  final double size;

  /// The color of the finished part. Defaults to the theme's `activeColor`.
  final Color? color;

  /// The color of the track, as broad as the finished part. Without one the
  /// track is a thin line of ink.
  final Color? backgroundColor;

  /// The width of the finished part, inside its ink.
  final double strokeWidth;

  /// Accessible description, such as "Uploading photos".
  final String? semanticLabel;

  /// Creates a hand-drawn circular progress indicator.
  const WiredCircularProgressIndicator({
    super.key,
    this.value,
    this.size = 48.0,
    this.color,
    this.backgroundColor,
    this.strokeWidth = 3.0,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);

    final controller = useAnimationController(
      duration: const Duration(milliseconds: 1200),
    );

    final indeterminate = value == null;
    useEffect(() {
      // Only the indeterminate sweep moves; a value stops the clock so the
      // indicator stops scheduling frames.
      if (indeterminate) {
        controller.repeat();
      } else {
        controller.stop();
      }
      return null;
    }, [indeterminate]);

    final indicator = AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _WiredCircularProgressPainter(
              value: value ?? controller.value,
              color: color ?? theme.activeColor,
              backgroundColor: backgroundColor,
              strokeWidth: strokeWidth,
              ink: theme.borderColor,
              inkWidth: theme.controlStrokeWidth,
              seed: theme.drawConfig.seed,
              isIndeterminate: indeterminate,
            ),
          ),
        );
      },
    );

    return Semantics(
      label: semanticLabel,
      value: indeterminate ? null : '${(value!.clamp(0, 1) * 100).round()}%',
      child: indicator,
    );
  }
}

/// Paints the ring. Its radius wanders a little on the way round, as a circle
/// drawn by hand does.
class _WiredCircularProgressPainter extends CustomPainter {
  _WiredCircularProgressPainter({
    required this.value,
    required this.color,
    required this.backgroundColor,
    required this.strokeWidth,
    required this.ink,
    required this.inkWidth,
    required this.seed,
    required this.isIndeterminate,
  });

  final double value;
  final Color color;
  final Color? backgroundColor;
  final double strokeWidth;

  /// The pen around the finished part, and along the rest of the way.
  final Color ink;
  final double inkWidth;
  final int seed;
  final bool isIndeterminate;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final room = size.shortestSide / 2 - strokeWidth / 2 - inkWidth;
    if (room <= 0) return;
    final wander = math.min(1.2, room * .03);
    final radius = room - wander;
    final phase = seed * 1.7;

    /// The circle from [start] through [sweep], in steps too short to see.
    Path arc(double start, double sweep, {bool close = false}) {
      final steps = math.max(2, (sweep.abs() * 12).ceil());
      return Path()..addPolygon([
        for (var i = 0; i <= steps; i++)
          () {
            final angle = start + sweep * i / steps;
            final r =
                radius +
                wander *
                    (.45 * math.sin(2 * angle + phase) +
                        .55 * math.sin(3 * angle + 2.3 * phase));
            return centre + Offset(math.cos(angle), math.sin(angle)) * r;
          }(),
      ], close);
    }

    Paint pen(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(
      arc(0, 2 * math.pi, close: true),
      switch (backgroundColor) {
        final track? => pen(track, strokeWidth),
        null => pen(ink, inkWidth),
      },
    );
    final sweep = isIndeterminate
        ? math.pi * 1.5
        : 2 * math.pi * value.clamp(0, 1);
    if (sweep <= 0) return;
    final start = isIndeterminate ? value * 2 * math.pi : -math.pi / 2;
    final done = arc(start, sweep, close: sweep >= 2 * math.pi);
    canvas
      ..drawPath(done, pen(ink, strokeWidth + inkWidth * 2))
      ..drawPath(done, pen(color, strokeWidth));
  }

  @override
  bool shouldRepaint(_WiredCircularProgressPainter oldDelegate) =>
      value != oldDelegate.value ||
      color != oldDelegate.color ||
      backgroundColor != oldDelegate.backgroundColor ||
      strokeWidth != oldDelegate.strokeWidth ||
      ink != oldDelegate.ink ||
      inkWidth != oldDelegate.inkWidth ||
      seed != oldDelegate.seed ||
      isIndeterminate != oldDelegate.isIndeterminate;
}

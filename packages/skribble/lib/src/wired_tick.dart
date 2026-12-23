import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'motion/wired_curves.dart';
import 'motion/wired_motion.dart';

/// The tick in a checked box: one flick of a thick pen, drawn on as the box is
/// checked.
///
/// Internal to the library. It fills the box it is given.
class WiredTick extends HookWidget {
  /// Draws a tick in [color] while [checked].
  const WiredTick({super.key, required this.checked, required this.color});

  /// Whether the tick shows.
  final bool checked;

  /// The ink.
  final Color color;

  @override
  Widget build(BuildContext context) {
    final controller = useAnimationController(
      duration: const Duration(milliseconds: 180),
      reverseDuration: const Duration(milliseconds: 90),
      initialValue: checked ? 1 : 0,
    );
    final moves = WiredMotion.enabledOf(context);
    useEffect(() {
      if (!moves) {
        controller.value = checked ? 1 : 0;
      } else {
        unawaited(checked ? controller.forward() : controller.reverse());
      }
      return null;
    }, [checked, moves]);
    return CustomPaint(
      painter: _TickPainter(progress: controller, color: color),
      child: const SizedBox.expand(),
    );
  }
}

class _TickPainter extends CustomPainter {
  _TickPainter({required this.progress, required this.color})
    : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final amount = WiredCurves.pen.transform(progress.value);
    if (amount == 0) return;
    // Down in a short stroke, then up and past it in a long, slightly bowed
    // one, as a hand flicks a tick.
    final tick = Path()
      ..moveTo(size.width * .2, size.height * .49)
      ..quadraticBezierTo(
        size.width * .33,
        size.height * .57,
        size.width * .415,
        size.height * .7,
      )
      ..quadraticBezierTo(
        size.width * .56,
        size.height * .43,
        size.width * .8,
        size.height * .27,
      );
    final metric = tick.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * amount),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.shortestSide * .107
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_TickPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

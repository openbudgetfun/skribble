import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'design_tokens.g.dart';
import 'motion/wired_curves.dart';
import 'motion/wired_motion.dart';
import 'wired_choice_style.dart';

/// The tick in a checked box: one flick of a thick pen, drawn on as the box is
/// checked.
///
/// Internal to the library. It fills the box it is given.
class WiredTick extends HookWidget {
  /// Draws a tick in [color] while [checked].
  const WiredTick({
    super.key,
    required this.checked,
    required this.color,
    required this.tickSize,
  });

  /// Whether the tick shows.
  final bool checked;

  /// The ink.
  final Color color;

  /// How far the flick reaches.
  final WiredTickSize tickSize;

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
      painter: _TickPainter(
        progress: controller,
        color: color,
        reach: switch (tickSize) {
          WiredTickSize.small => kSkribbleChoiceSmallTick,
          WiredTickSize.full => 1,
        },
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _TickPainter extends CustomPainter {
  _TickPainter({
    required this.progress,
    required this.color,
    required this.reach,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  /// The tick's share of its full width. Its pen stays as thick.
  final double reach;

  @override
  void paint(Canvas canvas, Size size) {
    final amount = WiredCurves.pen.transform(progress.value);
    if (amount == 0) return;
    double across(double at) => size.width * (.5 + (at - .5) * reach);
    double down(double at) => size.height * (.485 + (at - .485) * reach);
    // Down in a short stroke, then up and past it in a long, slightly bowed
    // one, as a hand flicks a tick.
    final tick = Path()
      ..moveTo(across(.2), down(.49))
      ..quadraticBezierTo(
        across(.33),
        down(.57),
        across(.415),
        down(.7),
      )
      ..quadraticBezierTo(
        across(.56),
        down(.43),
        across(.8),
        down(.27),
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
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.reach != reach;
}

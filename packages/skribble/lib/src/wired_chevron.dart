import 'package:flutter/widgets.dart';

/// Internal to the library: not exported.
///
/// A month arrow drawn as a single pen stroke with round ends, pointing to
/// the next month when [next] is true and the previous one otherwise.
class WiredChevronPainter extends CustomPainter {
  /// Creates a chevron painter.
  const WiredChevronPainter({required this.next, required this.color});

  /// Whether the chevron points to the next month (to the right).
  final bool next;

  /// The pen colour.
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final d = size.shortestSide * 0.13;
    final dir = next ? 1.0 : -1.0;
    final path = Path()
      ..moveTo(c.dx - d * 0.6 * dir, c.dy - d * 1.1)
      // A slight bow in each arm, as a hand draws it.
      ..quadraticBezierTo(
        c.dx + d * 0.2 * dir,
        c.dy - d * 0.5,
        c.dx + d * 0.6 * dir,
        c.dy,
      )
      ..quadraticBezierTo(
        c.dx + d * 0.1 * dir,
        c.dy + d * 0.6,
        c.dx - d * 0.55 * dir,
        c.dy + d * 1.1,
      );
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(WiredChevronPainter old) =>
      old.next != next || old.color != color;
}

import 'package:flutter/widgets.dart';

/// A highlighter swipe across a day cell: a broad, slightly tilted band
/// with chiselled ends, the shape `WiredHighlight` leaves behind a number.
///
/// Internal to the library. Every calendar marks its days with it.
class WiredDayMark extends OutlinedBorder {
  /// Creates a mark, inked around with [ring] on a selected day.
  const WiredDayMark({super.side, this.ring = BorderSide.none});

  /// The ink around the swipe on a selected day. The [side] the picker sets
  /// for today is drawn as a stroke under the number instead.
  final BorderSide ring;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  Path _swipe(Rect rect) {
    // A rounded band two thirds as tall as the cell, tipped a few degrees
    // like a quick pass of a chisel marker.
    final band = Rect.fromCenter(
      center: rect.center,
      width: rect.width * 0.96,
      height: rect.height * 0.68,
    );
    final tilt = Matrix4.identity()
      ..translateByDouble(rect.center.dx, rect.center.dy, 0, 1)
      ..rotateZ(-0.06)
      ..translateByDouble(-rect.center.dx, -rect.center.dy, 0, 1);
    return (Path()..addRRect(
          RRect.fromRectAndCorners(
            band,
            topLeft: Radius.circular(band.height * 0.5),
            bottomLeft: Radius.circular(band.height * 0.3),
            topRight: Radius.circular(band.height * 0.3),
            bottomRight: Radius.circular(band.height * 0.5),
          ),
        ))
        .transform(tilt.storage);
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => _swipe(rect);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => _swipe(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (ring.style != BorderStyle.none) {
      canvas.drawPath(_swipe(rect), ring.toPaint());
      return;
    }
    if (side.style == BorderStyle.none || side.width == 0) return;
    final reach = rect.width * .22;
    final y = rect.center.dy + rect.height * .28;
    canvas.drawPath(
      Path()
        ..moveTo(rect.center.dx - reach, y)
        ..quadraticBezierTo(
          rect.center.dx,
          y + 2,
          rect.center.dx + reach,
          y - 1,
        ),
      side.toPaint()..strokeCap = StrokeCap.round,
    );
  }

  @override
  ShapeBorder scale(double t) =>
      WiredDayMark(side: side.scale(t), ring: ring.scale(t));

  @override
  WiredDayMark copyWith({BorderSide? side}) =>
      WiredDayMark(side: side ?? this.side, ring: ring);
}

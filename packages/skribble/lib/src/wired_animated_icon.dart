import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'wired_base.dart';
import 'wired_theme.dart';

/// An icon that morphs between two shapes as an animation runs.
///
/// [AnimatedIcons.menu_arrow] and [AnimatedIcons.menu_close] are drawn with
/// skribble's own pen: three strokes, a little uneven, that swing into an
/// arrow or a cross. The other icons keep Material's smooth morph, in
/// skribble's text colour.
///
/// Use `WiredDraw` with rough icon geometry for a hand-drawn reveal.
class WiredAnimatedIcon extends HookWidget {
  /// The animated icon data (e.g. [AnimatedIcons.menu_arrow]).
  final AnimatedIconData icon;

  /// The animation progress (0.0 to 1.0).
  final Animation<double> progress;

  /// The color of the icon.
  final Color? color;

  /// The size of the icon.
  final double? size;

  /// Semantic label.
  final String? semanticLabel;

  /// Text direction for the icon.
  final TextDirection? textDirection;

  /// Creates an animated icon that morphs [icon] as [progress] runs.
  const WiredAnimatedIcon({
    super.key,
    required this.icon,
    required this.progress,
    this.color,
    this.size,
    this.semanticLabel,
    this.textDirection,
  });

  /// Creates a menu that crosses its strokes into a close mark.
  const WiredAnimatedIcon.menuClose({
    super.key,
    required this.progress,
    this.color,
    this.size,
    this.semanticLabel,
    this.textDirection,
  }) : icon = AnimatedIcons.menu_close;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final arrow = icon == AnimatedIcons.menu_arrow;
    if (arrow || icon == AnimatedIcons.menu_close) {
      final side = size ?? IconTheme.of(context).size ?? 24;
      final rtl =
          (textDirection ?? Directionality.of(context)) == TextDirection.rtl;
      return buildWiredElement(
        child: Semantics(
          label: semanticLabel,
          child: SizedBox.square(
            dimension: side,
            child: CustomPaint(
              painter: _MenuStrokes(
                progress: progress,
                arrow: arrow,
                rtl: rtl,
                color: color ?? theme.textColor,
              ),
            ),
          ),
        ),
      );
    }
    return buildWiredElement(
      child: AnimatedIcon(
        icon: icon,
        progress: progress,
        color: color ?? theme.textColor,
        size: size,
        semanticLabel: semanticLabel,
        textDirection: textDirection,
      ),
    );
  }
}

/// Three pen strokes that swing from a menu into a back arrow or a cross.
class _MenuStrokes extends CustomPainter {
  _MenuStrokes({
    required this.progress,
    required this.arrow,
    required this.rtl,
    required this.color,
  }) : super(repaint: progress);

  final Animation<double> progress;

  /// Whether the strokes end as an arrow, or else as a cross.
  final bool arrow;
  final bool rtl;
  final Color color;

  /// Where each stroke starts and ends on a 24-pixel grid, and how far it
  /// bows in between: no two are ruled alike.
  static const _menu = [
    (Offset(4.2, 6.7), Offset(19.6, 6.3), .5),
    (Offset(4, 12.2), Offset(18.6, 11.9), -.45),
    (Offset(4.4, 17.4), Offset(20, 17.8), .4),
  ];
  static const _arrow = [
    (Offset(4.4, 12), Offset(10.6, 5.6), .35),
    (Offset(4.6, 12.1), Offset(19.8, 11.8), -.4),
    (Offset(4.4, 12), Offset(10.9, 18.2), -.35),
  ];
  static const _cross = [
    (Offset(5.8, 5.9), Offset(18.3, 18.1), .5),
    (Offset(12, 12), Offset(12, 12), 0.0),
    (Offset(5.7, 18.2), Offset(18.2, 5.7), .45),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value.clamp(0.0, 1.0);
    if (rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    canvas.scale(size.width / 24, size.height / 24);
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.9;
    for (final (i, (from, to, bow)) in _menu.indexed) {
      final (endFrom, endTo, endBow) = (arrow ? _arrow : _cross)[i];
      final a = Offset.lerp(from, endFrom, t)!;
      final b = Offset.lerp(to, endTo, t)!;
      final along = b - a;
      // The middle stroke of a cross has shrunk away.
      if (along.distance < .1) continue;
      final aside = Offset(-along.dy, along.dx) / along.distance;
      final middle = (a + b) / 2 + aside * (bow + (endBow - bow) * t) * 2;
      canvas.drawPath(
        Path()
          ..moveTo(a.dx, a.dy)
          ..quadraticBezierTo(middle.dx, middle.dy, b.dx, b.dy),
        pen,
      );
    }
  }

  @override
  bool shouldRepaint(_MenuStrokes old) =>
      old.progress != progress ||
      old.arrow != arrow ||
      old.rtl != rtl ||
      old.color != color;
}

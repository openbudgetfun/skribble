import 'package:flutter/widgets.dart';
import 'package:skribble/skribble.dart';

/// The paper and pen line of a control that stands on a map, such as a zoom
/// button or a credit.
///
/// It answers the way skribble's own buttons do: the paper soaks up the
/// theme's active colour under a mouse and again when pressed, and keyboard
/// focus draws a band of that colour round it, held in by a line in full ink.
class WiredMapControlSurface extends StatelessWidget {
  /// Draws the surface of a control in the given state.
  const WiredMapControlSurface({
    required this.radius,
    required this.lineColor,
    required this.lineWidth,
    super.key,
    this.hovered = false,
    this.pressed = false,
    this.focused = false,
  });

  /// The corner radius of the control's own line.
  final double radius;

  /// The colour of the control's own line.
  final Color lineColor;

  /// The width of the control's own line.
  final double lineWidth;

  /// Whether a mouse is over the control.
  final bool hovered;

  /// Whether the control is held down.
  final bool pressed;

  /// Whether the control shows keyboard focus.
  final bool focused;

  /// How far the ring runs outside the control.
  static const double _gap = 4;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final paper = theme.fillColor;
    final soaked = theme.pressedColor();
    Widget line({
      required double outset,
      required double corner,
      required Color color,
      required double width,
      required Color fill,
    }) => Positioned(
      left: -outset,
      top: -outset,
      right: -outset,
      bottom: -outset,
      child: WiredCanvas(
        fillerType: RoughFilter.solidFiller,
        painter: WiredRoundedRectangleBase(
          borderRadius: BorderRadius.all(Radius.circular(corner)),
          fillColor: fill,
          borderColor: color,
          strokeWidth: width,
        ),
      ),
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (focused)
          line(
            outset: _gap,
            corner: radius + _gap,
            color: theme.borderColor,
            width: theme.strokeWidth,
            fill: theme.activeColor,
          ),
        line(
          outset: 0,
          corner: radius,
          color: lineColor,
          width: lineWidth,
          fill: pressed
              ? soaked
              : hovered
              ? WiredPalette.mix(soaked, paper, .5)
              : paper,
        ),
      ],
    );
  }
}

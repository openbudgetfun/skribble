import 'package:flutter/widgets.dart';
import 'package:skribble/skribble.dart';

/// Shows the ring that skribble draws round a control the keyboard is on,
/// without moving the reader's own focus.
class ShownFocus extends StatelessWidget {
  /// Puts the ring round [child], whose corners have a radius of [radius].
  const ShownFocus({required this.child, super.key, this.radius = 10});

  /// The control that looks focused.
  final Widget child;

  /// The corner radius of [child]'s own outline.
  final double radius;

  /// How far the ring's line runs outside the control's box, and how far the
  /// control's own line runs inside it.
  static const double _gap = 4;
  static const double _inset = 3;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final outer = BorderRadius.circular(radius + _gap + _inset);
    final line = -_gap - theme.inkExtent / 2;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          left: -_gap,
          top: -_gap,
          right: -_gap,
          bottom: -_gap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.fillColor,
              border: Border.all(color: theme.activeColor, width: _gap),
              borderRadius: outer,
            ),
          ),
        ),
        child,
        Positioned.fill(
          left: line,
          top: line,
          right: line,
          bottom: line,
          child: IgnorePointer(
            child: WiredCanvas(
              painter: WiredRoundedRectangleBase(
                borderRadius: outer,
                strokeWidth: theme.strokeWidth,
                borderColor: theme.borderColor,
              ),
              seed: 7,
              fillerType: RoughFilter.noFiller,
            ),
          ),
        ),
      ],
    );
  }
}

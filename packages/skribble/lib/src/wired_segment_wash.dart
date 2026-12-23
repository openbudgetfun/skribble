import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'motion/wired_ink_response.dart';
import 'wired_base.dart';
import 'wired_palette.dart';
import 'wired_theme.dart';

/// The look of a choice that was made and then switched off.
///
/// Internal to the library.
extension WiredSwitchedOffChoice on WiredThemeData {
  /// The wash of a chosen chip or segment that is switched off: a breath of
  /// [disabledTextColor] on the paper, so it still stands out beside its
  /// neighbours once the marker is gone. A control with a tick, a dot, or a
  /// knob shows its choice without one.
  Color get chosenOffColor =>
      WiredPalette.mix(disabledTextColor, fillColor, .16);
}

/// The bare paper under a row of joined segments, so the row stands out from
/// a tinted panel.
///
/// Internal to the library. It sits just inside the row's ink outline, which
/// goes on top.
class WiredSegmentPaper extends HookWidget {
  /// Creates the paper for a row whose outline has corners of [radius].
  const WiredSegmentPaper({super.key, this.radius = 8, this.color});

  /// The corner radius of the row's outline.
  final double radius;

  /// The paper's colour. Null uses the theme's.
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(WiredSegmentWash._inset),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? WiredTheme.of(context).fillColor,
        borderRadius: BorderRadius.circular(radius),
      ),
    ),
  );
}

/// The wash behind a segment in a row of joined segments: the marker on a
/// selected one, and nothing on the others until they are hovered or held.
///
/// Internal to the library. The wash sits just inside the row's ink outline
/// and follows its rounded ends, so its colour never pokes past the pen.
///
/// The row's outline and dividers go on top. With an [outline], the segment
/// is also inked all the way round in the full pen, as a selected chip is.
class WiredSegmentWash extends HookWidget {
  /// Creates the wash for one segment.
  const WiredSegmentWash({
    super.key,
    required this.color,
    required this.isFirst,
    required this.isLast,
    this.radius = 8,
    this.outline,
    this.enabled = true,
  });

  /// The colour of the wash. Null leaves the row's paper bare.
  final Color? color;

  /// Whether the segment can be picked, and so reacts to being hovered and
  /// held.
  final bool enabled;

  /// Whether this is the row's first segment, with rounded start corners.
  final bool isFirst;

  /// Whether this is the row's last segment, with rounded end corners.
  final bool isLast;

  /// The corner radius of the row's outline.
  final double radius;

  /// The full pen's colour around the segment, or null for the wash alone.
  final Color? outline;

  /// How far the ink outline sits inside its box.
  static const double _inset = 3;

  @override
  Widget build(BuildContext context) {
    final corner = Radius.circular(radius);
    final theme = WiredTheme.of(context);
    final pressed = !enabled ? null : theme.pressedColor(color);
    final reaction = pressed == null ? null : WiredInkResponse.washOf(context);
    Widget paper(Color? color) => DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadiusDirectional.horizontal(
          start: isFirst ? corner : Radius.zero,
          end: isLast ? corner : Radius.zero,
        ),
      ),
    );
    final wash = Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        isFirst ? _inset : 0,
        _inset,
        isLast ? _inset : 0,
        _inset,
      ),
      child: reaction == null
          ? paper(color)
          : AnimatedBuilder(
              animation: reaction,
              builder: (context, _) => paper(
                Color.lerp(
                  color ?? pressed!.withValues(alpha: 0),
                  pressed,
                  reaction.value,
                ),
              ),
            ),
    );
    final outline = this.outline;
    if (outline == null) return wash;

    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.expand,
      children: [
        wash,
        PositionedDirectional(
          // A canvas keeps its ink inside its box, so an inner edge reaches
          // past the join to land the pen on it.
          start: isFirst ? 0 : -_inset,
          end: isLast ? 0 : -_inset,
          top: 0,
          bottom: 0,
          child: WiredCanvas(
            painter: WiredRoundedRectangleBase(
              strokeWidth: theme.strokeWidth,
              borderRadius: BorderRadiusDirectional.horizontal(
                start: isFirst ? corner : const Radius.circular(2),
                end: isLast ? corner : const Radius.circular(2),
              ).resolve(Directionality.of(context)),
              borderColor: outline,
            ),
            fillerType: RoughFilter.noFiller,
          ),
        ),
      ],
    );
  }
}

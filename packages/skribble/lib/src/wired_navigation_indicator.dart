import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'design_tokens.g.dart';
import 'motion/wired_curves.dart';
import 'motion/wired_draw.dart';
import 'motion/wired_motion.dart';
import 'wired_base.dart';
import 'wired_focus_frame.dart';
import 'wired_icon.dart';
import 'wired_icon_scale.dart';
import 'wired_theme.dart';

/// How long a navigation indicator takes to pop in and draw its ink.
const Duration kWiredNavigationIndicatorDuration = Duration(milliseconds: 420);

/// The marker pill behind the selected icon of every navigation bar and rail,
/// so a chosen place looks the same wherever it is chosen. It grows with its
/// icon beside large text.
Size wiredMarkerPill(BuildContext context) =>
    kWiredMarkerPill * wiredControlSize(context, 1);

/// The size of a [wiredMarkerPill] at the normal text size.
const Size kWiredMarkerPill = Size(60, 36);

/// The hand-drawn wash behind a selected navigation destination.
///
/// Internal to the library. When [visible] turns on, the wash pops in on a
/// spring and its outline draws itself on, unless motion is off. [child]
/// (the icon, or the icon and label of an extended rail) sits on top and
/// stays put while the wash animates.
class WiredNavigationIndicator extends HookWidget {
  /// Creates an indicator around [child].
  const WiredNavigationIndicator({
    super.key,
    required this.visible,
    required this.color,
    required this.radius,
    required this.child,
    this.width,
    this.height,
    this.padding = EdgeInsets.zero,
    this.duration = kWiredNavigationIndicatorDuration,
    this.seed,
    this.showRing = true,
  });

  /// Whether the wash is drawn.
  final bool visible;

  /// The wash colour.
  final Color color;

  /// The corner radius of the wash.
  final double radius;

  /// The content drawn on the wash.
  final Widget child;

  /// A fixed width for the wash. Null sizes it to [child] plus [padding].
  final double? width;

  /// A minimum height for the wash. Null sizes it to [child] plus [padding].
  final double? height;

  /// Space between [child] and the edge of the wash.
  final EdgeInsetsGeometry padding;

  /// How long the wash takes to pop in and draw.
  final Duration duration;

  /// Varies the hand behind the wash.
  final int? seed;

  /// Whether the focus ring goes round the wash. A destination with its label
  /// underneath wears one round both, in a [WiredDestinationRing].
  final bool showRing;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final animate = WiredMotion.enabledOf(context) && duration > Duration.zero;
    final wash = WiredCanvas(
      painter: WiredRoundedRectangleBase(
        strokeWidth: theme.strokeWidth,
        borderRadius: BorderRadius.circular(radius),
        fillColor: color,
        borderColor: theme.borderColor,
      ),
      seed: seed,
      washColor: theme.pressedColor(color),
      fillerType: RoughFilter.solidFiller,
    );

    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: width ?? 0,
        maxWidth: width ?? double.infinity,
        minHeight: height ?? 0,
      ),
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // The pill's place reacts to the mouse before it is picked.
          Positioned.fill(
            child: visible
                ? WiredFocusFrame(
                    focused: showRing ? null : false,
                    radius: radius,
                    child: const SizedBox(),
                  )
                : WiredBacking(
                    radius: radius,
                    gap: kWiredFocusRingGap,
                    showRing: showRing,
                    child: const SizedBox(),
                  ),
          ),
          if (visible)
            Positioned.fill(
              child: animate
                  ? WiredDraw(
                      duration: duration,
                      curve: WiredCurves.pen,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.6, end: 1),
                        duration: duration,
                        curve: WiredCurves.springy,
                        builder: (context, scale, child) =>
                            Transform.scale(scale: scale, child: child),
                        child: wash,
                      ),
                    )
                  : wash,
            ),
          Padding(padding: padding, child: child),
        ],
      ),
    );
  }
}

/// A destination's icon and the label under it, with one focus ring round both.
///
/// Internal to the library. The destination's tap area is wider and taller;
/// the ring hugs what is drawn in it, with room to breathe at the sides of the
/// label and under it.
class WiredDestinationRing extends StatelessWidget {
  /// Puts a focus ring round [children], set one under the other.
  const WiredDestinationRing({super.key, required this.children});

  /// The indicator, and the label if it shows.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Center(
    heightFactor: 1,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        // Past the words without moving them.
        const Positioned(
          left: -3,
          top: 0,
          right: -3,
          bottom: -4,
          child: WiredFocusFrame(
            radius: kSkribbleRadiusInput,
            gap: 3,
            paper: false,
            child: SizedBox.expand(),
          ),
        ),
        Column(mainAxisSize: MainAxisSize.min, children: children),
      ],
    ),
  );
}

/// A destination's icon, with an optional badge over its top corner.
///
/// Internal to the library. A [badge] of `''` draws a dot; any other text
/// draws a pill around it. Like Material's navigation badges, the badge
/// starts near the icon's end edge and grows away from it, so a long count
/// never covers the glyph.
class WiredNavigationIcon extends HookWidget {
  /// Creates a destination icon.
  const WiredNavigationIcon({
    super.key,
    required this.icon,
    required this.color,
    this.badge,
    this.size = 24,
  });

  /// The glyph.
  final IconData icon;

  /// The glyph colour.
  final Color color;

  /// The badge text, `''` for a dot, or null for no badge.
  final String? badge;

  /// The glyph size.
  final double size;

  @override
  Widget build(BuildContext context) {
    final size = wiredControlSize(context, this.size);
    final glyph = WiredIcon(icon: icon, color: color, size: size);
    final badge = this.badge;
    if (badge == null) return glyph;
    final dot = badge.isEmpty;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        glyph,
        PositionedDirectional(
          // A dot overlaps the corner; a pill starts four fifths across, so
          // it hangs past the glyph instead of covering it.
          start: dot ? size - 10 : size * 0.8,
          top: dot ? -4 : -10,
          child: WiredNavigationCount(dot ? null : badge),
        ),
      ],
    );
  }
}

/// The hand-drawn dot or pill of a destination badge, washed with the
/// theme's first accent like `WiredBadge`.
///
/// Internal to the library. [WiredNavigationIcon] hangs it from the glyph,
/// and an extended rail sets it at the end of the row.
class WiredNavigationCount extends HookWidget {
  /// Creates a badge reading [label], or a dot when it is null.
  const WiredNavigationCount(this.label, {super.key});

  /// The text in the pill, or null for a dot.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final fill = theme.accentAt(0);
    final label = this.label;
    if (label == null) {
      return SizedBox.square(
        dimension: 14,
        child: WiredCanvas(
          painter: WiredCircleBase(
            strokeWidth: theme.strokeWidth,
            fillColor: fill,
            diameterRatio: 0.9,
            borderColor: theme.borderColor,
          ),
          fillerType: RoughFilter.solidFiller,
        ),
      );
    }
    return Stack(
      children: [
        Positioned.fill(
          child: WiredCanvas(
            painter: WiredRoundedRectangleBase(
              strokeWidth: theme.strokeWidth,
              fillColor: fill,
              borderColor: theme.borderColor,
              borderRadius: const BorderRadius.all(Radius.circular(11)),
            ),
            fillerType: RoughFilter.solidFiller,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Text(
            label,
            maxLines: 1,
            style: TextStyle(
              color: theme.onColor(fill),
              // Readable numerals: 13 pixels, bold.
              fontSize: 13,
              fontWeight: FontWeight.bold,
              height: 1.2,
            ),
          ),
        ),
      ],
    );
  }
}

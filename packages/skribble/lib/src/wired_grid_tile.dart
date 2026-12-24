import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'design_tokens.g.dart';
import 'motion/wired_ink_response.dart';
import 'wired_activatable.dart';
import 'wired_base.dart';
import 'wired_theme.dart';

/// A grid tile with a hand-drawn outline and optional header/footer bars.
///
/// Mirrors Material's `GridTile`: the [child] fills the tile, while [header]
/// and [footer] are stacked on top of it (top and bottom respectively). All
/// three are cut to the outline's rounded corners, like a photo with an inked
/// frame.
/// A tile that can be tapped is glazed with the theme's `activeColor` while it is
/// hovered and held, and wears a hand-drawn focus ring for the keyboard.
///
/// Typical usage inside a [GridView]:
///
/// ```dart
/// WiredGridTile(
///   onTap: () => print('tapped'),
///   footer: const WiredGridTileBar(title: Text('Gallery item')),
///   child: const ColoredBox(color: Color(0xFFDDDDDD)),
/// )
/// ```
class WiredGridTile extends HookWidget {
  /// The tile content, painted edge-to-edge beneath the bars and cut to the
  /// outline.
  final Widget child;

  /// Optional widget shown above the child, anchored to the top edge.
  final Widget? header;

  /// Optional widget shown above the child, anchored to the bottom edge.
  final Widget? footer;

  /// Called when the tile is tapped.
  final VoidCallback? onTap;

  /// <!-- {=dartSemanticLabelOptional|trim|linePrefix:"  /// "} -->
  /// Optional semantic label for accessibility.
  /// <!-- {/dartSemanticLabelOptional} -->
  final String? semanticLabel;

  /// Creates a grid tile around [child] with optional [header] and [footer] bars.
  const WiredGridTile({
    super.key,
    required this.child,
    this.header,
    this.footer,
    this.onTap,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return Semantics(
      container: onTap != null,
      label: semanticLabel,
      button: onTap != null,
      child: buildWiredElement(
        child: WiredActivatable(
          onActivate: onTap,
          ringRadius: _radius,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Padding(
                // Under the line wherever the hand wanders.
                padding: const EdgeInsets.all(2),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(_radius - 1),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      WiredInkRest(child: child),
                      if (header != null)
                        Positioned(top: 0, left: 0, right: 0, child: header!),
                      if (footer != null)
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: _GridTileFoot(child: footer!),
                        ),
                      if (onTap != null) const Positioned.fill(child: _Glaze()),
                    ],
                  ),
                ),
              ),
              IgnorePointer(
                child: WiredCanvas(
                  painter: WiredRoundedRectangleBase(
                    borderRadius: BorderRadius.circular(_radius),
                    strokeWidth: theme.surfaceStrokeWidth,
                    borderColor: theme.surfaceBorderColor(),
                  ),
                  fillerType: RoughFilter.noFiller,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const double _radius = kSkribbleRadiusInput;
}

/// A thin coat of colour over the picture of a tile that is hovered or held.
/// The picture hides the paper that other controls colour in.
class _Glaze extends StatelessWidget {
  const _Glaze();

  @override
  Widget build(BuildContext context) {
    final color = WiredTheme.of(context).activeColor;
    final wash = WiredInkResponse.washOf(context);
    if (wash == null) return const SizedBox();
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: wash,
        builder: (context, _) =>
            ColoredBox(color: color.withValues(alpha: wash.value * .4)),
      ),
    );
  }
}

/// Tells a [WiredGridTileBar] that it stands at the foot of its tile, so its
/// line goes along the top, against the picture.
class _GridTileFoot extends InheritedWidget {
  const _GridTileFoot({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_GridTileFoot>() != null;

  @override
  bool updateShouldNotify(_GridTileFoot oldWidget) => false;
}

/// A bar for use as [WiredGridTile.header] or [WiredGridTile.footer].
///
/// Mirrors Material's `GridTileBar`: a translucent horizontal strip
/// containing a [leading] widget, the [title] (with optional [subtitle])
/// and a [trailing] widget. A hand-drawn line parts the bar from the picture:
/// under a header, over a footer.
class WiredGridTileBar extends HookWidget {
  /// Foreground color for text and icons.
  final Color? color;

  /// Background color of the bar. Defaults to a translucent paper tone.
  final Color? backgroundColor;

  /// The bar's least height. It grows when large text needs more room.
  final double height;

  /// Spacing between the [leading], [title] and [trailing] widgets.
  final double titleSpacing;

  /// Widget shown at the start of the bar.
  final Widget? leading;

  /// Primary text of the bar.
  final Widget? title;

  /// Secondary text shown below [title].
  final Widget? subtitle;

  /// Widget shown at the end of the bar.
  final Widget? trailing;

  /// Creates a grid tile bar. [height] defaults to 56 and [titleSpacing] to 16
  /// logical pixels.
  const WiredGridTileBar({
    super.key,
    this.color,
    this.backgroundColor,
    this.height = 56,
    this.titleSpacing = 16,
    this.leading,
    this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final barColor = backgroundColor ?? theme.fillColor.withValues(alpha: 0.85);
    final foot = _GridTileFoot.of(context);

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(child: ColoredBox(color: barColor)),
          // Hand-drawn edge so the bar reads as sketched, not machine-cut.
          PositionedDirectional(
            top: foot ? 0 : null,
            bottom: foot ? null : 0,
            start: 0,
            end: 0,
            child: SizedBox(
              height: theme.inkExtent,
              child: WiredCanvas(
                painter: WiredLineBase(
                  strokeWidth: theme.surfaceStrokeWidth,
                  x1: 0,
                  y1: foot ? 1 : theme.inkExtent - 1,
                  x2: double.infinity,
                  y2: foot ? 1 : theme.inkExtent - 1,
                  borderColor: theme.surfaceBorderColor(),
                ),
                fillerType: RoughFilter.noFiller,
              ),
            ),
          ),
          // The Stack centres the row and grows with it, so the bar is at
          // least [height] tall and taller when large text needs it.
          // The ink padding keeps the title and subtitle clear of the
          // hand-drawn edge, even when large text makes the bar grow.
          Padding(
            padding: kWiredInkPadding,
            child: Row(
              children: [
                if (leading != null) ...[
                  leading!,
                  SizedBox(width: titleSpacing),
                ],
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (title != null)
                        DefaultTextStyle.merge(
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: color ?? theme.textColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                          child: title!,
                        ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        DefaultTextStyle.merge(
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color:
                                color ?? theme.textColor.withValues(alpha: 0.7),
                            fontSize: 14,
                          ),
                          child: subtitle!,
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  SizedBox(width: titleSpacing),
                  trailing!,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'generated/skribble_glyphs.g.dart';
import 'wired_base.dart';
import 'wired_icon.dart';
import 'wired_theme.dart';

/// A hand-drawn version of Flutter's [ReorderableListView].
///
/// Each item is wrapped in a sketchy rounded-rectangle border.
/// The drag handle has a hand-drawn grip icon drawn via [WiredCanvas].
class WiredReorderableListView extends HookWidget {
  /// The list of items to display. Each must have a unique [Key].
  final List<Widget> children;

  /// Called when a child is dropped into a new position.
  final ReorderCallback onReorder;

  /// Padding around the entire list.
  final EdgeInsets padding;

  /// The least height of each item's hand-drawn border. Items grow when
  /// their content or large text needs more room.
  final double itemHeight;

  /// Border radius of item cards.
  final double borderRadius;

  /// The room between one item and the next, in logical pixels.
  final double spacing;

  /// Whether to show the drag handle on each item.
  final bool showDragHandle;

  /// Creates a reorderable list. [itemHeight] defaults to 56,
  /// [borderRadius] to 8, and [spacing] to 6 logical pixels.
  const WiredReorderableListView({
    super.key,
    required this.children,
    required this.onReorder,
    this.padding = const EdgeInsets.all(8),
    this.itemHeight = 56,
    this.borderRadius = 8,
    this.spacing = 6,
    this.showDragHandle = true,
  }) : assert(spacing >= 0);

  @override
  Widget build(BuildContext context) {
    return buildWiredElement(
      child: ReorderableListView(
        onReorder: onReorder,
        padding: padding,
        proxyDecorator: _proxyDecorator,
        buildDefaultDragHandles: !showDragHandle,
        children: [
          for (var i = 0; i < children.length; i++)
            _WiredReorderableItem(
              key: children[i].key,
              index: i,
              height: itemHeight,
              borderRadius: borderRadius,
              spacing: spacing,
              showDragHandle: showDragHandle,
              child: children[i],
            ),
        ],
      ),
    );
  }

  Widget _proxyDecorator(Widget child, int index, Animation<double> animation) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(animation.value);
        final elevation = _lerpDouble(0, 6, t);
        return Material(
          elevation: elevation,
          color: Colors.transparent,
          shadowColor: Colors.black26,
          borderRadius: BorderRadius.circular(borderRadius),
          child: child,
        );
      },
    );
  }

  static double _lerpDouble(double a, double b, double t) => a + (b - a) * t;
}

class _WiredReorderableItem extends HookWidget {
  final Widget child;
  final int index;
  final double height;
  final double borderRadius;
  final double spacing;
  final bool showDragHandle;

  const _WiredReorderableItem({
    super.key,
    required this.child,
    required this.index,
    required this.height,
    required this.borderRadius,
    required this.spacing,
    required this.showDragHandle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final item = ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: Stack(
        // The row sits in the middle of the item, clear of the ink.
        alignment: AlignmentDirectional.centerStart,
        children: [
          Positioned.fill(
            child: WiredCanvas(
              painter: WiredRoundedRectangleBase(
                strokeWidth: theme.surfaceStrokeWidth,
                borderRadius: BorderRadius.circular(borderRadius),
                fillColor: theme.fillColor,
                borderColor: theme.surfaceBorderColor(),
              ),
              fillerType: RoughFilter.solidFiller,
            ),
          ),
          Padding(
            // The content keeps the ink's breathing room from the border.
            padding: EdgeInsetsDirectional.only(
              start: showDragHandle ? 4 : 12,
              end: 12,
              top: 8,
              bottom: 8,
            ),
            child: Row(
              children: [
                if (showDragHandle)
                  ReorderableDragStartListener(
                    index: index,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: WiredSvgIcon(
                        data: SkribbleGlyphs.grip,
                        color: theme.textColor,
                        size: 24,
                      ),
                    ),
                  ),
                Expanded(child: child),
              ],
            ),
          ),
        ],
      ),
    );
    return Padding(
      // Half above and half below, so a lifted row stays centred on its slot.
      padding: EdgeInsets.symmetric(vertical: spacing / 2),
      child: item,
    );
  }
}
